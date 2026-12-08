import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/backend_config.dart';
import 'attendance_models.dart';
import 'hrms_backend.dart';
import 'hrms_client.dart';
import 'tutorial_controller.dart';

export 'attendance_models.dart';
export 'hrms_models.dart';

class ApiService {

  static String baseUrl = "https://attendancesystem-production-8ce5.up.railway.app/api/v1";

  static String? authToken;
  static EmployeeProfile? currentEmployee;
  static AssignedOffice? assignedOffice;
  static SystemSettings? systemSettings;
  static VoidCallback? onLogoutCleanup;

  static bool get isBrandHrmsMode => BackendConfig.instance.isBrandHrms;

  static bool get isLocationAttendanceRequired {
    if (isBrandHrmsMode) return false;
    if (currentEmployee != null && !currentEmployee!.locationAttendanceEnabled) {
      return false;
    }
    if (systemSettings != null && !systemSettings!.locationAttendanceEnabled) {
      return false;
    }
    return true;
  }

  static Map<String, String> get _authHeaders => {
        'Content-Type': 'application/json',
        if (authToken != null) 'Authorization': 'Bearer $authToken',
      };

  static const String _prefTokenKey = 'auth_token';
  static VoidCallback? onSessionTerminated;

  /// Clears tokens and cached state across both modes before switching backends.
  static Future<void> clearAllSessionState({bool clearStandaloneToken = true}) async {
    authToken = null;
    currentEmployee = null;
    assignedOffice = null;
    systemSettings = null;
    await HrmsBackend.instance.clearLocalSession();
    onLogoutCleanup?.call();
    if (clearStandaloneToken) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_prefTokenKey);
      } catch (_) {}
    }
  }

  /// Ensures `HrmsBackend` 401 unauthorized events trigger the app's session termination flow
  /// only after `/sessioncheck` confirms the token itself is no longer valid.
  static HrmsBackend get _hrms {
    final backend = HrmsBackend.instance;
    if (backend.client.onUnauthorized == null) {
      backend.setClient(
        HrmsClient(
          baseUrl: BackendConfig.hrmsBaseUrl,
          confirmUnauthorized: () => backend.isSessionExpired(),
          onUnauthorized: () {
            authToken = null;
            if (onSessionTerminated != null) {
              onSessionTerminated!.call();
            } else {
              currentEmployee = null;
              assignedOffice = null;
              systemSettings = null;
              backend.clearInMemoryCache();
              onLogoutCleanup?.call();
            }
          },
        ),
      );
    }
    return backend;
  }

  static void handleAuthError(http.Response response) {
    if (isBrandHrmsMode) {
      if (response.statusCode == 401) {
        clearAllSessionState(clearStandaloneToken: false);
        onSessionTerminated?.call();
      }
      return;
    }
    if (response.statusCode == 401) {
      try {
        final data = jsonDecode(response.body);
        if (data is Map && (data['code'] == 'SESSION_TERMINATED' || data['code'] == 'AUTH_INVALID')) {
          authToken = null;
          currentEmployee = null;
          assignedOffice = null;
          SharedPreferences.getInstance().then((p) => p.remove(_prefTokenKey)).catchError((_) => false);
          onSessionTerminated?.call();
        }
      } catch (_) {}
    }
  }

  static Future<Map<String, dynamic>> login(String identifier, String password, {bool force = true, String? deviceId, String? deviceModel}) async {
    if (TutorialController.instance.isActive) {
      authToken = 'tutorial_mock_token';
      currentEmployee = TutorialController.instance.mockEmployee;
      return {
        'success': true,
        'data': {'accessToken': 'tutorial_mock_token'},
      };
    }
    if (isBrandHrmsMode) {
      final result = await _hrms.login(identifier, password);
      if (result['success'] == true) {
        authToken = result['token']?.toString();
        currentEmployee = result['profile'] as EmployeeProfile?;
        assignedOffice = null;
        systemSettings = SystemSettings(
          retryIntervalMinutes: 2,
          maxRetries: 1,
          telegramAlertsEnabled: false,
          forceCheckoutEnabled: false,
          locationAttendanceEnabled: false,
        );
      }
      return result;
    }
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'employeeCode': identifier.trim(),
          'password': password.trim(),
          if (deviceId != null && deviceId.isNotEmpty) 'deviceId': deviceId,
          if (deviceModel != null && deviceModel.isNotEmpty) 'deviceModel': deviceModel,
          if (force) 'force': true,
        }),
      );

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        authToken = data['data']['accessToken'];
        if (data['data']['employee'] != null) {
          currentEmployee = EmployeeProfile.fromJson(data['data']['employee']);
        }
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_prefTokenKey, authToken!);
        } catch (_) {}
        return {'success': true, 'data': data['data']};
      } else {
        return {
          'success': false,
          'code': data['code'] ?? 'AUTH_INVALID',
          'message': data['message'] ?? 'Login failed. Please check your credentials.',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'code': 'NETWORK_ERROR',
        'message': 'Cannot reach the backend server. Please verify network connection.',
      };
    }
  }

  static Future<bool> tryAutoLogin() async {
    if (TutorialController.instance.isActive) {
      return false;
    }
    if (isBrandHrmsMode) {
      final profile = await _hrms.tryRestoreSession();
      if (profile != null) {
        authToken = await _hrms.client.readToken();
        currentEmployee = profile;
        assignedOffice = null;
        systemSettings = SystemSettings(
          retryIntervalMinutes: 2,
          maxRetries: 1,
          telegramAlertsEnabled: false,
          forceCheckoutEnabled: false,
          locationAttendanceEnabled: false,
        );
        return true;
      }
      return false;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(_prefTokenKey);
      if (savedToken == null || savedToken.isEmpty) {
        return false;
      }
      authToken = savedToken;
      final profile = await getProfile();
      if (profile != null) {
        await getAssignedOffice();
        await getSettings();
        return true;
      }
      authToken = null;
      await prefs.remove(_prefTokenKey);
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<EmployeeProfile?> getProfile() async {
    if (TutorialController.instance.isActive) {
      currentEmployee = TutorialController.instance.mockEmployee;
      return currentEmployee;
    }
    if (isBrandHrmsMode) {
      final profile = await _hrms.fetchProfileFromSummary();
      if (profile != null) {
        currentEmployee = profile;
      }
      return currentEmployee;
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/me'),
        headers: _authHeaders,
      );
      handleAuthError(response);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          currentEmployee = EmployeeProfile.fromJson(data['data']);
          return currentEmployee;
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<AssignedOffice?> getAssignedOffice() async {
    if (TutorialController.instance.isActive) {
      assignedOffice = TutorialController.instance.mockOffice;
      return assignedOffice;
    }
    if (isBrandHrmsMode) {
      assignedOffice = null;
      return null;
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/offices/assigned'),
        headers: _authHeaders,
      );
      handleAuthError(response);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          assignedOffice = AssignedOffice.fromJson(data['data']);
          return assignedOffice;
        }
      }
    } catch (_) {}
    return null;
  }

  /// BrandHRMS attendance sign-in via `POST /attendance/webSignIn`.
  static Future<Map<String, dynamic>> checkInBrandHrms({
    required double latitude,
    required double longitude,
    required String city,
    required String area,
    required String country,
  }) =>
      _hrms.checkIn(
        latitude: latitude,
        longitude: longitude,
        city: city,
        area: area,
        country: country,
      );

  /// BrandHRMS attendance sign-out via `POST /attendance/webSignOut`.
  static Future<Map<String, dynamic>> checkOutBrandHrms() => _hrms.checkOut();

  /// Resolves primary reporting manager `{id, name}` in BrandHRMS mode.
  static Future<Map<String, String>?> getReportingManagerBrandHrms() =>
      _hrms.getPrimaryReportingManager();

  /// Submits a BrandHRMS permission request via `POST /permission/createPermissionApply`.
  static Future<Map<String, dynamic>> applyPermissionBrandHrms({
    required int permissionTypeId,
    required String date,
    required String fromTime,
    required String toTime,
    required String reason,
    String remarks = '',
    String? addCc,
  }) =>
      _hrms.applyPermission(
        permissionTypeId: permissionTypeId,
        date: date,
        fromTime: fromTime,
        toTime: toTime,
        reason: reason,
        remarks: remarks,
        addCc: addCc,
      );

  /// Withdraws a pending BrandHRMS permission via `POST /permission/permissionWithdraw/:id`.
  static Future<Map<String, dynamic>> withdrawPermissionBrandHrms(int id) =>
      _hrms.withdrawPermission(id);

  /// Cancels an approved BrandHRMS permission via `POST /permission/permissionCancel/:id`.
  static Future<Map<String, dynamic>> cancelPermissionBrandHrms(
    int id, {
    String cancelReason = 'Cancelled by employee',
    String cc = '',
  }) =>
      _hrms.cancelPermission(id, cancelReason: cancelReason, cc: cc);

  /// Syncs BrandHRMS email-template language when an active BrandHRMS session exists.
  static Future<bool> syncBrandHrmsLanguage(String langCode) async {
    if (!isBrandHrmsMode) return false;
    final token = await _hrms.client.readToken();
    if (token == null || token.isEmpty) return false;
    try {
      return await _hrms.syncUserLanguage(langCode);
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> checkIn({
    required double latitude,
    required double longitude,
    required double accuracyMeters,
    String? address,
  }) async {
    if (TutorialController.instance.isActive) {
      return {
        'success': true,
        'attendanceId': 'tut-att-today',
        'status': 'CHECKED_IN',
        'distanceMeters': 4.2,
        'allowedRadiusMeters': 10.0,
        'serverTime': DateTime.now().toUtc().toIso8601String(),
      };
    }
    if (isBrandHrmsMode) {
      final parts = (address ?? '')
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      final city = parts.length >= 3
          ? parts[parts.length - 3]
          : (parts.isNotEmpty ? parts.first : '');
      final area = parts.length >= 4 ? parts.first : '';
      final country = parts.isNotEmpty ? parts.last : '';
      return _hrms.checkIn(
        latitude: latitude,
        longitude: longitude,
        city: city,
        area: area,
        country: country,
      );
    }
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/attendance/check-in'),
        headers: _authHeaders,
        body: jsonEncode({
          'latitude': latitude,
          'longitude': longitude,
          'accuracyMeters': accuracyMeters,
          'capturedAt': DateTime.now().toUtc().toIso8601String(),
          if (address != null && address.trim().isNotEmpty) 'address': address.trim(),
        }),
      );
      handleAuthError(response);

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'attendanceId': data['attendanceId'],
          'status': data['status'],
          'distanceMeters': (data['distanceMeters'] as num?)?.toDouble() ?? 0.0,
          'allowedRadiusMeters': (data['allowedRadiusMeters'] as num?)?.toDouble() ?? 10.0,
          'serverTime': data['serverTime'],
        };
      } else {
        return {
          'success': false,
          'code': data['code'] ?? 'CHECK_IN_FAILED',
          'message': data['message'] ?? 'Check-in validation failed.',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'code': 'NETWORK_ERROR',
        'message': 'Failed to connect to attendance server. Please retry.',
      };
    }
  }

  static Future<Map<String, dynamic>> checkOut({
    required double latitude,
    required double longitude,
    required double accuracyMeters,
    String? address,
  }) async {
    if (TutorialController.instance.isActive) {
      return {
        'success': true,
        'attendanceId': 'tut-att-today',
        'status': 'COMPLETED',
        'distanceMeters': 3.8,
        'allowedRadiusMeters': 10.0,
        'durationSeconds': 29700,
        'serverTime': DateTime.now().toUtc().toIso8601String(),
      };
    }
    if (isBrandHrmsMode) {
      return _hrms.checkOut();
    }
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/attendance/check-out'),
        headers: _authHeaders,
        body: jsonEncode({
          'latitude': latitude,
          'longitude': longitude,
          'accuracyMeters': accuracyMeters,
          'capturedAt': DateTime.now().toUtc().toIso8601String(),
          if (address != null && address.trim().isNotEmpty) 'address': address.trim(),
        }),
      );
      handleAuthError(response);

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'attendanceId': data['attendanceId'],
          'status': data['status'],
          'distanceMeters': (data['distanceMeters'] as num?)?.toDouble() ?? 0.0,
          'allowedRadiusMeters': (data['allowedRadiusMeters'] as num?)?.toDouble() ?? 10.0,
          'durationSeconds': data['durationSeconds'] ?? 0,
          'serverTime': data['serverTime'],
        };
      } else {
        return {
          'success': false,
          'code': data['code'] ?? 'CHECK_OUT_FAILED',
          'message': data['message'] ?? 'Check-out validation failed.',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'code': 'NETWORK_ERROR',
        'message': 'Failed to connect to attendance server. Please retry.',
      };
    }
  }

  static Future<Map<String, dynamic>> forceCheckOut({
    required double latitude,
    required double longitude,
    required double accuracyMeters,
    DateTime? breachedAt,
    String? reason,
    String? address,
  }) async {
    if (isBrandHrmsMode) {
      return {
        'success': false,
        'code': 'NOT_SUPPORTED',
        'message': 'Force check-out is disabled in BrandHRMS mode.',
      };
    }
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/attendance/force-checkout'),
        headers: _authHeaders,
        body: jsonEncode({
          'latitude': latitude,
          'longitude': longitude,
          'accuracyMeters': accuracyMeters,
          'capturedAt': DateTime.now().toUtc().toIso8601String(),
          if (breachedAt != null) 'breachedAt': breachedAt.toUtc().toIso8601String(),
          if (reason != null && reason.isNotEmpty) 'reason': reason,
          if (address != null && address.trim().isNotEmpty) 'address': address.trim(),
        }),
      );
      handleAuthError(response);

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'attendanceId': data['attendanceId'],
          'status': data['status'],
          'checkoutReason': data['checkoutReason'] ?? 'FORCE_CHECKOUT_OUT_OF_RADIUS',
          'distanceMeters': (data['distanceMeters'] as num?)?.toDouble() ?? 0.0,
          'allowedRadiusMeters': (data['allowedRadiusMeters'] as num?)?.toDouble() ?? 10.0,
          'durationSeconds': data['durationSeconds'] ?? 0,
          'serverTime': data['serverTime'],
        };
      } else if (data['code'] == 'NO_ACTIVE_SESSION') {
        // Session already auto-checked out by backend background worker
        return {
          'success': true,
          'alreadyCheckedOut': true,
          'checkoutReason': 'FORCE_CHECKOUT_OUT_OF_RADIUS',
        };
      } else {
        return {
          'success': false,
          'code': data['code'] ?? 'FORCE_CHECKOUT_FAILED',
          'message': data['message'] ?? 'Force check-out failed.',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'code': 'NETWORK_ERROR',
        'message': 'Failed to connect to attendance server. Please retry.',
      };
    }
  }

  static Future<bool> recordBreachWarning({DateTime? breachedAt}) async {
    if (TutorialController.instance.isActive) return true;
    if (isBrandHrmsMode) return false;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/attendance/breach-warning'),
        headers: _authHeaders,
        body: jsonEncode({
          'breachedAt': (breachedAt ?? DateTime.now()).toUtc().toIso8601String(),
        }),
      );
      handleAuthError(response);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> clearBreachWarning() async {
    if (TutorialController.instance.isActive) return true;
    if (isBrandHrmsMode) return false;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/attendance/clear-breach'),
        headers: _authHeaders,
      );
      handleAuthError(response);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<SystemSettings?> getSettings() async {
    if (TutorialController.instance.isActive) {
      systemSettings = TutorialController.instance.mockSettings;
      return systemSettings;
    }
    if (isBrandHrmsMode) {
      systemSettings = SystemSettings(
        retryIntervalMinutes: 2,
        maxRetries: 1,
        telegramAlertsEnabled: false,
        forceCheckoutEnabled: false,
        locationAttendanceEnabled: false,
      );
      return systemSettings;
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/settings'),
        headers: _authHeaders,
      );
      handleAuthError(response);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          systemSettings = SystemSettings.fromJson(data['data']);
          return systemSettings;
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<List<AttendanceRecord>> getHistory({String? from, String? to}) async {
    if (TutorialController.instance.isActive) {
      return TutorialController.instance.mockAttendanceHistory;
    }
    if (isBrandHrmsMode) {
      return const [];
    }
    try {
      String endpoint = '$baseUrl/attendance/me';
      List<String> queryParams = ['pageSize=50'];
      if (from != null && from.isNotEmpty) queryParams.add('from=$from');
      if (to != null && to.isNotEmpty) queryParams.add('to=$to');
      if (queryParams.isNotEmpty) {
        endpoint += '?${queryParams.join('&')}';
      }

      final response = await http.get(
        Uri.parse(endpoint),
        headers: _authHeaders,
      );
      handleAuthError(response);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null && data['data']['sessions'] != null) {
          final List rawSessions = data['data']['sessions'];
          return rawSessions.map((s) => AttendanceRecord.fromJson(s)).toList();
        }
      }
    } catch (_) {}
    return [];
  }

  static Future<TodayStatusResult?> getTodayStatus() async {
    if (TutorialController.instance.isActive) {
      return TutorialController.instance.mockTodayStatus;
    }
    if (isBrandHrmsMode) {
      return _hrms.getTodayStatus();
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/attendance/today-status'),
        headers: _authHeaders,
      );
      handleAuthError(response);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return TodayStatusResult.fromJson(data['data']);
        }
      }
    } catch (_) {}
    return null;
  }

  // Leave Management APIs
  static Future<List<LeaveType>> getLeaveTypes() async {
    if (TutorialController.instance.isActive) {
      return TutorialController.instance.mockLeaveTypes;
    }
    if (isBrandHrmsMode) {
      return _hrms.getLeaveTypes();
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/leave/types'),
        headers: _authHeaders,
      );
      handleAuthError(response);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final List list = data['data'];
          return list.map((item) => LeaveType.fromJson(item)).toList();
        }
      }
    } catch (_) {}
    return [];
  }

  static Future<List<EmployeeLeaveBalance>> getLeaveBalances({int? year}) async {
    if (TutorialController.instance.isActive) {
      return TutorialController.instance.mockLeaveBalances;
    }
    if (isBrandHrmsMode) {
      return _hrms.getLeaveBalances(year: year);
    }
    try {
      String endpoint = '$baseUrl/leave/balances';
      if (year != null) {
        endpoint += '?year=$year';
      }
      final response = await http.get(
        Uri.parse(endpoint),
        headers: _authHeaders,
      );
      handleAuthError(response);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final List list = data['data'];
          return list.map((item) => EmployeeLeaveBalance.fromJson(item)).toList();
        }
      }
    } catch (_) {}
    return [];
  }

  static Future<Map<String, dynamic>> uploadAttachment(PlatformFile file) async {
    if (isBrandHrmsMode) {
      return {
        'success': false,
        'message': 'Leave attachments are not supported in BrandHRMS Phase 1.',
      };
    }
    try {
      final uri = Uri.parse('$baseUrl/upload');
      final request = http.MultipartRequest('POST', uri);

      if (authToken != null) {
        request.headers['Authorization'] = 'Bearer $authToken';
      }

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        return {'success': false, 'message': 'Selected file is empty'};
      }

      request.files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: file.name,
      ));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      handleAuthError(response);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        final fileData = data['data'] as Map<String, dynamic>?;
        return {
          'success': true,
          'url': fileData?['url'] ?? '',
          'filename': fileData?['filename'] ?? file.name,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to upload attachment',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Upload error: $e'};
    }
  }

  static Future<Map<String, dynamic>> addLeaveAttachment(String applicationId, PlatformFile file) async {
    try {
      final uri = Uri.parse('$baseUrl/leave/$applicationId/attachment');
      final request = http.MultipartRequest('POST', uri);

      if (authToken != null) {
        request.headers['Authorization'] = 'Bearer $authToken';
      }

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        return {'success': false, 'message': 'Selected file is empty'};
      }

      request.files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: file.name,
      ));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      handleAuthError(response);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        final fileData = data['data'] as Map<String, dynamic>?;
        return {
          'success': true,
          'attachmentUrl': fileData?['attachmentUrl'] ?? '',
          'message': fileData?['message'] ?? 'Attachment added successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to add attachment',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  static Future<Map<String, dynamic>> replaceLeaveAttachment(String applicationId, PlatformFile file, {String? oldAttachmentUrl}) async {
    try {
      String urlStr = '$baseUrl/leave/$applicationId/attachment';
      if (oldAttachmentUrl != null && oldAttachmentUrl.trim().isNotEmpty) {
        urlStr += '?oldUrl=${Uri.encodeComponent(oldAttachmentUrl.trim())}';
      }
      final uri = Uri.parse(urlStr);
      final request = http.MultipartRequest('PUT', uri);

      if (authToken != null) {
        request.headers['Authorization'] = 'Bearer $authToken';
      }

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        return {'success': false, 'message': 'Selected file is empty'};
      }

      request.files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: file.name,
      ));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      handleAuthError(response);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        final fileData = data['data'] as Map<String, dynamic>?;
        return {
          'success': true,
          'attachmentUrl': fileData?['attachmentUrl'] ?? '',
          'message': fileData?['message'] ?? 'Attachment updated successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to replace attachment',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  static Future<Map<String, dynamic>> removeLeaveAttachment(String applicationId, {String? attachmentUrl}) async {
    try {
      String urlStr = '$baseUrl/leave/$applicationId/attachment';
      if (attachmentUrl != null && attachmentUrl.isNotEmpty) {
        urlStr += '?url=${Uri.encodeComponent(attachmentUrl)}';
      }
      final uri = Uri.parse(urlStr);
      final response = await http.delete(uri, headers: _authHeaders);
      handleAuthError(response);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to remove attachment',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  static Future<Map<String, dynamic>> applyLeave({
    required String leaveTypeId,
    String? leaveTypeName,
    required String startDate,
    required String endDate,
    required bool isHalfDay,
    String? halfDaySession,
    required String reason,
    String? applyingTo,
    String? cc,
    String? attachmentUrl,
    PlatformFile? attachmentFile,
  }) async {
    if (isBrandHrmsMode) {
      var resolvedName = (leaveTypeName ?? '').trim();
      if (resolvedName.isEmpty) {
        final types = await _hrms.getLeaveTypes();
        final match = types.where((t) => t.id == leaveTypeId).toList();
        resolvedName = match.isNotEmpty ? match.first.name : leaveTypeId;
      }
      return _hrms.applyLeave(
        leaveTypeName: resolvedName,
        startDate: startDate,
        endDate: endDate,
        isHalfDay: isHalfDay,
        halfDaySession: halfDaySession,
        reason: reason,
        applyingTo: applyingTo,
        cc: cc,
        attachmentFile: attachmentFile,
      );
    }
    try {
      final payload = <String, dynamic>{
        'leaveTypeId': leaveTypeId,
        'startDate': startDate,
        'endDate': endDate,
        'isHalfDay': isHalfDay,
        'reason': reason,
      };
      if (halfDaySession != null) {
        payload['halfDaySession'] = halfDaySession;
      }
      if (applyingTo != null && applyingTo.isNotEmpty) {
        payload['applyingTo'] = applyingTo;
      }
      if (cc != null && cc.isNotEmpty) {
        payload['cc'] = cc;
      }
      if (attachmentUrl != null && attachmentUrl.isNotEmpty) {
        payload['attachmentUrl'] = attachmentUrl;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/leave/apply'),
        headers: _authHeaders,
        body: jsonEncode(payload),
      );
      handleAuthError(response);

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 || (response.statusCode == 200 && data['success'] == true)) {
        return {'success': true, 'data': LeaveApplication.fromJson(data['data'])};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to apply leave',
          'code': data['code'],
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  static Future<List<LeaveApplication>> getMyLeaveApplications({String? status}) async {
    if (TutorialController.instance.isActive) {
      return TutorialController.instance.mockLeaveApplications;
    }
    if (isBrandHrmsMode) {
      return _hrms.getMyLeaveApplications(status: status);
    }
    try {
      String endpoint = '$baseUrl/leave/my-applications';
      if (status != null && status.isNotEmpty) {
        endpoint += '?status=$status';
      }
      final response = await http.get(
        Uri.parse(endpoint),
        headers: _authHeaders,
      );
      handleAuthError(response);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final List list = data['data'];
          return list.map((item) => LeaveApplication.fromJson(item)).toList();
        }
      }
    } catch (_) {}
    return [];
  }

  static Future<Map<String, dynamic>> cancelLeaveApplicationWithResult(
    String id, {
    bool isPending = true,
    String cancelReason = 'Cancelled by employee',
  }) async {
    if (TutorialController.instance.isActive) return {'success': true};
    if (isBrandHrmsMode) {
      return isPending
          ? _hrms.withdrawLeave(id)
          : _hrms.cancelLeave(id, cancelReason: cancelReason);
    }
    final ok = await cancelLeaveApplication(id);
    return {'success': ok};
  }

  static Future<bool> cancelLeaveApplication(
    String id, {
    bool isPending = true,
    String cancelReason = 'Cancelled by employee',
  }) async {
    if (TutorialController.instance.isActive) return true;
    if (isBrandHrmsMode) {
      final res = await cancelLeaveApplicationWithResult(
        id,
        isPending: isPending,
        cancelReason: cancelReason,
      );
      return res['success'] == true;
    }
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/leave/$id/cancel'),
        headers: _authHeaders,
      );
      handleAuthError(response);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
    } catch (_) {}
    return false;
  }

  static Future<List<LeaveApplication>> getPendingLeaveApprovals() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/leave/approvals'),
        headers: _authHeaders,
      );
      handleAuthError(response);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final List list = data['data'];
          return list.map((item) => LeaveApplication.fromJson(item)).toList();
        }
      }
    } catch (_) {}
    return [];
  }

  static Future<bool> approveLeaveApplication(String id, {String? remarks}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/leave/$id/approve'),
        headers: _authHeaders,
        body: jsonEncode({'remarks': remarks}),
      );
      handleAuthError(response);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
    } catch (_) {}
    return false;
  }

  static Future<bool> rejectLeaveApplication(String id, {String? remarks}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/leave/$id/reject'),
        headers: _authHeaders,
        body: jsonEncode({'remarks': remarks}),
      );
      handleAuthError(response);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
    } catch (_) {}
    return false;
  }

  static Future<void> logout() async {
    if (TutorialController.instance.isActive) return;
    if (isBrandHrmsMode) {
      await _hrms.logout();
      authToken = null;
      currentEmployee = null;
      assignedOffice = null;
      systemSettings = null;
      onLogoutCleanup?.call();
      return;
    }
    try {
      if (authToken != null) {
        await http.post(
          Uri.parse('$baseUrl/auth/logout'),
          headers: _authHeaders,
        );
      }
    } catch (_) {}
    authToken = null;
    currentEmployee = null;
    assignedOffice = null;
    onLogoutCleanup?.call();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefTokenKey);
    } catch (_) {}
  }
}
