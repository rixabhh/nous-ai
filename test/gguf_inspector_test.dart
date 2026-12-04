import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nous/features/local_models/data/gguf_inspector.dart';
import 'package:nous/features/local_models/domain/gguf_metadata.dart';

void main() {
  group('GgufHeaderParser', () {
    const parser = GgufHeaderParser();

    test('parses fit metadata and skips unrelated arrays', () {
      final metadata = parser.parse(_validHeader());

      expect(metadata.version, 3);
      expect(metadata.tensorCount, 42);
      expect(metadata.quantization, 'Q4_K_M');
      expect(metadata.architecture, 'qwen2');
      expect(metadata.contextLength, 32768);
      expect(metadata.blockCount, 2);
      expect(metadata.attentionHeadCount, 4);
      expect(metadata.attentionHeadCountKv, 2);
      expect(metadata.kvCacheBytesPerToken, 64);
    });

    test('rejects non-GGUF input', () {
      final bytes = _validHeader()..[0] = 0;

      expect(() => parser.parse(bytes), throwsA(isA<GgufFormatException>()));
    });

    test('rejects unsupported versions', () {
      final bytes = _validHeader();
      ByteData.sublistView(bytes).setUint32(4, 4, Endian.little);

      expect(
        () => parser.parse(bytes),
        throwsA(
          isA<GgufFormatException>().having(
            (error) => error.message,
            'message',
            contains('version 4'),
          ),
        ),
      );
    });

    test('rejects a truncated metadata value', () {
      final bytes = _validHeader();

      expect(
        () => parser.parse(Uint8List.sublistView(bytes, 0, bytes.length - 2)),
        throwsA(isA<GgufFormatException>()),
      );
    });
  });

  group('GgufInspector', () {
    test('reads only HEAD and the first 64 KB from a remote file', () async {
      final header = _validHeader();
      final requests = <String>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        requests.add('${request.method}:${request.headers.value('range')}');
        if (request.method == 'HEAD') {
          request.response.contentLength = 123456;
        } else {
          request.response.statusCode = HttpStatus.partialContent;
          request.response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes 0-${header.length - 1}/123456',
          );
          request.response.contentLength = header.length;
          request.response.add(header);
        }
        await request.response.close();
      });
      final inspector = GgufInspector.testing(allowedHosts: {'127.0.0.1'});

      final result = await inspector.inspectRemote(
        Uri.parse('http://127.0.0.1:${server.port}/model.gguf'),
      );

      expect(result.fileSizeBytes, 123456);
      expect(result.metadata.architecture, 'qwen2');
      expect(requests, [
        'HEAD:null',
        'GET:bytes=0-${GgufHeaderParser.maxHeaderBytes - 1}',
      ]);
    });

    test('rejects a server that ignores the range request', () async {
      final header = _validHeader();
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response.contentLength = request.method == 'HEAD'
            ? 123456
            : header.length;
        if (request.method != 'HEAD') request.response.add(header);
        await request.response.close();
      });
      final inspector = GgufInspector.testing(allowedHosts: {'127.0.0.1'});

      expect(
        inspector.inspectRemote(
          Uri.parse('http://127.0.0.1:${server.port}/model.gguf'),
        ),
        throwsA(
          isA<GgufFormatException>().having(
            (error) => error.message,
            'message',
            contains('bounded'),
          ),
        ),
      );
    });

    test('inspects a local file without reading model weights', () async {
      final directory = await Directory.systemTemp.createTemp('nous_gguf_');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/model.gguf');
      final header = _validHeader();
      await file.writeAsBytes([...header, ...List.filled(100, 0)]);

      final result = await GgufInspector().inspectLocal(file.path);

      expect(result.fileSizeBytes, header.length + 100);
      expect(result.metadata.contextLength, 32768);
    });

    test('production inspector rejects non-Hugging-Face URLs', () {
      expect(
        GgufInspector().inspectRemote(
          Uri.parse('https://example.com/model.gguf'),
        ),
        throwsA(isA<GgufFormatException>()),
      );
    });
  });
}

Uint8List _validHeader() {
  final entries = <_Entry>[
    const _Entry('general.architecture', 8, 'qwen2'),
    const _Entry('general.file_type', 4, 15),
    const _Entry('tokenizer.test', 9, [1, 2, 3]),
    const _Entry('qwen2.context_length', 4, 32768),
    const _Entry('qwen2.block_count', 4, 2),
    const _Entry('qwen2.embedding_length', 4, 16),
    const _Entry('qwen2.attention.head_count', 4, 4),
    const _Entry('qwen2.attention.head_count_kv', 4, 2),
  ];
  final output = BytesBuilder(copy: false)
    ..add([0x47, 0x47, 0x55, 0x46])
    ..add(_uint32(3))
    ..add(_uint64(42))
    ..add(_uint64(entries.length));
  for (final entry in entries) {
    output
      ..add(_string(entry.key))
      ..add(_uint32(entry.type));
    switch (entry.type) {
      case 4:
        output.add(_uint32(entry.value as int));
      case 8:
        output.add(_string(entry.value as String));
      case 9:
        final values = entry.value as List<int>;
        output
          ..add(_uint32(4))
          ..add(_uint64(values.length));
        for (final value in values) {
          output.add(_uint32(value));
        }
    }
  }
  return output.takeBytes();
}

Uint8List _string(String value) {
  final bytes = Uint8List.fromList(value.codeUnits);
  return (BytesBuilder(copy: false)
        ..add(_uint64(bytes.length))
        ..add(bytes))
      .takeBytes();
}

Uint8List _uint32(int value) {
  final data = ByteData(4)..setUint32(0, value, Endian.little);
  return data.buffer.asUint8List();
}

Uint8List _uint64(int value) {
  final data = ByteData(8)..setUint64(0, value, Endian.little);
  return data.buffer.asUint8List();
}

class _Entry {
  const _Entry(this.key, this.type, this.value);

  final String key;
  final int type;
  final Object value;
}
