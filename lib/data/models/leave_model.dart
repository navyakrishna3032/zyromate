class LeaveModel {
  final int id;
  final String leaveMode; // half_day / full_day
  final String leaveType; // Casual, etc.
  final String startDate;
  final String endDate;
  final String reason;
  final String status; // pending / approved / rejected
  final String? appliedOn;

  const LeaveModel({
    required this.id,
    required this.leaveMode,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.appliedOn,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> json) {
    return LeaveModel(
      id: json['id'] ?? 0,
      leaveMode: json['leave_mode'] ?? 'full_day',
      leaveType: json['leave_type'] ?? '',
      startDate: json['start_date'] ?? json['from_date'] ?? '',
      endDate: json['end_date'] ?? json['to_date'] ?? '',
      reason: json['reason'] ?? '',
      status: json['status'] ?? 'pending',
      appliedOn: json['created_at'] ?? json['applied_on'],
    );
  }

  String get displayMode =>
      leaveMode == 'half_day' ? 'Half Day Application' : 'Full Day Application';

  String get statusDisplay {
    switch (status.toLowerCase()) {
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Pending';
    }
  }
}
