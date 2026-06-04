import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/leave_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';

class LeaveDataSource {
  final Dio _dio = ApiClient.instance.dio;

  /// POST /apply-leave
Future<void> applyLeave({
  required String leaveMode,
  required String leaveType,
  required String startDate,
  required String endDate,
  required String reason,
  required String userId,
}) async {
  try {
    final response = await _dio.post(
      AppConstants.applyLeaveEndpoint,
      data: {
        'leave_mode': leaveMode,
        'leave_type': leaveType,
        'start_date': startDate,
        'end_date': endDate,
        'reason': reason,
        'user_id': userId,        
      },
    );
    debugPrint('=== APPLY LEAVE RESPONSE ===');
    debugPrint(response.data.toString());
    debugPrint('===========================');
  } on DioException catch (e) {
    debugPrint('=== APPLY LEAVE ERROR ===');
    debugPrint(e.response?.data.toString());
    debugPrint('========================');
    throw ApiException.fromDioException(e);
  }
}

Future<List<LeaveModel>> getLeaves({
  required String employeeId,
  required String leaveType,
  required String month,
}) async {
  try {
    final response = await _dio.post(
      AppConstants.leavesEndpoint,
      data: {
        'employee_id': employeeId, 
        'leave_type': leaveType,
        'month': month,
      },
    );
    final data = response.data;
    debugPrint('Leaves raw response: ${response.data}');
    final list = data['sales_executive_leaves'] ?? data['data'] ?? data['leaves'] ?? [];
    debugPrint('Leaves list: $list');
    if (list is List) {
      return list
          .map((e) => LeaveModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  } on DioException catch (e) {
    throw ApiException.fromDioException(e);
  }
}
}
