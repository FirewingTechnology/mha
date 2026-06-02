import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class _Msg {
  final String text;
  final bool isMe;
  final String time;
  const _Msg({required this.text, required this.isMe, required this.time});
}

class ChatWithPsychiatristScreen extends StatefulWidget {
  final String psychiatristName;
  final String specialty;
  final String psychiatristImage;
  final String? psychiatristId;
  final String? roomId;

  const ChatWithPsychiatristScreen({
    super.key,
    required this.psychiatristName,
    required this.specialty,
    required this.psychiatristImage,
    this.psychiatristId,
    this.roomId,
  });

  @override
  State<ChatWithPsychiatristScreen> createState() =>
      _ChatWithPsychiatristScreenState();
}

class _ChatWithPsychiatristScreenState
    extends State<ChatWithPsychiatristScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();

  static const _primary = Color(0xFFFF6B35);
  static const _bg = Color(0xFFF7F8FC);
  static const _textDark = Color(0xFF1A2340);
  static const _textMid = Color(0xFF5A6B7A);

  final List<_Msg> _messages = [
    const _Msg(text: 'Hello! I\'m Dr. Aryan Sharma. How are you feeling today?', isMe: false, time: '10:00 AM'),
    const _Msg(text: 'Hi Doctor, I\'ve been feeling quite anxious lately and having trouble sleeping.', isMe: true, time: '10:02 AM'),
    const _Msg(text: 'I\'m sorry to hear that. How long have you been experiencing this? Any specific triggers?', isMe: false, time: '10:03 AM'),
    const _Msg(text: 'It started about 3 weeks ago after a stressful situation at work. I keep overthinking at night.', isMe: true, time: '10:05 AM'),
    const _Msg(text: 'That\'s quite common. Overthinking and sleep issues often go hand in hand with anxiety. Let me suggest a few breathing exercises that can help.', isMe: false, time: '10:06 AM'),
    const _Msg(text: 'Yes please, that would be really helpful!', isMe: true, time: '10:07 AM'),
    const _Msg(text: 'Great! Try the 4-7-8 breathing: Inhale for 4 seconds, hold for 7, exhale for 8. Do this 3 times before bed. Also, let\'s schedule a proper session this week to discuss further.', isMe: false, time: '10:08 AM'),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final now = TimeOfDay.now();
    setState(() {
      _messages.add(_Msg(
        text: text,
        isMe: true,
        time: '${now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period.name.toUpperCase()}',
      ));
    });
    _ctrl.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => Navigator.pop(context)),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white24,
              child: const Icon(Icons.person_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.psychiatristName, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                Row(
                  children: [
                    Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFF2ECC71), shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    Text('Online · ${widget.specialty}', style: GoogleFonts.inter(fontSize: 10.5, color: Colors.white70)),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.call_rounded), onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Audio call starting...')))),
          IconButton(icon: const Icon(Icons.videocam_rounded), onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Video call starting...')))),
        ],
      ),
      body: Column(
        children: [
          // Date divider
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(children: [
              const Expanded(child: Divider(indent: 16, endIndent: 8)),
              Text('Today', style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
              const Expanded(child: Divider(indent: 8, endIndent: 16)),
            ]),
          ),
          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _messages.length,
              itemBuilder: (_, i) => _bubble(_messages[i]),
            ),
          ),
          // Input bar
          _inputBar(),
        ],
      ),
    );
  }

  Widget _bubble(_Msg m) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: m.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!m.isMe) ...[
            CircleAvatar(radius: 14, backgroundColor: _primary.withValues(alpha: 0.15), child: const Icon(Icons.psychology_rounded, size: 16, color: _primary)),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: m.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: m.isMe ? _primary : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(m.isMe ? 18 : 4),
                      bottomRight: Radius.circular(m.isMe ? 4 : 18),
                    ),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2))],
                  ),
                  child: Text(m.text, style: GoogleFonts.inter(fontSize: 13, color: m.isMe ? Colors.white : _textDark, height: 1.45)),
                ),
                const SizedBox(height: 4),
                Text(m.time, style: GoogleFonts.inter(fontSize: 9.5, color: _textMid)),
              ],
            ),
          ),
          if (m.isMe) const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _inputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, -3))],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.attach_file_rounded, color: Color(0xFF5A6B7A)),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Attachments coming soon'))),
          ),
          Expanded(
            child: TextField(
              controller: _ctrl,
              onSubmitted: (_) => _send(),
              style: GoogleFonts.inter(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Type a message...',
                hintStyle: GoogleFonts.inter(color: _textMid, fontSize: 13),
                filled: true,
                fillColor: const Color(0xFFF7F8FC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
              ),
              maxLines: null,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _send,
            child: Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
