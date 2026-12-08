import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:brandhrms_attendance/config/backend_config.dart';
import 'package:brandhrms_attendance/main.dart';
import 'package:brandhrms_attendance/services/api_service.dart';
import 'package:brandhrms_attendance/services/hrms_backend.dart';
import 'package:brandhrms_attendance/services/hrms_client.dart';
import 'package:brandhrms_attendance/services/language_service.dart';

class _FailingTokenStore implements TokenStore {
  @override
  Future<String?> read(String key) async => throw Exception('keystore read error');

  @override
  Future<void> write(String key, String value) async =>
      throw Exception('keystore write error');

  @override
  Future<void> delete(String key) async =>
      throw Exception('keystore delete error');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await BackendConfig.instance.init();
    BackendConfig.instance.setModeForTest(BackendMode.standalone);
    HrmsBackend.instance.configureForTest(
      HrmsClient(
        tokenStore: MemoryTokenStore(),
        onUnauthorized: () {},
      ),
    );
    ApiService.authToken = null;
    ApiService.currentEmployee = null;
    ApiService.assignedOffice = null;
    ApiService.systemSettings = null;
  });

  tearDown(() async {
    BackendConfig.instance.setModeForTest(BackendMode.standalone);
    HrmsBackend.instance.clearInMemoryCache();
    ApiService.authToken = null;
    ApiService.currentEmployee = null;
  });

  group('HrmsClient', () {
    test('buildUri never doubles /server/api and preserves query params', () {
      final client = HrmsClient(
        baseUrl: 'https://sandboxapi.brandhrms.com/server/api/',
        httpClient: MockClient((_) async => http.Response('{}', 200)),
        tokenStore: MemoryTokenStore(),
      );

      expect(
        client.buildUri('/employees/employeeLogin').toString(),
        'https://sandboxapi.brandhrms.com/server/api/employees/employeeLogin',
      );
      expect(
        client.buildUri('/server/api/employees/employeeLogin').toString(),
        'https://sandboxapi.brandhrms.com/server/api/employees/employeeLogin',
      );
      expect(
        client
            .buildUri('/attendance/getMonthlyAttendance', {
              'month': '12',
              'year': '2026',
            })
            .toString(),
        'https://sandboxapi.brandhrms.com/server/api/attendance/getMonthlyAttendance?month=12&year=2026',
      );
    });

    test('sends User-Agent and Bearer header only when authenticated', () async {
      final store = MemoryTokenStore();
      await store.write(HrmsClient.tokenKey, 'jwt-abc-123');
      final capturedHeaders = <Map<String, String>>[];

      final client = HrmsClient(
        httpClient: MockClient((req) async {
          capturedHeaders.add(Map<String, String>.from(req.headers));
          return http.Response('{"ok":true}', 200);
        }),
        tokenStore: store,
      );

      await client.post('/employees/employeeLogin', body: {}, includeAuth: false);
      await client.get('/dashboard/employee/summary');

      expect(capturedHeaders.length, 2);
      expect(capturedHeaders[0]['User-Agent'], HrmsClient.userAgent);
      expect(capturedHeaders[0].containsKey('Authorization'), isFalse);

      expect(capturedHeaders[1]['User-Agent'], HrmsClient.userAgent);
      expect(capturedHeaders[1]['Authorization'], 'Bearer jwt-abc-123');
    });

    test('handles empty/null body and HTML responses safely', () async {
      final client = HrmsClient(
        httpClient: MockClient((req) async {
          if (req.url.path.endsWith('/logout')) {
            return http.Response('', 200);
          }
          return http.Response('<html><body>502 Bad Gateway</body></html>', 502);
        }),
        tokenStore: MemoryTokenStore(),
      );

      final logoutRes = await client.post('/logout', body: {});
      expect(logoutRes, isNull);

      expect(
        () => client.get('/dashboard/employee/summary'),
        throwsA(isA<HrmsApiError>()),
      );
    });

    test('401 clears MemoryTokenStore and invokes onUnauthorized', () async {
      final store = MemoryTokenStore();
      await store.write(HrmsClient.tokenKey, 'expired-jwt');
      var unauthorizedFired = 0;

      final client = HrmsClient(
        httpClient: MockClient(
          (_) async => http.Response('{"error":"Token expired"}', 401),
        ),
        tokenStore: store,
        onUnauthorized: () => unauthorizedFired++,
      );

      await expectLater(
        client.get('/dashboard/employee/summary'),
        throwsA(isA<HrmsUnauthorized>()),
      );
      expect(unauthorizedFired, 1);
      expect(await store.read(HrmsClient.tokenKey), isNull);
    });

    test('in-memory token fallback keeps active session working when TokenStore fails',
        () async {
      String? sentAuth;
      final client = HrmsClient(
        tokenStore: _FailingTokenStore(),
        httpClient: MockClient((req) async {
          sentAuth = req.headers['Authorization'];
          return http.Response('{"ok":true}', 200);
        }),
      );

      await client.saveToken('mem-only-token');
      expect(await client.readToken(), 'mem-only-token');

      await client.get('/dashboard/employee/summary');
      expect(sentAuth, 'Bearer mem-only-token');

      await client.clearToken();
      expect(await client.readToken(), isNull);
    });

    test('401 on secondary endpoint checks /sessioncheck before logging out',
        () async {
      final store = MemoryTokenStore();
      await store.write(HrmsClient.tokenKey, 'valid-token');
      var unauthorizedFired = 0;
      var sessionValid = true;
      var sessionChecks = 0;

      late HrmsBackend backend;
      final client = HrmsClient(
        tokenStore: store,
        confirmUnauthorized: () => backend.isSessionExpired(),
        onUnauthorized: () => unauthorizedFired++,
        httpClient: MockClient((req) async {
          if (req.url.path.endsWith('/sessioncheck')) {
            sessionChecks++;
            return sessionValid
                ? http.Response('{"valid":true}', 200)
                : http.Response('{"error":"Token expired"}', 401);
          }
          if (req.url.path.endsWith('/holiday/getHoliday')) {
            return http.Response(
              jsonEncode([
                {
                  'id': 1,
                  'holidayName': 'New Year',
                  'date': '2026-01-01',
                  'dayName': 'Thu',
                  'type': 'Public',
                },
              ]),
              200,
            );
          }
          if (req.url.path.endsWith('/holiday/getRHHoliday')) {
            return http.Response('{"error":"Unauthorized"}', 401);
          }
          return http.Response('{"error":"Unauthorized"}', 401);
        }),
      );
      backend = HrmsBackend(client: client);

      // Secondary endpoint 401 while /sessioncheck == 200 degrades safely without logout.
      final holidays = await backend.getAllHolidays();
      expect(sessionChecks, 1);
      expect(unauthorizedFired, 0);
      expect(await client.readToken(), 'valid-token');
      expect(holidays.length, 1);
      expect(holidays.first.name, 'New Year');

      // Confirmed expiry (/sessioncheck == 401) triggers logout and clears token.
      sessionValid = false;
      await expectLater(
        backend.getLeaveBalances(year: 2026),
        throwsA(isA<HrmsUnauthorized>()),
      );
      expect(unauthorizedFired, 1);
      expect(await client.readToken(), isNull);
    });
  });

  group('HrmsBackend endpoints & models', () {
    test('login + sessioncheck + dashboard summary + work-hours + pending leaves',
        () async {
      final store = MemoryTokenStore();
      final client = HrmsClient(
        httpClient: MockClient((req) async {
          final path = req.url.path;
          if (path.endsWith('/employees/employeeLogin')) {
            final payload = jsonDecode(req.body) as Map<String, dynamic>;
            expect(payload['identifier'], 'TST004');
            expect(payload['rememberMe'], isFalse);
            return http.Response(
              jsonEncode({
                'token': 'sandbox-jwt-token',
                'employee_id': 'TST004',
                'first_name': 'Aarav',
                'last_name': 'Menon',
                'email': 'aarav@brandhrms.example',
                'role': {'role_name': 'Employee'},
                'status': 'active',
                'activeCompany': {
                  'id': 42,
                  'name': 'BrandHRMS Demo Pvt Ltd',
                },
              }),
              200,
            );
          }
          if (path.endsWith('/sessioncheck')) {
            return http.Response(
              jsonEncode({
                'valid': true,
                'employee_id': 'TST004',
                'first_name': 'Aarav',
                'last_name': 'Menon',
                'activeCompany': {
                  'id': 42,
                  'name': 'BrandHRMS Demo Pvt Ltd',
                },
              }),
              200,
            );
          }
          if (path.endsWith('/dashboard/employee/summary')) {
            return http.Response(
              jsonEncode({
                'data': {
                  'profile': {
                    'employee_id': 'TST004',
                    'full_name': 'Aarav Menon',
                    'email': 'aarav@brandhrms.example',
                    'department': 'Engineering',
                    'designation': 'Software Engineer',
                  },
                  'attendance': {
                    'shift_name': 'General Shift',
                    'shift_from_time': '09:30:00',
                    'shift_to_time': '18:30:00',
                    'is_signed_in': true,
                    'is_signed_out': false,
                    'first_in': '09:32:10',
                    'last_out': '',
                    'total_work_hrs': '04:15:30',
                  },
                  'unread_notifications_count': 3,
                  'upcoming_holidays': [
                    {
                      'id': 1,
                      'holiday_name': 'Republic Day',
                      'date': '2026-01-26',
                      'day_name': 'Monday',
                      'holiday_type': 'Public',
                    },
                  ],
                },
              }),
              200,
            );
          }
          if (path.endsWith('/dashboard/employee/work-hours')) {
            return http.Response(
              jsonEncode({
                'data': {
                  'period': 'month',
                  'expected_hours': '160:00',
                  'actual_hours': '142:30',
                  'break_hours': '12:00',
                  'expected_mins': 9600,
                  'actual_mins': 8550,
                  'break_mins': 720,
                  'completion_percentage': 89.1,
                },
              }),
              200,
            );
          }
          if (path.endsWith('/dashboard/getMyPendingLeaves')) {
            return http.Response(jsonEncode({'count': 2}), 200);
          }
          return http.Response('{}', 404);
        }),
        tokenStore: store,
      );

      final backend = HrmsBackend(client: client);
      final loginRes = await backend.login('TST004', 'password123');
      expect(loginRes['success'], isTrue);
      expect(await store.read(HrmsClient.tokenKey), 'sandbox-jwt-token');
      expect(backend.activeCompanyId, 42);
      expect(backend.activeCompanyName, 'BrandHRMS Demo Pvt Ltd');

      final profile = loginRes['profile'] as EmployeeProfile;
      expect(profile.employeeCode, 'TST004');
      expect(profile.locationAttendanceEnabled, isFalse);

      final restored = await backend.tryRestoreSession();
      expect(restored?.fullName, 'Aarav Menon');

      final today = await backend.getTodayStatus();
      expect(today, isNotNull);
      expect(today!.activeSession, isNotNull);
      expect(today.totalWorkSeconds, (4 * 3600) + (15 * 60) + 30);

      final workHours = await backend.fetchWorkHours(period: 'month');
      expect(workHours?.expectedMins, 9600);
      expect(workHours?.actualMins, 8550);
      expect(workHours?.completionPercentage, 89.1);

      expect(await backend.fetchPendingLeavesCount(), 2);
      expect(backend.latestSummary?.department, 'Engineering');
      expect(backend.latestSummary?.upcomingHolidays.length, 1);
    });

    test('leaveBalance PascalCase + getLeaveHistory calendar date & sessions',
        () async {
      final backend = HrmsBackend(
        client: HrmsClient(
          tokenStore: MemoryTokenStore(),
          httpClient: MockClient((req) async {
            if (req.url.path.endsWith('/leaves/leaveBalance')) {
              expect(req.url.queryParameters['year'], '2026');
              return http.Response(
                jsonEncode([
                  {
                    'ID': 10,
                    'EmployeeID': 'TST004',
                    'LeaveTypeID': 3,
                    'Year': 2026,
                    'Granted': 12,
                    'Availed': 2.5,
                    'Balance': 9.5,
                    'LeaveType': {
                      'id': 3,
                      'leave_type': 'Casual Leave',
                      'leave_quota': 12,
                      'status': 'Active',
                    },
                  },
                ]),
                200,
              );
            }
            if (req.url.path.endsWith('/leaves/getLeaveHistory')) {
              return http.Response(
                jsonEncode({
                  'leaves': [
                    {
                      'id': 501,
                      'employee_id': 'TST004',
                      'leave_type_id': 3,
                      'leave_type': {'id': 3, 'leave_type': 'Casual Leave'},
                      'from_date': '2026-12-20T18:30:00.000Z',
                      'to_date': '2026-12-20T18:30:00.000Z',
                      'from_session': 'Session 2',
                      'to_session': 'Session 2',
                      'no_of_days': 0.5,
                      'reason': 'Doctor appointment',
                      'status': 'Cancellation Pending',
                    },
                    {
                      'id': 502,
                      'employee_id': 'TST004',
                      'leave_type_id': 3,
                      'leave_type': {'id': 3, 'leave_type': 'Casual Leave'},
                      'from_date': '2026-12-24',
                      'to_date': '2026-12-24',
                      'from_session': 'Session 1',
                      'to_session': 'Session 1',
                      'no_of_days': 0.5,
                      'reason': 'Morning errand',
                      'status': 'Approved',
                    },
                  ],
                }),
                200,
              );
            }
            return http.Response('{}', 404);
          }),
        ),
      );

      final balances = await backend.getLeaveBalances(year: 2026);
      expect(balances.length, 1);
      expect(balances.first.leaveTypeName, 'Casual Leave');
      expect(balances.first.allocatedDays, 12.0);
      expect(balances.first.usedDays, 2.5);
      expect(balances.first.remainingDays, 9.5);

      final types = await backend.getLeaveTypes(year: 2026);
      expect(types.length, 1);
      expect(types.first.annualAllowance, 12);

      final leaves = await backend.getMyLeaveApplications();
      expect(leaves.length, 2);
      // Leading YYYY-MM-DD preserved without UTC shift
      expect(leaves[0].startDate, DateTime(2026, 12, 20));
      expect(leaves[0].isHalfDay, isTrue);
      expect(leaves[0].halfDaySession, 'SECOND_HALF');
      expect(leaves[0].status, 'CANCELLATION_PENDING');

      expect(leaves[1].halfDaySession, 'FIRST_HALF');
      expect(leaves[1].status, 'APPROVED');

      final filtered = await backend.getMyLeaveApplications(status: 'APPROVED');
      expect(filtered.length, 1);
      expect(filtered.first.id, '502');
    });

    test('getMonthlyAttendance sends NO employee_id param and parses statuses',
        () async {
      Uri? capturedUri;
      final backend = HrmsBackend(
        client: HrmsClient(
          tokenStore: MemoryTokenStore(),
          httpClient: MockClient((req) async {
            if (req.url.path.endsWith('/attendance/getMonthlyAttendance')) {
              capturedUri = req.url;
              return http.Response(
                jsonEncode({
                  'attendance': {
                    '2026-12-01': {
                      'status': 'P',
                      'raw_status': 'Present',
                      'shift': 'General Shift',
                    },
                    '2026-12-02': {
                      'status': 'O',
                      'raw_status': 'Weekend Off',
                      'shift': 'General Shift',
                    },
                    '2026-12-03': {
                      'status': 'A',
                      'raw_status': 'Absent',
                      'shift': 'General Shift',
                    },
                  },
                }),
                200,
              );
            }
            if (req.url.path.endsWith('/attendance/getAttendance')) {
              return http.Response(
                jsonEncode({
                  'attendance': {
                    'attendance_date': '2026-12-01',
                    'status': 'Present',
                    'session_1': '09:30:00',
                    'session_2': '18:35:00',
                    'shift_name': 'General Shift',
                    'shift_from_time': '09:30:00',
                    'shift_to_time': '18:30:00',
                    'timezone': 'Europe/Berlin',
                    'total_work_hrs': '09:05:00',
                    'actual_work_hrs': '08:15:00',
                  },
                }),
                200,
              );
            }
            if (req.url.path.endsWith('/permission/attendance-shortfall')) {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'hasAttendance': true,
                    'shift': {'fromTime': '09:30:00', 'toTime': '18:30:00'},
                    'shortfalls': [
                      {'minutes': 15, 'type': 'LATE_IN'},
                    ],
                  },
                }),
                200,
              );
            }
            return http.Response('{}', 404);
          }),
        ),
      );

      final monthly = await backend.getMonthlyAttendance(12, 2026);
      expect(capturedUri, isNotNull);
      expect(capturedUri!.queryParameters.containsKey('employee_id'), isFalse);
      expect(capturedUri!.queryParameters['month'], '12');
      expect(capturedUri!.queryParameters['year'], '2026');
      expect(monthly['2026-12-01']?.statusCode, 'P');
      expect(monthly['2026-12-02']?.statusCode, 'O');
      expect(monthly['2026-12-03']?.statusCode, 'A');

      final daily = await backend.getDayAttendance('2026-12-01');
      expect(daily?.totalWorkHrs, '09:05:00');
      expect(daily?.actualWorkHrs, '08:15:00');
      // Shift hours (09:30 / 18:30) must not be treated as punch times when events are empty.
      expect(daily?.firstIn, isEmpty);
      expect(daily?.lastOut, isEmpty);

      final punchedDay = HrmsDailyAttendance.fromJson({
        'attendance_date': '2026-12-08',
        'shift_from_time': '09:00',
        'shift_to_time': '18:00',
        'events': [
          {'event_type': 'sign_in', 'time': '14:02:15'},
          {'event_type': 'sign_out', 'time': '14:05:40'},
        ],
      });
      expect(punchedDay.firstIn, '14:02:15');
      expect(punchedDay.lastOut, '14:05:40');

      final sf = await backend.getAttendanceShortfall('2026-12-01');
      expect(sf?.hasAttendance, isTrue);
      expect(sf?.shortfalls.length, 1);
      expect(backend.activeTimezone, 'Europe/Berlin');
    });

    test('holidays, notifications, markAsRead, permissions (data: null), and logout',
        () async {
      final store = MemoryTokenStore();
      await store.write(HrmsClient.tokenKey, 'active-token');

      final backend = HrmsBackend(
        client: HrmsClient(
          tokenStore: store,
          httpClient: MockClient((req) async {
            final path = req.url.path;
            if (path.endsWith('/holiday/getHoliday')) {
              return http.Response(
                jsonEncode([
                  {
                    'id': 1,
                    'holidayName': 'Christmas',
                    'date': '2026-12-25',
                    'dayName': 'Friday',
                    'type': 'Public',
                  },
                ]),
                200,
              );
            }
            if (path.endsWith('/holiday/getRHHoliday')) {
              return http.Response(
                jsonEncode({
                  'data': [
                    {
                      'id': 2,
                      'holidayName': 'Bakrid',
                      'fromDate': '2026-05-27T00:00:00.000Z',
                      'holidayType': 'Restricted',
                    },
                  ],
                }),
                200,
              );
            }
            if (path.endsWith('/dashboard/notifications')) {
              return http.Response(
                jsonEncode({
                  'total_unread_count': 1,
                  'notifications': [
                    {
                      'id': 91,
                      'title': 'Leave approved',
                      'reference_type': 'leave',
                      'reference_id': 502,
                      'is_read': false,
                    },
                  ],
                }),
                200,
              );
            }
            if (path.endsWith('/attendance/getNotificationsForAttendance')) {
              return http.Response(
                jsonEncode({
                  'data': [
                    {
                      'id': 92,
                      'message': 'Shortfall alert',
                      'is_read': true,
                    },
                  ],
                }),
                200,
              );
            }
            if (path.endsWith('/notifications/markAsRead')) {
              return http.Response(jsonEncode({'success': true}), 200);
            }
            if (path.endsWith('/permission/getAllPermission')) {
              return http.Response(jsonEncode({'data': null}), 200);
            }
            if (path.endsWith('/permission/getClosedPermission')) {
              return http.Response(
                jsonEncode({
                  'data': [
                    {
                      'id': 7,
                      'date': '2026-12-04',
                      'from_time': '10:00',
                      'to_time': '11:00',
                      'reason': 'Bank work',
                      'status': 'Approved',
                      'total_hours': 1.0,
                      'permission_type': {'name': 'Personal Permission'},
                    },
                  ],
                }),
                200,
              );
            }
            if (path.endsWith('/logout')) {
              return http.Response('', 200);
            }
            return http.Response('{}', 404);
          }),
        ),
      );

      final holidays = await backend.getAllHolidays();
      expect(holidays.length, 2);
      expect(holidays[0].date, '2026-05-27');
      expect(holidays[0].isRestricted, isTrue);
      expect(holidays[1].date, '2026-12-25');

      final notif = await backend.getNotifications();
      expect(notif.totalUnreadCount, 1);
      expect(notif.items.length, 2);
      expect(await backend.markNotificationAsRead(91), isTrue);
      expect(backend.unreadNotificationsCount, 0);

      expect(await backend.getPermissions(open: true), isEmpty);
      final closedPerms = await backend.getPermissions(open: false);
      expect(closedPerms.length, 1);
      expect(closedPerms.first.typeName, 'Personal Permission');

      await backend.logout();
      expect(await store.read(HrmsClient.tokenKey), isNull);
    });

    test('checkIn/checkOut + getWebLoginAccess WFH grant & leave write endpoints',
        () async {
      final store = MemoryTokenStore();
      await store.write(HrmsClient.tokenKey, 'active-token');
      var allowWfh = false;
      Map<String, dynamic>? lastCheckInBody;
      String? lastLeaveApplyRaw;
      Map<String, dynamic>? lastWithdrawBody;
      Map<String, dynamic>? lastCancelBody;

      final backend = HrmsBackend(
        client: HrmsClient(
          tokenStore: store,
          httpClient: MockClient((req) async {
            final path = req.url.path;
            if (path.endsWith('/dashboard/getWebLoginAccess')) {
              if (!allowWfh) {
                return http.Response(
                  '{"error":"web login access not found for this employee"}',
                  404,
                );
              }
              final today = DateTime.now();
              final ymd =
                  '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
              return http.Response(
                jsonEncode({
                  'data': {
                    'status': 'approved',
                    'working_type': 'WORK_FROM_HOME',
                    'effective_from': ymd,
                    'effective_to': ymd,
                  },
                }),
                200,
              );
            }
            if (path.endsWith('/attendance/webSignIn')) {
              lastCheckInBody = jsonDecode(req.body) as Map<String, dynamic>;
              return http.Response(
                jsonEncode({'message': 'Sign-in successful'}),
                200,
              );
            }
            if (path.endsWith('/attendance/webSignOut')) {
              return http.Response(
                jsonEncode({'message': 'Checked out', 'total_hrs': '08:15:00'}),
                200,
              );
            }
            if (path.endsWith('/employees/getReportingManagers')) {
              return http.Response(
                jsonEncode([
                  {
                    'employee_id': 'TST001',
                    'first_name': 'Test',
                    'last_name': 'Manager',
                  },
                ]),
                200,
              );
            }
            if (path.endsWith('/leaves/createLeaveApply')) {
              lastLeaveApplyRaw = req.body;
              return http.Response(
                jsonEncode({'message': 'Leave applied successfully'}),
                200,
              );
            }
            if (path.endsWith('/leaves/leaveWithdraw')) {
              lastWithdrawBody = jsonDecode(req.body) as Map<String, dynamic>;
              return http.Response(
                jsonEncode({'message': 'Leave withdrawn'}),
                200,
              );
            }
            if (path.endsWith('/leaves/createLeaveCancel')) {
              lastCancelBody = jsonDecode(req.body) as Map<String, dynamic>;
              return http.Response(
                jsonEncode({'message': 'Cancellation submitted'}),
                200,
              );
            }
            return http.Response('{}', 404);
          }),
        ),
      );

      final officeIn = await backend.checkIn(
        latitude: 12.9716,
        longitude: 77.5946,
        city: 'Bengaluru',
        area: 'MG Road',
        country: 'India',
      );
      expect(officeIn['success'], isTrue);
      expect(lastCheckInBody?['latitude'], '12.971600');
      expect(lastCheckInBody?['longitude'], '77.594600');
      expect(lastCheckInBody?['work_type'], 'office');

      allowWfh = true;
      final wfhIn = await backend.checkIn(
        latitude: 12.9716,
        longitude: 77.5946,
        city: 'Bengaluru',
        area: 'MG Road',
        country: 'India',
      );
      expect(wfhIn['success'], isTrue);
      expect(lastCheckInBody?['work_type'], 'wfh');

      final outRes = await backend.checkOut();
      expect(outRes['success'], isTrue);
      expect(outRes['total_hrs'], '08:15:00');

      final applyRes = await backend.applyLeave(
        leaveTypeName: 'Sick Leave',
        startDate: '2026-12-20',
        endDate: '2026-12-20',
        isHalfDay: true,
        halfDaySession: 'FIRST_HALF',
        reason: 'Doctor visit',
      );
      expect(applyRes['success'], isTrue);
      expect(lastLeaveApplyRaw, contains('Sick Leave'));
      expect(lastLeaveApplyRaw, contains('TST001'));
      expect(lastLeaveApplyRaw, contains('Session 1'));

      final withdrawRes = await backend.withdrawLeave('42');
      expect(withdrawRes['success'], isTrue);
      expect(lastWithdrawBody?['leave_id'], 42);

      final cancelRes = await backend.cancelLeave('43', cancelReason: 'Plans changed');
      expect(cancelRes['success'], isTrue);
      expect(lastCancelBody?['leave_id'], 43);
      expect(lastCancelBody?['cancel_reason'], 'Plans changed');
    });

    test('permission apply/withdraw/cancel & syncUserLanguage endpoints',
        () async {
      final store = MemoryTokenStore();
      await store.write(HrmsClient.tokenKey, 'active-token');
      Map<String, dynamic>? permApplyBody;
      Map<String, dynamic>? langBody;

      final backend = HrmsBackend(
        client: HrmsClient(
          tokenStore: store,
          httpClient: MockClient((req) async {
            final path = req.url.path;
            if (path.endsWith('/permission/createPermissionApply')) {
              permApplyBody = jsonDecode(req.body) as Map<String, dynamic>;
              return http.Response('{"id": 9}', 201);
            }
            if (path.endsWith('/permission/permissionWithdraw/5')) {
              return http.Response(
                '{"message":"Permission withdrawn successfully"}',
                200,
              );
            }
            if (path.endsWith('/permission/permissionCancel/6')) {
              return http.Response(
                '{"message":"Permission cancelled successfully"}',
                200,
              );
            }
            if (path.endsWith('/dashboard/userLanguage')) {
              langBody = jsonDecode(req.body) as Map<String, dynamic>;
              return http.Response('{"language":"de","persisted":true}', 200);
            }
            return http.Response('{}', 404);
          }),
        ),
      );

      final applyRes = await backend.applyPermission(
        permissionTypeId: 2,
        date: '2026-12-08',
        fromTime: '16:00',
        toTime: '17:00',
        reason: 'Personal work',
      );
      expect(applyRes['success'], isTrue);
      expect(permApplyBody?['permission_type_id'], 2);
      expect(permApplyBody?['from_time'], '16:00');
      expect(permApplyBody?.containsKey('employee_id'), isFalse);

      expect((await backend.withdrawPermission(5))['success'], isTrue);
      expect((await backend.cancelPermission(6))['success'], isTrue);

      expect(await backend.syncUserLanguage('de'), isTrue);
      expect(langBody?['language'], 'de');
      expect(await backend.syncUserLanguage('fr'), isFalse);
    });
  });

  group('Mode switching, ApiService routing & Translations', () {
    test('ApiService disables location attendance and routes BrandHRMS writes through HrmsBackend',
        () async {
      await BackendConfig.instance.setMode(BackendMode.brandhrms);
      expect(ApiService.isBrandHrmsMode, isTrue);
      expect(ApiService.isLocationAttendanceRequired, isFalse);

      HrmsBackend.instance.configureForTest(
        HrmsClient(
          tokenStore: MemoryTokenStore(),
          onUnauthorized: () {},
          httpClient: MockClient((req) async {
            if (req.url.path.endsWith('/leaves/createLeaveApply')) {
              return http.Response('{"message":"Created"}', 200);
            }
            if (req.url.path.endsWith('/leaves/leaveWithdraw')) {
              return http.Response('{"message":"Withdrawn"}', 200);
            }
            if (req.url.path.endsWith('/employees/getReportingManagers')) {
              return http.Response('[]', 200);
            }
            return http.Response('[]', 200);
          }),
        ),
      );

      final applyRes = await ApiService.applyLeave(
        leaveTypeId: '1',
        leaveTypeName: 'Casual Leave',
        startDate: '2026-12-20',
        endDate: '2026-12-20',
        isHalfDay: false,
        reason: 'Test',
      );
      expect(applyRes['success'], isTrue);

      final cancelOk = await ApiService.cancelLeaveApplication('1', isPending: true);
      expect(cancelOk, isTrue);

      await ApiService.clearAllSessionState();
      expect(ApiService.authToken, isNull);
      expect(ApiService.currentEmployee, isNull);
    });

    test('All mode_* and hrms_* keys have translations in en, de, and be',
        () async {
      const keys = [
        'mode_standalone',
        'mode_brandhrms_sandbox',
        'hrms_unread',
        'hrms_permissions',
        'hrms_regularization',
        'hrms_reporting_manager',
        'hrms_permission_types',
        'hrms_open',
        'hrms_closed',
        'hrms_no_records',
        'hrms_department',
        'hrms_designation',
        'hrms_company',
        'hrms_portal_title',
        'hrms_open_portal',
        'hrms_checkin_notice',
        'hrms_leave_portal_notice',
        'hrms_ai_voice_notice',
        'hrms_session_expired_msg',
        'hrms_apply_permission',
        'hrms_permission_type',
        'hrms_from_time',
        'hrms_to_time',
        'hrms_remarks',
      ];

      for (final lang in AppLanguage.values) {
        await LanguageService.instance.setLanguage(lang);
        for (final key in keys) {
          expect(tr(key), isNot(key), reason: 'Missing $key for ${lang.code}');
        }
      }
      await LanguageService.instance.setLanguage(AppLanguage.english);
    });

    testWidgets('LoginScreen toggle switches mode and clears credentials safely',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'remember_me': true,
        'saved_identifier': 'EMP001',
        'saved_password': 'secret-password',
      });
      await LanguageService.instance.setLanguage(AppLanguage.english);
      BackendConfig.instance.setModeForTest(BackendMode.standalone);

      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Standalone'), findsOneWidget);
      expect(find.text('BrandHRMS Sandbox'), findsOneWidget);
      expect(find.text('EMP001'), findsOneWidget);
      expect(find.text('Remember Me'), findsOneWidget);

      await tester.tap(find.text('BrandHRMS Sandbox'));
      await tester.pumpAndSettle();

      expect(BackendConfig.instance.isBrandHrms, isTrue);
      expect(find.text('EMP001'), findsNothing);
      expect(find.text('Remember Me'), findsNothing);

      await tester.tap(find.text('Standalone'));
      await tester.pumpAndSettle();

      expect(BackendConfig.instance.isBrandHrms, isFalse);
      expect(find.text('Remember Me'), findsOneWidget);
    });
  });
}
