import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  Future<bool> init() async {
    final ok = await _stt.initialize();
    await _tts.setLanguage('en-IN');
    await _tts.setSpeechRate(0.5);
    return ok;
  }

  bool get isListening => _stt.isListening;

  Future<void> startListening(void Function(String text, bool isFinal) onResult) async {
    await _stt.listen(
      onResult: (r) => onResult(r.recognizedWords, r.finalResult),
      localeId: 'en_IN',
    );
  }

  Future<void> stopListening() => _stt.stop();
  Future<void> speak(String text) => _tts.speak(text);
  Future<void> stopSpeaking() => _tts.stop();
}