/// Represents the status of attendance returned from /attendance/status
class AttendanceStatus {
  final bool isMarkedIn;
  final bool isMarkedOut;
  final String? markInTime;
  final String? markOutTime;
  final String? markInLocation;
  final String? markOutLocation;

  const AttendanceStatus({
    required this.isMarkedIn,
    required this.isMarkedOut,
    this.markInTime,
    this.markOutTime,
    this.markInLocation,
    this.markOutLocation,
  });

  factory AttendanceStatus.fromJson(Map<String, dynamic> json) {
    // The API may return different shapes; handle both
    final data = json['data'] ?? json;
    final status = data['status'] ?? data['attendance_status'] ?? '';
    return AttendanceStatus(
      isMarkedIn: status == 'mark_in' || data['is_marked_in'] == true,
      isMarkedOut: status == 'mark_out' || data['is_marked_out'] == true,
      markInTime: data['mark_in_time'],
      markOutTime: data['mark_out_time'],
      markInLocation: data['mark_in_location'],
      markOutLocation: data['mark_out_location'],
    );
  }

  factory AttendanceStatus.initial() {
    return const AttendanceStatus(isMarkedIn: false, isMarkedOut: false);
  }
}

/// Represents a single attendance record in the route list
class AttendanceRecord {
  final int id;
  final String date;
  final String? markInTime;
  final String? markOutTime;
  final double? markInLat;
  final double? markInLng;
  final double? markOutLat;
  final double? markOutLng;

  const AttendanceRecord({
    required this.id,
    required this.date,
    this.markInTime,
    this.markOutTime,
    this.markInLat,
    this.markInLng,
    this.markOutLat,
    this.markOutLng,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
  final markInLocation = json['mark_in_location'] as Map<String, dynamic>?;
  final markOutLocation = json['mark_out_location'] as Map<String, dynamic>?;

  return AttendanceRecord(
    id: json['id'] ?? 0,
    date: json['date'] ?? '',
    markInTime: json['mark_in'],        // ← mark_in_time → mark_in
    markOutTime: json['mark_out'],      // ← mark_out_time → mark_out
    markInLat: _toDouble(markInLocation?['latitude']),
    markInLng: _toDouble(markInLocation?['longitude']),
    markOutLat: _toDouble(markOutLocation?['latitude']),
    markOutLng: _toDouble(markOutLocation?['longitude']),
  );
}
  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    return double.tryParse(value.toString());
  }
}
