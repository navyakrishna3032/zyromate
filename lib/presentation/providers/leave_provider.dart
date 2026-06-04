import 'package:flutter/foundation.dart';
import 'package:zyromate/data/datasources/leave_datasource.dart';
import 'package:zyromate/data/models/leave_model.dart';


enum LeaveLoadState { idle, loading, success, error }

class LeaveProvider extends ChangeNotifier {
  final LeaveDataSource _dataSource = LeaveDataSource();

  LeaveLoadState _state = LeaveLoadState.idle;
  String? _errorMessage;
  List<LeaveModel> _leaves = [];
  String _selectedFilter = 'all';
  String _selectedMonth = '';

  LeaveLoadState get state => _state;
  String? get errorMessage => _errorMessage;
  List<LeaveModel> get leaves => _leaves;
  String get selectedFilter => _selectedFilter;
  String get selectedMonth => _selectedMonth;
  bool get isLoading => _state == LeaveLoadState.loading;

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  void setMonth(String month) {
    _selectedMonth = month;
    notifyListeners();
  }

  Future<bool> applyLeave({
    required String leaveMode,
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
    required String userId,
  }) async {
    _setState(LeaveLoadState.loading);
    try {
      await _dataSource.applyLeave(
        leaveMode: leaveMode,
        leaveType: leaveType,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
        userId: userId,
      );
      _setState(LeaveLoadState.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setState(LeaveLoadState.error);
      return false;
    }
  }

  Future<void> fetchLeaves({
    required String employeeId,
    String? filter,
    String? month,
  }) async {
    _setState(LeaveLoadState.loading);
    try {
      _leaves = await _dataSource.getLeaves(
        employeeId: employeeId,
        leaveType: filter ?? _selectedFilter,
        month: month ?? _selectedMonth,
      );
      _setState(LeaveLoadState.success);
    } catch (e) {
      _errorMessage = e.toString();
      _setState(LeaveLoadState.error);
    }
  }

  void clearError() {
    _errorMessage = null;
    _setState(LeaveLoadState.idle);
  }

  void _setState(LeaveLoadState state) {
    _state = state;
    notifyListeners();
  }
}
