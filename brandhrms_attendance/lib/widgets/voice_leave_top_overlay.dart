import 'dart:async';
import 'package:flutter/material.dart';
import '../services/ai_assistant_service.dart';
import '../services/api_service.dart';
import '../services/language_service.dart';
import '../services/tts_service.dart';
import '../services/tutorial_controller.dart';
import '../services/voice_service.dart';

enum VoiceOverlayState {
  listening,
  processing,
  needMoreInfo,
  showingBalance,
  showingLeaveStatus,
  showingTodayAttendance,
  showingLeaveSummary,
  submitting,
  success,
  error,
}

class VoiceLeaveTopOverlay extends StatefulWidget {
  final VoidCallback? onLeaveApplied;

  const VoiceLeaveTopOverlay({super.key, this.onLeaveApplied});

  static Future<void> show(BuildContext context, {VoidCallback? onLeaveApplied}) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'VoiceLeaveTopOverlay',
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration: const Duration(milliseconds: 320),
      transitionBuilder: (context, anim1, anim2, child) {
        final curved = CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic);
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.6),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(
            opacity: curved,
            child: child,
          ),
        );
      },
      pageBuilder: (context, anim1, anim2) {
        return Align(
          alignment: Alignment.topCenter,
          child: VoiceLeaveTopOverlay(onLeaveApplied: onLeaveApplied),
        );
      },
    );
  }

  @override
  State<VoiceLeaveTopOverlay> createState() => _VoiceLeaveTopOverlayState();
}

class _VoiceLeaveTopOverlayState extends State<VoiceLeaveTopOverlay>
    with SingleTickerProviderStateMixin {
  VoiceOverlayState _state = VoiceOverlayState.listening;

  String _spokenText = '';
  String _effectiveLang = 'en';
  String _botReply = '';
  String _errorMessage = '';

  List<LeaveType> _leaveTypes = [];
  List<EmployeeLeaveBalance> _allBalances = [];
  List<EmployeeLeaveBalance> _displayedBalances = [];
  List<LeaveApplication> _appliedLeaves = [];
  TodayStatusResult? _todayStatus;

  // Multi-turn conversation memory (matches Chatbot's _chatHistory)
  final List<Map<String, String>> _chatHistory = [];

  // Active drafted leave fields
  String? _leaveTypeId;
  String _leaveTypeName = 'Leave';
  DateTime? _startDate;
  DateTime? _endDate;
  double _totalDays = 1.0;
  bool _isHalfDay = false;
  String? _halfDaySession;
  String _reason = '';
  bool _hasActiveDraft = false;

  // Policy flags
  bool _hasConflict = false;
  String _conflictWarning = '';
  bool _hasCasualInMonth = false;
  LeaveApplication? _existingCasualLeaveInMonth;
  EmployeeLeaveBalance? _selectedBalance;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _effectiveLang = LanguageService.instance.currentCode;
    _preloadAndStart();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    if (VoiceService.instance.isRecording) {
      VoiceService.instance.cancelRecording();
    }
    super.dispose();
  }

  Future<void> _preloadAndStart() async {
    if (TutorialController.instance.isActive) {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      if (mounted) {
        setState(() {
          _leaveTypes = TutorialController.instance.mockLeaveTypes;
          _allBalances = TutorialController.instance.mockLeaveBalances;
          _displayedBalances = _allBalances;
          _spokenText = 'Apply sick leave tomorrow for fever';
          _leaveTypeId = 'tut-lt-sl';
          _leaveTypeName = 'Sick Leave';
          _startDate = tomorrow;
          _endDate = tomorrow;
          _totalDays = 1.0;
          _isHalfDay = false;
          _reason = 'Fever and medical rest (Demo)';
          _hasActiveDraft = true;
          _botReply = 'Please confirm your 1-day Sick Leave request for tomorrow.';
          _state = VoiceOverlayState.showingLeaveSummary;
        });
      }
      return;
    }
    try {
      final results = await Future.wait([
        ApiService.getLeaveTypes(),
        ApiService.getLeaveBalances(),
      ]);
      if (mounted) {
        _leaveTypes = results[0] as List<LeaveType>;
        _allBalances = results[1] as List<EmployeeLeaveBalance>;
        _displayedBalances = _allBalances;
      }
    } catch (_) {}

    _startVoiceRecording();
  }

  Future<void> _startVoiceRecording() async {
    setState(() {
      _state = VoiceOverlayState.listening;
      _errorMessage = '';
    });

    final started = await VoiceService.instance.startRecording();
    if (!started && mounted) {
      setState(() {
        _state = VoiceOverlayState.error;
        _errorMessage = _effectiveLang == 'ta'
            ? 'மைக்ரோஃபோனை அணுக முடியவில்லை. அமைப்புகளில் அனுமதிக்கவும்.'
            : 'Could not access microphone. Please check app permissions.';
      });
    }
  }

  Future<void> _handleDeleteAndRetry() async {
    await VoiceService.instance.cancelRecording();
    if (mounted) {
      _startVoiceRecording();
    }
  }

  Future<void> _stopAndProcessRecording() async {
    if (!VoiceService.instance.isRecording) return;

    setState(() {
      _state = VoiceOverlayState.processing;
    });

    final lang = LanguageService.instance.currentCode;
    final sttLang = (lang != 'en') ? lang : null;
    final result = await VoiceService.instance.stopAndTranscribe(languageCode: sttLang);

    if (!mounted) return;

    if (result.isServerUnreachable) {
      setState(() {
        _state = VoiceOverlayState.error;
        _errorMessage = _effectiveLang == 'ta'
            ? 'குரல் சேவையகத்தை இணைக்க முடியவில்லை.\nசேவையகம் (${VoiceService.sttServerUrl}) இயங்குகிறதா என சரிபார்க்கவும்.'
            : 'Cannot reach Voice Server at ${VoiceService.sttServerUrl}.\nPlease ensure server is running and reachable.';
      });
      return;
    }

    if (!result.success || result.noSpeech || result.text == null || result.text!.trim().isEmpty) {
      setState(() {
        _state = _hasActiveDraft ? VoiceOverlayState.showingLeaveSummary : VoiceOverlayState.error;
        _errorMessage = result.errorMessage ?? (_effectiveLang == 'ta'
            ? 'பேச்சு எதுவும் கேட்கவில்லை. மீண்டும் முயற்சி செய்யவும்.'
            : 'No speech heard. Please tap the mic and try again.');
      });
      return;
    }

    final userSpeech = result.text!.trim();
    String detectedLang = result.language ?? lang;

    // Guard: Prevent English voice misclassified as Tamil
    if (detectedLang == 'ta') {
      final textLower = userSpeech.toLowerCase();
      final hasTamilScript = RegExp(r'[\u0B80-\u0BFF]').hasMatch(userSpeech);
      const tanglishMarkers = [
        'enakku', 'leavukku', 'venum', 'nandri', 'romba', 'varugai',
        'karanam', 'viduppu', 'maruthuva', 'naalaikku', 'inraikku',
        'thevai', 'edukka', 'kodunga', 'pannu', 'panni', 'submit'
      ];
      final isTanglish = tanglishMarkers.any((m) => textLower.contains(m));
      if (!hasTamilScript && !isTanglish) {
        detectedLang = 'en';
      }
    }

    _effectiveLang = detectedLang;
    _spokenText = userSpeech;

    await _processMessageThroughEngine(userSpeech, detectedLang);
  }

  // ==================== EXACT CHATBOT ORCHESTRATION ENGINE ====================
  Future<void> _processMessageThroughEngine(String userText, String lang) async {
    // 1. Fast-Path: Quick Confirm & Submit
    if (_hasActiveDraft && _isQuickConfirmSubmit(userText)) {
      await _executeLeaveSubmission();
      return;
    }

    // 2. Fast-Path: Verify Draft details
    if (_hasActiveDraft && _isQuickVerifyDraft(userText)) {
      final dateStr = _startDate == _endDate
          ? _formatDatePretty(_startDate ?? DateTime.now())
          : '${_formatDatePretty(_startDate ?? DateTime.now())} to ${_formatDatePretty(_endDate ?? DateTime.now())}';
      final reply = lang == 'ta'
          ? '📋 உங்கள் விடுப்பு: $_leaveTypeName, தேதி: $dateStr, காரணம்: "$_reason". சமர்ப்பிக்கவா?'
          : '📋 Your drafted leave is $_leaveTypeName on $dateStr for "$_reason". Would you like to submit now?';
      setState(() {
        _state = VoiceOverlayState.showingLeaveSummary;
        _botReply = reply;
      });
      _speakResponse(reply);
      return;
    }

    // Ensure HR context is loaded
    if (_leaveTypes.isEmpty || _allBalances.isEmpty) {
      try {
        final res = await Future.wait([
          ApiService.getLeaveTypes(),
          ApiService.getLeaveBalances(),
        ]);
        _leaveTypes = res[0] as List<LeaveType>;
        _allBalances = res[1] as List<EmployeeLeaveBalance>;
      } catch (_) {}
    }

    // 3. Send to AI Agent with multi-turn conversation memory (_chatHistory)
    final aiResp = await AiAssistantService.instance.sendMessage(
      message: userText,
      languageCode: lang,
      leaveTypes: _leaveTypes,
      balances: _allBalances,
      history: _chatHistory,
    );

    if (!mounted) return;

    if (!aiResp.success) {
      setState(() {
        _state = VoiceOverlayState.error;
        _errorMessage = aiResp.reply.isNotEmpty
            ? aiResp.reply
            : 'Could not process request. Please try again.';
      });
      return;
    }

    final effectiveLang = aiResp.detectedLanguage ?? lang;
    _effectiveLang = effectiveLang;

    // Track conversation memory
    _chatHistory.add({'role': 'user', 'content': userText});
    if (aiResp.reply.isNotEmpty) {
      _chatHistory.add({'role': 'assistant', 'content': aiResp.reply});
    }
    if (_chatHistory.length > 8) {
      _chatHistory.removeRange(0, _chatHistory.length - 8);
    }

    _botReply = aiResp.reply;

    // 4. Intent Routing (Matches Chatbot Switch 100%)
    if (_isLeaveStatusInquiry(userText) || aiResp.intent == 'leave_status') {
      await _handleLeaveStatus(aiResp, userText, effectiveLang);
      return;
    }

    if (aiResp.intent == 'today_attendance' || _isTodayAttendanceInquiry(userText)) {
      await _handleTodayAttendance(aiResp, effectiveLang);
      return;
    }

    if (aiResp.intent == 'check_balance' || aiResp.intent == 'leave_types_inquiry') {
      await _handleCheckBalance(aiResp, userText, effectiveLang);
      return;
    }

    if (aiResp.intent == 'apply_leave' ||
        aiResp.intent == 'update_draft' ||
        aiResp.intent == 'need_more_info' ||
        aiResp.startDate != null) {
      await _handleApplyLeaveOrDraft(aiResp, userText, effectiveLang);
      return;
    }

    // Fallback: Filter balances and show prompt
    setState(() {
      _state = VoiceOverlayState.needMoreInfo;
      _filterBalances(aiResp, userText);
    });
    _speakResponse(_botReply);
  }

  bool _isLeaveStatusInquiry(String text) {
    final t = text.toLowerCase();
    const cues = [
      'see the applied', 'applied casual leave', 'applied leave', 'applied leaves',
      'see applied', 'show applied', 'check applied', 'view applied', 'my applied',
      'leave status', 'status of my leave', 'check my application', 'my requests',
      'விண்ணப்பித்த', 'விண்ணப்பித்த விடுப்பு', 'பார்க்க வேண்டும்'
    ];
    return cues.any((c) => t.contains(c));
  }

  bool _isTodayAttendanceInquiry(String text) {
    final t = text.toLowerCase();
    const cues = [
      'today attendance', 'my attendance', 'did i check in', 'check in time',
      'attendance status', 'punched in', 'work hours', 'இன்றைய வருகை'
    ];
    return cues.any((c) => t.contains(c));
  }

  void _filterBalances(AiChatResponse aiResp, String userText) {
    List<EmployeeLeaveBalance> filtered = _allBalances;

    String? targetType = aiResp.leaveTypeId;
    String? targetName = aiResp.leaveType;

    final tLower = userText.toLowerCase();
    if (targetName == null || targetName.isEmpty) {
      if (tLower.contains('casual') || tLower.contains('cl') || tLower.contains('தற்செயல்')) {
        targetName = 'casual';
      } else if (tLower.contains('sick') || tLower.contains('sl') || tLower.contains('மருத்துவ')) {
        targetName = 'sick';
      } else if (tLower.contains('paid') || tLower.contains('pl') || tLower.contains('annual') || tLower.contains('ஈட்டிய')) {
        targetName = 'paid';
      }
    }

    if (targetType != null && targetType.isNotEmpty) {
      final matches = _allBalances.where((b) => b.leaveTypeId == targetType).toList();
      if (matches.isNotEmpty) filtered = matches;
    } else if (targetName != null && targetName.isNotEmpty) {
      final nameLower = targetName.toLowerCase();
      final matches = _allBalances.where((b) =>
          b.leaveTypeName.toLowerCase().contains(nameLower) ||
          nameLower.contains(b.leaveTypeName.toLowerCase()) ||
          (b.leaveTypeCode != null && b.leaveTypeCode!.toLowerCase() == nameLower)).toList();
      if (matches.isNotEmpty) filtered = matches;
    }

    _displayedBalances = filtered;
  }

  // ==================== REAL DATABASE LEAVE STATUS HANDLER ====================
  Future<void> _handleLeaveStatus(AiChatResponse aiResp, String userText, String lang) async {
    // 100% Real Database Query: zero guessing!
    final apps = await ApiService.getMyLeaveApplications();
    if (!mounted) return;

    List<LeaveApplication> filteredApps = apps;
    final tLower = userText.toLowerCase();

    // Filter by requested leave type if user specifically mentioned one
    if (tLower.contains('casual') || tLower.contains('cl') || tLower.contains('தற்செயல்')) {
      final matches = apps.where((a) =>
          a.leaveTypeCode == 'CL' ||
          a.leaveTypeName.toLowerCase().contains('casual') ||
          a.leaveTypeName.contains('தற்செயல்')).toList();
      if (matches.isNotEmpty) filteredApps = matches;
    } else if (tLower.contains('sick') || tLower.contains('sl') || tLower.contains('மருத்துவ')) {
      final matches = apps.where((a) =>
          a.leaveTypeCode == 'SL' ||
          a.leaveTypeName.toLowerCase().contains('sick') ||
          a.leaveTypeName.contains('மருத்துவ')).toList();
      if (matches.isNotEmpty) filteredApps = matches;
    }

    _appliedLeaves = filteredApps;

    // Sanitize any raw hallucinated (null) text from AI model
    String cleanIntro = aiResp.reply
        .replaceAll(RegExp(r'-\s*.*\(null\).*\n?'), '')
        .trim();
    if (cleanIntro.isEmpty || cleanIntro.contains('(null)')) {
      cleanIntro = lang == 'ta'
          ? 'இதோ உங்கள் விண்ணப்பிக்கப்பட்ட விடுப்பு விவரங்கள்:'
          : 'Here are your applied leave details from the system:';
    }

    _botReply = cleanIntro;

    setState(() {
      _state = VoiceOverlayState.showingLeaveStatus;
    });

    _speakResponse(cleanIntro);
  }

  // ==================== REAL DATABASE TODAY ATTENDANCE HANDLER ====================
  Future<void> _handleTodayAttendance(AiChatResponse aiResp, String lang) async {
    final status = await ApiService.getTodayStatus();
    if (!mounted) return;

    _todayStatus = status;

    String cleanIntro = aiResp.reply
        .replaceAll(RegExp(r'-\s*.*\(null\).*\n?'), '')
        .trim();
    if (cleanIntro.isEmpty) {
      cleanIntro = lang == 'ta'
          ? 'இதோ உங்கள் இன்றைய வருகை பதிவு விவரங்கள்:'
          : 'Here is your attendance status for today:';
    }
    _botReply = cleanIntro;

    setState(() {
      _state = VoiceOverlayState.showingTodayAttendance;
    });

    _speakResponse(cleanIntro);
  }

  Future<void> _handleCheckBalance(AiChatResponse aiResp, String userText, String lang) async {
    try {
      final fresh = await ApiService.getLeaveBalances();
      if (mounted && fresh.isNotEmpty) {
        _allBalances = fresh;
      }
    } catch (_) {}

    _filterBalances(aiResp, userText);

    String cleanIntro = aiResp.reply
        .replaceAll(RegExp(r'-\s*.*\(null\).*\n?'), '')
        .trim();
    _botReply = cleanIntro;

    setState(() {
      _state = VoiceOverlayState.showingBalance;
    });

    _speakResponse(_botReply);
  }

  Future<void> _handleApplyLeaveOrDraft(AiChatResponse aiResp, String userText, String lang) async {
    final results = await Future.wait([
      ApiService.getLeaveBalances(),
      ApiService.getMyLeaveApplications(),
    ]);
    final freshBalances = results[0] as List<EmployeeLeaveBalance>;
    final freshApps = results[1] as List<LeaveApplication>;
    if (freshBalances.isNotEmpty) _allBalances = freshBalances;

    LeaveType? matched;
    if (aiResp.leaveTypeId != null) {
      try {
        matched = _leaveTypes.firstWhere((lt) => lt.id == aiResp.leaveTypeId);
      } catch (_) {}
    }
    if (matched == null && aiResp.leaveType != null) {
      final target = aiResp.leaveType!.toLowerCase();
      try {
        matched = _leaveTypes.firstWhere(
          (lt) =>
              lt.name.toLowerCase() == target ||
              lt.name.toLowerCase().contains(target) ||
              target.contains(lt.name.toLowerCase()),
        );
      } catch (_) {}
    }
    if (matched == null && _leaveTypeId != null) {
      try {
        matched = _leaveTypes.firstWhere((lt) => lt.id == _leaveTypeId);
      } catch (_) {}
    }

    final startDate = DateTime.tryParse(aiResp.startDate ?? '') ?? _startDate;
    final endDate = DateTime.tryParse(aiResp.endDate ?? '') ?? (startDate ?? _endDate);
    final reason = (aiResp.reason != null && aiResp.reason!.trim().isNotEmpty)
        ? aiResp.reason!.trim()
        : (_reason.isNotEmpty ? _reason : null);

    // ZERO GUESS GUARD: Require all 3 fields explicitly!
    if (matched == null || startDate == null || reason == null || reason.isEmpty) {
      _filterBalances(aiResp, userText);
      if (matched != null) {
        _leaveTypeId = matched.id;
        _leaveTypeName = matched.name;
      }

      String cleanReply = aiResp.reply
          .replaceAll(RegExp(r'-\s*.*\(null\).*\n?'), '')
          .trim();
      _botReply = cleanReply;

      setState(() {
        _state = VoiceOverlayState.needMoreInfo;
      });
      _speakResponse(_botReply);
      return;
    }

    // Complete fields available -> configure full draft card!
    final effectiveEnd = endDate ?? startDate;
    _leaveTypeId = matched.id;
    _leaveTypeName = matched.name;
    _startDate = startDate;
    _endDate = effectiveEnd;
    _totalDays = aiResp.totalDays ?? _totalDays;
    _isHalfDay = aiResp.isHalfDay;
    _halfDaySession = aiResp.halfDaySession;
    _reason = reason;
    _hasActiveDraft = true;

    // Get balance for matched leave type
    EmployeeLeaveBalance? balance;
    try {
      balance = freshBalances.firstWhere((b) => b.leaveTypeId == matched!.id);
    } catch (_) {}
    _selectedBalance = balance;

    // Check overlap conflict against real database applications
    final conflict = _findConflict(startDate, effectiveEnd, freshApps);
    _hasConflict = conflict != null;
    if (_hasConflict) {
      _conflictWarning = lang == 'ta'
          ? 'எச்சரிக்கை: நீங்கள் ஏற்கனவே ${conflict!.leaveTypeName} (${_formatDatePretty(conflict.startDate)}) விண்ணப்பித்துள்ளீர்கள்.'
          : 'Warning: You already have ${conflict!.leaveTypeName} on ${_formatDatePretty(conflict.startDate)}.';
    }

    // Check Monthly Casual Leave Policy (matching help_bot_sheet line 1035-1049)
    final isCasual = matched.code == 'CL' || matched.name.toLowerCase().contains('casual');
    LeaveApplication? existingCasualLeaveInMonth;
    if (isCasual) {
      for (final app in freshApps) {
        final isCl = app.leaveTypeCode == 'CL' || app.leaveTypeName.toLowerCase().contains('casual');
        final isSameMonth = app.startDate.year == startDate.year && app.startDate.month == startDate.month;
        final isActive = ['PENDING', 'APPROVED', 'CANCELLATION_PENDING'].contains(app.status.toUpperCase());
        if (isCl && isSameMonth && isActive) {
          existingCasualLeaveInMonth = app;
          break;
        }
      }
    }
    _existingCasualLeaveInMonth = existingCasualLeaveInMonth;
    _hasCasualInMonth = existingCasualLeaveInMonth != null;

    // Set botReply to match help_bot_sheet line 1053-1063
    String botReply = aiResp.reply.replaceAll(RegExp(r'-\s*.*\(null\).*\n?'), '').trim();
    if (_hasCasualInMonth) {
      final monthName = _getMonthName(startDate.month, lang);
      final yearStr = startDate.year.toString();
      if (lang == 'ta') {
        botReply = 'இந்த மாதத்திற்கு ($monthName $yearStr) நீங்கள் ஏற்கனவே சாதாரண விடுப்பு (Casual Leave) விண்ணப்பித்துள்ளீர்கள். நிறுவன விதிகளின்படி ஒரு மாதத்திற்கு 1 முறை மட்டுமே அனுமதிக்கப்படும்.';
      } else {
        botReply = 'You have already applied for a Casual Leave for this month ($monthName $yearStr). Company policy allows only 1 Casual Leave per calendar month.';
      }
    } else if (_hasConflict) {
      botReply = _conflictWarning;
    } else if (botReply.isEmpty) {
      botReply = lang == 'ta'
          ? 'உங்கள் $_leaveTypeName விவரங்கள் தயாராக உள்ளன. சமர்ப்பிக்கவும் அல்லது "சரிபார்த்து சமர்ப்பிக்கவும்" என்று கூறவும்.'
          : 'Your $_leaveTypeName details are ready. Tap submit or say "Verify this and submit it".';
    }

    _botReply = botReply;

    setState(() {
      _state = VoiceOverlayState.showingLeaveSummary;
    });

    _speakResponse(botReply);
  }

  LeaveApplication? _findConflict(DateTime start, DateTime end, List<LeaveApplication> apps) {
    for (final app in apps) {
      if (!['PENDING', 'APPROVED', 'CANCELLATION_PENDING'].contains(app.status.toUpperCase())) continue;
      final aStart = DateTime(app.startDate.year, app.startDate.month, app.startDate.day);
      final aEnd = DateTime(app.endDate.year, app.endDate.month, app.endDate.day);
      final reqStart = DateTime(start.year, start.month, start.day);
      final reqEnd = DateTime(end.year, end.month, end.day);
      if (!(reqEnd.isBefore(aStart) || reqStart.isAfter(aEnd))) {
        return app;
      }
    }
    return null;
  }

  bool _isQuickConfirmSubmit(String text) {
    final t = text.trim().toLowerCase();
    const inquiryCues = [
      'check', 'verify', 'before', 'once again', 'what', 'which', 'wait', 'hold on',
      'can you', 'could you', 'please check', 'tell me', 'show me', 'überprüfen',
      'சரிபார்', 'சரிபார்க்க', 'சரி பார்க்க', 'правер'
    ];
    if (inquiryCues.any((c) => t.contains(c)) && !t.contains('submit') && !t.contains('சமர்ப்பி')) {
      return false;
    }

    const cues = [
      'verify this and submit it', 'verify and submit', 'verify this and submit',
      'submit now', 'submit it', 'yes submit', 'please submit', 'confirm and apply',
      'confirm submit', 'confirm and submit', 'go ahead and submit', 'apply it',
      'apply now', 'jetzt einreichen', 'bitte einreichen', 'bestätigen', 'absenden',
      'சரிபார்த்து சமர்ப்பிக்கவும்', 'சமர்ப்பி', 'சமர்ப்பிக்கவும்', 'உறுதிப்படுத்து',
      'submit pannu', 'submit pannidunga', 'confirm pannu', 'падаць заяўку', 'адправіць'
    ];
    return cues.any((c) => t.contains(c));
  }

  bool _isQuickVerifyDraft(String text) {
    final t = text.trim().toLowerCase();
    const cues = [
      'what date', 'which date', 'what type', 'which leave', 'what leave',
      'check date', 'check reason', 'verify details', 'verify my leave',
      'what did you draft', 'check the leave', 'verify that', 'welches datum',
      'என்ன தேதி', 'என்ன விடுப்பு', 'என்ன காரணம்', 'சரிபார்', 'சரிபார்க்க'
    ];
    return cues.any((c) => t.contains(c));
  }

  void _speakResponse(String text) {
    if (text.isNotEmpty) {
      TtsService.instance.speak(text, languageCode: _effectiveLang);
    }
  }

  Future<void> _executeLeaveSubmission() async {
    if (_state == VoiceOverlayState.submitting) return;

    if (_hasCasualInMonth) {
      final msg = _effectiveLang == 'ta'
          ? 'இந்த விண்ணப்பத்தை சமர்ப்பிக்க முடியாது: நிறுவன விதிமுறைகளின்படி இந்த மாதத்திற்கு நீங்கள் ஏற்கனவே சாதாரண விடுப்பு எடுத்துள்ளீர்கள்.'
          : 'Cannot submit: Casual Leave is limited to 1 per month and you already have an active request this month.';
      _speakResponse(msg);
      return;
    }

    if (_hasConflict) {
      final msg = _conflictWarning;
      _speakResponse(msg);
      return;
    }

    setState(() {
      _state = VoiceOverlayState.submitting;
    });

    final start = _startDate ?? DateTime.now();
    final end = _endDate ?? start;

    String isoDate(DateTime dt) =>
        '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

    final res = await ApiService.applyLeave(
      leaveTypeId: _leaveTypeId ?? (_leaveTypes.isNotEmpty ? _leaveTypes.first.id : ''),
      startDate: isoDate(start),
      endDate: isoDate(end),
      isHalfDay: _isHalfDay,
      halfDaySession: _halfDaySession,
      reason: _reason.isNotEmpty ? _reason : 'Personal',
      applyingTo: 'Mathumitha',
    );

    if (!mounted) return;

    if (res['success'] == true) {
      setState(() {
        _state = VoiceOverlayState.success;
      });

      final successMsg = _effectiveLang == 'ta'
          ? 'உங்கள் $_leaveTypeName வெற்றிகரமாக சமர்ப்பிக்கப்பட்டது!'
          : 'Your $_leaveTypeName application has been submitted successfully!';
      _speakResponse(successMsg);

      widget.onLeaveApplied?.call();

      Future.delayed(const Duration(milliseconds: 1800), () {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    } else {
      final err = (res['message'] as String?) ?? 'Failed to apply leave.';
      setState(() {
        _state = VoiceOverlayState.error;
        _errorMessage = err;
      });
      _speakResponse(err);
    }
  }

  String _formatDatePretty(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  static String _getMonthName(int month, String lang) {
    const en = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    const de = [
      'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni',
      'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'
    ];
    const ta = [
      'ஜனவரி', 'பிப்ரவரி', 'மார்ச்', 'ஏப்ரல்', 'மே', 'ஜூன்',
      'ஜூலை', 'ஆகஸ்ட்', 'செப்டம்பர்', 'அக்டோபர்', 'நவம்பர்', 'டிசம்பர்'
    ];
    final idx = (month - 1).clamp(0, 11);
    if (lang == 'de') return de[idx];
    if (lang == 'ta') return ta[idx];
    return en[idx];
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showExistingCasualLeaveCard(LeaveApplication? app) async {
    LeaveApplication? target = app ?? _existingCasualLeaveInMonth;
    if (target == null) {
      final apps = await ApiService.getMyLeaveApplications();
      try {
        target = apps.firstWhere((a) =>
            (a.leaveTypeCode == 'CL' ||
                a.leaveTypeName.toLowerCase().contains('casual')) &&
            ['PENDING', 'APPROVED', 'CANCELLATION_PENDING']
                .contains(a.status.toUpperCase()));
      } catch (_) {}
    }

    if (!mounted) return;

    final intro = _effectiveLang == 'ta'
        ? 'இதோ உங்கள் ஏற்கனவே விண்ணப்பித்த சாதாரண விடுப்பு (Casual Leave) விவரம்:'
        : 'Here is your active Casual Leave application:';

    setState(() {
      _botReply = intro;
      _appliedLeaves = target != null ? [target] : [];
      _state = VoiceOverlayState.showingLeaveStatus;
    });

    _speakResponse(intro);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final topPadding = media.padding.top;

    return Material(
      color: Colors.transparent,
      child: Container(
        key: TutorialController.instance.isActive
            ? TutorialController.instance.voiceOverlayCardKey
            : null,
        margin: EdgeInsets.fromLTRB(14, topPadding + 8, 14, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFF0F9D8A).withValues(alpha: 0.25),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                child: _buildBody(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F9D8A), Color(0xFF0B7E6F)],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mic, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _effectiveLang == 'ta'
                      ? 'BrandHR குரல் உதவியாளர்'
                      : 'BrandHR Voice Assistant',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  _effectiveLang == 'ta' ? 'தமிழ் / English' : 'English / தமிழ் / Deutsch',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_state) {
      case VoiceOverlayState.listening:
        return _buildListeningState();
      case VoiceOverlayState.processing:
        return _buildProcessingState();
      case VoiceOverlayState.showingLeaveStatus:
        return _buildLeaveStatusCard();
      case VoiceOverlayState.showingTodayAttendance:
        return _buildTodayAttendanceCard();
      case VoiceOverlayState.needMoreInfo:
      case VoiceOverlayState.showingBalance:
        return _buildBalanceOrNeedInfoState();
      case VoiceOverlayState.showingLeaveSummary:
        return _buildLeaveSummaryState();
      case VoiceOverlayState.submitting:
        return _buildSubmittingState();
      case VoiceOverlayState.success:
        return _buildSuccessState();
      case VoiceOverlayState.error:
        return _buildErrorState();
    }
  }

  Widget _buildListeningState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0F9D8A).withValues(alpha: 0.15),
                  border: Border.all(
                    color: const Color(0xFF0F9D8A),
                    width: 2.5,
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.mic, color: Color(0xFF0F9D8A), size: 34),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          _effectiveLang == 'ta'
              ? 'கேட்கிறது... உங்கள் விடுப்பு அல்லது விடுப்பு நிலுவை பற்றி பேசுங்கள்'
              : 'Listening... Speak your leave request or balance inquiry',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _effectiveLang == 'ta'
              ? 'எ.கா: "விண்ணப்பித்த சாதாரண விடுப்பை பார்க்க வேண்டும்" அல்லது "நாளை விடுப்பு வேண்டும்"'
              : 'e.g. "I need to see the applied casual leave" or "Apply sick leave tomorrow"',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _handleDeleteAndRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(_effectiveLang == 'ta' ? 'அழித்து மீண்டும் பேசு' : 'Delete & Retry'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFEF4444),
                side: const BorderSide(color: Color(0xFFFCA5A5)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: _stopAndProcessRecording,
              icon: const Icon(Icons.stop_circle_outlined, size: 18),
              label: Text(_effectiveLang == 'ta' ? 'முடிந்தது' : 'Done Speaking'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F9D8A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProcessingState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        const SizedBox(
          width: 36,
          height: 36,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: Color(0xFF0F9D8A),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          _effectiveLang == 'ta'
              ? 'உங்கள் கோரிக்கையை பகுப்பாய்வு செய்கிறது...'
              : 'Understanding your request...',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  // ==================== REAL DATABASE LEAVE STATUS CARD (IMAGE 1 MATCH) ====================
  Widget _buildLeaveStatusCard() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_spokenText.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.record_voice_over, size: 14, color: Color(0xFF64748B)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '"$_spokenText"',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (_botReply.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _botReply,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF1E293B)),
            ),
          ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('📋', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    _appliedLeaves.length == 1 &&
                            (_appliedLeaves.first.leaveTypeCode == 'CL' ||
                                _appliedLeaves.first.leaveTypeName.toLowerCase().contains('casual'))
                        ? (_effectiveLang == 'ta' ? 'விண்ணப்பிக்கப்பட்ட சாதாரண விடுப்பு' : 'Active Casual Leave')
                        : (_effectiveLang == 'ta' ? 'சமீபத்திய விடுப்பு விண்ணப்பங்கள்' : 'Recent Leave Requests'),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              const Divider(height: 16, color: Color(0xFFE2E8F0)),
              if (_appliedLeaves.isEmpty)
                Text(
                  _effectiveLang == 'ta'
                      ? 'விண்ணப்பிக்கப்பட்ட விடுப்புகள் எதுவும் இல்லை.'
                      : 'You have no applied leave requests in the database.',
                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                )
              else
                ..._appliedLeaves.take(5).map((app) {
                  Color badgeColor = const Color(0xFFF59E0B);
                  if (app.status.toUpperCase() == 'APPROVED') {
                    badgeColor = const Color(0xFF16A34A);
                  } else if (app.status.toUpperCase() == 'REJECTED' ||
                      app.status.toUpperCase() == 'CANCELLED' ||
                      app.status.toUpperCase() == 'WITHDRAWN') {
                    badgeColor = const Color(0xFFDC2626);
                  }
                  final dateStr = app.startDate == app.endDate
                      ? _formatDatePretty(app.startDate)
                      : '${_formatDatePretty(app.startDate)} → ${_formatDatePretty(app.endDate)}';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                app.leaveTypeName,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              Text(
                                '$dateStr (${app.totalDays.toStringAsFixed(app.totalDays.truncateToDouble() == app.totalDays ? 0 : 1)}d)',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            app.status.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: badgeColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton.icon(
              onPressed: _startVoiceRecording,
              icon: const Icon(Icons.mic, size: 16),
              label: Text(_effectiveLang == 'ta' ? 'மீண்டும் பேசு' : 'Speak Again'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0F9D8A),
                side: const BorderSide(color: Color(0xFF0F9D8A)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F9D8A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(_effectiveLang == 'ta' ? 'சரி' : 'Done'),
            ),
          ],
        ),
      ],
    );
  }

  // ==================== REAL DATABASE TODAY ATTENDANCE CARD ====================
  Widget _buildTodayAttendanceCard() {
    final status = _todayStatus;
    final active = status?.activeSession;
    final hasActive = active != null && active.checkOutTime == null;

    String checkInTimeStr = '--:--';
    if (active != null) {
      final dt = active.checkInTime.toLocal();
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      checkInTimeStr = '$h:$m';
    }

    final totalSeconds = status?.totalWorkSeconds ?? 0;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final durationStr = '${hours.toString().padLeft(2, '0')}h ${minutes.toString().padLeft(2, '0')}m';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_spokenText.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.record_voice_over, size: 14, color: Color(0xFF64748B)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '"$_spokenText"',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.access_time_filled, color: Color(0xFF0F9D8A), size: 18),
                      const SizedBox(width: 6),
                      Text(
                        _effectiveLang == 'ta' ? 'இன்றைய வருகை பதிவு' : 'Today Attendance Status',
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (hasActive ? const Color(0xFF16A34A) : Colors.grey.shade600).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      hasActive ? 'PUNCHED IN' : 'NOT PUNCHED IN',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: hasActive ? const Color(0xFF16A34A) : Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 16, color: Color(0xFFE2E8F0)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(_effectiveLang == 'ta' ? 'உள்நுழைவு' : 'Check-In', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                      const SizedBox(height: 4),
                      Text(checkInTimeStr, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                    ],
                  ),
                  Column(
                    children: [
                      Text(_effectiveLang == 'ta' ? 'மொத்த வேலை நேரம்' : 'Total Work Time', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                      const SizedBox(height: 4),
                      Text(durationStr, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F9D8A))),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton.icon(
              onPressed: _startVoiceRecording,
              icon: const Icon(Icons.mic, size: 16),
              label: Text(_effectiveLang == 'ta' ? 'மீண்டும் பேசு' : 'Speak Again'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0F9D8A),
                side: const BorderSide(color: Color(0xFF0F9D8A)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F9D8A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(_effectiveLang == 'ta' ? 'சரி' : 'Done'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBalanceOrNeedInfoState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_spokenText.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.record_voice_over, size: 14, color: Color(0xFF64748B)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '"$_spokenText"',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (_botReply.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _botReply,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF1E293B)),
            ),
          ),
        if (_displayedBalances.isNotEmpty) ...[
          Text(
            _displayedBalances.length == 1
                ? (_effectiveLang == 'ta' ? '📊 விடுப்பு இருப்பு:' : '📊 Your Leave Balance:')
                : (_effectiveLang == 'ta' ? '📊 உங்கள் விடுப்பு நிலுவைகள்:' : '📊 Your Leave Balances:'),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _displayedBalances.map((b) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF86EFAC)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      b.leaveTypeName,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF166534),
                      ),
                    ),
                    Text(
                      '${b.remainingDays.toStringAsFixed(1)} days left',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton.icon(
              onPressed: _startVoiceRecording,
              icon: const Icon(Icons.mic, size: 16),
              label: Text(_effectiveLang == 'ta' ? 'விவரங்களை கூறு' : 'Speak Again'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0F9D8A),
                side: const BorderSide(color: Color(0xFF0F9D8A)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F9D8A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(_effectiveLang == 'ta' ? 'சரி' : 'Done'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLeaveSummaryState() {
    final startStr = _startDate != null ? _formatDatePretty(_startDate!) : 'Today';
    final endStr = _endDate != null ? _formatDatePretty(_endDate!) : startStr;
    final dateDisplay = (_startDate == _endDate) ? startStr : '$startStr → $endStr';
    final daysDisplay = _isHalfDay
        ? (_effectiveLang == 'ta'
            ? '0.5 நாள் (${_halfDaySession == 'SECOND_HALF' ? 'மதியம் / பிற்பகல்' : 'காலை / முற்பகல்'})'
            : '0.5 day (${_halfDaySession == 'SECOND_HALF' ? 'Afternoon / PM' : 'Morning / AM'})')
        : (_effectiveLang == 'ta'
            ? '${_totalDays.toStringAsFixed(_totalDays % 1 == 0 ? 0 : 1)} ${_totalDays == 1.0 ? 'நாள்' : 'நாட்கள்'}'
            : '${_totalDays.toStringAsFixed(_totalDays % 1 == 0 ? 0 : 1)} ${_totalDays == 1.0 ? 'day' : 'days'}');

    final canDirectSubmit = !_hasCasualInMonth && !_hasConflict;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_spokenText.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.record_voice_over, size: 14, color: Color(0xFF64748B)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '"$_spokenText"',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (_botReply.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              _botReply,
              style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.35),
            ),
          ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('📋', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _effectiveLang == 'ta' ? 'விடுப்பு கோரிக்கை சுருக்கம்' : 'Leave Request Summary',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 14, color: Color(0xFFE2E8F0)),
              _infoRow(
                _effectiveLang == 'ta' ? 'வகை' : 'Type',
                _selectedBalance != null
                    ? '$_leaveTypeName (${_selectedBalance!.remainingDays.toStringAsFixed(_selectedBalance!.remainingDays % 1 == 0 ? 0 : 1)}d left)'
                    : _leaveTypeName,
              ),
              _infoRow(_effectiveLang == 'ta' ? 'தேதிகள்' : 'Dates', dateDisplay),
              _infoRow(_effectiveLang == 'ta' ? 'கால அளவு' : 'Duration', daysDisplay),
              _infoRow(
                _effectiveLang == 'ta' ? 'காரணம்' : 'Reason',
                _reason.isNotEmpty
                    ? _reason
                    : (_effectiveLang == 'ta' ? 'சொந்த காரணம்' : 'Personal Reason'),
              ),

              // Rule Warnings (Option 3 Hybrid - identical to Chatbot)
              if (_hasCasualInMonth) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🚫 ', style: TextStyle(fontSize: 12)),
                      Expanded(
                        child: Text(
                          _effectiveLang == 'ta'
                              ? 'சாதாரண விடுப்பு ஒரு மாதத்திற்கு 1 முறை மட்டுமே அனுமதிக்கப்படும். ${_startDate != null ? _getMonthName(_startDate!.month, _effectiveLang) : ''} ${_startDate?.year ?? ''} மாதத்திற்கு உங்களிடம் ஏற்கனவே ஒரு செயலில் உள்ள விண்ணப்பம் உள்ளது.'
                              : 'Casual Leave is limited to 1 per calendar month. You already have an active request for ${_startDate != null ? _getMonthName(_startDate!.month, _effectiveLang) : ''} ${_startDate?.year ?? ''}.',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF991B1B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_hasConflict) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.block, size: 14, color: Color(0xFFDC2626)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _conflictWarning,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFFB91C1C),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Action Buttons (Parity with help_bot_sheet.dart)
        if (_hasCasualInMonth)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showExistingCasualLeaveCard(_existingCasualLeaveInMonth),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0F172A),
                side: const BorderSide(color: Color(0xFFCBD5E1)),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.list_alt_rounded, size: 16),
              label: Text(
                _effectiveLang == 'ta'
                    ? 'ஏற்கனவே உள்ள சாதாரண விடுப்பை காண்க'
                    : 'View Existing Casual Leave',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )
        else if (canDirectSubmit) ...[
          // Voice confirmation banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.keyboard_voice, color: Color(0xFF16A34A), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _effectiveLang == 'ta'
                        ? 'குரல் மூலம் சமர்ப்பிக்க: "சரிபார்த்து சமர்ப்பிக்கவும்" என்று கூறவும்'
                        : 'Say "Verify this and submit it" or tap button below',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF15803D),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 1,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF64748B),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(_effectiveLang == 'ta' ? 'மூடு' : 'Close'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () => _startVoiceRecording(),
                icon: const Icon(Icons.mic, color: Color(0xFF0F9D8A)),
                tooltip: 'Speak to verify & submit',
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF0F9D8A).withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _executeLeaveSubmission,
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(
                    _effectiveLang == 'ta' ? 'உறுதிசெய்து சமர்ப்பி' : 'Confirm & Submit',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F9D8A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ] else if (_hasConflict) ...[
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF64748B),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(_effectiveLang == 'ta' ? 'மூடு' : 'Close'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: () {
                    _handleLeaveStatus(
                      const AiChatResponse(success: true, reply: '', intent: 'leave_status'),
                      'leave status',
                      _effectiveLang,
                    );
                  },
                  icon: const Icon(Icons.list_alt_rounded, size: 16),
                  label: Text(
                    _effectiveLang == 'ta' ? 'அனைத்து விடுப்புகளை காண்க' : 'View All Leaves',
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0F172A),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildSubmittingState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        const SizedBox(
          width: 36,
          height: 36,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: Color(0xFF0F9D8A),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          _effectiveLang == 'ta'
              ? 'விடுப்பு விண்ணப்பம் சமர்ப்பிக்கப்படுகிறது...'
              : 'Submitting leave application...',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildSuccessState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: Color(0xFFDCFCE7),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(Icons.check, color: Color(0xFF16A34A), size: 32),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _effectiveLang == 'ta'
              ? '🎉 விடுப்பு வெற்றிகரமாக சமர்ப்பிக்கப்பட்டது!'
              : '🎉 Leave Submitted Successfully!',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF166534),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _effectiveLang == 'ta'
              ? '$_leaveTypeName விண்ணப்பம் ஒப்புதலுக்கு அனுப்பப்பட்டுள்ளது.'
              : '$_leaveTypeName has been sent to your manager for approval.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildErrorState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: Color(0xFFFEE2E2),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 28),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _errorMessage.isNotEmpty ? _errorMessage : 'Something went wrong.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Color(0xFF991B1B)),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(_effectiveLang == 'ta' ? 'மூடு' : 'Close'),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: _startVoiceRecording,
              icon: const Icon(Icons.refresh, size: 16),
              label: Text(_effectiveLang == 'ta' ? 'மீண்டும் முயற்சி செய்' : 'Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F9D8A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
