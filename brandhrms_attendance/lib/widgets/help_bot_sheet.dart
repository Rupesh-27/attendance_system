import 'package:flutter/material.dart';
import '../screens/leave_management_screen.dart';
import '../services/ai_assistant_service.dart';
import '../services/api_service.dart';
import '../services/language_service.dart';
import '../services/tts_service.dart';
import '../services/tutorial_controller.dart';
import '../services/voice_service.dart';

class HelpBotSheet extends StatefulWidget {
  final VoidCallback? onLeaveApplied;

  const HelpBotSheet({super.key, this.onLeaveApplied});

  @override
  State<HelpBotSheet> createState() => _HelpBotSheetState();
}

class _HelpBotSheetState extends State<HelpBotSheet> {
  static const Color brandPrimary = Color(0xFF0F9D8A);

  List<Map<String, dynamic>> get _messages =>
      AiAssistantService.instance.savedMessages;
  List<Map<String, String>> get _chatHistory =>
      AiAssistantService.instance.savedChatHistory;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();

  List<LeaveType> _leaveTypes = [];
  List<EmployeeLeaveBalance> _balances = [];

  bool _isRecording = false;
  bool _isTranscribing = false;
  bool _isThinking = false;
  bool _lastInputWasVoice = false;

  @override
  void initState() {
    super.initState();
    TtsService.instance.init();
    if (TutorialController.instance.isActive) {
      _leaveTypes = TutorialController.instance.mockLeaveTypes;
      _balances = TutorialController.instance.mockLeaveBalances;
      _messages.clear();
      _messages.addAll([
        {
          'sender': 'bot',
          'type': 'text',
          'text': _getWelcomeMessage(LanguageService.instance.currentCode),
          'time': _formatTime(DateTime.now()),
        },
        {
          'sender': 'user',
          'type': 'text',
          'text': 'How many sick leave days do I have?',
          'time': _formatTime(DateTime.now()),
        },
        {
          'sender': 'bot',
          'type': 'text',
          'text': 'You have 7.0 Sick Leave, 10.0 Casual Leave, and 12.0 Paid Leave days remaining.',
          'time': _formatTime(DateTime.now()),
        },
      ]);
      return;
    }
    AiAssistantService.instance.ensureUserSession(ApiService.currentEmployee?.id);
    final lang = LanguageService.instance.currentCode;
    if (_messages.isEmpty) {
      _messages.add({
        'sender': 'bot',
        'type': 'text',
        'text': _getWelcomeMessage(lang),
        'time': _formatTime(DateTime.now()),
      });
    } else if (_messages.length == 1 && _messages.first['sender'] == 'bot') {
      // If user hasn't chatted yet, update welcome greeting to current language
      _messages[0]['text'] = _getWelcomeMessage(lang);
      _messages[0]['time'] = _formatTime(DateTime.now());
    } else {
      // Resuming existing conversation — jump straight to where the user left off
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    }
    if (AiAssistantService.instance.savedDraftText.isNotEmpty) {
      _textController.text = AiAssistantService.instance.savedDraftText;
    }
    _preloadHrContext();
  }

  @override
  void dispose() {
    if (!TutorialController.instance.isActive) {
      TtsService.instance.stop();
    }
    if (_isRecording) {
      VoiceService.instance.cancelRecording();
    }
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _resetConversation() {
    TtsService.instance.stop();
    if (_isRecording) {
      VoiceService.instance.cancelRecording();
    }
    AiAssistantService.instance.clearSession();
    _textController.clear();
    final lang = LanguageService.instance.currentCode;
    setState(() {
      _isRecording = false;
      _isTranscribing = false;
      _isThinking = false;
      _messages.add({
        'sender': 'bot',
        'type': 'text',
        'text': _getWelcomeMessage(lang),
        'time': _formatTime(DateTime.now()),
      });
    });
  }

  Future<void> _preloadHrContext() async {
    try {
      final results = await Future.wait([
        ApiService.getLeaveTypes(),
        ApiService.getLeaveBalances(),
      ]);
      if (!mounted) return;
      setState(() {
        _leaveTypes = results[0] as List<LeaveType>;
        _balances = results[1] as List<EmployeeLeaveBalance>;
      });
    } catch (_) {}
  }

  static String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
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

  static String _formatDatePretty(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  static String _formatIsoDate(DateTime dt) {
    return '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  String _getAssistantTitle(String lang) {
    switch (lang) {
      case 'de':
        return 'BrandHR-Assistent';
      case 'be':
        return 'BrandHR-асістэнт';
      case 'ta':
        return 'BrandHR உதவியாளர்';
      case 'en':
      default:
        return 'BrandHR Assistant';
    }
  }

  String _getWelcomeMessage(String lang) {
    switch (lang) {
      case 'de':
        return 'Hallo! 👋 Ich bin Ihr BrandHR-Assistent.\nTippen Sie auf das Mikrofon oder schreiben Sie Ihre Anfrage (z. B. „Ich brauche morgen 2 Tage Krankmeldung“ oder „Urlaubssaldo prüfen“).';
      case 'be':
        return 'Прывітанне! 👋 Я ваш асістэнт BrandHR.\nНацісніце мікрафон або напішыце запыт (напрыклад: «Мне патрэбны 2 дні бальнічнага з заўтра» або «Праверыць баланс»).';
      case 'ta':
        return 'வணக்கம்! 👋 நான் உங்கள் BrandHR உதவியாளர்.\nமைக்ரோஃபோனைத் தட்டிப் பேசுங்கள் அல்லது தட்டச்சு செய்யுங்கள் (எ.கா: "நாளை 2 நாள் மருத்துவ விடுப்பு வேண்டும்").';
      case 'en':
      default:
        return 'Hello! 👋 I am your BrandHR Assistant.\nSpeak or type your request — e.g. "I need 2 days sick leave from tomorrow for fever" or "Check my leave balance".';
    }
  }

  String _getTranscribeErrorMsg(String lang) {
    switch (lang) {
      case 'de':
        return 'Audio konnte nicht transkribiert werden. Bitte stellen Sie sicher, dass der Server auf Port 8000 läuft.';
      case 'be':
        return 'Не атрымалася транскрыбаваць аўдыё. Пераканайцеся, што сервер працуе на порце 8000.';
      case 'ta':
        return 'ஆடியோவை மாற்ற முடியவில்லை. சர்வர் போர்ட் 8000 இல் இயங்குவதை உறுதிசெய்யவும்.';
      case 'en':
      default:
        return 'Could not transcribe audio. Please make sure the AI server is running on port 8000.';
    }
  }

  Future<LeaveApplication?> _findConflictingLeave(DateTime start, DateTime end) async {
    try {
      final apps = await ApiService.getMyLeaveApplications();
      final rStart = DateTime(start.year, start.month, start.day);
      final rEnd = DateTime(end.year, end.month, end.day);

      for (final a in apps) {
        final status = a.status.toUpperCase();
        if (['PENDING', 'APPROVED', 'CANCELLATION_PENDING'].contains(status)) {
          final aStart = DateTime(a.startDate.year, a.startDate.month, a.startDate.day);
          final aEnd = DateTime(a.endDate.year, a.endDate.month, a.endDate.day);
          if (!rEnd.isBefore(aStart) && !rStart.isAfter(aEnd)) {
            return a;
          }
        }
      }
    } catch (_) {}
    return null;
  }

  String _getOverlapConflictMessage(LeaveApplication conflict, String lang) {
    final startStr = _formatDatePretty(conflict.startDate);
    final endStr = _formatDatePretty(conflict.endDate);
    final dateRangeStr = (conflict.startDate.year == conflict.endDate.year &&
            conflict.startDate.month == conflict.endDate.month &&
            conflict.startDate.day == conflict.endDate.day)
        ? startStr
        : '$startStr – $endStr';
    final typeName = conflict.leaveTypeName;
    final statusName = conflict.status.toUpperCase();

    switch (lang) {
      case 'de':
        return '⚠️ Sie haben für diesen Zeitraum bereits einen aktiven Urlaubsantrag ($typeName, Status: $statusName für $dateRangeStr).\nBitte wählen Sie ein anderes Datum oder verwalten Sie Ihren Antrag unter „Meine Anträge“.';
      case 'ta':
        return '⚠️ நீங்கள் ஏற்கனவே $dateRangeStr தேதியில் விடுப்பு விண்ணப்பித்துள்ளீர்கள் ($typeName - $statusName).\nதயவுசெய்து வேறு தேதியைத் தேர்ந்தெடுக்கவும் அல்லது உங்கள் விண்ணப்பங்களைச் சரிபார்க்கவும்.';
      case 'be':
        return '⚠️ У вас ужо ёсць актыўная заяўка на гэтыя даты ($typeName, статус: $statusName на $dateRangeStr).\nКалі ласка, абярыце іншую дату або праверце свае заяўкі.';
      case 'en':
      default:
        return '⚠️ You already have an active leave request covering these dates ($typeName – $statusName on $dateRangeStr).\nPlease choose a different date, or tap "My Requests" to view your existing application.';
    }
  }

  String _getNoSpeechMsg(String lang) {
    switch (lang) {
      case 'de':
        return 'Ich konnte keine Sprache erkennen. Bitte sprechen Sie deutlich in das Mikrofon und versuchen Sie es erneut.';
      case 'be':
        return 'Я не пачуў голасу. Калі ласка, кажыце выразна ў мікрафон і паспрабуйце зноў.';
      case 'ta':
        return 'குரல் எதுவும் கேட்கவில்லை. தயவுசெய்து மைக்ரோஃபோனில் தெளிவாகப் பேசி மீண்டும் முயற்சிக்கவும்.';
      case 'en':
      default:
        return "I didn't catch any speech. Please hold the mic closer, speak clearly, and tap stop.";
    }
  }

  String _getAiErrorMsg(String lang) {
    switch (lang) {
      case 'de':
        return 'Der KI-Assistent ist derzeit nicht erreichbar. Bitte überprüfen Sie den Dienst.';
      case 'be':
        return 'AI-асістэнт зараз недаступны. Калі ласка, праверце службу.';
      case 'ta':
        return 'AI உதவியாளர் தற்போது கிடைக்கவில்லை. சேவையை சரிபார்க்கவும்.';
      case 'en':
      default:
        return 'Could not reach AI assistant server. Please make sure the service is running.';
    }
  }

  String _getInputHint(String lang) {
    switch (lang) {
      case 'de':
        return 'Ihre Anfrage eingeben...';
      case 'be':
        return 'Задайце пытанне ці ўвядзіце запыт...';
      case 'ta':
        return 'கோரிக்கையை உள்ளிடவும்...';
      case 'en':
      default:
        return 'Ask or type your request...';
    }
  }

  String _getTranscribingText(String lang) {
    switch (lang) {
      case 'de':
        return 'Sprache wird transkribiert...';
      case 'be':
        return 'Транскрыбаванне голасу...';
      case 'ta':
        return 'குரல் உரையாக மாற்றப்படுகிறது...';
      case 'en':
      default:
        return 'Transcribing voice...';
    }
  }

  String _getThinkingText(String lang) {
    switch (lang) {
      case 'de':
        return 'BrandHR-Assistent verarbeitet Ihre Anfrage...';
      case 'be':
        return 'BrandHR-асістэнт апрацоўвае ваш запыт...';
      case 'ta':
        return 'BrandHR உதவியாளர் சிந்திக்கிறது...';
      case 'en':
      default:
        return 'BrandHR Assistant is thinking...';
    }
  }

  String _getListeningText(String lang) {
    switch (lang) {
      case 'de':
        return '🔴 Zuhören... [⏹] zum Senden oder [🗑️] zum Verwerfen';
      case 'be':
        return '🔴 Слухаю... [⏹] каб адправіць або [🗑️] каб скінуць';
      case 'ta':
        return '🔴 கேட்கிறது... [⏹] அனுப்ப அல்லது [🗑️] அழிக்க';
      case 'en':
      default:
        return '🔴 Listening... Tap [⏹] to send or [🗑️] to discard';
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _speakIfVoiceTurn(String text, String lang) {
    if (_lastInputWasVoice) {
      TtsService.instance.speak(text, languageCode: lang);
    }
  }

  bool _isQuickConfirmSubmit(String text) {
    final t = text.trim().toLowerCase();

    // If user is asking to check, verify, or holds off before submitting, DO NOT submit!
    const inquiryCues = [
      'check', 'verify', 'before', 'once again', 'what', 'which', 'wait', 'hold on',
      'can you', 'could you', 'please check', 'tell me', 'show me',
      'überprüfen', 'சரிபார்', 'சரிபார்க்க', 'சரி பார்க்க', 'правер'
    ];
    if (inquiryCues.any((c) => t.contains(c))) {
      return false;
    }

    const cues = [
      'submit now', 'submit it', 'yes submit', 'please submit',
      'confirm and apply', 'confirm submit', 'confirm and submit',
      'go ahead and submit', 'apply it', 'yes please submit',
      'apply now', 'jetzt einreichen', 'bitte einreichen',
      'bestätigen', 'absenden', 'சமர்ப்பி', 'சமர்ப்பிக்கவும்', 'உறுதிப்படுத்து',
      'submit pannu', 'submit panni kudu', 'submit pannidunga', 'confirm pannu',
      'aama submit', 'падаць заяўку', 'адправіць', 'пацвердзіць'
    ];
    return cues.any((c) => t.contains(c));
  }

  bool _isQuickVerifyDraft(String text) {
    final t = text.trim().toLowerCase();
    const cues = [
      'what date', 'which date', 'what type', 'which leave', 'what leave',
      'check date', 'check reason', 'what reason', 'what did you draft',
      'verify details', 'verify my leave', 'what is the date', 'what is the reason',
      'check details', 'verify that', 'can you check', 'check the leave',
      'check the date', 'check the reason', 'check leave type', 'check duration',
      'check the duration', 'verify the leave', 'verify leave', 'once again can you check',
      'can you verify', 'welches datum', 'welche art', 'welcher grund', 'überprüfen',
      'என்ன தேதி', 'என்ன விடுப்பு', 'என்ன காரணம்', 'சரிபார்', 'சரிபார்க்க', 'சரி பார்க்க',
      'enna date', 'enna leave', 'enna reason', 'check pannu',
      'якая дата', 'які від', 'якая прычына', 'правер'
    ];
    return cues.any((c) => t.contains(c));
  }

  // ==================== VOICE RECORDING ====================
  Future<void> _handleMicTap() async {
    if (_isTranscribing || _isThinking) return;

    if (!_isRecording) {
      final started = await VoiceService.instance.startRecording();
      if (started) {
        setState(() => _isRecording = true);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Microphone permission denied. Please allow in app settings.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } else {
      setState(() {
        _isRecording = false;
        _isTranscribing = true;
      });

      // If user selected a specific language (e.g. 'be', 'de', 'ta'), pass it as hint;
      // if 'en', leave null so Faster-Whisper freely auto-detects whichever of the 4 languages is spoken.
      final lang = LanguageService.instance.currentCode;
      final sttLang = (lang != 'en') ? lang : null;
      final result = await VoiceService.instance.stopAndTranscribe(languageCode: sttLang);

      if (!mounted) return;
      setState(() => _isTranscribing = false);

      if (result.success &&
          !result.noSpeech &&
          result.text != null &&
          result.text!.isNotEmpty) {
        _lastInputWasVoice = true;

        String? effectiveSpokenLang = result.language;
        // Guard: If Whisper acoustically tagged audio as 'ta', but the transcribed text has
        // NO Tamil script and NO Tanglish words, keep it as 'en' (prevents English voice from misclassifying).
        if (effectiveSpokenLang == 'ta') {
          final textLower = result.text!.toLowerCase();
          final hasTamilScript = RegExp(r'[\u0B80-\u0BFF]').hasMatch(result.text!);
          const tanglishMarkers = [
            'enakku', 'ippadi', 'katturiya', 'leavukku', 'venum', 'nandri', 'romba',
            'varugai', 'karanam', 'viduppu', 'maruthuva', 'naalaikku', 'inraikku',
            'enraikku', 'thevai', 'edukka', 'kodunga', 'thirumba', 'pannu', 'panni'
          ];
          final isTanglish = tanglishMarkers.any((m) => textLower.contains(m));
          if (!hasTamilScript && !isTanglish) {
            effectiveSpokenLang = 'en';
          }
        }

        await _processUserMessage(result.text!, spokenLang: effectiveSpokenLang);
      } else if (result.noSpeech) {
        _lastInputWasVoice = true;
        final msg = _getNoSpeechMsg(lang);
        setState(() {
          _messages.add({
            'sender': 'bot',
            'type': 'text',
            'text': msg,
            'time': _formatTime(DateTime.now()),
          });
        });
        _speakIfVoiceTurn(msg, lang);
        _scrollToBottom();
      } else {
        _lastInputWasVoice = true;
        final msg = _getTranscribeErrorMsg(lang);
        setState(() {
          _messages.add({
            'sender': 'bot',
            'type': 'text',
            'text': msg,
            'time': _formatTime(DateTime.now()),
          });
        });
        _speakIfVoiceTurn(msg, lang);
        _scrollToBottom();
      }
    }
  }

  Future<void> _handleCancelRecording() async {
    await VoiceService.instance.cancelRecording();
    setState(() {
      _isRecording = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recording discarded. Tap mic to retry.'),
          duration: Duration(seconds: 2),
          backgroundColor: Color(0xFF475569),
        ),
      );
    }
  }

  void _sendQuickAction(String actionText) {
    if (_isTranscribing || _isThinking) return;
    _lastInputWasVoice = false;
    _processUserMessage(actionText);
  }

  void _handleSendText() {
    if (_isTranscribing || _isThinking) return;
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    AiAssistantService.instance.savedDraftText = '';
    _lastInputWasVoice = false;
    _processUserMessage(text);
  }

  // ==================== AI BRAIN ORCHESTRATION ====================
  Future<void> _processUserMessage(String userText, {String? spokenLang}) async {
    final lang = spokenLang ?? LanguageService.instance.currentCode;
    setState(() {
      _messages.add({
        'sender': 'user',
        'type': 'text',
        'text': userText,
        'time': _formatTime(DateTime.now()),
      });
      _isThinking = true;
    });
    _scrollToBottom();

    // Fast-path: Verify draft must be evaluated before submit confirmation!
    if (_isQuickVerifyDraft(userText)) {
      await _handleVerifyDraftIntent(
        const AiChatResponse(
          success: true,
          intent: 'verify_draft',
          reply: '',
        ),
        lang,
      );
      return;
    }

    if (_isQuickConfirmSubmit(userText)) {
      await _handleConfirmSubmitIntent(
        const AiChatResponse(
          success: true,
          intent: 'confirm_submit',
          reply: '',
        ),
        lang,
      );
      return;
    }

    // Ensure leave types & balances are loaded before sending to Qwen3.5
    if (_leaveTypes.isEmpty || _balances.isEmpty) {
      await _preloadHrContext();
    }

    final aiResp = await AiAssistantService.instance.sendMessage(
      message: userText,
      languageCode: lang,
      leaveTypes: _leaveTypes,
      balances: _balances,
      history: _chatHistory,
    );

    if (!mounted) return;

    final effectiveLang = aiResp.detectedLanguage ?? lang;

    if (!aiResp.success) {
      final err = _getAiErrorMsg(effectiveLang);
      setState(() {
        _isThinking = false;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text': err,
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn(err, effectiveLang);
      _scrollToBottom();
      return;
    }

    // Track conversation memory for multi-turn follow-ups
    _chatHistory.add({'role': 'user', 'content': userText});
    if (aiResp.reply.isNotEmpty) {
      _chatHistory.add({'role': 'assistant', 'content': aiResp.reply});
    }
    if (_chatHistory.length > 8) {
      _chatHistory.removeRange(0, _chatHistory.length - 8);
    }

    // Early Date-Conflict Validation: Warn at the very starting if the requested date is already booked!
    if (aiResp.startDate != null &&
        (aiResp.intent == 'apply_leave' || aiResp.intent == 'need_more_info')) {
      final reqStart = DateTime.tryParse(aiResp.startDate!);
      final reqEnd = DateTime.tryParse(aiResp.endDate ?? aiResp.startDate!) ?? reqStart;
      if (reqStart != null && reqEnd != null) {
        final conflict = await _findConflictingLeave(reqStart, reqEnd);
        if (conflict != null) {
          final conflictMsg = _getOverlapConflictMessage(conflict, effectiveLang);
          setState(() {
            _isThinking = false;
            _messages.add({
              'sender': 'bot',
              'type': 'text',
              'text': conflictMsg,
              'time': _formatTime(DateTime.now()),
            });
          });
          _speakIfVoiceTurn(conflictMsg, effectiveLang);
          _scrollToBottom();
          return;
        }
      }
    }

    switch (aiResp.intent) {
      case 'check_balance':
        await _handleCheckBalanceIntent(aiResp, effectiveLang);
        break;
      case 'leave_status':
        await _handleLeaveStatusIntent(aiResp, effectiveLang);
        break;
      case 'today_attendance':
        await _handleTodayAttendanceIntent(aiResp, effectiveLang);
        break;
      case 'apply_leave':
        await _handleApplyLeaveIntent(aiResp, effectiveLang);
        break;
      case 'update_draft':
        await _handleUpdateDraftIntent(aiResp, effectiveLang);
        break;
      case 'withdraw_leave':
        await _handleWithdrawLeaveIntent(aiResp, effectiveLang);
        break;
      case 'confirm_submit':
        await _handleConfirmSubmitIntent(aiResp, effectiveLang);
        break;
      case 'verify_draft':
        await _handleVerifyDraftIntent(aiResp, effectiveLang);
        break;
      case 'need_more_info':
      case 'general_help':
      default:
        final replyText = aiResp.reply.isNotEmpty
            ? aiResp.reply
            : _getWelcomeMessage(effectiveLang);
        setState(() {
          _isThinking = false;
          _messages.add({
            'sender': 'bot',
            'type': 'text',
            'text': replyText,
            'time': _formatTime(DateTime.now()),
          });
        });
        _speakIfVoiceTurn(replyText, effectiveLang);
        _scrollToBottom();
        break;
    }
  }

  Future<void> _handleCheckBalanceIntent(AiChatResponse aiResp, String lang) async {
    final freshBalances = await ApiService.getLeaveBalances();
    if (!mounted) return;

    List<EmployeeLeaveBalance> displayBalances = freshBalances;
    if (aiResp.leaveTypeId != null && aiResp.leaveTypeId!.isNotEmpty) {
      final filtered = freshBalances.where((b) => b.leaveTypeId == aiResp.leaveTypeId).toList();
      if (filtered.isNotEmpty) {
        displayBalances = filtered;
      }
    } else if (aiResp.leaveType != null && aiResp.leaveType!.isNotEmpty) {
      final ltLower = aiResp.leaveType!.toLowerCase();
      final filtered = freshBalances.where((b) =>
          b.leaveTypeName.toLowerCase().contains(ltLower) ||
          ltLower.contains(b.leaveTypeName.toLowerCase()) ||
          (b.leaveTypeCode != null && b.leaveTypeCode!.toLowerCase() == ltLower)).toList();
      if (filtered.isNotEmpty) {
        displayBalances = filtered;
      }
    }

    setState(() {
      _balances = freshBalances;
      _isThinking = false;
      _messages.add({
        'sender': 'bot',
        'type': 'balance_card',
        'text': aiResp.reply,
        'balances': displayBalances,
        'allBalances': freshBalances,
        'time': _formatTime(DateTime.now()),
      });
    });
    _speakIfVoiceTurn(aiResp.reply, lang);
    _scrollToBottom();
  }

  Future<void> _showExistingCasualLeaveCard(LeaveApplication? app) async {
    final lang = LanguageService.instance.currentCode;
    LeaveApplication? target = app;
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

    String intro;
    if (lang == 'de') {
      intro = 'Hier ist Ihr bestehender Casual Leave Antrag:';
    } else if (lang == 'ta') {
      intro = 'இதோ உங்கள் ஏற்கனவே விண்ணப்பித்த சாதாரண விடுப்பு (Casual Leave) விவரம்:';
    } else {
      intro = 'Here is your active Casual Leave application:';
    }

    setState(() {
      _messages.add({
        'sender': 'bot',
        'type': 'status_card',
        'text': intro,
        'applications': target != null ? [target] : <LeaveApplication>[],
        'time': _formatTime(DateTime.now()),
      });
    });
    _scrollToBottom();
  }

  Future<void> _handleLeaveStatusIntent(AiChatResponse aiResp, String lang) async {
    final apps = await ApiService.getMyLeaveApplications();
    if (!mounted) return;
    setState(() {
      _isThinking = false;
      _messages.add({
        'sender': 'bot',
        'type': 'status_card',
        'text': aiResp.reply,
        'applications': apps.take(5).toList(),
        'time': _formatTime(DateTime.now()),
      });
    });
    _speakIfVoiceTurn(aiResp.reply, lang);
    _scrollToBottom();
  }

  Future<void> _handleWithdrawLeaveIntent(AiChatResponse aiResp, String lang) async {
    final allApps = await ApiService.getMyLeaveApplications();
    if (!mounted) return;

    // Filter only withdrawable / cancellable applications (PENDING or APPROVED)
    final activeApps = allApps
        .where((a) =>
            a.status.toUpperCase() == 'PENDING' ||
            a.status.toUpperCase() == 'APPROVED')
        .toList();

    if (activeApps.isEmpty) {
      final noAppsMsg = lang == 'de'
          ? 'Sie haben derzeit keine ausstehenden oder genehmigten Urlaubsanträge zum Zurückziehen.'
          : lang == 'ta'
              ? 'திரும்பப் பெற உங்களிடம் நிலுவையிலுள்ள விடுப்பு விண்ணப்பங்கள் எதுவும் இல்லை.'
              : lang == 'be'
                  ? 'У вас няма актыўных заявак для адклікання.'
                  : 'You do not have any pending or approved leave applications to withdraw.';
      setState(() {
        _isThinking = false;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text': noAppsMsg,
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn(noAppsMsg, lang);
      _scrollToBottom();
      return;
    }

    // Match by date or leave type if specified by user
    List<LeaveApplication> matchedApps = [];
    final targetDateStr = aiResp.startDate;
    final targetType = (aiResp.leaveType ?? '').trim().toLowerCase();

    for (final app in activeApps) {
      bool dateMatch = true;
      bool typeMatch = true;

      if (targetDateStr != null && targetDateStr.isNotEmpty) {
        final targetDate = DateTime.tryParse(targetDateStr);
        if (targetDate != null) {
          final appStart = DateTime(app.startDate.year, app.startDate.month, app.startDate.day);
          final appEnd = DateTime(app.endDate.year, app.endDate.month, app.endDate.day);
          final check = DateTime(targetDate.year, targetDate.month, targetDate.day);
          dateMatch = (check.isAtSameMomentAs(appStart) ||
              check.isAtSameMomentAs(appEnd) ||
              (check.isAfter(appStart) && check.isBefore(appEnd)));
        }
      }

      if (targetType.isNotEmpty) {
        final appTypeName = app.leaveTypeName.toLowerCase();
        typeMatch = appTypeName.contains(targetType) || targetType.contains(appTypeName);
      }

      if (dateMatch && typeMatch) {
        matchedApps.add(app);
      }
    }

    // If no exact date+type filter matched, show all active apps
    if (matchedApps.isEmpty) {
      matchedApps = activeApps;
    }

    final withdrawReply = aiResp.reply.isNotEmpty
        ? aiResp.reply
        : (lang == 'de'
            ? 'Hier sind Ihre Anträge, die Sie zurückziehen können:'
            : lang == 'ta'
                ? 'திரும்பப் பெறக்கூடிய உங்கள் விடுப்பு விண்ணப்பங்கள்:'
                : 'I found the following leave application to withdraw:');

    setState(() {
      _isThinking = false;
      _messages.add({
        'sender': 'bot',
        'type': 'withdraw_card',
        'text': withdrawReply,
        'applications': matchedApps,
        'withdrawnIds': <String>{},
        'time': _formatTime(DateTime.now()),
      });
    });
    _speakIfVoiceTurn(withdrawReply, lang);
    _scrollToBottom();
  }

  Future<void> _handleUpdateDraftIntent(AiChatResponse aiResp, String lang) async {
    int activeCardIndex = -1;
    for (int i = _messages.length - 1; i >= 0; i--) {
      if (_messages[i]['type'] == 'leave_action_card' &&
          _messages[i]['isSubmitted'] != true) {
        activeCardIndex = i;
        break;
      }
    }

    if (activeCardIndex != -1) {
      final card = _messages[activeCardIndex];
      if (aiResp.reason != null && aiResp.reason!.isNotEmpty) {
        card['reason'] = aiResp.reason;
      }
      if (aiResp.startDate != null) {
        final s = DateTime.tryParse(aiResp.startDate!);
        if (s != null) card['startDate'] = s;
      }
      if (aiResp.endDate != null) {
        final e = DateTime.tryParse(aiResp.endDate!);
        if (e != null) card['endDate'] = e;
      }
      if (aiResp.totalDays != null) {
        card['totalDays'] = aiResp.totalDays;
      }
      if (aiResp.leaveTypeId != null) {
        card['leaveTypeId'] = aiResp.leaveTypeId;
      }
      if (aiResp.leaveType != null && aiResp.leaveType!.isNotEmpty) {
        card['leaveTypeName'] = aiResp.leaveType;
      }

      final updatedReason = card['reason'] ?? aiResp.reason ?? '';
      final updatedType = card['leaveTypeName'] ?? 'Leave';
      final updatedStart = card['startDate'] as DateTime?;

      final updateReply = aiResp.reply.isNotEmpty
          ? aiResp.reply
          : 'Updated! I have changed your reason to: "$updatedReason". You can tap Submit Now.';

      setState(() {
        _isThinking = false;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text': updateReply,
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn(updateReply, lang);

      _chatHistory.add({
        'role': 'assistant',
        'content':
            'Updated draft: $updatedType${updatedStart != null ? ' on ${_formatIsoDate(updatedStart)}' : ''}, reason: $updatedReason',
      });

      _scrollToBottom();
    } else {
      await _handleApplyLeaveIntent(aiResp, lang);
    }
  }

  Future<void> _handleTodayAttendanceIntent(AiChatResponse aiResp, String lang) async {
    final today = await ApiService.getTodayStatus();
    if (!mounted) return;
    setState(() {
      _isThinking = false;
      _messages.add({
        'sender': 'bot',
        'type': 'attendance_card',
        'text': aiResp.reply,
        'attendance': today,
        'time': _formatTime(DateTime.now()),
      });
    });
    _speakIfVoiceTurn(aiResp.reply, lang);
    _scrollToBottom();
  }

  Future<void> _handleApplyLeaveIntent(AiChatResponse aiResp, String lang) async {
    // Refresh balances and existing applications so we validate against live numbers & monthly rules
    final results = await Future.wait([
      ApiService.getLeaveBalances(),
      ApiService.getMyLeaveApplications(),
    ]);
    final freshBalances = results[0] as List<EmployeeLeaveBalance>;
    final freshApps = results[1] as List<LeaveApplication>;

    if (freshBalances.isNotEmpty) {
      _balances = freshBalances;
    }
    if (!mounted) return;

    // Resolve LeaveType object
    LeaveType? matchedType;
    if (aiResp.leaveTypeId != null) {
      try {
        matchedType = _leaveTypes.firstWhere((lt) => lt.id == aiResp.leaveTypeId);
      } catch (_) {}
    }
    if (matchedType == null && aiResp.leaveType != null) {
      final target = aiResp.leaveType!.toLowerCase();
      try {
        matchedType = _leaveTypes.firstWhere(
          (lt) =>
              lt.name.toLowerCase() == target ||
              lt.name.toLowerCase().contains(target) ||
              target.contains(lt.name.toLowerCase()),
        );
      } catch (_) {}
    }

    // Strict Zero-Guess Guard: Ensure Leave Type, Start Date, and Reason are all explicitly provided
    final startDate = DateTime.tryParse(aiResp.startDate ?? '');
    final reason = (aiResp.reason != null && aiResp.reason!.trim().isNotEmpty)
        ? aiResp.reason!.trim()
        : null;

    if (matchedType == null || startDate == null || reason == null) {
      String promptReply = aiResp.reply.isNotEmpty ? aiResp.reply : '';
      if (promptReply.isEmpty) {
        if (matchedType == null && startDate == null) {
          promptReply = lang == 'de'
              ? 'Welche Urlaubsart, welches Datum und welchen Grund möchten Sie angeben?'
              : lang == 'ta'
                  ? 'எந்த வகை விடுப்பு, எந்த தேதி மற்றும் என்ன காரணத்திற்காக விண்ணப்பிக்க விரும்புகிறீர்கள்?'
                  : 'Which leave type, start date, and reason would you like to apply for?';
        } else if (startDate == null && reason == null) {
          final tName = matchedType?.name ?? 'Leave';
          promptReply = lang == 'de'
              ? 'Für welches Datum und welchen Grund möchten Sie $tName beantragen?'
              : lang == 'ta'
                  ? '$tName விண்ணப்பிக்க எந்த தேதி மற்றும் என்ன காரணம்?'
                  : 'Which date and reason do you need for your $tName?';
        } else if (startDate == null) {
          promptReply = lang == 'de'
              ? 'Für welches Datum möchten Sie den Urlaub beantragen?'
              : lang == 'ta'
                  ? 'எந்த தேதியில் விடுப்பு எடுக்க விரும்புகிறீர்கள்?'
                  : 'Which date do you need your leave for?';
        } else {
          promptReply = lang == 'de'
              ? 'Was ist der Grund für Ihren Urlaub?'
              : lang == 'ta'
                  ? 'விடுப்புக்கான காரணம் என்ன?'
                  : 'What is the reason for your leave?';
        }
      }

      setState(() {
        _isThinking = false;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text': promptReply,
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn(promptReply, lang);
      _scrollToBottom();
      return;
    }

    // Resolve End Date
    DateTime endDate = DateTime.tryParse(aiResp.endDate ?? '') ?? startDate;
    if (endDate.isBefore(startDate)) endDate = startDate;

    final isHalfDay = aiResp.isHalfDay;
    final halfDaySession = isHalfDay
        ? (aiResp.halfDaySession == 'SECOND_HALF' ? 'SECOND_HALF' : 'FIRST_HALF')
        : null;
    if (isHalfDay) {
      endDate = startDate;
    }

    final totalDays =
        isHalfDay ? 0.5 : (endDate.difference(startDate).inDays + 1.0);

    // Find live balance for this leave type
    EmployeeLeaveBalance? balance;
    if (matchedType != null) {
      try {
        balance = _balances.firstWhere((b) => b.leaveTypeId == matchedType!.id);
      } catch (_) {}
    }

    final isSick = matchedType != null &&
        (matchedType.code == 'SL' ||
            matchedType.name.toLowerCase().contains('sick'));
    final isCasual = matchedType != null &&
        (matchedType.code == 'CL' ||
            matchedType.name.toLowerCase().contains('casual'));

    final requiresAttachment = (isSick && totalDays > 2.0) || aiResp.requiresAttachment;
    final exceedsCasualRule = isCasual && totalDays > 1.0;
    final insufficientBalance =
        balance != null && totalDays > balance.remainingDays;

    // Monthly Casual Leave limit check: only 1 per calendar month allowed
    LeaveApplication? existingCasualLeaveInMonth;
    if (isCasual) {
      for (final app in freshApps) {
        final isCl = app.leaveTypeCode == 'CL' ||
            app.leaveTypeName.toLowerCase().contains('casual');
        final isSameMonth = app.startDate.year == startDate.year &&
            app.startDate.month == startDate.month;
        final isActive = ['PENDING', 'APPROVED', 'CANCELLATION_PENDING']
            .contains(app.status.toUpperCase());
        if (isCl && isSameMonth && isActive) {
          existingCasualLeaveInMonth = app;
          break;
        }
      }
    }
    final hasCasualInMonth = existingCasualLeaveInMonth != null;

    String botReply = aiResp.reply;
    if (hasCasualInMonth) {
      final monthName = _getMonthName(startDate.month, lang);
      final yearStr = startDate.year.toString();
      if (lang == 'de') {
        botReply = 'Sie haben für diesen Monat ($monthName $yearStr) bereits Casual Leave beantragt. Laut Unternehmensrichtlinie ist nur 1 Casual Leave pro Kalendermonat zulässig.';
      } else if (lang == 'ta') {
        botReply = 'இந்த மாதத்திற்கு ($monthName $yearStr) நீங்கள் ஏற்கனவே சாதாரண விடுப்பு (Casual Leave) விண்ணப்பித்துள்ளீர்கள். நிறுவன விதிகளின்படி ஒரு மாதத்திற்கு 1 முறை மட்டுமே அனுமதிக்கப்படும்.';
      } else {
        botReply = 'You have already applied for a Casual Leave for this month ($monthName $yearStr). Company policy allows only 1 Casual Leave per calendar month.';
      }
    }

    setState(() {
      _isThinking = false;
      _messages.add({
        'sender': 'bot',
        'type': 'leave_action_card',
        'text': botReply,
        'leaveTypeId': matchedType?.id,
        'leaveTypeName': matchedType?.name ?? aiResp.leaveType ?? 'Leave',
        'remainingDays': balance?.remainingDays,
        'startDate': startDate,
        'endDate': endDate,
        'totalDays': totalDays,
        'isHalfDay': isHalfDay,
        'halfDaySession': halfDaySession,
        'reason': reason,
        'requiresAttachment': requiresAttachment,
        'exceedsCasualRule': exceedsCasualRule,
        'hasCasualInMonth': hasCasualInMonth,
        'existingCasualLeave': existingCasualLeaveInMonth,
        'insufficientBalance': insufficientBalance,
        'isSubmitting': false,
        'isSubmitted': false,
        'time': _formatTime(DateTime.now()),
      });
      _chatHistory.add({
        'role': 'assistant',
        'content':
            'Draft leave summary: ${matchedType?.name ?? 'Leave'} from ${_formatIsoDate(startDate)} to ${_formatIsoDate(endDate)}, reason: $reason',
      });
    });
    _speakIfVoiceTurn(botReply, lang);
    _scrollToBottom();
  }

  // ==================== VOICE / VERBAL COMMAND HANDLERS ====================
  Future<void> _handleConfirmSubmitIntent(AiChatResponse aiResp, String lang) async {
    // 1. Find the latest unsubmitted leave_action_card
    int activeCardIndex = -1;
    for (int i = _messages.length - 1; i >= 0; i--) {
      if (_messages[i]['type'] == 'leave_action_card' &&
          _messages[i]['isSubmitted'] != true) {
        activeCardIndex = i;
        break;
      }
    }

    if (activeCardIndex == -1) {
      String noDraftMsg;
      if (lang == 'de') {
        noDraftMsg = 'Sie haben derzeit keinen aktiven Urlaubsantrag zum Einreichen. Möchten Sie einen Urlaub beantragen?';
      } else if (lang == 'ta') {
        noDraftMsg = 'சமர்ப்பிக்க உங்களிடம் வரைவு விடுப்பு விண்ணப்பம் எதுவும் இல்லை. விடுப்புக்கு விண்ணப்பிக்க விரும்புகிறீர்களா?';
      } else if (lang == 'be') {
        noDraftMsg = 'У вас няма актыўнага чарнавіка для адпраўкі. Жадаеце аформіць адпачынак?';
      } else {
        noDraftMsg = 'You do not have an active leave draft to submit. Would you like to apply for a leave?';
      }

      setState(() {
        _isThinking = false;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text': noDraftMsg,
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn(noDraftMsg, lang);
      _scrollToBottom();
      return;
    }

    final card = _messages[activeCardIndex];
    final bool requiresAttachment = card['requiresAttachment'] == true;
    final bool hasCasualInMonth = card['hasCasualInMonth'] == true;
    final bool insufficientBalance = card['insufficientBalance'] == true;

    if (hasCasualInMonth) {
      String msg;
      if (lang == 'de') {
        msg = 'Dieser Antrag kann nicht eingereicht werden: Sie haben für diesen Monat bereits Casual Leave beantragt.';
      } else if (lang == 'ta') {
        msg = 'இந்த விண்ணப்பத்தை சமர்ப்பிக்க முடியாது: இந்த மாதத்திற்கு நீங்கள் ஏற்கனவே சாதாரண விடுப்பு எடுத்துள்ளீர்கள்.';
      } else {
        msg = 'Cannot submit: Casual Leave is limited to 1 per month and you already have an active request this month.';
      }
      setState(() {
        _isThinking = false;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text': msg,
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn(msg, lang);
      _scrollToBottom();
      return;
    }

    if (requiresAttachment) {
      String msg;
      if (lang == 'de') {
        msg = 'Für Krankmeldungen über 2 Tage ist ein ärztliches Attest erforderlich. Bitte tippen Sie auf „Formular bearbeiten“, um es hochzuladen.';
      } else if (lang == 'ta') {
        msg = '2 நாட்களுக்கு மேற்பட்ட மருத்துவ விடுப்பிற்கு சான்றிதழ் தேவை. பதிவேற்ற "Edit Form" என்பதை அழுத்தவும்.';
      } else {
        msg = 'Sick leave for more than 2 days requires a medical certificate. Please tap "Edit Form" to attach it.';
      }
      setState(() {
        _isThinking = false;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text': msg,
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn(msg, lang);
      _scrollToBottom();
      return;
    }

    if (insufficientBalance) {
      String msg;
      if (lang == 'de') {
        msg = 'Ihr Urlaubsguthaben reicht für diesen Antrag nicht aus.';
      } else if (lang == 'ta') {
        msg = 'இந்த விண்ணப்பத்திற்கு உங்களிடம் போதுமான விடுப்பு இருப்பு இல்லை.';
      } else {
        msg = 'You do not have enough leave balance to submit this request.';
      }
      setState(() {
        _isThinking = false;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text': msg,
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn(msg, lang);
      _scrollToBottom();
      return;
    }

    setState(() {
      _isThinking = false;
    });

    // All clear -> directly submit the leave!
    await _submitLeaveDirectly(activeCardIndex, lang: lang);
  }

  Future<void> _handleVerifyDraftIntent(AiChatResponse aiResp, String lang) async {
    // 1. Check if there is an active unsubmitted leave card
    int activeCardIndex = -1;
    for (int i = _messages.length - 1; i >= 0; i--) {
      if (_messages[i]['type'] == 'leave_action_card' &&
          _messages[i]['isSubmitted'] != true) {
        activeCardIndex = i;
        break;
      }
    }

    if (activeCardIndex != -1) {
      final card = _messages[activeCardIndex];
      final leaveType = (card['leaveTypeName'] as String?) ?? 'Leave';
      final startDate = card['startDate'] as DateTime;
      final endDate = card['endDate'] as DateTime;
      final totalDays = (card['totalDays'] as num?)?.toDouble() ?? 1.0;
      final isHalfDay = card['isHalfDay'] == true;
      final reason = (card['reason'] as String?) ?? 'Personal';

      final dateStr = startDate == endDate
          ? _formatDatePretty(startDate)
          : '${_formatDatePretty(startDate)} to ${_formatDatePretty(endDate)}';

      final durationStr = isHalfDay ? 'half day' : (totalDays == 1.0 ? '1 day' : '$totalDays days');

      String verifyText;
      String spokenText;
      if (lang == 'de') {
        verifyText = '📋 **Überprüfung Ihres Antragsentwurfs:**\n'
            '• **Urlaubsart:** $leaveType\n'
            '• **Datum:** $dateStr ($durationStr)\n'
            '• **Grund:** "$reason"\n\nMöchten Sie diesen Antrag jetzt einreichen? Sagen Sie „Jetzt einreichen“ oder tippen Sie auf die Schaltfläche.';
        spokenText = 'Ihr Entwurf ist für $durationStr $leaveType am $dateStr mit dem Grund: $reason. Möchten Sie ihn jetzt einreichen?';
      } else if (lang == 'ta') {
        verifyText = '📋 **வரைவு விடுப்பு விவரங்கள் சரிபார்ப்பு:**\n'
            '• **விடுப்பு வகை:** $leaveType\n'
            '• **தேதி:** $dateStr ($durationStr)\n'
            '• **காரணம்:** "$reason"\n\nஇதை இப்போது சமர்ப்பிக்க விரும்புகிறீர்களா? "சமர்ப்பி" என்று சொல்லவும் அல்லது பொத்தானை அழுத்தவும்.';
        spokenText = 'உங்கள் வரைவு $dateStr அன்று $durationStr $leaveType, காரணம்: $reason. இதை இப்போது சமர்ப்பிக்கவா?';
      } else if (lang == 'be') {
        verifyText = '📋 **Праверка чарнавіка заяўкі:**\n'
            '• **Від адпачынку:** $leaveType\n'
            '• **Дата:** $dateStr ($durationStr)\n'
            '• **Прычына:** "$reason"\n\nАдправіць гэтую заяўку зараз? Скажыце «Адправіць» або націсніце кнопку.';
        spokenText = 'Ваш чарнавік: $durationStr $leaveType на $dateStr з прычынай: $reason. Адправіць зараз?';
      } else {
        verifyText = '📋 **Leave Draft Verification:**\n'
            '• **Leave Type:** $leaveType\n'
            '• **Date:** $dateStr ($durationStr)\n'
            '• **Reason:** "$reason"\n\nWould you like to submit this now? You can say "Submit now" or tap the button.';
        spokenText = 'Your draft is for $durationStr of $leaveType on $dateStr with reason: $reason. Would you like me to submit it now?';
      }

      setState(() {
        _isThinking = false;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text': verifyText,
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn(spokenText, lang);
      _scrollToBottom();
      return;
    }

    // 2. If no active unsubmitted draft, check recent submitted applications
    final apps = await ApiService.getMyLeaveApplications();
    if (!mounted) return;

    if (apps.isNotEmpty) {
      final latest = apps.first;
      final dateStr = latest.startDate == latest.endDate
          ? _formatDatePretty(latest.startDate)
          : '${_formatDatePretty(latest.startDate)} to ${_formatDatePretty(latest.endDate)}';
      final reasonStr = latest.reason.isNotEmpty ? latest.reason : 'Not specified';
      final statusStr = latest.status;

      String recentText;
      String spokenText;
      if (lang == 'de') {
        recentText = 'Sie haben derzeit keinen Entwurf auf dem Bildschirm. Ihr letzter eingereichter Antrag:\n'
            '• **Art:** ${latest.leaveTypeName}\n'
            '• **Datum:** $dateStr\n'
            '• **Grund:** "$reasonStr"\n'
            '• **Status:** $statusStr';
        spokenText = 'Ihr letzter eingereichter Antrag ist ${latest.leaveTypeName} am $dateStr mit Status $statusStr.';
      } else if (lang == 'ta') {
        recentText = 'திரையில் வரைவு எதுவும் இல்லை. கடைசியாக சமர்ப்பிக்கப்பட்ட விண்ணப்பம்:\n'
            '• **வகை:** ${latest.leaveTypeName}\n'
            '• **தேதி:** $dateStr\n'
            '• **காரணம்:** "$reasonStr"\n'
            '• **நிலை:** $statusStr';
        spokenText = 'கடைசியாக சமர்ப்பிக்கப்பட்ட விண்ணப்பம் $dateStr அன்று ${latest.leaveTypeName}, நிலை: $statusStr.';
      } else {
        recentText = 'You do not have a draft on screen. Your latest submitted leave request was:\n'
            '• **Type:** ${latest.leaveTypeName}\n'
            '• **Date:** $dateStr\n'
            '• **Reason:** "$reasonStr"\n'
            '• **Status:** $statusStr';
        spokenText = 'Your latest submitted leave was ${latest.leaveTypeName} on $dateStr with status $statusStr.';
      }

      setState(() {
        _isThinking = false;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text': recentText,
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn(spokenText, lang);
      _scrollToBottom();
      return;
    }

    // 3. No drafts and no past applications
    String emptyMsg;
    if (lang == 'de') {
      emptyMsg = 'Kein Urlaubsantrag gefunden. Möchten Sie einen neuen Antrag erstellen?';
    } else if (lang == 'ta') {
      emptyMsg = 'எந்த விடுப்பு விண்ணப்பமும் இல்லை. புதிதாக விண்ணப்பிக்க விரும்புகிறீர்களா?';
    } else {
      emptyMsg = 'No leave applications found. Would you like to apply for a leave?';
    }

    setState(() {
      _isThinking = false;
      _messages.add({
        'sender': 'bot',
        'type': 'text',
        'text': emptyMsg,
        'time': _formatTime(DateTime.now()),
      });
    });
    _speakIfVoiceTurn(emptyMsg, lang);
    _scrollToBottom();
  }

  // ==================== OPTION 3 HYBRID ACTIONS ====================
  Future<void> _submitLeaveDirectly(int messageIndex, {String? lang}) async {
    final msg = _messages[messageIndex];
    final leaveTypeId = msg['leaveTypeId'] as String?;
    if (leaveTypeId == null) {
      _openPreFilledApplyLeaveForm(msg);
      return;
    }

    setState(() {
      _messages[messageIndex]['isSubmitting'] = true;
    });

    final startDate = msg['startDate'] as DateTime;
    final endDate = msg['endDate'] as DateTime;
    final isHalfDay = msg['isHalfDay'] as bool;
    final halfDaySession = msg['halfDaySession'] as String?;
    final reason = msg['reason'] as String;

    final res = await ApiService.applyLeave(
      leaveTypeId: leaveTypeId,
      startDate: _formatIsoDate(startDate),
      endDate: _formatIsoDate(endDate),
      isHalfDay: isHalfDay,
      halfDaySession: halfDaySession,
      reason: reason,
      applyingTo: 'Mathumitha',
    );

    if (!mounted) return;

    if (res['success'] == true) {
      final successSpeech = lang == 'ta'
          ? 'உங்கள் ${msg['leaveTypeName']} வெற்றிகரமாக சமர்ப்பிக்கப்பட்டது!'
          : lang == 'de'
              ? 'Ihr ${msg['leaveTypeName']} wurde erfolgreich eingereicht!'
              : lang == 'be'
                  ? 'Ваша заяўка паспяхова адпраўлена!'
                  : 'Your ${msg['leaveTypeName']} application has been submitted successfully!';
      setState(() {
        _messages[messageIndex]['isSubmitting'] = false;
        _messages[messageIndex]['isSubmitted'] = true;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text':
              '🎉 Your ${msg['leaveTypeName']} (${_formatDatePretty(startDate)}${startDate == endDate ? '' : ' → ${_formatDatePretty(endDate)}'}) has been submitted successfully! You can view it in the Leave tab.',
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn(successSpeech, lang ?? LanguageService.instance.currentCode);
      widget.onLeaveApplied?.call();
      _preloadHrContext();
      _scrollToBottom();
    } else {
      final errMsg = (res['message'] as String?) ?? 'Failed to apply leave.';
      setState(() {
        _messages[messageIndex]['isSubmitting'] = false;
        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text': '⚠️ Could not submit leave: $errMsg\nYou can tap "Edit in Form" to adjust details.',
          'time': _formatTime(DateTime.now()),
        });
      });
      _speakIfVoiceTurn('Could not submit leave: $errMsg', lang ?? LanguageService.instance.currentCode);
      _scrollToBottom();
    }
  }

  void _openPreFilledApplyLeaveForm(Map<String, dynamic> msg) {
    final parentNavigator = Navigator.of(context);
    final rootContext = parentNavigator.context;
    final leaveTypes = _leaveTypes;
    final balances = _balances;
    final onAppliedCallback = widget.onLeaveApplied;

    final String? initialTypeId = msg['leaveTypeId'] as String?;
    final DateTime? initialStart = msg['startDate'] as DateTime?;
    final DateTime? initialEnd = msg['endDate'] as DateTime?;
    final bool initialHalfDay = (msg['isHalfDay'] as bool?) ?? false;
    final String? initialSession = msg['halfDaySession'] as String?;
    final String? initialReason = msg['reason'] as String?;

    // Close the AI bot sheet first, then open the real Apply Leave modal pre-filled
    parentNavigator.pop();

    Future.delayed(const Duration(milliseconds: 180), () {
      if (!rootContext.mounted) return;
      showModalBottomSheet(
        context: rootContext,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (modalCtx) => ApplyLeaveBottomSheet(
          leaveTypes: leaveTypes,
          balances: balances,
          initialLeaveTypeId: initialTypeId,
          initialStartDate: initialStart,
          initialEndDate: initialEnd,
          initialIsHalfDay: initialHalfDay,
          initialHalfDaySession: initialSession,
          initialReason: initialReason,
          onApplied: () {
            msg['isSubmitted'] = true;
            Navigator.pop(modalCtx);
            onAppliedCallback?.call();
            if (rootContext.mounted) {
              ScaffoldMessenger.of(rootContext).showSnackBar(
                SnackBar(
                  content: Text(tr('leave_applied_success')),
                  backgroundColor: brandPrimary,
                ),
              );
            }
          },
        ),
      );
    });
  }

  List<Widget> _buildQuickActionPills(String lang) {
    switch (lang) {
      case 'de':
        return [
          _quickActionPill('Urlaubssaldo', () => _sendQuickAction('Urlaubssaldo prüfen')),
          const SizedBox(width: 8),
          _quickActionPill('Krankmeldung', () => _sendQuickAction('Ich brauche 1 Tag Krankmeldung wegen Fieber')),
          const SizedBox(width: 8),
          _quickActionPill('Meine Anträge', () => _sendQuickAction('Status meiner Urlaubsanträge')),
          const SizedBox(width: 8),
          _quickActionPill('Heutige Anwesenheit', () => _sendQuickAction('Wie ist meine heutige Anwesenheit?')),
        ];
      case 'be':
        return [
          _quickActionPill('Баланс водпуску', () => _sendQuickAction('Праверыць баланс водпуску')),
          const SizedBox(width: 8),
          _quickActionPill('Бальнічны', () => _sendQuickAction('Мне патрэбны бальнічны')),
          const SizedBox(width: 8),
          _quickActionPill('Мае заяўкі', () => _sendQuickAction('Статус маіх заявак на водпуск')),
          const SizedBox(width: 8),
          _quickActionPill('Сённяшняя праца', () => _sendQuickAction('Ці адзначыўся я сёння?')),
        ];
      case 'ta':
        return [
          _quickActionPill('விடுப்பு இருப்பு', () => _sendQuickAction('என் விடுப்பு இருப்பு எவ்வளவு?')),
          const SizedBox(width: 8),
          _quickActionPill('மருத்துவ விடுப்பு', () => _sendQuickAction('மருத்துவ விடுப்பு வேண்டும்')),
          const SizedBox(width: 8),
          _quickActionPill('என் விண்ணப்பங்கள்', () => _sendQuickAction('என் விடுப்பு விண்ணப்ப நிலை')),
          const SizedBox(width: 8),
          _quickActionPill('இன்றைய வருகை', () => _sendQuickAction('இன்றைய வருகை நிலை என்ன?')),
        ];
      case 'en':
      default:
        return [
          _quickActionPill('Leave Balance', () => _sendQuickAction('Check my leave balance')),
          const SizedBox(width: 8),
          _quickActionPill('Sick Leave', () => _sendQuickAction('Apply 1 day sick leave for fever')),
          const SizedBox(width: 8),
          _quickActionPill('My Requests', () => _sendQuickAction('Show my leave request status')),
          const SizedBox(width: 8),
          _quickActionPill('Today Attendance', () => _sendQuickAction('What is my attendance status today?')),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance.currentCode;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        key: TutorialController.instance.isActive
            ? TutorialController.instance.aiBotSheetKey
            : null,
        height: MediaQuery.of(context).size.height * 0.82,
        decoration: const BoxDecoration(
          color: Color(0xFFF8FAFC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          children: [
            // Top Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x08000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: brandPrimary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('🤖', style: TextStyle(fontSize: 22)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getAssistantTitle(lang),
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF16A34A),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Text(
                              'Online',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      TtsService.instance.isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: const Color(0xFF64748B),
                      size: 22,
                    ),
                    tooltip: TtsService.instance.isMuted ? 'Unmute voice' : 'Mute voice',
                    onPressed: () {
                      setState(() {
                        TtsService.instance.toggleMute();
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, color: Color(0xFF64748B), size: 22),
                    tooltip: 'New Chat',
                    onPressed: _resetConversation,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 24),
                    tooltip: tr('cancel'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Quick Action Pills
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: Colors.white,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _buildQuickActionPills(lang),
                ),
              ),
            ),

            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // Messages List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final type = (msg['type'] as String?) ?? 'text';
                  final isBot = msg['sender'] == 'bot';
                  final time = msg['time'] as String;

                  if (type == 'balance_card') {
                    return _buildBalanceCardBubble(msg, time);
                  }
                  if (type == 'status_card') {
                    return _buildStatusCardBubble(msg, time);
                  }
                  if (type == 'attendance_card') {
                    return _buildAttendanceCardBubble(msg, time);
                  }
                  if (type == 'leave_action_card') {
                    return _buildLeaveActionCardBubble(msg, index, time);
                  }
                  if (type == 'withdraw_card') {
                    return _buildWithdrawCardBubble(msg, index, time);
                  }

                  return _buildMessageBubble(
                    text: msg['text'] as String,
                    time: time,
                    isBot: isBot,
                  );
                },
              ),
            ),

            // Bottom Input & Voice Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isTranscribing || _isThinking)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: brandPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isTranscribing
                                  ? _getTranscribingText(lang)
                                  : _getThinkingText(lang),
                              style: const TextStyle(
                                fontSize: 12,
                                color: brandPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_isRecording)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          _getListeningText(lang),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                    // Input Row: Text Field + Send Button + Delete Button + Mic Button
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _textController,
                                    enabled: !_isThinking && !_isTranscribing,
                                    textInputAction: TextInputAction.send,
                                    onSubmitted: (_) => _handleSendText(),
                                    onChanged: (val) {
                                      AiAssistantService.instance.savedDraftText = val;
                                      setState(() {});
                                    },
                                    style: const TextStyle(fontSize: 13.5),
                                    decoration: InputDecoration(
                                      hintText: _getInputHint(lang),
                                      hintStyle: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF94A3B8),
                                      ),
                                      border: InputBorder.none,
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                    ),
                                  ),
                                ),
                                if (_textController.text.trim().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 4),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.send_rounded,
                                        color: brandPrimary,
                                        size: 20,
                                      ),
                                      onPressed: _handleSendText,
                                      tooltip: 'Send',
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (_isRecording) ...[
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _handleCancelRecording,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEE2E2),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFFCA5A5)),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Color(0xFFDC2626),
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _handleMicTap,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _isRecording ? Colors.red : brandPrimary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: (_isRecording ? Colors.red : brandPrimary)
                                      .withValues(alpha: _isRecording ? 0.45 : 0.25),
                                  blurRadius: _isRecording ? 12 : 6,
                                  spreadRadius: _isRecording ? 3 : 0,
                                ),
                              ],
                            ),
                            child: Icon(
                              _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== RICH CHAT CARDS ====================

  Widget _buildBalanceCardBubble(Map<String, dynamic> msg, String time) {
    final balances = (msg['balances'] as List<EmployeeLeaveBalance>?) ?? [];
    final intro = (msg['text'] as String?) ?? '';

    return _wrapBotCard(
      time: time,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (intro.isNotEmpty) ...[
            Text(
              intro,
              style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              const Text('🌴', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(
                balances.length == 1
                    ? '${balances.first.leaveTypeName} Balance'
                    : 'Live Leave Balances',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const Divider(height: 16, color: Color(0xFFE2E8F0)),
          if (balances.isEmpty)
            const Text(
              'No leave balance records found.',
              style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
            )
          else
            ...balances.map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        b.leaveTypeName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: brandPrimary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${b.remainingDays.toStringAsFixed(b.remainingDays % 1 == 0 ? 0 : 1)} / ${b.allocatedDays.toStringAsFixed(0)} left',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: brandPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (msg['allBalances'] != null &&
              (msg['allBalances'] as List<EmployeeLeaveBalance>).length > balances.length) ...[
            const SizedBox(height: 4),
            InkWell(
              onTap: () {
                setState(() {
                  msg['balances'] = msg['allBalances'];
                });
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'View all leave balances →',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: brandPrimary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusCardBubble(Map<String, dynamic> msg, String time) {
    final apps = (msg['applications'] as List<LeaveApplication>?) ?? [];
    final intro = (msg['text'] as String?) ?? '';

    return _wrapBotCard(
      time: time,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (intro.isNotEmpty) ...[
            Text(
              intro,
              style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              const Text('📋', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(
                apps.length == 1 &&
                        (apps.first.leaveTypeCode == 'CL' ||
                            apps.first.leaveTypeName.toLowerCase().contains('casual'))
                    ? 'Active Casual Leave'
                    : 'Recent Leave Requests',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const Divider(height: 16, color: Color(0xFFE2E8F0)),
          if (apps.isEmpty)
            const Text(
              'You have no leave applications yet.',
              style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
            )
          else
            ...apps.map((app) {
              Color badgeColor = const Color(0xFFF59E0B);
              if (app.status.toUpperCase() == 'APPROVED') {
                badgeColor = const Color(0xFF16A34A);
              } else if (app.status.toUpperCase() == 'REJECTED' ||
                  app.status.toUpperCase() == 'CANCELLED') {
                badgeColor = const Color(0xFFDC2626);
              }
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
                            '${_formatDatePretty(app.startDate)}${app.startDate == app.endDate ? '' : ' → ${_formatDatePretty(app.endDate)}'} (${app.totalDays}d)',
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
                        borderRadius: BorderRadius.circular(10),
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
    );
  }

  Widget _buildAttendanceCardBubble(Map<String, dynamic> msg, String time) {
    final today = msg['attendance'] as TodayStatusResult?;
    final intro = (msg['text'] as String?) ?? '';

    String statusLine = 'Not checked in yet today.';
    if (today != null) {
      if (today.isOnLeave) {
        statusLine = 'On Approved Leave today.';
      } else if (today.activeSession != null) {
        final ci = today.activeSession!.checkInTime.toLocal();
        statusLine = 'Checked in at ${_formatTime(ci)} (Active session)';
      } else if (today.todaySessions.isNotEmpty) {
        final first = today.todaySessions.first.checkInTime.toLocal();
        statusLine = 'Checked in at ${_formatTime(first)} (Checked out)';
      }
    }

    final totalSecs = today?.totalWorkSeconds ?? 0;
    final hours = totalSecs ~/ 3600;
    final mins = (totalSecs % 3600) ~/ 60;

    return _wrapBotCard(
      time: time,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (intro.isNotEmpty) ...[
            Text(
              intro,
              style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 10),
          ],
          const Row(
            children: [
              Text('🕒', style: TextStyle(fontSize: 16)),
              SizedBox(width: 6),
              Text(
                "Today's Attendance",
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const Divider(height: 14, color: Color(0xFFE2E8F0)),
          Text(
            statusLine,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          if (totalSecs > 0) ...[
            const SizedBox(height: 4),
            Text(
              'Logged time: ${hours}h ${mins}m',
              style: const TextStyle(fontSize: 12, color: brandPrimary, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLeaveActionCardBubble(
    Map<String, dynamic> msg,
    int index,
    String time,
  ) {
    final intro = (msg['text'] as String?) ?? '';
    final leaveTypeName = (msg['leaveTypeName'] as String?) ?? 'Leave';
    final remainingDays = msg['remainingDays'] as double?;
    final startDate = msg['startDate'] as DateTime;
    final endDate = msg['endDate'] as DateTime;
    final totalDays = (msg['totalDays'] as double?) ?? 1.0;
    final isHalfDay = (msg['isHalfDay'] as bool?) ?? false;
    final halfDaySession = msg['halfDaySession'] as String?;
    final reason = (msg['reason'] as String?) ?? '';
    final requiresAttachment = (msg['requiresAttachment'] as bool?) ?? false;
    final exceedsCasualRule = (msg['exceedsCasualRule'] as bool?) ?? false;
    final hasCasualInMonth = (msg['hasCasualInMonth'] as bool?) ?? false;
    final insufficientBalance = (msg['insufficientBalance'] as bool?) ?? false;
    final isSubmitting = (msg['isSubmitting'] as bool?) ?? false;
    final isSubmitted = (msg['isSubmitted'] as bool?) ?? false;

    final canDirectSubmit =
        !requiresAttachment && !exceedsCasualRule && !hasCasualInMonth && !insufficientBalance;

    final durationText = isHalfDay
        ? '0.5 day (${halfDaySession == 'SECOND_HALF' ? 'Afternoon / PM' : 'Morning / AM'})'
        : '${totalDays.toStringAsFixed(totalDays % 1 == 0 ? 0 : 1)} ${totalDays == 1.0 ? 'day' : 'days'}';

    final dateRangeText = startDate == endDate
        ? _formatDatePretty(startDate)
        : '${_formatDatePretty(startDate)} → ${_formatDatePretty(endDate)}';

    return _wrapBotCard(
      time: time,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (intro.isNotEmpty) ...[
            Text(
              intro,
              style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              const Text('📋', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isSubmitted ? 'Leave Submitted ✅' : 'Leave Request Summary',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: isSubmitted
                        ? const Color(0xFF16A34A)
                        : const Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 14, color: Color(0xFFE2E8F0)),
          _infoRow('Type', remainingDays != null
              ? '$leaveTypeName (${remainingDays.toStringAsFixed(remainingDays % 1 == 0 ? 0 : 1)}d left)'
              : leaveTypeName),
          _infoRow('Dates', dateRangeText),
          _infoRow('Duration', durationText),
          _infoRow('Reason', reason),

          // Rule Warnings (Option 3 Hybrid)
          if (requiresAttachment && !isSubmitted) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFCD34D)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('⚠️ ', style: TextStyle(fontSize: 12)),
                  Expanded(
                    child: Text(
                      'Sick leave over 2 days requires a medical certificate attachment before submitting.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF92400E),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (exceedsCasualRule && !isSubmitted) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '⚠️ Casual Leave is limited to 1 day per request. Open the form to adjust dates or pick another leave type.',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF991B1B)),
              ),
            ),
          ],
          if (hasCasualInMonth && !isSubmitted) ...[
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
                      'Casual Leave is limited to 1 per calendar month. You already have an active request for ${_getMonthName(startDate.month, LanguageService.instance.currentCode)} ${startDate.year}.',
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
          if (insufficientBalance && !isSubmitted) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '⚠️ Insufficient balance: requested $totalDays day(s), but only ${remainingDays?.toStringAsFixed(1)} day(s) remain.',
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF991B1B)),
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Action Buttons (Option 3 Hybrid)
          if (isSubmitted)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Text(
                  '✅ Submitted to BrandHRMS',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF15803D),
                  ),
                ),
              ),
            )
          else if (canDirectSubmit)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isSubmitting ? null : () => _submitLeaveDirectly(index),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline, size: 16),
                    label: Text(
                      isSubmitting ? 'Submitting...' : 'Submit Now',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: isSubmitting
                      ? null
                      : () => _openPreFilledApplyLeaveForm(msg),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF334155),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: const Text(
                    'Edit Form',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            )
          else if (hasCasualInMonth)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showExistingCasualLeaveCard(
                    msg['existingCasualLeave'] as LeaveApplication?),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0F172A),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.list_alt_rounded, size: 16),
                label: const Text(
                  'View Existing Casual Leave',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openPreFilledApplyLeaveForm(msg),
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: Icon(
                  requiresAttachment ? Icons.attach_file_rounded : Icons.edit_outlined,
                  size: 16,
                ),
                label: Text(
                  requiresAttachment
                      ? 'Open Pre-Filled Form & Attach'
                      : 'Open Pre-Filled Form',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 68,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 12,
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
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawCardBubble(
    Map<String, dynamic> msg,
    int msgIndex,
    String time,
  ) {
    final apps = (msg['applications'] as List<LeaveApplication>?) ?? [];
    final intro = (msg['text'] as String?) ?? '';
    final withdrawnIds = (msg['withdrawnIds'] as Set<String>?) ?? <String>{};

    return _wrapBotCard(
      time: time,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (intro.isNotEmpty) ...[
            Text(
              intro,
              style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 10),
          ],
          const Row(
            children: [
              Text('🗑️', style: TextStyle(fontSize: 16)),
              SizedBox(width: 6),
              Text(
                'Withdraw Leave Application',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const Divider(height: 16, color: Color(0xFFE2E8F0)),
          if (apps.isEmpty)
            const Text(
              'No active leave applications found to withdraw.',
              style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
            )
          else
            ...apps.map((app) {
              final isWithdrawn = withdrawnIds.contains(app.id);
              final isPending = app.status.toUpperCase() == 'PENDING';
              final statusColor =
                  isPending ? const Color(0xFFD97706) : const Color(0xFF16A34A);

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isWithdrawn ? const Color(0xFFF1F5F9) : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isWithdrawn
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            app.leaveTypeName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isWithdrawn
                                  ? const Color(0xFF64748B)
                                  : const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: isWithdrawn
                                ? const Color(0xFFE2E8F0)
                                : statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isWithdrawn ? 'WITHDRAWN' : app.status.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: isWithdrawn
                                  ? const Color(0xFF64748B)
                                  : statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '📅 ${_formatDatePretty(app.startDate)}${app.startDate == app.endDate ? '' : ' → ${_formatDatePretty(app.endDate)}'} • ${app.totalDays} day${app.totalDays > 1 ? 's' : ''}',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF475569)),
                    ),
                    if (app.reason.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        '💬 Reason: ${app.reason}',
                        style: const TextStyle(
                            fontSize: 11.5, color: Color(0xFF64748B)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 10),
                    if (isWithdrawn)
                      const Row(
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 16, color: Color(0xFF16A34A)),
                          SizedBox(width: 6),
                          Text(
                            'Withdrawn successfully',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _handleConfirmWithdraw(app, msgIndex),
                          icon: const Icon(Icons.undo,
                              size: 16, color: Colors.white),
                          label: Text(
                            isPending
                                ? 'Withdraw Application'
                                : 'Request Cancellation',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _handleConfirmWithdraw(
    LeaveApplication app,
    int msgIndex,
  ) async {
    final isPending = app.status.toUpperCase() == 'PENDING';
    final title = isPending
        ? 'Withdraw Leave Application?'
        : 'Request Cancellation?';
    final message = isPending
        ? 'Are you sure you want to withdraw your ${app.leaveTypeName} application for ${_formatDatePretty(app.startDate)}? Your leave days will be returned immediately.'
        : 'Are you sure you want to request cancellation for your approved ${app.leaveTypeName}?';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold)),
        content: Text(message, style: const TextStyle(fontSize: 13.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                const Text('Back', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              elevation: 0,
            ),
            child: Text(isPending ? 'Withdraw' : 'Submit Request',
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await ApiService.cancelLeaveApplication(app.id);
    if (!mounted) return;

    if (success) {
      setState(() {
        final card = _messages[msgIndex];
        final currentSet =
            (card['withdrawnIds'] as Set<String>?) ?? <String>{};
        currentSet.add(app.id);
        card['withdrawnIds'] = currentSet;

        _messages.add({
          'sender': 'bot',
          'type': 'text',
          'text':
              '✓ Your ${app.leaveTypeName} application (${_formatDatePretty(app.startDate)}) has been withdrawn successfully.',
          'time': _formatTime(DateTime.now()),
        });
      });
      widget.onLeaveApplied?.call();
      _preloadHrContext();
      _scrollToBottom();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Failed to withdraw application. Please try again.'),
            backgroundColor: Color(0xFFDC2626),
          ),
        );
      }
    }
  }

  Widget _wrapBotCard({required String time, required Widget child}) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.88,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                  bottomLeft: Radius.circular(2),
                  bottomRight: Radius.circular(14),
                ),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: child,
            ),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                time,
                style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickActionPill(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF334155),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble({
    required String text,
    required String time,
    required bool isBot,
  }) {
    return Align(
      alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.80,
        ),
        child: Column(
          crossAxisAlignment:
              isBot ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isBot ? Colors.white : brandPrimary,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(14),
                  topRight: const Radius.circular(14),
                  bottomLeft: Radius.circular(isBot ? 2 : 14),
                  bottomRight: Radius.circular(isBot ? 14 : 2),
                ),
                border: isBot ? Border.all(color: const Color(0xFFE2E8F0)) : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1.5),
                  ),
                ],
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: isBot ? const Color(0xFF1E293B) : Colors.white,
                  fontSize: 13.5,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                time,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
