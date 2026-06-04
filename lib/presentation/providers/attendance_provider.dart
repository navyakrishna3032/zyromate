import 'package:flutter/foundation.dart';
import 'package:zyromate/core/utils/location_utils.dart';
import 'package:zyromate/data/datasources/attendance_datasource.dart';
import 'package:zyromate/data/models/attendance_model.dart';


enum AttendanceLoadState { idle, loading, success, error }

class AttendanceProvider extends ChangeNotifier {
  final AttendanceDataSource _dataSource = AttendanceDataSource();

  AttendanceLoadState _state = AttendanceLoadState.idle;
  String? _errorMessage;
  AttendanceStatus _status = AttendanceStatus.initial();
  List<AttendanceRecord> _routeList = [];

  AttendanceLoadState get state => _state;
  String? get errorMessage => _errorMessage;
  AttendanceStatus get status => _status;
  List<AttendanceRecord> get routeList => _routeList;
  bool get isLoading => _state == AttendanceLoadState.loading;

  Future<void> fetchStatus() async {
    _setState(AttendanceLoadState.loading);
    try {
      _status = await _dataSource.getStatus();
      _setState(AttendanceLoadState.success);
    } catch (e) {
      _errorMessage = e.toString();
      _setState(AttendanceLoadState.error);
    }
  }

  
  Future<bool> markAttendance({required String attendanceStatus}) async {
    _setState(AttendanceLoadState.loading);
    try {
      final position = await LocationUtils.getCurrentPosition();
      await _dataSource.markAttendance(
        status: attendanceStatus,
        latitude: position.latitude,
        longitude: position.longitude,
      );
      // Refresh status after marking
      _status = await _dataSource.getStatus();
      _setState(AttendanceLoadState.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setState(AttendanceLoadState.error);
      return false;
    }
  }

  Future<void> fetchRouteList() async {
    _setState(AttendanceLoadState.loading);
    try {
      _routeList = await _dataSource.getRouteList();
      _setState(AttendanceLoadState.success);
    } catch (e) {
      _errorMessage = e.toString();
      _setState(AttendanceLoadState.error);
    }
  }

  void clearError() {
    _errorMessage = null;
    _setState(AttendanceLoadState.idle);
  }

  void _setState(AttendanceLoadState state) {
    _state = state;
    notifyListeners();
  }
}
