import 'dart:convert';
import 'dart:typed_data';

class GgufMetadata {
  const GgufMetadata({
    required this.version,
    required this.tensorCount,
    required this.metadataCount,
    required this.fileType,
    required this.architecture,
    required this.contextLength,
    required this.blockCount,
    required this.embeddingLength,
    required this.attentionHeadCount,
    required this.attentionHeadCountKv,
    required this.kvCacheBytesPerToken,
  });

  final int version;
  final int tensorCount;
  final int metadataCount;
  final int? fileType;
  final String architecture;
  final int contextLength;
  final int blockCount;
  final int embeddingLength;
  final int attentionHeadCount;
  final int attentionHeadCountKv;

  /// F16 K/V cache bytes per token, matching the current local runtime.
  final int kvCacheBytesPerToken;

  String get quantization => switch (fileType) {
    0 => 'F32',
    1 => 'F16',
    2 => 'Q4_0',
    7 => 'Q8_0',
    8 => 'Q5_0',
    10 => 'Q2_K',
    11 => 'Q3_K_S',
    12 => 'Q3_K_M',
    13 => 'Q3_K_L',
    14 => 'Q4_K_S',
    15 => 'Q4_K_M',
    16 => 'Q5_K_S',
    17 => 'Q5_K_M',
    18 => 'Q6_K',
    32 => 'BF16',
    _ => 'Unknown',
  };
}

class GgufFormatException implements Exception {
  const GgufFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GgufHeaderParser {
  const GgufHeaderParser();

  static const maxHeaderBytes = 64 * 1024;
  static const _maxMetadataEntries = 100000;
  static const _maxKeyBytes = 1024;

  GgufMetadata parse(Uint8List bytes) {
    final reader = _GgufReader(bytes);
    final magic = reader.readBytes(4);
    if (ascii.decode(magic, allowInvalid: true) != 'GGUF') {
      throw const GgufFormatException('The file does not start with GGUF.');
    }

    final version = reader.readUint32();
    if (version < 2 || version > 3) {
      throw GgufFormatException('GGUF version $version is not supported.');
    }
    final tensorCount = reader.readUint64();
    final metadataCount = reader.readUint64();
    if (tensorCount > 10000000) {
      throw const GgufFormatException('The GGUF tensor count is not credible.');
    }
    if (metadataCount > _maxMetadataEntries) {
      throw const GgufFormatException(
        'The GGUF metadata entry count is not credible.',
      );
    }

    final values = <String, Object>{};
    final seenKeys = <String>{};
    for (var index = 0; index < metadataCount; index++) {
      final key = reader.readString(maxBytes: _maxKeyBytes);
      if (key.isEmpty || !seenKeys.add(key)) {
        throw const GgufFormatException(
          'The GGUF metadata contains an empty or duplicate key.',
        );
      }
      final type = reader.readUint32();
      final value = reader.readValue(type);
      if (_isFitMetadataKey(key)) values[key] = value;

      final metadata = _tryBuild(
        version: version,
        tensorCount: tensorCount,
        metadataCount: metadataCount,
        values: values,
        allowDefaultKvHeads: key.startsWith('tokenizer.'),
      );
      if (metadata != null) return metadata;
    }

    final metadata = _tryBuild(
      version: version,
      tensorCount: tensorCount,
      metadataCount: metadataCount,
      values: values,
      allowDefaultKvHeads: true,
    );
    if (metadata != null) return metadata;

    throw const GgufFormatException(
      'The first 64 KB does not contain enough model metadata.',
    );
  }

  GgufMetadata? _tryBuild({
    required int version,
    required int tensorCount,
    required int metadataCount,
    required Map<String, Object> values,
    required bool allowDefaultKvHeads,
  }) {
    final architecture = values['general.architecture'];
    if (architecture is! String || architecture.isEmpty) return null;

    final prefix = '$architecture.';
    final contextLength = _positiveInt(values['${prefix}context_length']);
    final blockCount = _positiveInt(values['${prefix}block_count']);
    final embeddingLength = _positiveInt(values['${prefix}embedding_length']);
    final headCount = _positiveInt(values['${prefix}attention.head_count']);
    if (contextLength == null ||
        blockCount == null ||
        embeddingLength == null ||
        headCount == null) {
      return null;
    }

    final kvHeadValue = values['${prefix}attention.head_count_kv'];
    final kvHeadCount = _positiveInt(kvHeadValue);
    if (kvHeadCount == null && !allowDefaultKvHeads) return null;
    final defaultHeadLength = embeddingLength ~/ headCount;
    if (defaultHeadLength <= 0 || embeddingLength % headCount != 0) {
      throw const GgufFormatException(
        'The GGUF attention dimensions are inconsistent.',
      );
    }
    final keyLength =
        _positiveInt(values['${prefix}attention.key_length']) ??
        defaultHeadLength;
    final valueLength =
        _positiveInt(values['${prefix}attention.value_length']) ??
        defaultHeadLength;

    return GgufMetadata(
      version: version,
      tensorCount: tensorCount,
      metadataCount: metadataCount,
      fileType: values['general.file_type'] is int
          ? values['general.file_type']! as int
          : null,
      architecture: architecture,
      contextLength: contextLength,
      blockCount: blockCount,
      embeddingLength: embeddingLength,
      attentionHeadCount: headCount,
      attentionHeadCountKv: kvHeadCount ?? headCount,
      kvCacheBytesPerToken:
          blockCount *
          (kvHeadCount ?? headCount) *
          (keyLength + valueLength) *
          2,
    );
  }
}

bool _isFitMetadataKey(String key) =>
    key == 'general.architecture' ||
    key == 'general.file_type' ||
    key.endsWith('.context_length') ||
    key.endsWith('.block_count') ||
    key.endsWith('.embedding_length') ||
    key.endsWith('.attention.head_count') ||
    key.endsWith('.attention.head_count_kv') ||
    key.endsWith('.attention.key_length') ||
    key.endsWith('.attention.value_length');

int? _positiveInt(Object? value) => value is int && value > 0 ? value : null;

class _GgufReader {
  _GgufReader(this.bytes) : data = ByteData.sublistView(bytes);

  final Uint8List bytes;
  final ByteData data;
  int offset = 0;

  Uint8List readBytes(int count) {
    if (count < 0 || offset + count > bytes.length) {
      throw const GgufFormatException('The GGUF header is truncated.');
    }
    final value = Uint8List.sublistView(bytes, offset, offset + count);
    offset += count;
    return value;
  }

  int readUint8() => readBytes(1)[0];

  int readInt8() {
    final start = offset;
    readBytes(1);
    return data.getInt8(start);
  }

  int readUint16() {
    final start = offset;
    readBytes(2);
    return data.getUint16(start, Endian.little);
  }

  int readInt16() {
    final start = offset;
    readBytes(2);
    return data.getInt16(start, Endian.little);
  }

  int readUint32() {
    final start = offset;
    readBytes(4);
    return data.getUint32(start, Endian.little);
  }

  int readInt32() {
    final start = offset;
    readBytes(4);
    return data.getInt32(start, Endian.little);
  }

  int readUint64() {
    final start = offset;
    readBytes(8);
    return data.getUint64(start, Endian.little);
  }

  int readInt64() {
    final start = offset;
    readBytes(8);
    return data.getInt64(start, Endian.little);
  }

  double readFloat32() {
    final start = offset;
    readBytes(4);
    return data.getFloat32(start, Endian.little);
  }

  double readFloat64() {
    final start = offset;
    readBytes(8);
    return data.getFloat64(start, Endian.little);
  }

  String readString({int? maxBytes}) {
    final length = readUint64();
    if (maxBytes != null && length > maxBytes) {
      throw const GgufFormatException('A GGUF metadata key is too long.');
    }
    try {
      return utf8.decode(readBytes(length), allowMalformed: false);
    } on FormatException {
      throw const GgufFormatException('GGUF metadata is not valid UTF-8.');
    }
  }

  Object readValue(int type) => switch (type) {
    0 => readUint8(),
    1 => readInt8(),
    2 => readUint16(),
    3 => readInt16(),
    4 => readUint32(),
    5 => readInt32(),
    6 => readFloat32(),
    7 => readUint8() != 0,
    8 => readString(),
    9 => _readArray(),
    10 => readUint64(),
    11 => readInt64(),
    12 => readFloat64(),
    _ => throw const GgufFormatException(
      'The GGUF metadata uses an unknown value type.',
    ),
  };

  Object _readArray() {
    final elementType = readUint32();
    if (elementType == 9 || elementType > 12) {
      throw const GgufFormatException('The GGUF array type is invalid.');
    }
    final count = readUint64();
    final fixedSize = switch (elementType) {
      0 || 1 || 7 => 1,
      2 || 3 => 2,
      4 || 5 || 6 => 4,
      10 || 11 || 12 => 8,
      _ => null,
    };
    if (fixedSize != null) {
      readBytes(count * fixedSize);
      return const <Object>[];
    }
    for (var index = 0; index < count; index++) {
      readString();
    }
    return const <Object>[];
  }
}
