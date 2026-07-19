import 'package:flutter/material.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';

class SpicyChatScreen extends StatefulWidget {
  const SpicyChatScreen({super.key});

  @override
  State<SpicyChatScreen> createState() => _SpicyChatScreenState();
}

class _SpicyChatScreenState extends State<SpicyChatScreen> with TickerProviderStateMixin {
  final LovelingState _state = LovelingState();
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _pulseController;

  final List<String> _quickReactions = ['🥵 Hot!', '😈 More!', '🔥 Damn!', '💦 OMG!', '🫦 Yes!', '😏 Hmm...'];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    _state.addSpicyMessage(text);
    _msgController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final messages = _state.spicyMessages;

        return Scaffold(
          backgroundColor: LovelingColors.intimateBg,
          appBar: AppBar(
            backgroundColor: LovelingColors.intimateCard,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: LovelingColors.intimateText, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: LovelingColors.intimatePrimary.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Text('🫦', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spicy Chat 🔥',
                      style: const TextStyle(color: LovelingColors.intimateText, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      '${_state.partnerName} sedang online...',
                      style: TextStyle(color: LovelingColors.intimateAccent, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline, color: LovelingColors.intimateMuted, size: 20),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: LovelingColors.intimateCard,
                      title: const Text('Hapus Semua Chat?', style: TextStyle(color: LovelingColors.intimateText)),
                      content: const Text('Semua pesan akan dihapus permanen.', style: TextStyle(color: LovelingColors.intimateMuted)),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                        TextButton(
                          onPressed: () { Navigator.pop(ctx); },
                          child: const Text('Hapus', style: TextStyle(color: Colors.redAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // Messages
              Expanded(
                child: messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, _) {
                                return Transform.scale(
                                  scale: 1.0 + _pulseController.value * 0.1,
                                  child: const Text('🔥', style: TextStyle(fontSize: 64)),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Ruang obrolan privat kalian',
                              style: TextStyle(color: LovelingColors.intimateText, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Semua pesan aman dan terenkripsi',
                              style: TextStyle(color: LovelingColors.intimateMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[index];
                          final isMe = msg.senderName == _state.myName;
                          return _buildChatBubble(msg, isMe);
                        },
                      ),
              ),

              // Quick reactions
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _quickReactions.map((r) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          _state.addSpicyMessage(r);
                          _scrollToBottom();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: LovelingColors.intimateCard,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: LovelingColors.intimateBorder),
                          ),
                          child: Text(r, style: const TextStyle(fontSize: 12, color: LovelingColors.intimateText)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),

              // Input bar
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
                decoration: BoxDecoration(
                  color: LovelingColors.intimateCard,
                  border: Border(top: BorderSide(color: LovelingColors.intimateBorder)),
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      // Camera button
                      GestureDetector(
                        onTap: () {
                          _state.addSpicyMessage('📸 Mengirim Spicy Snap...', autoDeleteSeconds: 10);
                          _scrollToBottom();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: LovelingColors.intimatePrimary.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt, color: LovelingColors.intimateAccent, size: 20),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Text input
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: LovelingColors.intimateBg,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: LovelingColors.intimateBorder),
                          ),
                          child: TextField(
                            controller: _msgController,
                            style: const TextStyle(color: LovelingColors.intimateText, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Bisikkan sesuatu... 🤫',
                              hintStyle: TextStyle(color: LovelingColors.intimateMuted.withOpacity(0.5)),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Send button
                      GestureDetector(
                        onTap: _sendMessage,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LovelingColors.fireGradient,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: LovelingColors.intimatePrimary.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4)),
                            ],
                          ),
                          child: const Icon(Icons.send, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChatBubble(NaughtyMessage msg, bool isMe) {
    final hasTimer = msg.autoDeleteSeconds != null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: isMe
                ? const LinearGradient(colors: [Color(0xFF831843), Color(0xFF9F1239)])
                : null,
            color: isMe ? null : LovelingColors.intimateCard,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(isMe ? 20 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 20),
            ),
            border: isMe ? null : Border.all(color: LovelingColors.intimateBorder),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isMe)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(msg.senderName, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: LovelingColors.intimateAccent)),
                ),
              Text(
                msg.content,
                style: TextStyle(
                  color: isMe ? Colors.white : LovelingColors.intimateText,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasTimer) ...[
                    Icon(Icons.timer, color: Colors.amber.withOpacity(0.7), size: 12),
                    const SizedBox(width: 3),
                    Text('${msg.autoDeleteSeconds}s', style: TextStyle(fontSize: 9, color: Colors.amber.withOpacity(0.7))),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 9, color: isMe ? Colors.white70 : LovelingColors.intimateMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
