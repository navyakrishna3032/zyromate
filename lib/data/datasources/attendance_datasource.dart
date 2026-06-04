import 'package:dio/dio.dart';
import '../models/attendance_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';

class AttendanceDataSource {
  final Dio _dio = ApiClient.instance.dio;

  /// GET /attendance/status - returns current day's attendance status
 Future<AttendanceStatus> getStatus() async {
  try {
    final response = await _dio.get(AppConstants.attendanceStatusEndpoint);
    print('=== STATUS RESPONSE ===');
    print(response.data);
    print('======================');
    return AttendanceStatus.fromJson(response.data as Map<String, dynamic>);
  } on DioException catch (e) {
    throw ApiException.fromDioException(e);
  }
}

  /// POST /attendance/mark - mark in or mark out
  /// [status] is 'mark_in' or 'mark_out'
  Future<void> markAttendance({
    required String status,
    required double latitude,
    required double longitude,
  }) async {
    try {
      await _dio.post(
        AppConstants.markAttendanceEndpoint,
        data: {
          'attendance_status': status,
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
        },
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<AttendanceRecord>> getRouteList() async {
  try {
    final response = await _dio.get(AppConstants.routeListEndpoint);
    print('=== ROUTE API RESPONSE ===');
    print(response.data);
    print('==========================');
    final data = response.data;
   final list = data['route_list'] ?? data['data'] ?? data['routes'] ?? [];
    if (list is List) {
      return list
          .map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  } on DioException catch (e) {
    print('=== ROUTE API ERROR ===');
    print(e.response?.data);
    print(e.message);
    print('======================');
    throw ApiException.fromDioException(e);
  }
}
}