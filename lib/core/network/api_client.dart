import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';

class ApiClient {
  static ApiClient? _instance;
  late final http.Client _httpClient;

  ApiClient._internal() : _httpClient = http.Client();

  static ApiClient get instance {
    _instance ??= ApiClient._internal();
    return _instance!;
  }

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<Map<String, String>> _getMultipartHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  String _buildUrl(String endpoint, {Map<String, String>? queryParams}) {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams).toString();
    }
    return uri.toString();
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (body is Map<String, dynamic>) {
          return body;
        }
        return {'data': body, 'success': true};
      }
      if (body is Map<String, dynamic>) {
        return body;
      }
      return {
        'success': false,
        'message': 'Server error (${response.statusCode})',
      };
    } catch (e) {
      // If response body is not valid JSON, return a clear error message
      final bodyStr = response.body.toString();
      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Successful HTTP status but non-JSON body
        return {'data': bodyStr, 'success': true};
      }
      return {
        'success': false,
        'message': bodyStr.isNotEmpty
            ? 'Server returned: $bodyStr'
            : 'Server error (${response.statusCode})',
      };
    }
  }

  Map<String, dynamic> _handleError(dynamic error) {
    if (error is SocketException || error is HttpException) {
      return {
        'success': false,
        'message': 'Tidak ada koneksi internet',
      };
    }
    // Handle http.ClientException (e.g., web "Failed to fetch") with a
    // clearer, actionable message for the UI.
    if (error is http.ClientException) {
      return {
        'success': false,
        'message': 'Gagal terhubung ke server. Periksa backend atau pengaturan CORS.',
      };
    }
    if (error is FormatException) {
      return {
        'success': false,
        'message': 'Format data tidak valid',
      };
    }
    if (error is TimeoutException) {
      return {
        'success': false,
        'message': 'Koneksi timeout. Server tidak merespons.',
      };
    }
    // For other error types, provide the error message to help debugging
    final msg = error?.toString() ?? 'Terjadi kesalahan. Silakan coba lagi.';
    return {
      'success': false,
      'message': msg,
    };
  }

  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    try {
      final headers = await _getHeaders();
      final url = _buildUrl(endpoint, queryParams: queryParams);
      final response = await _httpClient
          .get(Uri.parse(url), headers: headers)
          .timeout(const Duration(milliseconds: AppConstants.connectionTimeout));
      return _handleResponse(response);
    } on SocketException {
      return _handleError(SocketException(''));
    } on HttpException {
      return _handleError(HttpException(''));
    } on FormatException {
      return _handleError(FormatException(''));
    } on TimeoutException {
      return _handleError(TimeoutException(''));
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final headers = await _getHeaders();
      final url = _buildUrl(endpoint);
      final response = await _httpClient
          .post(
            Uri.parse(url),
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(milliseconds: AppConstants.connectionTimeout));
      return _handleResponse(response);
    } on SocketException {
      return _handleError(SocketException(''));
    } on HttpException {
      return _handleError(HttpException(''));
    } on FormatException {
      return _handleError(FormatException(''));
    } on TimeoutException {
      return _handleError(TimeoutException(''));
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> postMultipart(
    String endpoint, {
    Map<String, dynamic>? fields,
    Object? file,
    String fileField = 'photo',
  }) async {
    try {
      final headers = await _getMultipartHeaders();
      final url = _buildUrl(endpoint);
      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll(headers);

      if (fields != null) {
        for (final entry in fields.entries) {
          request.fields[entry.key] = entry.value.toString();
        }
      }

      if (file != null) {
        // Support File (mobile) and XFile (web) and raw bytes
        if (file is File) {
          if (await file.exists()) {
            request.files.add(
              await http.MultipartFile.fromPath(fileField, file.path),
            );
          }
        } else if (file is XFile) {
          final bytes = await file.readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes(
              fileField,
              bytes,
              filename: file.name,
            ),
          );
        } else if (file is Uint8List) {
          request.files.add(
            http.MultipartFile.fromBytes(
              fileField,
              file,
              filename: 'upload.jpg',
            ),
          );
        }
      }

      final streamedResponse = await request
          .send()
          .timeout(const Duration(milliseconds: AppConstants.connectionTimeout));
      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } on SocketException {
      return _handleError(SocketException(''));
    } on HttpException {
      return _handleError(HttpException(''));
    } on FormatException {
      return _handleError(FormatException(''));
    } on TimeoutException {
      return _handleError(TimeoutException(''));
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final headers = await _getHeaders();
      final url = _buildUrl(endpoint);
      final response = await _httpClient
          .put(
            Uri.parse(url),
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(milliseconds: AppConstants.connectionTimeout));
      return _handleResponse(response);
    } on SocketException {
      return _handleError(SocketException(''));
    } on HttpException {
      return _handleError(HttpException(''));
    } on FormatException {
      return _handleError(FormatException(''));
    } on TimeoutException {
      return _handleError(TimeoutException(''));
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final url = _buildUrl(endpoint);
      final response = await _httpClient
          .delete(Uri.parse(url), headers: headers)
          .timeout(const Duration(milliseconds: AppConstants.connectionTimeout));
      return _handleResponse(response);
    } on SocketException {
      return _handleError(SocketException(''));
    } on HttpException {
      return _handleError(HttpException(''));
    } on FormatException {
      return _handleError(FormatException(''));
    } on TimeoutException {
      return _handleError(TimeoutException(''));
    } catch (e) {
      return _handleError(e);
    }
  }

  void dispose() {
    _httpClient.close();
    _instance = null;
  }
}
