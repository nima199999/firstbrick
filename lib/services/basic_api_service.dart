import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/utils/constants.dart';

class BasicApiService<T> {
  final Dio _dio = Dio();
  final String endPoint;
  final T Function(Map<String, dynamic>) fromJson;

  BasicApiService(this.endPoint,this.fromJson) {
    _dio.options.headers={'X-Requested-With':'XMLHttpRequest',
      'Connection':'keep-alive','Content-Type':'application/json'};
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.sendTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 20);
  }

  Future<List<T>> fetchData({DateTime? latestUpdatedAt}) async {
    try {
      // تبدیل تاریخ به فرمت 'yyyy-MM-dd'
      final formattedDate = latestUpdatedAt != null
          ? DateFormat('yyyy-MM-dd').format(latestUpdatedAt)
          : null;

      // اضافه کردن تاریخ به URL (اگر وجود داشته باشد)
      final response = await _dio.get(
        '${AppConstants.baseUrl}/$endPoint',
        queryParameters: formattedDate != null
            ? {'last_update': formattedDate}
            : null,
      );
      if (response.statusCode == 200) {
        final payload = response.data is Map
            ? (response.data as Map)['data']
            : response.data;
        if (endPoint == 'phone') {
          print(
            '[PHONE_SYNC] response payload type=${payload.runtimeType}, '
            'keys=${payload is Map ? payload.keys.join(',') : '-'}, '
            'valueTypes=${payload is Map ? payload.entries.map((e) => '${e.key}:${e.value.runtimeType}').join(',') : '-'}',
          );
        }
        final data = _extractCollection(response.data);
        if (endPoint == 'phone') {
          print('[PHONE_SYNC] extracted record count=${data.length}');
        }
        List<T> l=data.map((json) => fromJson(json)).toList();
        return l;
      } else {
        throw Exception('Failed to load $endPoint');
      }
    } catch (e) {
      throw Exception('Failed to fetch $endPoint: $e');
    }
  }

  Future<List<T>> syncWithServer(List<T> models, Map<String, dynamic> Function(T) toJson) async {
    try {
      Map<String,dynamic> dataJson={
        "list":List<dynamic>.from(models.map((x) =>toJson(x)))
      };

      final response = await _dio.post(
        '${AppConstants.baseUrl}/$endPoint',
        data: dataJson,
      );
      if (response.statusCode == 200) {
        final data = _extractCollection(response.data);
        return data.map((json) => fromJson(json)).toList();
      }
      else  {
        throw Exception('Failed to sync $endPoint');
      }
    }on DioError catch (e) {
      print('Failed to sync $endPoint: ${e.message}  ;  ${e.response}');
      throw Exception('Failed to sync $endPoint: ${e.response?.data['message']}');
    }
  }

  /// The API normally returns `data` as a list, but the phone endpoint can
  /// return a map containing the collection (or a map keyed by record id).
  /// Normalize all supported response shapes before model conversion.
  List<dynamic> _extractCollection(dynamic responseData) {
    dynamic payload = responseData;

    if (payload is Map && payload.containsKey('data')) {
      payload = payload['data'];
    }

    if (payload is List) {
      return List<dynamic>.from(payload);
    }

    if (payload is Map) {
      const collectionKeys = <String>[
        'items',
        'records',
        'list',
        'results',
        'phones',
        'phone',
        'data',
      ];

      for (final key in collectionKeys) {
        final nested = payload[key];
        if (nested is List) {
          return List<dynamic>.from(nested);
        }
      }

      // The server may return the whole sync payload with a table key such
      // as `Phone` while this service uses the lower-case endpoint `phone`.
      for (final entry in payload.entries) {
        if (entry.key.toString().toLowerCase() == endPoint.toLowerCase() &&
            entry.value is List) {
          return List<dynamic>.from(entry.value as List);
        }
      }

      // Some responses are maps keyed by the record UUID.
      final values = payload.values.toList();
      if (values.isNotEmpty && values.every((value) => value is Map)) {
        return values;
      }

      // A single record is also accepted as a one-item collection.
      if (payload.containsKey('uuid') || payload.containsKey('id')) {
        return <dynamic>[payload];
      }
    }

    throw FormatException(
      'Expected a list response for $endPoint, got ${payload.runtimeType}',
    );
  }

  Future<List<String>> syncDeletedWithServer(List<String> uuids) async {
    try {
      Map<String,dynamic> dataJson={
        "uuids":List<dynamic>.from(uuids.map((x) =>x))
      };
      final response = await _dio.post(
        '${AppConstants.baseUrl}/$endPoint/destroy_list',
        data: dataJson,
      );
      if (response.statusCode == 200) {
        Map<String,dynamic> data = response.data['data'];
        List<String> deletedIds=(data['deleted_ids'] as List<dynamic>).map((e) => e.toString()).toList();
        List<String> notExistIds=(data['not_exist'] as List<dynamic>).map((e) => e.toString()).toList();
        deletedIds.addAll(notExistIds);
        return deletedIds;
      }
      else  {
        throw Exception('Failed to sync $endPoint');
      }
    } on DioError catch (e) {
      print('Failed to sync $endPoint: ${e.response?.data['message']}');
      throw Exception('Failed to sync $endPoint: ${e.response?.data['message']}');
    }
  }

  Future<int?> lastInvoiceId() async {
    try {
      // اضافه کردن تاریخ به URL (اگر وجود داشته باشد)
      final response = await _dio.get('${AppConstants.baseUrl}/last_id',);
      if (response.statusCode == 200) {
        return int.tryParse(response.data['id'].toString());
      } else {
        throw Exception('Failed to load $endPoint');
      }
    } catch (e) {
      throw Exception('Failed to fetch $endPoint: $e');
    }
  }

  Future<bool> uploadInvoiceImage(String uuid,String path,{String? pathEndPoint}) async {
    try {
      print('${AppConstants.baseUrl}/$endPoint/file');
      _dio.options.connectTimeout = const Duration(seconds: 20);
      FormData data = await FormData.fromMap({
        'file': await MultipartFile.fromFile(
          path,
        ),
        'uuid':uuid
      });
      print(data.fields);
      Response response = await _dio.post('${AppConstants.baseUrl}/$endPoint/${pathEndPoint??'file'}', data: data,
        options: Options(
          contentType: "multipart/form-data",
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 30),
        ),);
      print(response);

      final statusCode = response.statusCode;
      if (statusCode != null && statusCode >= 200 && statusCode < 300) {
        return true;
      }
      else  {
        throw Exception('Failed to sync $endPoint');
      }
    } on DioException catch (e) {
      final responseData = e.response?.data;
      final serverMessage = responseData is Map
          ? (responseData['message'] ?? responseData['error'])?.toString()
          : responseData?.toString();
      final status = e.response?.statusCode;
      final trimmedMessage = serverMessage?.trim();
      final details = <String>[
        if (status != null) 'HTTP $status',
        if (trimmedMessage != null && trimmedMessage.isNotEmpty)
          trimmedMessage.substring(
            0,
            trimmedMessage.length > 500 ? 500 : trimmedMessage.length,
          ),
        if ((trimmedMessage == null || trimmedMessage.isEmpty) &&
            e.message != null)
          e.message!,
      ].join(': ');
      throw Exception(
        'آپلود فایل در سرور ناموفق بود${details.isEmpty ? '' : ': $details'}',
      );
    }
  }
}
