// api_client.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class ApiClient {
  String appBaseUrl = 'https://dummyjson.com';

  late Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: appBaseUrl,
        headers: {'Content-Type': 'application/json'},
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: true,
          error: true,
          compact: true,
          maxWidth: 90,
          enabled: kDebugMode,
        ),
      );
    }

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            print(options.data);
          }
          // Add authorization token to all requests here if needed
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            return handler.next(error);
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<Response> getData(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.get(
        url,
        queryParameters: query,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      return Response(statusCode: 1, requestOptions: RequestOptions(path: url));
    }
  }

  Future<Response> postData(
    String uri,
    dynamic body, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.post(
        uri,
        data: body,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      return Response(statusCode: 1, requestOptions: RequestOptions(path: uri));
    }
  }

  Future<Response> putData(
    String uri,
    dynamic body, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.put(
        uri,
        data: body,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      return Response(statusCode: 1, requestOptions: RequestOptions(path: uri));
    }
  }

  Future<Response> patchData(
    String uri,
    dynamic body, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.patch(
        uri,
        data: body,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      return Response(statusCode: 1, requestOptions: RequestOptions(path: uri));
    }
  }

  Future<Response> deleteData(
    String uri, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.delete(
        uri,
        options: Options(headers: headers),
      );
      return response;
    } catch (e) {
      return Response(statusCode: 1, requestOptions: RequestOptions(path: uri));
    }
  }
}









