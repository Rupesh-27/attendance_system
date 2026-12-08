import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import 'attendance_models.dart';
import 'hrms_client.dart';
import 'hrms_models.dart';

/// Adapter mapping BrandHRMS `/server/api` endpoints into the Flutter app's models.
class HrmsBackend {
  HrmsBackend({HrmsClient? client}) : _client = client ?? HrmsClient();

  static final HrmsBackend instance = HrmsBackend();

  HrmsClient _client;
  HrmsClient get client => _client;

  int? activeCompanyId;
  String activeCompanyName = '';
  HrmsDashboardSummary? latestSummary;
  HrmsWorkHours? latestMonthWorkHours;
  EmployeeProfile? cachedProfile;
  int unreadNotificationsCount = 0;
  int pendingLeavesCount = 0;
  String activeTimezone = 'Asia/Kolkata';

  /// Replaces the underlying HTTP client (used by [ApiService] wiring).
  void setClient(HrmsClient customClient) {
    _client = customClient;
  }

  @visibleForTesting
  void configureForTest(HrmsClient customClient) => setClient(customClient);

  void clearInMemoryCache() {
    activeCompanyId = null;
    activeCompanyName = '';
    latestSummary = null;
    latestMonthWorkHours = null;
    cachedProfile = null;
    unreadNotificationsCount = 0;
    pendingLeavesCount = 0;
    activeTimezone = 'Asia/Kolkata';
  }

  /// Authenticates against `POST /employees/employeeLogin` without storing passwords.
  Future<Map<String, dynamic>> login(String identifier, String password) async {
    try {
      final decoded = await _client.post(
        '/employees/employeeLogin',
        body: {
          'identifier': identifier.trim(),
          'password': password,
          'rememberMe': false,
        },
        includeAuth: false,
        fireUnauthorizedCallback: false,
      );

      if (decoded is! Map<String, dynamic>) {
        return {
          'success': false,
          'code': 'INVALID_RESPONSE',
          'message': 'Unexpected login response from BrandHRMS server.',
        };
      }

      final token = decoded['token']?.toString() ?? '';
      if (token.isEmpty) {
        return {
          'success': false,
          'code': 'AUTH_INVALID',
          'message': (decoded['error'] ?? decoded['message'] ?? 'Login failed.')
              .toString(),
        };
      }

      await _client.saveToken(token);
      _extractCompanyMeta(decoded['activeCompany']);
      final profile = _mapLoginProfile(decoded);
      cachedProfile = profile;

      return {
        'success': true,
        'token': token,
        'profile': profile,
      };
    } on HrmsUnauthorized catch (e) {
      return {'success': false, 'code': 'AUTH_INVALID', 'message': e.message};
    } on HrmsApiError catch (e) {
      return {
        'success': false,
        'code': 'HTTP_${e.status}',
        'message': e.message,
      };
    } catch (_) {
      return {
        'success': false,
        'code': 'NETWORK_ERROR',
        'message': 'Cannot reach BrandHRMS server. Please verify network.',
      };
    }
  }

  /// Verifies with `POST /sessioncheck` whether the current token is actually expired/invalid.
  Future<bool> isSessionExpired() async {
    final token = await _client.readToken();
    if (token == null || token.isEmpty) return true;
    try {
      await _client.post(
        '/sessioncheck',
        body: const {},
        fireUnauthorizedCallback: false,
      );
      return false;
    } on HrmsUnauthorized {
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _isTokenCleared() async {
    final token = await _client.readToken();
    return token == null || token.isEmpty;
  }

  /// Restores session using `POST /sessioncheck` then `GET /dashboard/employee/summary`.
  Future<EmployeeProfile?> tryRestoreSession() async {
    final savedToken = await _client.readToken();
    if (savedToken == null || savedToken.isEmpty) return null;

    try {
      final session = await _client.post(
        '/sessioncheck',
        body: const {},
        fireUnauthorizedCallback: false,
      );
      if (session is Map<String, dynamic>) {
        _extractCompanyMeta(session['activeCompany']);
        cachedProfile = _mapLoginProfile(session);
      }
      final summaryProfile = await fetchProfileFromSummary();
      return summaryProfile ?? cachedProfile;
    } on HrmsUnauthorized {
      await clearLocalSession();
      return null;
    } on HrmsApiError {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Fetches `/dashboard/employee/summary` and updates cached employee + dashboard summary.
  Future<HrmsDashboardSummary?> fetchDashboardSummary() async {
    try {
      final decoded = await _client.get('/dashboard/employee/summary');
      if (decoded is! Map<String, dynamic>) return null;
      final data = decoded['data'] as Map<String, dynamic>?;
      if (data == null) return null;

      final p = data['profile'] as Map<String, dynamic>? ?? const {};
      final att = data['attendance'] as Map<String, dynamic>? ?? const {};
      final holidaysRaw = (data['upcoming_holidays'] as List?) ?? const [];

      final empId = p['employee_id']?.toString() ?? cachedProfile?.id ?? '';
      final fullName = (p['full_name']?.toString().trim().isNotEmpty == true)
          ? p['full_name'].toString().trim()
          : '${p['first_name'] ?? ''} ${p['last_name'] ?? ''}'.trim();

      if (empId.isNotEmpty || fullName.isNotEmpty) {
        cachedProfile = EmployeeProfile(
          id: empId,
          employeeCode: empId,
          fullName: fullName.isNotEmpty ? fullName : empId,
          role: cachedProfile?.role ?? 'Employee',
          officeId: '',
          email: p['email']?.toString() ?? cachedProfile?.email,
          locationAttendanceEnabled: false,
          isActive: cachedProfile?.isActive ?? true,
        );
      }

      unreadNotificationsCount =
          (data['unread_notifications_count'] as num?)?.toInt() ?? 0;

      final summary = HrmsDashboardSummary(
        companyName: activeCompanyName.isNotEmpty
            ? activeCompanyName
            : 'BrandHRMS',
        department: p['department']?.toString() ?? '',
        designation: p['designation']?.toString() ?? '',
        shiftName: att['shift_name']?.toString() ?? 'General Shift',
        shiftFromTime: att['shift_from_time']?.toString() ?? '',
        shiftToTime: att['shift_to_time']?.toString() ?? '',
        isSignedIn: att['is_signed_in'] == true,
        isSignedOut: att['is_signed_out'] == true,
        firstIn: att['first_in']?.toString() ?? '',
        lastOut: att['last_out']?.toString() ?? '',
        totalWorkHrs: att['total_work_hrs']?.toString() ?? '00:00:00',
        unreadNotificationsCount: unreadNotificationsCount,
        upcomingHolidays: holidaysRaw
            .whereType<Map<String, dynamic>>()
            .map(HrmsHoliday.fromSummaryJson)
            .toList(),
      );
      latestSummary = summary;
      return summary;
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<EmployeeProfile?> fetchProfileFromSummary() async {
    await fetchDashboardSummary();
    return cachedProfile;
  }

  Future<HrmsWorkHours?> fetchWorkHours({String period = 'month'}) async {
    try {
      final decoded = await _client.post(
        '/dashboard/employee/work-hours',
        body: {'period': period},
      );
      if (decoded is Map<String, dynamic> && decoded['data'] is Map<String, dynamic>) {
        final wh = HrmsWorkHours.fromJson(decoded['data'] as Map<String, dynamic>);
        if (period == 'month' || period == 'monthly') {
          latestMonthWorkHours = wh;
        }
        return wh;
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return null;
  }

  Future<int> fetchPendingLeavesCount() async {
    try {
      final decoded = await _client.post(
        '/dashboard/getMyPendingLeaves',
        body: const {},
      );
      if (decoded is Map<String, dynamic>) {
        pendingLeavesCount = (decoded['count'] as num?)?.toInt() ?? 0;
        return pendingLeavesCount;
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return pendingLeavesCount;
  }

  /// Builds [TodayStatusResult] from BrandHRMS dashboard summary + today work hours.
  Future<TodayStatusResult?> getTodayStatus() async {
    final summary = await fetchDashboardSummary();
    if (summary == null) return null;

    var totalWorkSec = parseHrmsDurationSeconds(summary.totalWorkHrs);
    if (totalWorkSec == 0) {
      final todayWh = await fetchWorkHours(period: 'today');
      if (todayWh != null && todayWh.actualMins > 0) {
        totalWorkSec = todayWh.actualMins * 60;
      }
    }

    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final sessions = <AttendanceRecord>[];
    if (summary.isSignedIn || summary.firstIn.isNotEmpty) {
      final empId = cachedProfile?.id ?? '';
      final checkInDt = _combineDateAndTime(now, summary.firstIn) ?? now;
      final checkOutDt = summary.isSignedOut && summary.lastOut.isNotEmpty
          ? _combineDateAndTime(now, summary.lastOut)
          : null;
      sessions.add(
        AttendanceRecord(
          id: 'hrms-$todayStr',
          employeeId: empId,
          officeId: '',
          officeSnapshotName: summary.companyName,
          checkInTime: checkInDt,
          checkInDistanceMeters: 0.0,
          checkOutTime: checkOutDt,
          durationSeconds: totalWorkSec,
          status: summary.isSignedOut ? 'COMPLETED' : 'CHECKED_IN',
          checkoutReason: 'HRMS_PORTAL',
          attendanceDay: todayStr,
        ),
      );
    }

    return TodayStatusResult(
      attendanceDay: todayStr,
      isCarriedOver: false,
      activeSession:
          summary.isSignedIn && !summary.isSignedOut && sessions.isNotEmpty
              ? sessions.first
              : null,
      todaySessions: sessions,
      totalWorkSeconds: totalWorkSec,
      isOnLeave: false,
    );
  }

  /// Fetches monthly calendar map (`YYYY-MM-DD -> status`) without sending `employee_id`.
  Future<Map<String, HrmsMonthlyDayStatus>> getMonthlyAttendance(
    int month,
    int year,
  ) async {
    try {
      final decoded = await _client.get(
        '/attendance/getMonthlyAttendance',
        query: {'month': '$month', 'year': '$year'},
      );
      if (decoded is Map<String, dynamic> &&
          decoded['attendance'] is Map<String, dynamic>) {
        final attMap = decoded['attendance'] as Map<String, dynamic>;
        final result = <String, HrmsMonthlyDayStatus>{};
        attMap.forEach((key, value) {
          if (value is Map<String, dynamic>) {
            result[key] = HrmsMonthlyDayStatus.fromJson(key, value);
          }
        });
        return result;
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return {};
  }

  Future<HrmsDailyAttendance?> getDayAttendance(String dateYmd) async {
    try {
      final decoded = await _client.get(
        '/attendance/getAttendance',
        query: {'date': dateYmd},
      );
      if (decoded is Map<String, dynamic> &&
          decoded['attendance'] is Map<String, dynamic>) {
        final rawAtt = decoded['attendance'] as Map<String, dynamic>;
        final rawTz = rawAtt['timezone']?.toString().trim() ?? '';
        if (rawTz.isNotEmpty) {
          activeTimezone = rawTz;
        }
        return HrmsDailyAttendance.fromJson(rawAtt);
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return null;
  }

  Future<HrmsShortfallInfo?> getAttendanceShortfall(String dateYmd) async {
    try {
      final decoded = await _client.get(
        '/permission/attendance-shortfall',
        query: {'date': dateYmd},
      );
      if (decoded is Map<String, dynamic> &&
          decoded['success'] == true &&
          decoded['data'] is Map<String, dynamic>) {
        final rawData = decoded['data'] as Map<String, dynamic>;
        final rawTz = rawData['timezone']?.toString().trim() ?? '';
        if (rawTz.isNotEmpty) {
          activeTimezone = rawTz;
        }
        return HrmsShortfallInfo.fromJson(rawData);
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return null;
  }

  /// Calls `POST /leaves/leaveBalance?year=` and parses PascalCase rows.
  Future<List<EmployeeLeaveBalance>> getLeaveBalances({int? year}) async {
    final targetYear = year ?? DateTime.now().year;
    final rawList = await _fetchLeaveBalanceRows(targetYear);
    return rawList.map((e) {
      final typeMap = e['LeaveType'] as Map<String, dynamic>? ?? const {};
      return EmployeeLeaveBalance(
        id: '${e['ID'] ?? ''}',
        employeeId: e['EmployeeID']?.toString() ?? cachedProfile?.id ?? '',
        leaveTypeId: '${e['LeaveTypeID'] ?? typeMap['id'] ?? ''}',
        leaveTypeName: typeMap['leave_type']?.toString() ?? 'Leave',
        leaveTypeCode: '',
        year: (e['Year'] as num?)?.toInt() ?? targetYear,
        allocatedDays: (e['Granted'] as num?)?.toDouble() ?? 0.0,
        usedDays: (e['Availed'] as num?)?.toDouble() ?? 0.0,
        remainingDays: (e['Balance'] as num?)?.toDouble() ?? 0.0,
      );
    }).toList();
  }

  /// Derives active [LeaveType] objects from `POST /leaves/leaveBalance?year=`.
  Future<List<LeaveType>> getLeaveTypes({int? year}) async {
    final targetYear = year ?? DateTime.now().year;
    final rawList = await _fetchLeaveBalanceRows(targetYear);
    final seen = <String, LeaveType>{};
    for (final e in rawList) {
      final typeMap = e['LeaveType'] as Map<String, dynamic>? ?? const {};
      final id = '${e['LeaveTypeID'] ?? typeMap['id'] ?? ''}';
      if (id.isEmpty || seen.containsKey(id)) continue;
      final statusStr = typeMap['status']?.toString() ?? 'Active';
      seen[id] = LeaveType(
        id: id,
        name: typeMap['leave_type']?.toString() ?? 'Leave',
        code: '',
        description: null,
        annualAllowance: (typeMap['leave_quota'] as num?)?.toInt() ?? 0,
        isPaid: true,
        isActive: statusStr.toLowerCase() == 'active',
      );
    }
    return seen.values.toList();
  }

  Future<List<Map<String, dynamic>>> _fetchLeaveBalanceRows(int year) async {
    try {
      final decoded = await _client.post(
        '/leaves/leaveBalance',
        query: {'year': '$year'},
        body: const {},
      );
      if (decoded is List) {
        return decoded.whereType<Map<String, dynamic>>().toList();
      }
      if (decoded is Map<String, dynamic> && decoded['data'] is List) {
        return (decoded['data'] as List).whereType<Map<String, dynamic>>().toList();
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return const [];
  }

  /// Fetches leave history (`GET /leaves/getLeaveHistory`), slicing dates to YYYY-MM-DD.
  Future<List<LeaveApplication>> getMyLeaveApplications({String? status}) async {
    final results = <LeaveApplication>[];
    try {
      final decoded = await _client.get('/leaves/getLeaveHistory');
      final rawList = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> && decoded['leaves'] is List
              ? decoded['leaves'] as List
              : const []);

      for (final item in rawList.whereType<Map<String, dynamic>>()) {
        results.add(_mapLeaveApplication(item));
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}

    if (status == null || status.trim().isEmpty || status.toUpperCase() == 'ALL') {
      return results;
    }
    final filter = status.trim().toUpperCase().replaceAll('_', ' ');
    return results
        .where((app) => app.status.toUpperCase().replaceAll('_', ' ') == filter)
        .toList();
  }

  LeaveApplication _mapLeaveApplication(Map<String, dynamic> item) {
    final leaveType = item['leave_type'] as Map<String, dynamic>? ?? const {};
    final fromSession = item['from_session']?.toString() ?? '';
    final toSession = item['to_session']?.toString() ?? '';
    final totalDays = (item['no_of_days'] as num?)?.toDouble() ?? 1.0;

    final isHalfDay = fromSession == 'Session 2' ||
        toSession == 'Session 1' ||
        totalDays < 1.0;
    String? halfDaySession;
    if (isHalfDay) {
      if (fromSession == 'Session 2') {
        halfDaySession = 'SECOND_HALF';
      } else if (fromSession == 'Session 1' || toSession == 'Session 1') {
        halfDaySession = 'FIRST_HALF';
      }
    }

    final rawStatus = (item['status']?.toString() ?? 'PENDING').toUpperCase();
    final normalizedStatus = rawStatus == 'CANCELLATION PENDING'
        ? 'CANCELLATION_PENDING'
        : rawStatus;

    final cancelReason = item['cancel_reason']?.toString();
    final createdRaw = item['created_at']?.toString();

    return LeaveApplication(
      id: '${item['id'] ?? ''}',
      employeeId: item['employee_id']?.toString() ?? cachedProfile?.id ?? '',
      employeeCode: item['employee_id']?.toString(),
      leaveTypeId: '${item['leave_type_id'] ?? leaveType['id'] ?? ''}',
      leaveTypeName: leaveType['leave_type']?.toString() ?? 'Leave',
      leaveTypeCode: '',
      startDate: parseHrmsCalendarDate(item['from_date']?.toString()),
      endDate: parseHrmsCalendarDate(item['to_date']?.toString()),
      totalDays: totalDays,
      isHalfDay: isHalfDay,
      halfDaySession: halfDaySession,
      reason: item['reason']?.toString() ?? '',
      attachmentUrl: null, // Excluded in Phase 1
      status: normalizedStatus,
      applyingTo: item['applying_to_name']?.toString() ??
          item['applying_to']?.toString(),
      cc: item['cc']?.toString(),
      reviewedBy: item['approved_by']?.toString(),
      reviewedByName: item['approved_by_name']?.toString(),
      reviewedAt: item['approved_at'] != null
          ? DateTime.tryParse(item['approved_at'].toString())
          : null,
      managerRemarks:
          (cancelReason != null && cancelReason.isNotEmpty) ? cancelReason : null,
      createdAt: (createdRaw != null
              ? DateTime.tryParse(createdRaw)
              : null) ??
          DateTime.now(),
    );
  }

  /// Fetches both public and restricted holidays.
  Future<List<HrmsHoliday>> getAllHolidays() async {
    final all = <HrmsHoliday>[];
    try {
      final pub = await _client.get('/holiday/getHoliday', includeAuth: false);
      if (pub is List) {
        all.addAll(
          pub.whereType<Map<String, dynamic>>().map(HrmsHoliday.fromPublicJson),
        );
      }
    } catch (_) {}

    try {
      final rh = await _client.get('/holiday/getRHHoliday');
      if (rh is Map<String, dynamic> && rh['data'] is List) {
        all.addAll(
          (rh['data'] as List)
              .whereType<Map<String, dynamic>>()
              .map(HrmsHoliday.fromRestrictedJson),
        );
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}

    all.sort((a, b) => a.date.compareTo(b.date));
    return all;
  }

  Future<HrmsNotificationsSummary> getNotifications() async {
    final items = <HrmsNotification>[];
    int totalUnread = 0;

    try {
      final decoded = await _client.post(
        '/dashboard/notifications',
        body: const {},
      );
      if (decoded is Map<String, dynamic>) {
        totalUnread = (decoded['total_unread_count'] as num?)?.toInt() ?? 0;
        final raw = (decoded['notifications'] as List?) ?? const [];
        items.addAll(
          raw
              .whereType<Map<String, dynamic>>()
              .map((m) => HrmsNotification.fromJson(m)),
        );
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}

    try {
      final attNotif =
          await _client.get('/attendance/getNotificationsForAttendance');
      if (attNotif is Map<String, dynamic> && attNotif['data'] is List) {
        items.addAll(
          (attNotif['data'] as List).whereType<Map<String, dynamic>>().map(
                (m) => HrmsNotification.fromJson(m, isAttendance: true),
              ),
        );
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}

    unreadNotificationsCount = totalUnread;
    return HrmsNotificationsSummary(
      totalUnreadCount: totalUnread,
      items: items,
    );
  }

  Future<bool> markNotificationAsRead(int id) async {
    try {
      await _client.post('/notifications/markAsRead', body: {'id': id});
      if (unreadNotificationsCount > 0) unreadNotificationsCount--;
      return true;
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<List<HrmsPermissionType>> getPermissionTypes() async {
    try {
      final decoded = await _client.get('/permission/getPermissionType');
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(HrmsPermissionType.fromJson)
            .where((t) {
              if (t.status.toLowerCase() != 'active') return false;
              if (activeCompanyId != null &&
                  t.companyId != 0 &&
                  t.companyId != activeCompanyId) {
                return false;
              }
              return true;
            })
            .toList();
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return [];
  }

  Future<List<HrmsPermissionItem>> getPermissions({required bool open}) async {
    final path = open
        ? '/permission/getAllPermission'
        : '/permission/getClosedPermission';
    try {
      final decoded = await _client.get(path);
      if (decoded is Map<String, dynamic> && decoded['data'] is List) {
        return (decoded['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map(HrmsPermissionItem.fromJson)
            .toList();
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return [];
  }

  Future<List<HrmsRegularizationItem>> getRegularizations({
    required bool pending,
  }) async {
    final empId = cachedProfile?.id ?? '';
    if (empId.isEmpty) return [];
    final path = pending
        ? '/permission/getRegularizationPending/$empId'
        : '/permission/getRegularizationHistory/$empId';
    try {
      final decoded = await _client.get(path);
      if (decoded is Map<String, dynamic> && decoded['data'] is List) {
        return (decoded['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map(HrmsRegularizationItem.fromJson)
            .toList();
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return [];
  }

  Future<List<String>> getReportingManagerNames() async {
    try {
      final decoded = await _client.get('/employees/getReportingManagers');
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(
              (m) => '${m['first_name'] ?? ''} ${m['last_name'] ?? ''}'.trim(),
            )
            .where((n) => n.isNotEmpty)
            .toList();
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return [];
  }

  /// Returns the primary reporting manager `{id, name}` from `/employees/getReportingManagers`.
  Future<Map<String, String>?> getPrimaryReportingManager() async {
    try {
      final decoded = await _client.get('/employees/getReportingManagers');
      if (decoded is List) {
        for (final raw in decoded.whereType<Map<String, dynamic>>()) {
          final id = raw['employee_id']?.toString().trim() ?? '';
          final name =
              '${raw['first_name'] ?? ''} ${raw['last_name'] ?? ''}'.trim();
          if (id.isNotEmpty || name.isNotEmpty) {
            return {
              'id': id,
              'name': name.isNotEmpty ? name : id,
            };
          }
        }
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return null;
  }

  /// Checks `POST /dashboard/getWebLoginAccess` for approved WFH / On-Duty grants;
  /// defaults to `'office'` when no active approved grant exists.
  Future<String> resolveWorkType() async {
    try {
      final decoded = await _client.post(
        '/dashboard/getWebLoginAccess',
        body: const {},
      );
      if (decoded is Map<String, dynamic> &&
          decoded['data'] is Map<String, dynamic>) {
        final data = decoded['data'] as Map<String, dynamic>;
        final status = data['status']?.toString().trim().toLowerCase() ?? '';
        if (status == 'approved') {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final fromRaw = data['effective_from']?.toString();
          final toRaw = data['effective_to']?.toString();
          final withinFrom = fromRaw == null ||
              fromRaw.isEmpty ||
              !today.isBefore(parseHrmsCalendarDate(fromRaw));
          final withinTo = toRaw == null ||
              toRaw.isEmpty ||
              !today.isAfter(parseHrmsCalendarDate(toRaw));
          if (withinFrom && withinTo) {
            final wt = data['working_type']?.toString().trim().toUpperCase();
            if (wt == 'WORK_FROM_HOME') return 'wfh';
            if (wt == 'ON_DUTY') return 'on_duty';
          }
        }
      }
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
    } catch (_) {}
    return 'office';
  }

  /// Submits attendance sign-in via `POST /attendance/webSignIn`.
  Future<Map<String, dynamic>> checkIn({
    required double latitude,
    required double longitude,
    String city = '',
    String area = '',
    String country = '',
    String? workType,
  }) async {
    try {
      final resolvedType = workType ?? await resolveWorkType();
      final decoded = await _client.post(
        '/attendance/webSignIn',
        body: {
          'latitude': latitude.toStringAsFixed(6),
          'longitude': longitude.toStringAsFixed(6),
          'city': city,
          'area': area,
          'country': country,
          'work_type': resolvedType,
        },
      );
      final msg = decoded is Map
          ? (decoded['message']?.toString() ?? 'Sign-in successful')
          : 'Sign-in successful';
      return {
        'success': true,
        'message': msg,
        'work_type': resolvedType,
        if (decoded is Map && decoded['attendance'] != null)
          'attendance': decoded['attendance'],
      };
    } on HrmsUnauthorized catch (e) {
      if (await _isTokenCleared()) rethrow;
      return {'success': false, 'code': 'UNAUTHORIZED', 'message': e.message};
    } on HrmsApiError catch (e) {
      return {
        'success': false,
        'code': 'HTTP_${e.status}',
        'message': e.message,
      };
    } catch (_) {
      return {
        'success': false,
        'code': 'NETWORK_ERROR',
        'message': 'Failed to connect to BrandHRMS server. Please retry.',
      };
    }
  }

  /// Submits attendance sign-out via `POST /attendance/webSignOut`.
  Future<Map<String, dynamic>> checkOut() async {
    try {
      final decoded = await _client.post('/attendance/webSignOut', body: const {});
      final msg = decoded is Map
          ? (decoded['message']?.toString() ?? 'Checked out successfully')
          : 'Checked out successfully';
      return {
        'success': true,
        'message': msg,
        if (decoded is Map && decoded['total_hrs'] != null)
          'total_hrs': decoded['total_hrs'].toString(),
      };
    } on HrmsUnauthorized catch (e) {
      if (await _isTokenCleared()) rethrow;
      return {'success': false, 'code': 'UNAUTHORIZED', 'message': e.message};
    } on HrmsApiError catch (e) {
      return {
        'success': false,
        'code': 'HTTP_${e.status}',
        'message': e.message,
      };
    } catch (_) {
      return {
        'success': false,
        'code': 'NETWORK_ERROR',
        'message': 'Failed to connect to BrandHRMS server. Please retry.',
      };
    }
  }

  /// Submits a leave application via `POST /leaves/createLeaveApply` (`multipart/form-data`).
  Future<Map<String, dynamic>> applyLeave({
    required String leaveTypeName,
    required String startDate,
    required String endDate,
    required bool isHalfDay,
    String? halfDaySession,
    required String reason,
    String? applyingTo,
    String? cc,
    String contact = '',
    PlatformFile? attachmentFile,
  }) async {
    try {
      final empId = cachedProfile?.id ?? '';
      final fromSession =
          isHalfDay && halfDaySession == 'SECOND_HALF' ? 'Session 2' : 'Session 1';
      final toSession =
          isHalfDay && halfDaySession == 'FIRST_HALF' ? 'Session 1' : 'Session 2';

      String? resolvedManager = applyingTo?.trim();
      if (resolvedManager == null || resolvedManager.isEmpty) {
        final mgr = await getPrimaryReportingManager();
        resolvedManager = mgr?['id'] ?? '';
      }

      final fields = <String, String>{
        if (empId.isNotEmpty) 'employee_id': empId,
        'leave_type': leaveTypeName,
        'from_date': startDate,
        'to_date': endDate,
        'from_session': fromSession,
        'to_session': toSession,
        'applying_to': resolvedManager,
        'cc': cc ?? '',
        'contact': contact,
        'reason': reason,
      };

      final decoded = await _client.postMultipart(
        '/leaves/createLeaveApply',
        fields: fields,
        file: attachmentFile,
      );
      return {
        'success': true,
        'message': decoded is Map
            ? (decoded['message']?.toString() ?? 'Leave applied successfully')
            : 'Leave applied successfully',
        if (decoded is Map && decoded['data'] != null) 'data': decoded['data'],
      };
    } on HrmsUnauthorized catch (e) {
      if (await _isTokenCleared()) rethrow;
      return {'success': false, 'message': e.message};
    } on HrmsApiError catch (e) {
      return {'success': false, 'message': e.message};
    } catch (_) {
      return {
        'success': false,
        'message': 'Failed to submit leave request. Please retry.',
      };
    }
  }

  /// Withdraws a pending leave via `POST /leaves/leaveWithdraw`.
  Future<Map<String, dynamic>> withdrawLeave(String leaveId) async {
    try {
      final parsedId = int.tryParse(leaveId.trim()) ?? leaveId.trim();
      final empId = cachedProfile?.id ?? '';
      final decoded = await _client.post(
        '/leaves/leaveWithdraw',
        body: {
          'leave_id': parsedId,
          if (empId.isNotEmpty) 'employee_id': empId,
        },
      );
      return {
        'success': true,
        'message': decoded is Map
            ? (decoded['message']?.toString() ?? 'Leave withdrawn successfully')
            : 'Leave withdrawn successfully',
      };
    } on HrmsUnauthorized catch (e) {
      if (await _isTokenCleared()) rethrow;
      return {'success': false, 'message': e.message};
    } on HrmsApiError catch (e) {
      return {'success': false, 'message': e.message};
    } catch (_) {
      return {
        'success': false,
        'message': 'Failed to withdraw leave request. Please retry.',
      };
    }
  }

  /// Requests cancellation of an approved leave via `POST /leaves/createLeaveCancel`.
  Future<Map<String, dynamic>> cancelLeave(
    String leaveId, {
    String cancelReason = 'Cancelled by employee',
    String cc = '',
  }) async {
    try {
      final parsedId = int.tryParse(leaveId.trim()) ?? leaveId.trim();
      final decoded = await _client.post(
        '/leaves/createLeaveCancel',
        body: {
          'leave_id': parsedId,
          'cancel_reason': cancelReason,
          'cc': cc,
        },
      );
      return {
        'success': true,
        'message': decoded is Map
            ? (decoded['message']?.toString() ?? 'Leave cancellation submitted')
            : 'Leave cancellation submitted',
      };
    } on HrmsUnauthorized catch (e) {
      if (await _isTokenCleared()) rethrow;
      return {'success': false, 'message': e.message};
    } on HrmsApiError catch (e) {
      return {'success': false, 'message': e.message};
    } catch (_) {
      return {
        'success': false,
        'message': 'Failed to submit leave cancellation. Please retry.',
      };
    }
  }

  /// Submits a permission request via `POST /permission/createPermissionApply`.
  Future<Map<String, dynamic>> applyPermission({
    required int permissionTypeId,
    required String date,
    required String fromTime,
    required String toTime,
    required String reason,
    String remarks = '',
    String? addCc,
  }) =>
      _postAction(
        '/permission/createPermissionApply',
        body: {
          'permission_type_id': permissionTypeId,
          'date': date,
          'from_time': fromTime,
          'to_time': toTime,
          'reason': reason,
          'remarks': remarks,
          'add_cc': (addCc != null && addCc.trim().isNotEmpty) ? addCc.trim() : null,
        },
        defaultSuccessMessage: 'Permission request submitted',
        networkErrorMessage: 'Failed to submit permission request. Please retry.',
      );

  /// Withdraws a pending permission via `POST /permission/permissionWithdraw/:id`.
  Future<Map<String, dynamic>> withdrawPermission(int id) => _postAction(
        '/permission/permissionWithdraw/$id',
        body: const {},
        defaultSuccessMessage: 'Permission withdrawn successfully',
        networkErrorMessage: 'Failed to withdraw permission. Please retry.',
      );

  /// Requests cancellation of an approved permission via `POST /permission/permissionCancel/:id`.
  Future<Map<String, dynamic>> cancelPermission(
    int id, {
    String cancelReason = 'Cancelled by employee',
    String cc = '',
  }) =>
      _postAction(
        '/permission/permissionCancel/$id',
        body: {
          'cancel_reason': cancelReason,
          'cc': cc,
        },
        defaultSuccessMessage: 'Permission cancellation submitted',
        networkErrorMessage: 'Failed to cancel permission. Please retry.',
      );

  /// Syncs BrandHRMS email-template language (`en`, `de`, `be`) via `POST /dashboard/userLanguage`.
  Future<bool> syncUserLanguage(String langCode) async {
    final normalized = langCode.trim().toLowerCase();
    if (normalized != 'en' && normalized != 'de' && normalized != 'be') {
      return false;
    }
    try {
      await _client.post(
        '/dashboard/userLanguage',
        body: {'language': normalized},
      );
      return true;
    } on HrmsUnauthorized {
      if (await _isTokenCleared()) rethrow;
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> _postAction(
    String path, {
    required Map<String, dynamic> body,
    required String defaultSuccessMessage,
    required String networkErrorMessage,
  }) async {
    try {
      final decoded = await _client.post(path, body: body);
      return {
        'success': true,
        'message': decoded is Map
            ? (decoded['message']?.toString() ?? defaultSuccessMessage)
            : defaultSuccessMessage,
        if (decoded is Map && decoded['data'] != null) 'data': decoded['data'],
      };
    } on HrmsUnauthorized catch (e) {
      if (await _isTokenCleared()) rethrow;
      return {'success': false, 'message': e.message};
    } on HrmsApiError catch (e) {
      return {'success': false, 'message': e.message};
    } catch (_) {
      return {'success': false, 'message': networkErrorMessage};
    }
  }

  Future<void> logout() async {
    try {
      final token = await _client.readToken();
      if (token != null && token.isNotEmpty) {
        await _client.post(
          '/logout',
          body: const {},
          fireUnauthorizedCallback: false,
        );
      }
    } catch (_) {}
    await clearLocalSession();
  }

  Future<void> clearLocalSession() async {
    await _client.clearToken();
    clearInMemoryCache();
  }

  EmployeeProfile _mapLoginProfile(Map<String, dynamic> j) {
    final empId = j['employee_id']?.toString() ?? '';
    final full = '${j['first_name'] ?? ''} ${j['last_name'] ?? ''}'.trim();
    final roleMap = j['role'] as Map<String, dynamic>?;
    return EmployeeProfile(
      id: empId,
      employeeCode: empId,
      fullName: full.isNotEmpty ? full : empId,
      role: (roleMap?['role_name'] ?? 'Employee').toString(),
      officeId: '',
      email: j['email']?.toString(),
      locationAttendanceEnabled: false,
      isActive: (j['status']?.toString().toLowerCase() ?? 'active') == 'active',
    );
  }

  void _extractCompanyMeta(dynamic activeCompany) {
    if (activeCompany is Map<String, dynamic>) {
      final cid = (activeCompany['id'] as num?)?.toInt();
      if (cid != null) activeCompanyId = cid;
      final cname = activeCompany['name']?.toString().trim() ?? '';
      if (cname.isNotEmpty) activeCompanyName = cname;
    }
  }

  DateTime? _combineDateAndTime(DateTime date, String rawTime) {
    final parts = rawTime.trim().split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final s = parts.length >= 3 ? (int.tryParse(parts[2]) ?? 0) : 0;
    if (h == null || m == null) return null;
    return DateTime(date.year, date.month, date.day, h, m, s);
  }
}
