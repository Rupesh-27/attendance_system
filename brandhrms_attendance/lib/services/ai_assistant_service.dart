import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import 'voice_service.dart';

class AiChatResponse {
  final bool success;
  final String intent;
  final String? leaveType;
  final String? leaveTypeId;
  final String? leaveTypeCode;
  final String? startDate;
  final String? endDate;
  final double? totalDays;
  final bool isHalfDay;
  final String? halfDaySession;
  final String? reason;
  final bool requiresAttachment;
  final String reply;
  final String? detectedLanguage;
  final String? errorMessage;

  const AiChatResponse({
    required this.success,
    required this.intent,
    this.leaveType,
    this.leaveTypeId,
    this.leaveTypeCode,
    this.startDate,
    this.endDate,
    this.totalDays,
    this.isHalfDay = false,
    this.halfDaySession,
    this.reason,
    this.requiresAttachment = false,
    required this.reply,
    this.detectedLanguage,
    this.errorMessage,
  });

  factory AiChatResponse.fromJson(Map<String, dynamic> json) {
    return AiChatResponse(
      success: json['success'] == true,
      intent: (json['intent'] as String?) ?? 'general_help',
      leaveType: json['leave_type'] as String?,
      leaveTypeId: json['leave_type_id'] as String?,
      leaveTypeCode: json['leave_type_code'] as String?,
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
      totalDays: (json['total_days'] as num?)?.toDouble(),
      isHalfDay: json['is_half_day'] == true,
      halfDaySession: json['half_day_session'] as String?,
      reason: json['reason'] as String?,
      requiresAttachment: json['requires_attachment'] == true,
      reply: (json['reply'] as String?)?.trim() ?? '',
      detectedLanguage: json['detected_language'] as String?,
    );
  }
}

class AiAssistantService {
  AiAssistantService._() {
    ApiService.onLogoutCleanup = clearSession;
  }
  static final AiAssistantService instance = AiAssistantService._();

  // Persistent conversation state across bottom-sheet open/close & tab switches
  final List<Map<String, dynamic>> savedMessages = [];
  final List<Map<String, String>> savedChatHistory = [];
  String savedDraftText = '';
  String? _sessionUserId;

  /// Reset session automatically if a different employee logged in.
  void ensureUserSession(String? userId) {
    if (_sessionUserId != null && _sessionUserId != userId) {
      clearSession();
    }
    _sessionUserId = userId;
  }

  /// Clear all retained messages, AI memory, and unsent draft.
  void clearSession() {
    savedMessages.clear();
    savedChatHistory.clear();
    savedDraftText = '';
  }

  /// Send a user message (from voice or text) + live HR context to Ollama (Qwen) via the AI server.
  Future<AiChatResponse> sendMessage({
    required String message,
    required String languageCode,
    required List<LeaveType> leaveTypes,
    required List<EmployeeLeaveBalance> balances,
    List<Map<String, String>> history = const [],
  }) async {
    try {
      final now = DateTime.now();
      final todayStr =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final payload = <String, dynamic>{
        'message': message,
        'language': languageCode,
        'today': todayStr,
        'leave_types': leaveTypes
            .map((lt) => {
                  'id': lt.id,
                  'name': lt.name,
                  'code': lt.code,
                })
            .toList(),
        'balances': balances
            .map((b) => {
                  'leaveTypeId': b.leaveTypeId,
                  'leaveTypeName': b.leaveTypeName,
                  'leaveTypeCode': b.leaveTypeCode,
                  'remainingDays': b.remainingDays,
                  'allocatedDays': b.allocatedDays,
                })
            .toList(),
        'history': history,
      };

      final response = await http
          .post(
            Uri.parse('${VoiceService.sttServerUrl}/api/v1/ai/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 120));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return AiChatResponse.fromJson(data);
      }

      return AiChatResponse(
        success: false,
        intent: 'error',
        reply: '',
        errorMessage: 'HTTP ${response.statusCode}: ${response.body}',
      );
    } catch (e) {
      print('AiAssistantService Error: $e');
      return AiChatResponse(
        success: false,
        intent: 'error',
        reply: '',
        errorMessage: e.toString(),
      );
    }
  }
}
