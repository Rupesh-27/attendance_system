import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class TranscriptionResult {
  final bool success;
  final String? text;
  final String? language;
  final bool noSpeech;
  final bool isServerUnreachable;
  final String? errorMessage;

  const TranscriptionResult({
    required this.success,
    this.text,
    this.language,
    this.noSpeech = false,
    this.isServerUnreachable = false,
    this.errorMessage,
  });
}

class VoiceService {
  VoiceService._();
  static final VoiceService instance = VoiceService._();

  final AudioRecorder _audioRecorder = AudioRecorder();
  String? _currentRecordingPath;
  bool _isRecording = false;
  bool get isRecording => _isRecording;

  // Production Railway cloud AI service:
  static String sttServerUrl = 'https://attendancesystem-production-d852bcf4.up.railway.app';
  // Local testing (use with `adb reverse tcp:8000 tcp:8000`):
  // static String sttServerUrl = 'http://127.0.0.1:8000';
  /// Check & request microphone permission from the user
  Future<bool> hasPermission() async {
    return await _audioRecorder.hasPermission();
  }

  /// Start recording voice to temporary cache file
  Future<bool> startRecording() async {
    final granted = await hasPermission();
    if (!granted) return false;

    final tempDir = await getTemporaryDirectory();
    _currentRecordingPath =
        '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.wav';

    await _audioRecorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      ),
      path: _currentRecordingPath!,
    );
    _isRecording = true;
    return true;
  }

  /// Stop recording, upload audio to STT server with language code, and delete local audio file
  Future<TranscriptionResult> stopAndTranscribe({String? languageCode}) async {
    _isRecording = false;
    final path = await _audioRecorder.stop();
    if (path == null) {
      return const TranscriptionResult(
        success: false,
        errorMessage: 'Recording path was null',
      );
    }

    final file = File(path);
    if (!await file.exists()) {
      return const TranscriptionResult(
        success: false,
        errorMessage: 'Audio file does not exist',
      );
    }

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$sttServerUrl/api/v1/stt/transcribe'),
      );
      request.files.add(await http.MultipartFile.fromPath('file', file.path));
      if (languageCode != null && languageCode.isNotEmpty) {
        request.fields['language'] = languageCode;
      }

      // Increased timeout to 45s for CPU processing of full sentences
      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 45),
          );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final text = (data['text'] as String?)?.trim();
          final detectedLang = data['language'] as String?;
          if (text == null || text.isEmpty) {
            return TranscriptionResult(
              success: true,
              noSpeech: true,
              language: detectedLang,
            );
          }
          return TranscriptionResult(
            success: true,
            text: text,
            language: detectedLang,
          );
        }
      }
      return TranscriptionResult(
        success: false,
        errorMessage: 'Server returned HTTP ${response.statusCode}: ${response.body}',
      );
    } catch (e) {
      print('VoiceService Transcription Error: $e');
      return TranscriptionResult(
        success: false,
        isServerUnreachable: true,
        errorMessage: e.toString(),
      );
    } finally {
      // Clean up temporary local file immediately
      if (await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }
    }
  }

  /// Cancel and delete audio without transcribing
  Future<void> cancelRecording() async {
    _isRecording = false;
    final path = await _audioRecorder.stop();
    if (path != null) {
      final file = File(path);
      if (await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }
    }
  }
}
