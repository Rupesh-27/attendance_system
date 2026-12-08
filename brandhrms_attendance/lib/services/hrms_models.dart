// Models for BrandHRMS Sandbox /server/api payloads and adapters.

/// Parses a BrandHRMS date/timestamp string into a calendar-only local [DateTime]
/// without timezone shifting by slicing the leading `YYYY-MM-DD`.
DateTime parseHrmsCalendarDate(String? raw) {
  if (raw == null || raw.trim().isEmpty) return DateTime.now();
  final trimmed = raw.trim();
  if (trimmed.length >= 10 &&
      RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(trimmed)) {
    final parts = trimmed.substring(0, 10).split('-');
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) {
        return DateTime(y, m, d);
      }
    }
  }
  return DateTime.tryParse(trimmed) ?? DateTime.now();
}

/// Parses `"HH:MM:SS"` or `"HH:MM"` into total seconds; returns `0` for `"0"` or empty.
int parseHrmsDurationSeconds(String? raw) {
  if (raw == null) return 0;
  final s = raw.trim();
  if (s.isEmpty || s == '0') return 0;
  final parts = s.split(':');
  if (parts.length == 2) {
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return (h * 3600) + (m * 60);
  }
  if (parts.length == 3) {
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final sec = int.tryParse(parts[2]) ?? 0;
    return (h * 3600) + (m * 60) + sec;
  }
  return 0;
}

class HrmsWorkHours {
  final String period;
  final String expectedHours;
  final String actualHours;
  final String breakHours;
  final int expectedMins;
  final int actualMins;
  final int breakMins;
  final double completionPercentage;

  const HrmsWorkHours({
    required this.period,
    required this.expectedHours,
    required this.actualHours,
    required this.breakHours,
    required this.expectedMins,
    required this.actualMins,
    required this.breakMins,
    required this.completionPercentage,
  });

  factory HrmsWorkHours.fromJson(Map<String, dynamic> json) {
    return HrmsWorkHours(
      period: json['period']?.toString() ?? 'month',
      expectedHours: json['expected_hours']?.toString() ?? '0',
      actualHours: json['actual_hours']?.toString() ?? '0',
      breakHours: json['break_hours']?.toString() ?? '0',
      expectedMins: (json['expected_mins'] as num?)?.toInt() ?? 0,
      actualMins: (json['actual_mins'] as num?)?.toInt() ?? 0,
      breakMins: (json['break_mins'] as num?)?.toInt() ?? 0,
      completionPercentage:
          (json['completion_percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class HrmsHoliday {
  final int id;
  final String name;
  final String date;
  final String dayName;
  final String type;
  final String description;
  final String location;
  final bool isRestricted;

  const HrmsHoliday({
    required this.id,
    required this.name,
    required this.date,
    required this.dayName,
    required this.type,
    required this.description,
    this.location = '',
    this.isRestricted = false,
  });

  factory HrmsHoliday.fromPublicJson(Map<String, dynamic> json) {
    return HrmsHoliday(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['holidayName']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      dayName: json['dayName']?.toString() ?? '',
      type: json['type']?.toString() ?? 'Public',
      description: json['description']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      isRestricted: false,
    );
  }

  factory HrmsHoliday.fromRestrictedJson(Map<String, dynamic> json) {
    final fromRaw = json['fromDate']?.toString() ?? '';
    final ymd = fromRaw.length >= 10 ? fromRaw.substring(0, 10) : fromRaw;
    return HrmsHoliday(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['holidayName']?.toString() ?? '',
      date: ymd,
      dayName: '',
      type: json['holidayType']?.toString() ?? 'Restricted',
      description: json['description']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      isRestricted: true,
    );
  }

  factory HrmsHoliday.fromSummaryJson(Map<String, dynamic> json) {
    return HrmsHoliday(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['holiday_name']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      dayName: json['day_name']?.toString() ?? '',
      type: json['holiday_type']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isRestricted:
          (json['holiday_type']?.toString().toLowerCase() ?? '') == 'restricted',
    );
  }
}

class HrmsNotification {
  final int id;
  final String title;
  final String referenceType;
  final int referenceId;
  final bool isRead;
  final DateTime? createdAt;
  final bool isAttendanceNotification;

  const HrmsNotification({
    required this.id,
    required this.title,
    required this.referenceType,
    required this.referenceId,
    required this.isRead,
    this.createdAt,
    this.isAttendanceNotification = false,
  });

  factory HrmsNotification.fromJson(
    Map<String, dynamic> json, {
    bool isAttendance = false,
  }) {
    return HrmsNotification(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? json['message'] ?? '').toString(),
      referenceType: json['reference_type']?.toString() ?? '',
      referenceId: (json['reference_id'] as num?)?.toInt() ?? 0,
      isRead: json['is_read'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      isAttendanceNotification: isAttendance,
    );
  }

  HrmsNotification copyWith({bool? isRead}) {
    return HrmsNotification(
      id: id,
      title: title,
      referenceType: referenceType,
      referenceId: referenceId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      isAttendanceNotification: isAttendanceNotification,
    );
  }
}

class HrmsNotificationsSummary {
  final int totalUnreadCount;
  final List<HrmsNotification> items;

  const HrmsNotificationsSummary({
    required this.totalUnreadCount,
    required this.items,
  });
}

class HrmsPermissionType {
  final int id;
  final int companyId;
  final String name;
  final int maxCounts;
  final int maxHours;
  final String status;

  const HrmsPermissionType({
    required this.id,
    required this.companyId,
    required this.name,
    required this.maxCounts,
    required this.maxHours,
    required this.status,
  });

  factory HrmsPermissionType.fromJson(Map<String, dynamic> json) {
    return HrmsPermissionType(
      id: (json['id'] as num?)?.toInt() ?? 0,
      companyId: (json['company_id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      maxCounts: (json['max_counts'] as num?)?.toInt() ?? 0,
      maxHours: (json['max_hours'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? '',
    );
  }
}

class HrmsPermissionItem {
  final int id;
  final String date;
  final String fromTime;
  final String toTime;
  final String reason;
  final String status;
  final double totalHours;
  final String typeName;

  const HrmsPermissionItem({
    required this.id,
    required this.date,
    required this.fromTime,
    required this.toTime,
    required this.reason,
    required this.status,
    required this.totalHours,
    required this.typeName,
  });

  factory HrmsPermissionItem.fromJson(Map<String, dynamic> json) {
    final typeMap = json['permission_type'] as Map<String, dynamic>?;
    return HrmsPermissionItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      date: json['date']?.toString() ?? '',
      fromTime: json['from_time']?.toString() ?? '',
      toTime: json['to_time']?.toString() ?? '',
      reason: json['reason']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      totalHours: (json['total_hours'] as num?)?.toDouble() ?? 0.0,
      typeName: (typeMap?['name'] ?? json['permission_type_name'] ?? 'Permission')
          .toString(),
    );
  }
}

class HrmsRegularizationItem {
  final int id;
  final String date;
  final String fromTime;
  final String toTime;
  final String reason;
  final String status;
  final String shiftName;

  const HrmsRegularizationItem({
    required this.id,
    required this.date,
    required this.fromTime,
    required this.toTime,
    required this.reason,
    required this.status,
    required this.shiftName,
  });

  factory HrmsRegularizationItem.fromJson(Map<String, dynamic> json) {
    final shiftMap = json['shift'] as Map<String, dynamic>?;
    return HrmsRegularizationItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      date: json['date']?.toString() ?? '',
      fromTime: json['from_time']?.toString() ?? '',
      toTime: json['to_time']?.toString() ?? '',
      reason: json['reason']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      shiftName: (shiftMap?['shift_name'] ?? shiftMap?['name'] ?? '').toString(),
    );
  }
}

class HrmsMonthlyDayStatus {
  final String dateYmd;
  final String statusCode;
  final String rawStatus;
  final String shift;

  const HrmsMonthlyDayStatus({
    required this.dateYmd,
    required this.statusCode,
    required this.rawStatus,
    required this.shift,
  });

  factory HrmsMonthlyDayStatus.fromJson(String dateKey, Map<String, dynamic> json) {
    return HrmsMonthlyDayStatus(
      dateYmd: dateKey,
      statusCode: json['status']?.toString() ?? '',
      rawStatus: json['raw_status']?.toString() ?? '',
      shift: json['shift']?.toString() ?? '',
    );
  }
}

class HrmsDailyAttendance {
  final String attendanceDate;
  final String status;
  final String session1;
  final String session2;
  final String shiftName;
  final String shiftFromTime;
  final String shiftToTime;
  final String timezone;
  final String totalWorkHrs;
  final String actualWorkHrs;
  final String location;
  final String firstIn;
  final String lastOut;

  const HrmsDailyAttendance({
    required this.attendanceDate,
    required this.status,
    required this.session1,
    required this.session2,
    required this.shiftName,
    required this.shiftFromTime,
    required this.shiftToTime,
    required this.timezone,
    required this.totalWorkHrs,
    required this.actualWorkHrs,
    required this.location,
    this.firstIn = '',
    this.lastOut = '',
  });

  factory HrmsDailyAttendance.fromJson(Map<String, dynamic> json) {
    final punches = _extractDailyPunchTimes(json);
    return HrmsDailyAttendance(
      attendanceDate: json['attendance_date']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      session1: json['session_1']?.toString() ?? '',
      session2: json['session_2']?.toString() ?? '',
      shiftName: json['shift_name']?.toString() ?? '',
      shiftFromTime: json['shift_from_time']?.toString() ?? '',
      shiftToTime: json['shift_to_time']?.toString() ?? '',
      timezone: json['timezone']?.toString() ?? 'Asia/Kolkata',
      totalWorkHrs: json['total_work_hrs']?.toString() ?? '00:00:00',
      actualWorkHrs: json['actual_work_hrs']?.toString() ?? '00:00:00',
      location: json['location']?.toString() ?? '',
      firstIn: punches.$1,
      lastOut: punches.$2,
    );
  }
}

/// Extracts actual check-in / check-out punch strings from top-level fields
/// or `events[]` / `web_login_events[]` (never falling back to shift times).
(String, String) _extractDailyPunchTimes(Map<String, dynamic> json) {
  String firstIn = _firstNonEmptyString(
    json,
    const ['first_in', 'check_in', 'checkIn', 'in_time', 'sign_in_time'],
  );
  String lastOut = _firstNonEmptyString(
    json,
    const ['last_out', 'check_out', 'checkOut', 'out_time', 'sign_out_time'],
  );

  final combinedEvents = <Map<String, dynamic>>[
    ...((json['events'] as List?) ?? const []).whereType<Map<String, dynamic>>(),
    ...((json['web_login_events'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>(),
  ];

  final inTimes = <String>[];
  final outTimes = <String>[];
  final allTimes = <String>[];

  for (final ev in combinedEvents) {
    final directIn = _firstNonEmptyString(
      ev,
      const ['in_time', 'sign_in', 'check_in', 'checkIn', 'first_in', 'login_time'],
    );
    final directOut = _firstNonEmptyString(
      ev,
      const ['out_time', 'sign_out', 'check_out', 'checkOut', 'last_out', 'logout_time'],
    );
    if (directIn.isNotEmpty) inTimes.add(directIn);
    if (directOut.isNotEmpty) outTimes.add(directOut);
    if (directIn.isNotEmpty || directOut.isNotEmpty) continue;

    final timeVal = _firstNonEmptyString(
      ev,
      const [
        'time',
        'event_time',
        'punch_time',
        'logged_at',
        'timestamp',
        'created_at',
        'date_time',
      ],
    );
    if (timeVal.isEmpty) continue;
    allTimes.add(timeVal);

    final kind = _firstNonEmptyString(
      ev,
      const ['event_type', 'type', 'action', 'direction', 'in_out', 'status', 'event'],
    ).toLowerCase();

    if (kind == 'in' ||
        kind == '0' ||
        kind == 'i' ||
        kind.contains('sign_in') ||
        kind.contains('signin') ||
        kind.contains('check_in') ||
        kind.contains('checkin') ||
        kind.contains('entry')) {
      inTimes.add(timeVal);
    } else if (kind == 'out' ||
        kind == '1' ||
        kind == 'o' ||
        kind.contains('sign_out') ||
        kind.contains('signout') ||
        kind.contains('check_out') ||
        kind.contains('checkout') ||
        kind.contains('exit')) {
      outTimes.add(timeVal);
    }
  }

  if (firstIn.isEmpty) {
    if (inTimes.isNotEmpty) {
      firstIn = inTimes.first;
    } else if (allTimes.isNotEmpty) {
      firstIn = allTimes.first;
    }
  }
  if (lastOut.isEmpty) {
    if (outTimes.isNotEmpty) {
      lastOut = outTimes.last;
    } else if (allTimes.length >= 2) {
      lastOut = allTimes.last;
    }
  }

  return (firstIn, lastOut);
}

String _firstNonEmptyString(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final raw = map[key]?.toString().trim() ?? '';
    if (raw.isNotEmpty && raw != 'null' && raw != '00:00:00' && raw != '0') {
      return raw;
    }
  }
  return '';
}

class HrmsShortfallInfo {
  final bool hasAttendance;
  final String shiftFromTime;
  final String shiftToTime;
  final List<Map<String, dynamic>> shortfalls;
  final String timezone;

  const HrmsShortfallInfo({
    required this.hasAttendance,
    required this.shiftFromTime,
    required this.shiftToTime,
    required this.shortfalls,
    required this.timezone,
  });

  factory HrmsShortfallInfo.fromJson(Map<String, dynamic> json) {
    final shift = json['shift'] as Map<String, dynamic>? ?? const {};
    final rawList = (json['shortfalls'] as List?) ?? const [];
    return HrmsShortfallInfo(
      hasAttendance: json['hasAttendance'] == true,
      shiftFromTime: shift['fromTime']?.toString() ?? '',
      shiftToTime: shift['toTime']?.toString() ?? '',
      shortfalls: rawList.whereType<Map<String, dynamic>>().toList(),
      timezone: json['timezone']?.toString() ?? 'Asia/Kolkata',
    );
  }
}

class HrmsDashboardSummary {
  final String companyName;
  final String department;
  final String designation;
  final String shiftName;
  final String shiftFromTime;
  final String shiftToTime;
  final bool isSignedIn;
  final bool isSignedOut;
  final String firstIn;
  final String lastOut;
  final String totalWorkHrs;
  final int unreadNotificationsCount;
  final List<HrmsHoliday> upcomingHolidays;

  const HrmsDashboardSummary({
    required this.companyName,
    required this.department,
    required this.designation,
    required this.shiftName,
    required this.shiftFromTime,
    required this.shiftToTime,
    required this.isSignedIn,
    required this.isSignedOut,
    required this.firstIn,
    required this.lastOut,
    required this.totalWorkHrs,
    required this.unreadNotificationsCount,
    required this.upcomingHolidays,
  });
}
