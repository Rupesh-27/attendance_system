import 'dart:async';
import 'package:flutter/material.dart';

import '../main.dart';
import '../screens/dashboard_screen.dart';
import '../screens/location_verification_screen.dart';
import '../screens/profile_screen.dart';
import 'api_service.dart';
import 'language_service.dart';
import 'tts_service.dart';

enum TutorialStepId {
  loginCredentials,
  loginSubmit,
  dashboardOverview,
  assignedOffice,
  locationVerification,
  checkedInActive,
  geofenceGpsOff,
  geofenceBreach,
  manualCheckOut,
  attendanceHistory,
  leaveBalances,
  leavePolicies,
  aiChatbot,
  voiceLeaveOverlay,
  moreDrawer,
  profileAndLogout,
}

class TutorialStepDef {
  final TutorialStepId id;
  final String badgeKey;
  final String titleKey;
  final String descKey;
  final int durationSeconds;
  final GlobalKey? targetKey;

  const TutorialStepDef({
    required this.id,
    required this.badgeKey,
    required this.titleKey,
    required this.descKey,
    this.durationSeconds = 6,
    this.targetKey,
  });
}

/// Manages the automatic, read-only, mock-data App Tutorial walkthrough
/// across the real BrandHRMS UI screens without altering live data.
class TutorialController extends ChangeNotifier {
  static final TutorialController instance = TutorialController._();
  TutorialController._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // Spotlight GlobalKeys attached only while tutorial mode is active
  final GlobalKey loginFormKey = GlobalKey(debugLabel: 'tut_login_form');
  final GlobalKey loginButtonKey = GlobalKey(debugLabel: 'tut_login_btn');
  final GlobalKey dashboardAttendanceCardKey =
      GlobalKey(debugLabel: 'tut_dash_att_card');
  final GlobalKey dashboardCheckInButtonKey =
      GlobalKey(debugLabel: 'tut_dash_checkin_btn');
  final GlobalKey dashboardOfficeCardKey =
      GlobalKey(debugLabel: 'tut_dash_office_card');
  final GlobalKey dashboardGeofenceCardKey =
      GlobalKey(debugLabel: 'tut_dash_geo_card');
  final GlobalKey dashboardBreachBannerKey =
      GlobalKey(debugLabel: 'tut_dash_breach_banner');
  final GlobalKey locVerifyCardKey = GlobalKey(debugLabel: 'tut_loc_verify');
  final GlobalKey historySummaryKey = GlobalKey(debugLabel: 'tut_history_card');
  final GlobalKey leaveBalancesKey = GlobalKey(debugLabel: 'tut_leave_bal');
  final GlobalKey leaveApplyFabKey = GlobalKey(debugLabel: 'tut_leave_fab');
  final GlobalKey dashboardBotIconKey = GlobalKey(debugLabel: 'tut_bot_icon');
  final GlobalKey dashboardMicIconKey = GlobalKey(debugLabel: 'tut_mic_icon');
  final GlobalKey aiBotSheetKey = GlobalKey(debugLabel: 'tut_ai_bot_sheet');
  final GlobalKey voiceOverlayCardKey =
      GlobalKey(debugLabel: 'tut_voice_overlay_card');
  final GlobalKey moreDrawerProfileKey =
      GlobalKey(debugLabel: 'tut_drawer_profile');
  final GlobalKey profileLanguageKey = GlobalKey(debugLabel: 'tut_prof_lang');
  final GlobalKey profileLogoutKey = GlobalKey(debugLabel: 'tut_prof_logout');

  bool _isActive = false;
  bool _isPaused = false;
  bool _isVoiceEnabled = true;
  bool _isCompleted = false;
  bool _waitingForSpeech = false;
  bool _isTransitioning = false;
  bool _onLoginRoute = false;
  int _currentIndex = 0;
  int _layoutRevision = 0;
  int _remainingStepSeconds = 10;
  Timer? _tickTimer;

  // Live session snapshot so Exit Tutorial restores the exact original user state
  String? _savedAuthToken;
  EmployeeProfile? _savedEmployee;
  AssignedOffice? _savedOffice;
  SystemSettings? _savedSettings;
  bool _hadLoggedInSession = false;

  // Mock state rendered by live UI screens during tutorial
  bool mockCheckedIn = false;
  bool mockCheckedOutDone = false;
  bool mockGpsDisabled = false;
  bool mockBreachWarning = false;
  double mockDistanceMeters = 4.2;
  int mockBreachCountdownSeconds = 118;
  int mockWorkSeconds = 0;

  // Registered UI navigation hooks from active screens
  void Function(int index)? onDashboardSelectTab;
  VoidCallback? onDashboardOpenDrawer;
  VoidCallback? onDashboardOpenBot;
  VoidCallback? onDashboardOpenVoice;
  VoidCallback? onDashboardRefresh;
  void Function(String code, String password)? onLoginFillCredentials;
  void Function(int tabIndex)? onLeaveSelectTab;

  bool get isActive => _isActive;
  bool get isPaused => _isPaused;
  bool get isVoiceEnabled => _isVoiceEnabled;
  bool get isCompleted => _isCompleted;
  bool get isWaitingForSpeech => _waitingForSpeech;
  bool get isTransitioning => _isTransitioning;
  bool get canGoPrevious =>
      _isActive && !_isTransitioning && (_isCompleted || _currentIndex > 0);
  bool get canGoNext => _isActive && !_isTransitioning && !_isCompleted;
  int get currentIndex => _currentIndex;
  int get layoutRevision => _layoutRevision;
  int get remainingStepSeconds => _remainingStepSeconds;

  late final List<TutorialStepDef> steps = [
    TutorialStepDef(
      id: TutorialStepId.loginCredentials,
      badgeKey: 'tut_badge_auth',
      titleKey: 'tut_step1_title',
      descKey: 'tut_step1_desc',
      durationSeconds: 10,
      targetKey: loginFormKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.loginSubmit,
      badgeKey: 'tut_badge_auth',
      titleKey: 'tut_step2_title',
      descKey: 'tut_step2_desc',
      durationSeconds: 10,
      targetKey: loginButtonKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.dashboardOverview,
      badgeKey: 'tut_badge_dashboard',
      titleKey: 'tut_step3_title',
      descKey: 'tut_step3_desc',
      durationSeconds: 10,
      targetKey: dashboardAttendanceCardKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.assignedOffice,
      badgeKey: 'tut_badge_geofence',
      titleKey: 'tut_step4_title',
      descKey: 'tut_step4_desc',
      durationSeconds: 10,
      targetKey: dashboardOfficeCardKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.locationVerification,
      badgeKey: 'tut_badge_checkin',
      titleKey: 'tut_step5_title',
      descKey: 'tut_step5_desc',
      durationSeconds: 10,
      targetKey: locVerifyCardKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.checkedInActive,
      badgeKey: 'tut_badge_checkin',
      titleKey: 'tut_step6_title',
      descKey: 'tut_step6_desc',
      durationSeconds: 10,
      targetKey: dashboardGeofenceCardKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.geofenceGpsOff,
      badgeKey: 'tut_badge_geofence',
      titleKey: 'tut_step7_title',
      descKey: 'tut_step7_desc',
      durationSeconds: 11,
      targetKey: dashboardBreachBannerKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.geofenceBreach,
      badgeKey: 'tut_badge_geofence',
      titleKey: 'tut_step8_title',
      descKey: 'tut_step8_desc',
      durationSeconds: 11,
      targetKey: dashboardBreachBannerKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.manualCheckOut,
      badgeKey: 'tut_badge_checkout',
      titleKey: 'tut_step9_title',
      descKey: 'tut_step9_desc',
      durationSeconds: 10,
      targetKey: dashboardCheckInButtonKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.attendanceHistory,
      badgeKey: 'tut_badge_history',
      titleKey: 'tut_step10_title',
      descKey: 'tut_step10_desc',
      durationSeconds: 10,
      targetKey: historySummaryKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.leaveBalances,
      badgeKey: 'tut_badge_leave',
      titleKey: 'tut_step11_title',
      descKey: 'tut_step11_desc',
      durationSeconds: 10,
      targetKey: leaveBalancesKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.leavePolicies,
      badgeKey: 'tut_badge_leave',
      titleKey: 'tut_step12_title',
      descKey: 'tut_step12_desc',
      durationSeconds: 11,
      targetKey: leaveApplyFabKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.aiChatbot,
      badgeKey: 'tut_badge_ai',
      titleKey: 'tut_step13_title',
      descKey: 'tut_step13_desc',
      durationSeconds: 10,
      targetKey: aiBotSheetKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.voiceLeaveOverlay,
      badgeKey: 'tut_badge_ai',
      titleKey: 'tut_step14_title',
      descKey: 'tut_step14_desc',
      durationSeconds: 10,
      targetKey: voiceOverlayCardKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.moreDrawer,
      badgeKey: 'tut_badge_profile',
      titleKey: 'tut_step15_title',
      descKey: 'tut_step15_desc',
      durationSeconds: 9,
      targetKey: moreDrawerProfileKey,
    ),
    TutorialStepDef(
      id: TutorialStepId.profileAndLogout,
      badgeKey: 'tut_badge_profile',
      titleKey: 'tut_step16_title',
      descKey: 'tut_step16_desc',
      durationSeconds: 10,
      targetKey: profileLogoutKey,
    ),
  ];

  TutorialStepDef get currentStep =>
      steps[_currentIndex.clamp(0, steps.length - 1)];

  int get totalSteps => steps.length;

  double get stepProgress => _isCompleted
      ? 1.0
      : ((_currentIndex + 1) / steps.length).clamp(0.0, 1.0);

  String get formattedMockCountdown {
    final m = (mockBreachCountdownSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (mockBreachCountdownSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// Mock objects returned by ApiService when tutorial mode is active
  EmployeeProfile get mockEmployee => EmployeeProfile(
        id: 'tutorial-emp-001',
        employeeCode: 'EMP1001',
        fullName: 'Arjun Kumar (Demo)',
        role: 'EMPLOYEE',
        officeId: 'tutorial-office-001',
        email: 'arjun.demo@brandcrock.com',
        locationAttendanceEnabled: true,
        isActive: true,
      );

  AssignedOffice get mockOffice => AssignedOffice(
        id: 'tutorial-office-001',
        name: 'BrandCrock Tech Hub',
        latitude: 13.082700,
        longitude: 80.270700,
        radiusMeters: 10.0,
        timezone: 'Asia/Kolkata',
        isActive: true,
      );

  SystemSettings get mockSettings => SystemSettings(
        retryIntervalMinutes: 2,
        maxRetries: 1,
        telegramAlertsEnabled: true,
        forceCheckoutEnabled: true,
        locationAttendanceEnabled: true,
      );

  List<LeaveType> get mockLeaveTypes => [
        LeaveType(
          id: 'tut-lt-cl',
          name: 'Casual Leave',
          code: 'CL',
          description: 'Short personal work (max 1 day/month)',
          annualAllowance: 12,
          isPaid: true,
          isActive: true,
        ),
        LeaveType(
          id: 'tut-lt-sl',
          name: 'Sick Leave',
          code: 'SL',
          description: 'Medical recovery (attachment required if > 2 days)',
          annualAllowance: 8,
          isPaid: true,
          isActive: true,
        ),
        LeaveType(
          id: 'tut-lt-pl',
          name: 'Paid Leave',
          code: 'PL',
          description: 'Planned vacation & annual privilege leave',
          annualAllowance: 15,
          isPaid: true,
          isActive: true,
        ),
      ];

  List<EmployeeLeaveBalance> get mockLeaveBalances => [
        EmployeeLeaveBalance(
          id: 'tut-bal-cl',
          employeeId: 'tutorial-emp-001',
          leaveTypeId: 'tut-lt-cl',
          leaveTypeName: 'Casual Leave',
          leaveTypeCode: 'CL',
          year: DateTime.now().year,
          allocatedDays: 12.0,
          usedDays: 2.0,
          remainingDays: 10.0,
        ),
        EmployeeLeaveBalance(
          id: 'tut-bal-sl',
          employeeId: 'tutorial-emp-001',
          leaveTypeId: 'tut-lt-sl',
          leaveTypeName: 'Sick Leave',
          leaveTypeCode: 'SL',
          year: DateTime.now().year,
          allocatedDays: 8.0,
          usedDays: 1.0,
          remainingDays: 7.0,
        ),
        EmployeeLeaveBalance(
          id: 'tut-bal-pl',
          employeeId: 'tutorial-emp-001',
          leaveTypeId: 'tut-lt-pl',
          leaveTypeName: 'Paid Leave',
          leaveTypeCode: 'PL',
          year: DateTime.now().year,
          allocatedDays: 15.0,
          usedDays: 3.0,
          remainingDays: 12.0,
        ),
      ];

  List<LeaveApplication> get mockLeaveApplications {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      LeaveApplication(
        id: 'tut-app-1',
        employeeId: 'tutorial-emp-001',
        leaveTypeId: 'tut-lt-cl',
        leaveTypeName: 'Casual Leave',
        leaveTypeCode: 'CL',
        startDate: today,
        endDate: today,
        totalDays: 1.0,
        isHalfDay: false,
        reason: 'Personal family errand (Demo)',
        status: 'PENDING',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      LeaveApplication(
        id: 'tut-app-2',
        employeeId: 'tutorial-emp-001',
        leaveTypeId: 'tut-lt-sl',
        leaveTypeName: 'Sick Leave',
        leaveTypeCode: 'SL',
        startDate: today,
        endDate: today,
        totalDays: 1.0,
        isHalfDay: false,
        reason: 'Fever & rest (Demo)',
        status: 'APPROVED',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
    ];
  }

  AttendanceRecord _buildTodayMockSession(DateTime now, String todayStr) {
    return AttendanceRecord(
      id: 'tut-att-today',
      employeeId: 'tutorial-emp-001',
      officeId: 'tutorial-office-001',
      officeSnapshotName: 'BrandCrock Tech Hub',
      checkInTime: now.subtract(
        Duration(seconds: mockWorkSeconds > 0 ? mockWorkSeconds : 3600),
      ),
      checkInDistanceMeters: 4.2,
      checkInAddress: '131 Lakeview Street, Tambaram, Chennai',
      checkOutTime: mockCheckedOutDone ? now : null,
      checkOutDistanceMeters: mockCheckedOutDone ? 3.8 : null,
      checkOutAddress:
          mockCheckedOutDone ? '131 Lakeview Street, Tambaram, Chennai' : null,
      durationSeconds: mockCheckedOutDone ? mockWorkSeconds : null,
      status: mockCheckedOutDone ? 'COMPLETED' : 'CHECKED_IN',
      checkoutReason: mockCheckedOutDone ? 'MANUAL' : null,
      attendanceDay: todayStr,
    );
  }

  List<AttendanceRecord> get mockAttendanceHistory {
    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final yest = now.subtract(const Duration(days: 1));
    final yestStr =
        '${yest.year}-${yest.month.toString().padLeft(2, '0')}-${yest.day.toString().padLeft(2, '0')}';

    return [
      if (mockCheckedIn || mockCheckedOutDone)
        _buildTodayMockSession(now, todayStr),
      AttendanceRecord(
        id: 'tut-att-yest',
        employeeId: 'tutorial-emp-001',
        officeId: 'tutorial-office-001',
        officeSnapshotName: 'BrandCrock Tech Hub',
        checkInTime: DateTime(yest.year, yest.month, yest.day, 9, 15),
        checkInDistanceMeters: 3.1,
        checkInAddress: '131 Lakeview Street, Tambaram, Chennai',
        checkOutTime: DateTime(yest.year, yest.month, yest.day, 18, 5),
        checkOutDistanceMeters: 4.0,
        checkOutAddress: '131 Lakeview Street, Tambaram, Chennai',
        durationSeconds: 31800, // 8h 50m (PRESENT)
        status: 'COMPLETED',
        checkoutReason: 'MANUAL',
        attendanceDay: yestStr,
      ),
    ];
  }

  TodayStatusResult get mockTodayStatus {
    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final sessions = <AttendanceRecord>[];
    if (mockCheckedIn || mockCheckedOutDone) {
      sessions.add(_buildTodayMockSession(now, todayStr));
    }

    return TodayStatusResult(
      attendanceDay: todayStr,
      isCarriedOver: false,
      activeSession:
          mockCheckedIn && sessions.isNotEmpty ? sessions.first : null,
      todaySessions: sessions,
      totalWorkSeconds: mockWorkSeconds,
      isOnLeave: false,
    );
  }

  /// Starts the automatic App Tutorial cleanly from any screen.
  Future<void> startTutorial() async {
    if (_isActive) return;

    // 1. Snapshot live user state in memory (never touches SharedPreferences)
    _savedAuthToken = ApiService.authToken;
    _savedEmployee = ApiService.currentEmployee;
    _savedOffice = ApiService.assignedOffice;
    _savedSettings = ApiService.systemSettings;
    _hadLoggedInSession = _savedAuthToken != null && _savedEmployee != null;

    // 2. Activate mock mode
    _isActive = true;
    _isPaused = false;
    _isCompleted = false;
    _waitingForSpeech = false;
    _onLoginRoute = true;
    _currentIndex = 0;
    _layoutRevision = 0;
    _resetMockState();
    TtsService.instance.onSpeechCompleted = _handleTtsCompleted;

    ApiService.authToken = null;
    ApiService.currentEmployee = mockEmployee;
    ApiService.assignedOffice = mockOffice;
    ApiService.systemSettings = mockSettings;

    notifyListeners();

    // 3. Navigate cleanly to the real LoginScreen in a fresh route stack
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );

    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!_isActive) return;
    await _enterStep(0);
    _startTicker();
  }

  void replayTutorial() {
    if (!_isActive) return;
    _isPaused = false;
    _isCompleted = false;
    _onLoginRoute = true;
    _currentIndex = 0;
    _layoutRevision = 0;
    _resetMockState();

    ApiService.authToken = null;
    ApiService.currentEmployee = mockEmployee;
    ApiService.assignedOffice = mockOffice;
    ApiService.systemSettings = mockSettings;

    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );

    Future<void>.delayed(const Duration(milliseconds: 350), () async {
      if (!_isActive) return;
      await _enterStep(0);
    });
  }

  /// Immediately exits tutorial, stops audio/timers, and restores real live state.
  void exitTutorial() {
    if (!_isActive) return;

    _tickTimer?.cancel();
    _tickTimer = null;
    if (TtsService.instance.onSpeechCompleted == _handleTtsCompleted) {
      TtsService.instance.onSpeechCompleted = null;
    }
    TtsService.instance.stop();

    _isActive = false;
    _isPaused = false;
    _isCompleted = false;
    _waitingForSpeech = false;
    _isTransitioning = false;
    _onLoginRoute = false;
    _layoutRevision = 0;
    _resetMockState();

    // Restore live user state verbatim
    ApiService.authToken = _savedAuthToken;
    ApiService.currentEmployee = _savedEmployee;
    ApiService.assignedOffice = _savedOffice;
    ApiService.systemSettings = _savedSettings;

    final restoreToDashboard = _hadLoggedInSession;
    _savedAuthToken = null;
    _savedEmployee = null;
    _savedOffice = null;
    _savedSettings = null;
    _hadLoggedInSession = false;

    notifyListeners();

    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) =>
            restoreToDashboard ? const DashboardScreen() : const LoginScreen(),
      ),
      (route) => false,
    );
  }

  void togglePause() {
    if (!_isActive || _isCompleted) return;
    _isPaused = !_isPaused;
    if (_isPaused) {
      TtsService.instance.stop();
    } else {
      _speakCurrentStep();
    }
    notifyListeners();
  }

  void toggleVoice() {
    _isVoiceEnabled = !_isVoiceEnabled;
    if (!_isVoiceEnabled) {
      _waitingForSpeech = false;
      _remainingStepSeconds = currentStep.durationSeconds;
      TtsService.instance.stop();
    } else if (_isActive && !_isPaused && !_isCompleted) {
      _speakCurrentStep();
    }
    notifyListeners();
  }

  /// Advances manually to the next tutorial step (or marks completion on the final step).
  Future<void> nextStep() async {
    if (!_isActive || _isTransitioning) return;
    TtsService.instance.stop();
    _waitingForSpeech = false;
    if (_isCompleted) return;
    if (_currentIndex + 1 < steps.length) {
      await _enterStep(_currentIndex + 1);
    } else {
      _isCompleted = true;
      notifyListeners();
    }
  }

  /// Goes back one tutorial step, normalizing routes, tabs, drawers, and modals cleanly.
  Future<void> previousStep() async {
    if (!_isActive || _isTransitioning) return;
    TtsService.instance.stop();
    _waitingForSpeech = false;
    if (_isCompleted) {
      _isCompleted = false;
      await _enterStep(steps.length - 1);
      return;
    }
    if (_currentIndex > 0) {
      await _enterStep(_currentIndex - 1);
    }
  }

  void _handleTtsCompleted() {
    if (!_isActive || _isPaused || _isCompleted) return;
    if (_waitingForSpeech) {
      _waitingForSpeech = false;
      // Leave a natural 2-second visual pause after voice completes before next step
      _remainingStepSeconds = 2;
      notifyListeners();
    }
  }

  void _resetMockState() {
    mockCheckedIn = false;
    mockCheckedOutDone = false;
    mockGpsDisabled = false;
    mockBreachWarning = false;
    mockDistanceMeters = 4.2;
    mockBreachCountdownSeconds = 118;
    mockWorkSeconds = 0;
  }

  void _startTicker() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!_isActive || _isPaused || _isCompleted || _isTransitioning) return;

      if (currentStep.id == TutorialStepId.geofenceBreach &&
          mockBreachCountdownSeconds > 110) {
        mockBreachCountdownSeconds--;
        onDashboardRefresh?.call();
      }

      if (mockCheckedIn && !mockCheckedOutDone) {
        mockWorkSeconds++;
      }

      _remainingStepSeconds--;
      if (_remainingStepSeconds <= 0) {
        _waitingForSpeech = false;
        if (_currentIndex + 1 < steps.length) {
          await _enterStep(_currentIndex + 1);
        } else {
          _isCompleted = true;
          TtsService.instance.stop();
          notifyListeners();
        }
      } else {
        notifyListeners();
      }
    });
  }

  Future<void> _enterStep(int index) async {
    if (!_isActive || _isTransitioning) return;
    _isTransitioning = true;
    try {
      _currentIndex = index.clamp(0, steps.length - 1);
      final step = currentStep;
      _waitingForSpeech = _isVoiceEnabled && !_isPaused;
      _remainingStepSeconds = _isVoiceEnabled ? 16 : step.durationSeconds;
      notifyListeners();

      final isLoginStep =
          step.id == TutorialStepId.loginCredentials ||
          step.id == TutorialStepId.loginSubmit;
      final nav = navigatorKey.currentState;

      if (isLoginStep) {
        if (!_onLoginRoute) {
          ApiService.authToken = null;
          _onLoginRoute = true;
          _resetMockState();
          nav?.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
          await Future<void>.delayed(const Duration(milliseconds: 350));
          if (!_isActive) return;
        }
      } else {
        ApiService.authToken = 'tutorial_mock_token';
        ApiService.currentEmployee = mockEmployee;
        ApiService.assignedOffice = mockOffice;
        ApiService.systemSettings = mockSettings;
        if (_onLoginRoute) {
          _onLoginRoute = false;
          _resetMockState();
          nav?.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const DashboardScreen()),
            (route) => false,
          );
          await Future<void>.delayed(const Duration(milliseconds: 350));
          if (!_isActive) return;
        } else if (nav != null && nav.canPop()) {
          // Close any open modal sheet, dialog, drawer, or pushed detail route
          nav.popUntil((route) => route.isFirst);
          await Future<void>.delayed(const Duration(milliseconds: 280));
          if (!_isActive) return;
        }
      }

      switch (step.id) {
        case TutorialStepId.loginCredentials:
          Future<void>.delayed(const Duration(milliseconds: 250), () {
            if (_isActive) {
              onLoginFillCredentials?.call('EMP1001', '••••••••');
            }
          });
          break;

        case TutorialStepId.loginSubmit:
          onLoginFillCredentials?.call('EMP1001', '••••••••');
          break;

        case TutorialStepId.dashboardOverview:
          _resetMockState();
          onDashboardSelectTab?.call(0);
          onDashboardRefresh?.call();
          break;

        case TutorialStepId.assignedOffice:
          mockCheckedIn = false;
          mockCheckedOutDone = false;
          mockGpsDisabled = false;
          mockBreachWarning = false;
          onDashboardSelectTab?.call(0);
          onDashboardRefresh?.call();
          break;

        case TutorialStepId.locationVerification:
          mockCheckedIn = false;
          mockCheckedOutDone = false;
          mockGpsDisabled = false;
          mockBreachWarning = false;
          nav?.push(
            MaterialPageRoute(
              builder: (_) =>
                  const LocationVerificationScreen(isCheckOut: false),
            ),
          );
          await Future<void>.delayed(const Duration(milliseconds: 350));
          break;

        case TutorialStepId.checkedInActive:
          mockCheckedIn = true;
          mockCheckedOutDone = false;
          mockGpsDisabled = false;
          mockBreachWarning = false;
          mockDistanceMeters = 4.2;
          mockWorkSeconds = 3612; // 1h 00m 12s
          onDashboardSelectTab?.call(0);
          onDashboardRefresh?.call();
          break;

        case TutorialStepId.geofenceGpsOff:
          mockCheckedIn = true;
          mockCheckedOutDone = false;
          mockGpsDisabled = true;
          mockBreachWarning = false;
          onDashboardSelectTab?.call(0);
          onDashboardRefresh?.call();
          break;

        case TutorialStepId.geofenceBreach:
          mockCheckedIn = true;
          mockCheckedOutDone = false;
          mockGpsDisabled = false;
          mockBreachWarning = true;
          mockDistanceMeters = 28.4;
          mockBreachCountdownSeconds = 118;
          onDashboardSelectTab?.call(0);
          onDashboardRefresh?.call();
          break;

        case TutorialStepId.manualCheckOut:
          // Keep checked-in state so the red "Check Out" button is highlighted accurately
          mockCheckedIn = true;
          mockCheckedOutDone = false;
          mockGpsDisabled = false;
          mockBreachWarning = false;
          mockWorkSeconds = 29700; // 8h 15m
          onDashboardSelectTab?.call(0);
          onDashboardRefresh?.call();
          break;

        case TutorialStepId.attendanceHistory:
          // Complete the shift before reviewing today's record in Attendance History
          mockCheckedIn = false;
          mockCheckedOutDone = true;
          mockGpsDisabled = false;
          mockBreachWarning = false;
          onDashboardSelectTab?.call(1);
          await Future<void>.delayed(const Duration(milliseconds: 220));
          break;

        case TutorialStepId.leaveBalances:
          onDashboardSelectTab?.call(2);
          await Future<void>.delayed(const Duration(milliseconds: 220));
          onLeaveSelectTab?.call(0);
          break;

        case TutorialStepId.leavePolicies:
          onDashboardSelectTab?.call(2);
          await Future<void>.delayed(const Duration(milliseconds: 220));
          onLeaveSelectTab?.call(1);
          break;

        case TutorialStepId.aiChatbot:
          onDashboardSelectTab?.call(0);
          await Future<void>.delayed(const Duration(milliseconds: 200));
          onDashboardOpenBot?.call();
          await Future<void>.delayed(const Duration(milliseconds: 380));
          break;

        case TutorialStepId.voiceLeaveOverlay:
          onDashboardSelectTab?.call(0);
          await Future<void>.delayed(const Duration(milliseconds: 200));
          onDashboardOpenVoice?.call();
          await Future<void>.delayed(const Duration(milliseconds: 380));
          break;

        case TutorialStepId.moreDrawer:
          onDashboardSelectTab?.call(0);
          await Future<void>.delayed(const Duration(milliseconds: 160));
          onDashboardOpenDrawer?.call();
          await Future<void>.delayed(const Duration(milliseconds: 380));
          break;

        case TutorialStepId.profileAndLogout:
          nav?.push(
            MaterialPageRoute(builder: (_) => const ProfileDetailsScreen()),
          );
          await Future<void>.delayed(const Duration(milliseconds: 380));
          break;
      }

      if (!_isActive) return;
      await _ensureTargetVisible(step.targetKey);
      await Future<void>.delayed(const Duration(milliseconds: 140));
      if (!_isActive) return;
      _layoutRevision++;
      _speakCurrentStep();
    } finally {
      _isTransitioning = false;
      if (_isActive) {
        notifyListeners();
      }
    }
  }

  Future<void> _ensureTargetVisible(GlobalKey? key) async {
    final targetCtx = key?.currentContext;
    if (targetCtx != null && targetCtx.mounted) {
      try {
        await Scrollable.ensureVisible(
          targetCtx,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          alignment: 0.5,
        );
      } catch (_) {}
    }
  }

  void _speakCurrentStep() {
    if (!_isActive || _isPaused || !_isVoiceEnabled || _isCompleted) {
      _waitingForSpeech = false;
      return;
    }
    final step = currentStep;
    final narration = '${tr(step.titleKey)}. ${tr(step.descKey)}';
    final words = narration.trim().split(RegExp(r'\s+')).length;
    _waitingForSpeech = true;
    // Smart safety cap based on word count in case device TTS doesn't fire completion
    _remainingStepSeconds = (words * 0.65).ceil().clamp(11, 18);
    TtsService.instance.speak(
      narration,
      languageCode: LanguageService.instance.currentCode,
    );
  }
}
