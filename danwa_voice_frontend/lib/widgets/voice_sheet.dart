import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/chat_message.dart';
import '../services/api_service.dart';
import '../services/voice_service.dart';
import 'result_card.dart';

class VoiceSheet extends StatefulWidget {
  const VoiceSheet({super.key});

  @override
  State<VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends State<VoiceSheet> {
  final _api = ApiService();
  final _voice = VoiceService();
  final _textController = TextEditingController();
  final _scroll = ScrollController();

  final List<ChatMessage> _messages = [
    ChatMessage(text: 'Hi! Tap the mic and ask me anything, like "find nearby restaurants".', isUser: false),
  ];
  bool _voiceReady = false;
  bool _listening = false;
  bool _loading = false;
  String _liveText = '';

  @override
  void initState() {
    super.initState();
    _voice.init().then((ok) => setState(() => _voiceReady = ok));
  }

  @override
  void dispose() {
    _voice.stopListening();
    _voice.stopSpeaking();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _toggleMic() async {
    if (!_voiceReady) return;
    if (_listening) {
      await _voice.stopListening();
      setState(() => _listening = false);
      return;
    }
    await _voice.stopSpeaking();
    setState(() {
      _listening = true;
      _liveText = '';
    });
    await _voice.startListening((text, isFinal) {
      setState(() => _liveText = text);
      if (isFinal && text.isNotEmpty) {
        setState(() => _listening = false);
        _send(text);
      }
    });
  }

  Future<void> _send(String text) async {
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _liveText = '';
      _loading = true;
    });
    _scrollDown();

    final reply = await _api.sendMessage(text);

    setState(() {
      _messages.add(reply);
      _loading = false;
    });
    _scrollDown();
    _voice.speak(reply.text);
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent + 200,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Danwa Assistant', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _messages.length + (_loading ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == _messages.length) {
                    return const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Thinking...', style: TextStyle(color: Colors.grey)),
                    );
                  }
                  return _bubble(_messages[i]);
                },
              ),
            ),
            if (_listening)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(_liveText.isEmpty ? 'Listening...' : _liveText,
                    style: const TextStyle(color: AppColors.purple, fontStyle: FontStyle.italic)),
              ),
            _inputBar(),
          ],
        ),
      ),
    );
  }

  Widget _bubble(ChatMessage m) {
    return Column(
      crossAxisAlignment: m.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(12),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            color: m.isUser ? AppColors.green : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(m.text, style: TextStyle(color: m.isUser ? Colors.white : Colors.black87)),
        ),
        if (m.cards.isNotEmpty)
          SizedBox(
            height: 110,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: m.cards.map((c) => ResultCard(data: c)).toList(),
            ),
          ),
      ],
    );
  }

  Widget _inputBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: InputDecoration(
                hintText: 'Or type here...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
              ),
              onSubmitted: (t) {
                if (t.trim().isEmpty) return;
                _textController.clear();
                _send(t.trim());
              },
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _toggleMic,
            child: CircleAvatar(
              radius: 26,
              backgroundColor: _listening ? AppColors.purple : AppColors.green,
              child: Icon(_listening ? Icons.stop : Icons.mic, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}