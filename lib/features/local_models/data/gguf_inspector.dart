import 'dart:io';
import 'dart:typed_data';

import 'package:nous/features/local_models/domain/gguf_metadata.dart';

class GgufInspection {
  const GgufInspection({required this.fileSizeBytes, required this.metadata});

  final int fileSizeBytes;
  final GgufMetadata metadata;
}

class GgufInspector {
  GgufInspector({Set<String> allowedHosts = const {'huggingface.co'}})
    : _allowedHosts = Set.unmodifiable(allowedHosts),
      _requireHttps = true;

  GgufInspector.testing({required Set<String> allowedHosts})
    : _allowedHosts = Set.unmodifiable(allowedHosts),
      _requireHttps = false;

  final Set<String> _allowedHosts;
  final bool _requireHttps;
  static const _parser = GgufHeaderParser();
  static const _networkTimeout = Duration(seconds: 20);

  Future<GgufInspection> inspectLocal(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw const GgufFormatException('The model file is missing.');
    }
    final size = await file.length();
    if (size < 24) {
      throw const GgufFormatException('The model file is too small.');
    }
    final handle = await file.open();
    try {
      final bytes = await handle.read(
        size < GgufHeaderParser.maxHeaderBytes
            ? size
            : GgufHeaderParser.maxHeaderBytes,
      );
      return GgufInspection(
        fileSizeBytes: size,
        metadata: _parser.parse(Uint8List.fromList(bytes)),
      );
    } finally {
      await handle.close();
    }
  }

  Future<GgufInspection> inspectRemote(Uri uri) async {
    _validateRemoteUri(uri);
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15)
      ..autoUncompress = false;
    try {
      final fileSize = await _readContentLength(client, uri);
      final header = await _readHeaderRange(client, uri, fileSize);
      return GgufInspection(
        fileSizeBytes: fileSize,
        metadata: _parser.parse(header),
      );
    } on GgufFormatException {
      rethrow;
    } catch (_) {
      throw const GgufFormatException(
        'The remote GGUF metadata could not be inspected.',
      );
    } finally {
      client.close(force: true);
    }
  }

  void _validateRemoteUri(Uri uri) {
    if ((_requireHttps && uri.scheme != 'https') ||
        (!_requireHttps && uri.scheme != 'http') ||
        !_allowedHosts.contains(uri.host.toLowerCase()) ||
        uri.userInfo.isNotEmpty ||
        uri.fragment.isNotEmpty) {
      throw const GgufFormatException(
        'Only direct HTTPS Hugging Face model links can be inspected.',
      );
    }
  }

  Future<int> _readContentLength(HttpClient client, Uri uri) async {
    final request = await client.openUrl('HEAD', uri);
    _setHeaders(request);
    final response = await request.close().timeout(_networkTimeout);
    await response.drain<void>().timeout(_networkTimeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const GgufFormatException('The model file is not available.');
    }
    final linkedSize = int.tryParse(
      response.headers.value('x-linked-size') ?? '',
    );
    final size = linkedSize ?? response.contentLength;
    if (size <= 0) {
      throw const GgufFormatException(
        'The model host did not report a file size.',
      );
    }
    return size;
  }

  Future<Uint8List> _readHeaderRange(
    HttpClient client,
    Uri uri,
    int expectedFileSize,
  ) async {
    final request = await client.getUrl(uri);
    _setHeaders(request);
    request.headers.set(
      HttpHeaders.rangeHeader,
      'bytes=0-${GgufHeaderParser.maxHeaderBytes - 1}',
    );
    final response = await request.close().timeout(_networkTimeout);
    if (response.statusCode != HttpStatus.partialContent) {
      throw const GgufFormatException(
        'The model host does not support bounded header inspection.',
      );
    }
    final contentRange = response.headers.value(HttpHeaders.contentRangeHeader);
    final rangeMatch = contentRange == null
        ? null
        : RegExp(r'^bytes 0-\d+/(\d+)$').firstMatch(contentRange);
    if (rangeMatch == null ||
        int.tryParse(rangeMatch.group(1)!) != expectedFileSize) {
      throw const GgufFormatException(
        'The model host returned inconsistent range metadata.',
      );
    }

    final output = BytesBuilder(copy: false);
    await for (final chunk in response.timeout(_networkTimeout)) {
      final remaining = GgufHeaderParser.maxHeaderBytes - output.length;
      if (remaining <= 0) break;
      output.add(
        chunk.length <= remaining ? chunk : chunk.sublist(0, remaining),
      );
      if (output.length == GgufHeaderParser.maxHeaderBytes) break;
    }
    if (output.length < 24) {
      throw const GgufFormatException('The remote GGUF header is truncated.');
    }
    return output.takeBytes();
  }
}

void _setHeaders(HttpClientRequest request) {
  request.followRedirects = true;
  request.maxRedirects = 8;
  request.headers.set(HttpHeaders.acceptHeader, 'application/octet-stream');
  request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
  request.headers.set(HttpHeaders.userAgentHeader, 'Nous/1.0 GGUF inspector');
}
