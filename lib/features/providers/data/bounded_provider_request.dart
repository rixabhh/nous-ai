import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

const providerDiscoveryTimeout = Duration(seconds: 12);
const providerDiscoveryMaxBytes = 1024 * 1024;

Future<Map<String, dynamic>> getBoundedProviderJson(
  Dio dio,
  String url, {
  required Map<String, String> headers,
  Duration timeout = providerDiscoveryTimeout,
  int maxBytes = providerDiscoveryMaxBytes,
}) {
  final cancelToken = CancelToken();
  return _readBoundedProviderJson(
    dio,
    url,
    headers: headers,
    maxBytes: maxBytes,
    cancelToken: cancelToken,
  ).timeout(
    timeout,
    onTimeout: () {
      cancelToken.cancel('Provider discovery timed out.');
      throw TimeoutException('Provider discovery timed out.', timeout);
    },
  );
}

Future<Map<String, dynamic>> _readBoundedProviderJson(
  Dio dio,
  String url, {
  required Map<String, String> headers,
  required int maxBytes,
  required CancelToken cancelToken,
}) async {
  if (maxBytes <= 0) throw ArgumentError.value(maxBytes, 'maxBytes');
  final response = await dio.get<ResponseBody>(
    url,
    cancelToken: cancelToken,
    options: Options(
      headers: headers,
      responseType: ResponseType.stream,
      followRedirects: false,
      receiveTimeout: providerDiscoveryTimeout,
      sendTimeout: providerDiscoveryTimeout,
    ),
  );
  final body = response.data;
  if (body == null) throw const FormatException('Empty provider response.');

  final bytes = BytesBuilder(copy: false);
  await for (final chunk in body.stream) {
    if (bytes.length + chunk.length > maxBytes) {
      throw const FormatException('Provider response is too large.');
    }
    bytes.add(chunk);
  }
  final decoded = jsonDecode(utf8.decode(bytes.takeBytes()));
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Provider response must be a JSON object.');
  }
  return decoded;
}
