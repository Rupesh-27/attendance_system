// Shared domain models returned to UI screens by both StandaloneBackend and HrmsBackend.

class EmployeeProfile {
  final String id;
  final String employeeCode;
  final String fullName;
  final String role;
  final String officeId;
  final String? email;
  final bool locationAttendanceEnabled;
  final bool isActive;

  EmployeeProfile({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    required this.role,
    required this.officeId,
    this.email,
    this.locationAttendanceEnabled = true,
    required this.isActive,
  });

  factory EmployeeProfile.fromJson(Map<String, dynamic> json) {
    return EmployeeProfile(
      id: json['id'] ?? '',
      employeeCode: json['employeeCode'] ?? '',
      fullName: json['fullName'] ?? '',
      role: json['role'] ?? 'EMPLOYEE',
      officeId: json['officeId'] ?? '',
      email: json['email'],
      locationAttendanceEnabled: json['locationAttendanceEnabled'] ?? true,
      isActive: json['isActive'] ?? true,
    );
  }
}

class AssignedOffice {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final String timezone;
  final bool isActive;

  AssignedOffice({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    this.timezone = 'Asia/Kolkata',
    required this.isActive,
  });

  factory AssignedOffice.fromJson(Map<String, dynamic> json) {
    return AssignedOffice(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      radiusMeters: (json['radiusMeters'] as num?)?.toDouble() ?? 10.0,
      timezone: json['timezone'] ?? 'Asia/Kolkata',
      isActive: json['isActive'] ?? true,
    );
  }
}

class SystemSettings {
  final int retryIntervalMinutes;
  final int maxRetries;
  final bool telegramAlertsEnabled;
  final bool forceCheckoutEnabled;
  final bool locationAttendanceEnabled;

  SystemSettings({
    required this.retryIntervalMinutes,
    required this.maxRetries,
    required this.telegramAlertsEnabled,
    required this.forceCheckoutEnabled,
    this.locationAttendanceEnabled = true,
  });

  factory SystemSettings.fromJson(Map<String, dynamic> json) {
    return SystemSettings(
      retryIntervalMinutes: (json['retryIntervalMinutes'] as num?)?.toInt() ?? 2,
      maxRetries: (json['maxRetries'] as num?)?.toInt() ?? 1,
      telegramAlertsEnabled: json['telegramAlertsEnabled'] ?? true,
      forceCheckoutEnabled: json['forceCheckoutEnabled'] ?? true,
      locationAttendanceEnabled: json['locationAttendanceEnabled'] ?? true,
    );
  }
}

class AttendanceRecord {
  final String id;
  final String employeeId;
  final String officeId;
  final String officeSnapshotName;
  final DateTime checkInTime;
  final double checkInLatitude;
  final double checkInLongitude;
  final double checkInAccuracyMeters;
  final double checkInDistanceMeters;
  final String? checkInAddress;
  final DateTime? checkOutTime;
  final double? checkOutLatitude;
  final double? checkOutLongitude;
  final double? checkOutAccuracyMeters;
  final double? checkOutDistanceMeters;
  final String? checkOutAddress;
  final int? durationSeconds;
  final String status;
  final String? checkoutReason;
  final DateTime? initialOutOfRadiusAt;
  final String? attendanceDay;

  AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.officeId,
    required this.officeSnapshotName,
    required this.checkInTime,
    this.checkInLatitude = 0.0,
    this.checkInLongitude = 0.0,
    this.checkInAccuracyMeters = 0.0,
    required this.checkInDistanceMeters,
    this.checkInAddress,
    this.checkOutTime,
    this.checkOutLatitude,
    this.checkOutLongitude,
    this.checkOutAccuracyMeters,
    this.checkOutDistanceMeters,
    this.checkOutAddress,
    this.durationSeconds,
    required this.status,
    this.checkoutReason,
    this.initialOutOfRadiusAt,
    this.attendanceDay,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] ?? '',
      employeeId: json['employeeId'] ?? '',
      officeId: json['officeId'] ?? '',
      officeSnapshotName: json['officeSnapshotName'] ?? '',
      checkInTime: DateTime.parse(json['checkInTime']),
      checkInLatitude: (json['checkInLatitude'] as num?)?.toDouble() ?? 0.0,
      checkInLongitude: (json['checkInLongitude'] as num?)?.toDouble() ?? 0.0,
      checkInAccuracyMeters: (json['checkInAccuracyMeters'] as num?)?.toDouble() ?? 0.0,
      checkInDistanceMeters: (json['checkInDistanceMeters'] as num?)?.toDouble() ?? 0.0,
      checkInAddress: json['checkInAddress'],
      checkOutTime: json['checkOutTime'] != null ? DateTime.parse(json['checkOutTime']) : null,
      checkOutLatitude: (json['checkOutLatitude'] as num?)?.toDouble(),
      checkOutLongitude: (json['checkOutLongitude'] as num?)?.toDouble(),
      checkOutAccuracyMeters: (json['checkOutAccuracyMeters'] as num?)?.toDouble(),
      checkOutDistanceMeters: (json['checkOutDistanceMeters'] as num?)?.toDouble(),
      checkOutAddress: json['checkOutAddress'],
      durationSeconds: json['durationSeconds'] as int?,
      status: json['status'] ?? 'CHECKED_IN',
      checkoutReason: json['checkoutReason'],
      initialOutOfRadiusAt: json['initialOutOfRadiusAt'] != null
          ? DateTime.parse(json['initialOutOfRadiusAt'])
          : null,
      attendanceDay: json['attendanceDay'],
    );
  }
}

class TodayStatusResult {
  final String attendanceDay;
  final bool isCarriedOver;
  final AttendanceRecord? activeSession;
  final List<AttendanceRecord> todaySessions;
  final int totalWorkSeconds;

  final bool isOnLeave;
  final LeaveApplication? approvedLeave;

  TodayStatusResult({
    required this.attendanceDay,
    required this.isCarriedOver,
    this.activeSession,
    required this.todaySessions,
    required this.totalWorkSeconds,
    this.isOnLeave = false,
    this.approvedLeave,
  });

  factory TodayStatusResult.fromJson(Map<String, dynamic> json) {
    return TodayStatusResult(
      attendanceDay: json['attendanceDay'] ?? '',
      isCarriedOver: json['isCarriedOver'] ?? false,
      activeSession: json['activeSession'] != null
          ? AttendanceRecord.fromJson(json['activeSession'])
          : null,
      todaySessions: (json['todaySessions'] as List? ?? [])
          .map((s) => AttendanceRecord.fromJson(s))
          .toList(),
      totalWorkSeconds: (json['totalWorkSeconds'] as num?)?.toInt() ?? 0,
      isOnLeave: json['isOnLeave'] ?? false,
      approvedLeave: json['approvedLeave'] != null
          ? LeaveApplication.fromJson(json['approvedLeave'])
          : null,
    );
  }
}

class LeaveType {
  final String id;
  final String name;
  final String code;
  final String? description;
  final int annualAllowance;
  final bool isPaid;
  final bool isActive;

  LeaveType({
    required this.id,
    required this.name,
    required this.code,
    this.description,
    required this.annualAllowance,
    required this.isPaid,
    required this.isActive,
  });

  factory LeaveType.fromJson(Map<String, dynamic> json) {
    return LeaveType(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      description: json['description'],
      annualAllowance: (json['annualAllowance'] as num?)?.toInt() ?? 0,
      isPaid: json['isPaid'] ?? true,
      isActive: json['isActive'] ?? true,
    );
  }
}

class EmployeeLeaveBalance {
  final String id;
  final String employeeId;
  final String leaveTypeId;
  final String leaveTypeName;
  final String leaveTypeCode;
  final int year;
  final double allocatedDays;
  final double usedDays;
  final double remainingDays;

  EmployeeLeaveBalance({
    required this.id,
    required this.employeeId,
    required this.leaveTypeId,
    required this.leaveTypeName,
    required this.leaveTypeCode,
    required this.year,
    required this.allocatedDays,
    required this.usedDays,
    required this.remainingDays,
  });

  factory EmployeeLeaveBalance.fromJson(Map<String, dynamic> json) {
    return EmployeeLeaveBalance(
      id: json['id'] ?? '',
      employeeId: json['employeeId'] ?? '',
      leaveTypeId: json['leaveTypeId'] ?? '',
      leaveTypeName: json['leaveTypeName'] ?? '',
      leaveTypeCode: json['leaveTypeCode'] ?? '',
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      allocatedDays: (json['allocatedDays'] as num?)?.toDouble() ?? 0.0,
      usedDays: (json['usedDays'] as num?)?.toDouble() ?? 0.0,
      remainingDays: (json['remainingDays'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class LeaveApplication {
  final String id;
  final String employeeId;
  final String? employeeName;
  final String? employeeCode;
  final String leaveTypeId;
  final String leaveTypeName;
  final String leaveTypeCode;
  final DateTime startDate;
  final DateTime endDate;
  final double totalDays;
  final bool isHalfDay;
  final String? halfDaySession;
  final String reason;
  final String? attachmentUrl;
  final String status;
  final String? applyingTo;
  final String? cc;
  final String? reviewedBy;
  final String? reviewedByName;
  final DateTime? reviewedAt;
  final String? managerRemarks;
  final DateTime createdAt;

  List<String> get attachmentUrls {
    if (attachmentUrl == null || attachmentUrl!.trim().isEmpty) return [];
    return attachmentUrl!
        .split(',')
        .map((u) => u.trim())
        .where((u) => u.isNotEmpty)
        .toList();
  }

  LeaveApplication({
    required this.id,
    required this.employeeId,
    this.employeeName,
    this.employeeCode,
    required this.leaveTypeId,
    required this.leaveTypeName,
    required this.leaveTypeCode,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.isHalfDay,
    this.halfDaySession,
    required this.reason,
    this.attachmentUrl,
    required this.status,
    this.applyingTo,
    this.cc,
    this.reviewedBy,
    this.reviewedByName,
    this.reviewedAt,
    this.managerRemarks,
    required this.createdAt,
  });

  factory LeaveApplication.fromJson(Map<String, dynamic> json) {
    return LeaveApplication(
      id: json['id'] ?? '',
      employeeId: json['employeeId'] ?? '',
      employeeName: json['employeeName'],
      employeeCode: json['employeeCode'],
      leaveTypeId: json['leaveTypeId'] ?? '',
      leaveTypeName: json['leaveTypeName'] ?? '',
      leaveTypeCode: json['leaveTypeCode'] ?? '',
      startDate: DateTime.tryParse(json['startDate'] ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['endDate'] ?? '') ?? DateTime.now(),
      totalDays: (json['totalDays'] as num?)?.toDouble() ?? 1.0,
      isHalfDay: json['isHalfDay'] ?? false,
      halfDaySession: json['halfDaySession'],
      reason: json['reason'] ?? '',
      attachmentUrl: json['attachmentUrl'],
      status: json['status'] ?? 'PENDING',
      applyingTo: json['applyingTo'],
      cc: json['cc'],
      reviewedBy: json['reviewedBy'],
      reviewedByName: json['reviewedByName'],
      reviewedAt: json['reviewedAt'] != null ? DateTime.tryParse(json['reviewedAt']) : null,
      managerRemarks: json['managerRemarks'],
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) ?? DateTime.now() : DateTime.now(),
    );
  }
}
