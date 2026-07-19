import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';
import 'package:loveling/services/media_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final LovelingState _state = LovelingState();
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isRecording = false;
  String? _recordingPath;
  DateTime? _recordingStartTime;
  Timer? _recordingTimer;
  int _recordDurationSeconds = 0;

  bool _showDrawingPad = false;
  final List<Offset?> _drawingPoints = [];

  // For Miss U romantic floating particles
  final List<_ChatParticle> _particles = [];
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..addListener(() {
        if (mounted) {
          setState(() {
            _particles.removeWhere((p) => p.isDead);
            for (var p in _particles) {
              p.update();
            }
          });
        }
      });
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _recordingTimer?.cancel();
    _particleController.dispose();
    super.dispose();
  }

  // Pick camera or gallery for ShareNow
  void _sendInstantMedia({required bool isVideo}) async {
    final path = isVideo
        ? await MediaService().pickVideo(source: ImageSource.camera)
        : await MediaService().pickImage(source: ImageSource.camera);

    if (path != null) {
      // Add as post
      _state.addPost(
        isVideo ? '📹 Mengirim Video Note instan!' : '📸 Mengirim Snap Foto instan!',
        mediaPath: path,
        isVideo: isVideo,
      );
      _scrollToBottom();
    }
  }

  // Voice Recording functions
  Future<void> _startVoiceRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        final path = '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        
        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
        );

        setState(() {
          _isRecording = true;
          _recordingPath = path;
          _recordDurationSeconds = 0;
          _recordingStartTime = DateTime.now();
        });

        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            _recordDurationSeconds++;
          });
        });
      }
    } catch (e) {
      debugPrint("Voice recording error: $e");
    }
  }

  Future<void> _stopVoiceRecording({required bool mustSend}) async {
    try {
      _recordingTimer?.cancel();
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
      });

      if (mustSend && path != null) {
        _state.addPost(
          '🎙 Voice Note (${_recordDurationSeconds}s)',
          audioPath: path,
        );
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint("Voice recording stop error: $e");
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0, // scrolling to top of ListView.builder if reverse: true
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final role = _state.currentRole;
        final primaryColor = LovelingColors.getPrimary(role);
        final cardBg = LovelingColors.getCardBg(role);
        final border = LovelingColors.getBorder(role);
        final textPrimary = LovelingColors.getTextPrimary(role);
        final textMuted = LovelingColors.getTextMuted(role);
        final isPartnerHorny = _state.partnerMood.toLowerCase() == 'horny';

        final posts = _state.posts;

        return Scaffold(
          appBar: _buildHeaderBar(primaryColor, cardBg, border, textPrimary, textMuted),
          body: Stack(
            children: [
              // Background Gradient
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        primaryColor.withOpacity(0.02),
                        primaryColor.withOpacity(0.06),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),

              // Floating Particles Overlay (Kangen & Intimate mode effects)
              Positioned.fill(
                child: IgnorePointer(
                  child: _buildHornyConfetti(),
                ),
              ),

              // Chat Messages Stream
              Column(
                children: [
                  // Nudge Status Warnings (e.g. low battery nudges)
                  _buildSweetNudges(primaryColor, cardBg, border, textPrimary),

                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      reverse: true, // Show newest at the bottom
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return _buildChatBubble(post, primaryColor, cardBg, border, textPrimary, textMuted);
                      },
                    ),
                  ),

                  // Bottom Input Section
                  _buildBottomInputBar(primaryColor, cardBg, border, textPrimary),
                ],
              ),

              // Drawing pad overlay
              if (_showDrawingPad) _buildDrawingPadOverlay(primaryColor, cardBg, border),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildHeaderBar(
    Color primaryColor,
    Color cardBg,
    Color border,
    Color textPrimary,
    Color textMuted,
  ) {
    final partnerName = _state.partnerName;
    final partnerBattery = _state.currentRole == 'ryo' ? _state.nailaBattery : _state.ryoBattery;
    final partnerCharging = _state.currentRole == 'ryo' ? _state.nailaCharging : _state.ryoCharging;
    final partnerLoc = _state.currentRole == 'ryo' ? _state.nailaLocation : _state.ryoLocation;
    final partnerMood = _state.partnerMood;

    return AppBar(
      backgroundColor: cardBg,
      elevation: 0,
      shape: Border(bottom: BorderSide(color: border, width: 1.5)),
      titleSpacing: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: primaryColor.withOpacity(0.1),
          child: Text(partnerName == 'Ryo' ? '👨‍💻' : '👩‍🎨'),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                partnerName,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  partnerMood,
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: primaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '$partnerLoc • $partnerBattery% Baterai',
            style: TextStyle(fontSize: 10, color: textMuted),
          ),
        ],
      ),
      actions: [
        // Miss U Action Button
        IconButton(
          icon: const Icon(Icons.favorite, color: Colors.redAccent),
          onPressed: () {
            _state.sendMissU();
            _triggerMissUParticles();
          },
          tooltip: 'Kirim Kangen',
        ),
        // Switch Dev Role (useful for development testing)
        IconButton(
          icon: const Icon(Icons.swap_horiz),
          onPressed: () {
            _state.devToggleRole();
          },
          tooltip: 'Ganti Peran (Dev)',
        ),
      ],
    );
  }

  Widget _buildSweetNudges(Color primaryColor, Color cardBg, Color border, Color textPrimary) {
    final partnerBattery = _state.currentRole == 'ryo' ? _state.nailaBattery : _state.ryoBattery;
    if (partnerBattery <= 20) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.shade200, width: 1),
        ),
        child: Row(
          children: [
            const Icon(Icons.battery_alert, color: Colors.red, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Baterai ${_state.partnerName} lemah ($partnerBattery%)! Hubungi dia segera 🔌⚡',
                style: TextStyle(fontSize: 11, color: Colors.red.shade800, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildChatBubble(
    LdrPost post,
    Color primaryColor,
    Color cardBg,
    Color border,
    Color textPrimary,
    Color textMuted,
  ) {
    final isMe = post.senderName == _state.myName;
    final bubbleColor = isMe ? primaryColor : Colors.white;
    final textColor = isMe ? Colors.white : textPrimary;
    final align = isMe ? Alignment.centerRight : Alignment.centerLeft;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      alignment: align,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Bubble content container
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(0),
                bottomRight: isMe ? const Radius.circular(0) : const Radius.circular(16),
              ),
              border: isMe ? null : Border.all(color: border, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Render Media (Image/Video note circular)
                if (post.mediaPath != null) _buildBubbleMedia(post),

                // Render Audio Player (Voice note)
                if (post.audioPath != null) _buildBubbleAudio(post, isMe),

                // Text Content
                if (post.content.isNotEmpty)
                  Text(
                    post.content,
                    style: TextStyle(color: textColor, fontSize: 13, height: 1.3),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          // Timestamp
          Text(
            '${post.timestamp.hour.toString().padLeft(2, '0')}:${post.timestamp.minute.toString().padLeft(2, '0')}',
            style: TextStyle(fontSize: 9, color: textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildBubbleMedia(LdrPost post) {
    final mediaFile = File(post.mediaPath!);
    final isVideo = post.isVideo;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.black12,
        shape: isVideo ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isVideo ? null : BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Image / Video mock thumbnail
          mediaFile.existsSync()
              ? Image.file(mediaFile, fit: BoxFit.cover, width: double.infinity, height: double.infinity)
              : Container(
                  color: Colors.grey.shade300,
                  child: Icon(isVideo ? Icons.videocam : Icons.image, color: Colors.white, size: 30),
                ),
          // Save option button overlay
          Positioned(
            bottom: 4,
            right: 4,
            child: CircleAvatar(
              radius: 12,
              backgroundColor: Colors.black54,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.download, size: 12, color: Colors.white),
                onPressed: () async {
                  final savedPath = await MediaService().saveFileToDevice(
                    post.mediaPath!,
                    isVideo ? 'video' : 'photo',
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          savedPath != null
                              ? 'Tersimpan ke folder Downloads! 💾'
                              : 'Gagal menyimpan file',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
              ),
            ),
          ),
          if (isVideo)
            const CircleAvatar(
              radius: 18,
              backgroundColor: Colors.black45,
              child: Icon(Icons.play_arrow, color: Colors.white, size: 18),
            ),
        ],
      ),
    );
  }

  Widget _buildBubbleAudio(LdrPost post, bool isMe) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              Icons.play_circle_fill,
              color: isMe ? Colors.white : Colors.blue,
              size: 28,
            ),
            onPressed: () async {
              try {
                await _audioPlayer.play(DeviceFileSource(post.audioPath!));
              } catch (e) {
                debugPrint("Play voice note error: $e");
              }
            },
          ),
          Text(
            'Putar Suara 🎙',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isMe ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInputBar(Color primaryColor, Color cardBg, Color border, Color textPrimary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border(top: BorderSide(color: border, width: 1.5)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // ShareNow instant camera photo button
            IconButton(
              icon: Icon(Icons.camera_alt, color: primaryColor),
              onPressed: () => _sendInstantMedia(isVideo: false),
              tooltip: 'Kirim Foto Instan (ShareNow)',
            ),

            // Video Note camera button
            IconButton(
              icon: Icon(Icons.videocam, color: primaryColor),
              onPressed: () => _sendInstantMedia(isVideo: true),
              tooltip: 'Kirim Video Note (WhatsApp Style)',
            ),

            // Canvas drawing pad button
            IconButton(
              icon: Icon(Icons.brush, color: primaryColor),
              onPressed: () {
                setState(() {
                  _showDrawingPad = !_showDrawingPad;
                  _drawingPoints.clear();
                });
              },
              tooltip: 'Menggambar Bersama',
            ),

            // Text Input Field
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  controller: _msgController,
                  maxLines: null,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                  decoration: const InputDecoration(
                    hintText: 'Ketik pesan...',
                    hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 6),

            // Voice Recording / Send Button
            GestureDetector(
              onLongPress: () {
                _startVoiceRecording();
              },
              onLongPressEnd: (details) {
                _stopVoiceRecording(mustSend: true);
              },
              child: FloatingActionButton.small(
                onPressed: () {
                  if (_msgController.text.trim().isNotEmpty) {
                    _state.addPost(_msgController.text.trim());
                    _msgController.clear();
                    _scrollToBottom();
                  }
                },
                backgroundColor: _isRecording ? Colors.red : primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                child: Icon(
                  _isRecording
                      ? Icons.mic_none
                      : (_msgController.text.isEmpty ? Icons.mic : Icons.send),
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawingPadOverlay(Color primaryColor, Color cardBg, Color border) {
    return Positioned(
      bottom: 60,
      left: 16,
      right: 16,
      child: Container(
        height: 220,
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: border, width: 2),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Menggambar Bersama 🎨', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.clear, size: 16),
                        onPressed: () {
                          setState(() {
                            _drawingPoints.clear();
                          });
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.send, size: 16, color: Colors.green),
                        onPressed: () {
                          _state.addPost('🎨 Mengirim gambar coretan kanvas bersama!');
                          setState(() {
                            _showDrawingPad = false;
                          });
                          _scrollToBottom();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 16, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _showDrawingPad = false;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: GestureDetector(
                onPanUpdate: (details) {
                  RenderBox renderBox = context.findRenderObject() as RenderBox;
                  setState(() {
                    _drawingPoints.add(renderBox.globalToLocal(details.globalPosition));
                  });
                },
                onPanEnd: (details) {
                  _drawingPoints.add(null);
                },
                child: CustomPaint(
                  painter: _CanvasPainter(_drawingPoints, primaryColor),
                  size: Size.infinite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHornyConfetti() {
    final isPartnerHorny = _state.partnerMood.toLowerCase() == 'horny';
    return Container(
      color: isPartnerHorny ? Colors.pink.withOpacity(0.04) : Colors.transparent,
      child: CustomPaint(
        painter: _ChatParticlePainter(_particles),
        size: Size.infinite,
      ),
    );
  }

  void _triggerMissUParticles() {
    final random = math.Random();
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final emojis = ['💖', '💝', '❤', '💋', '😘', '💕', '💘'];
    for (int i = 0; i < 18; i++) {
      final emoji = emojis[random.nextInt(emojis.length)];
      _particles.add(_ChatParticle(
        x: screenWidth / 2 + (random.nextDouble() - 0.5) * 160,
        y: screenHeight - 140,
        vx: (random.nextDouble() - 0.5) * 5.0,
        vy: -5.0 - random.nextDouble() * 7.0,
        emoji: emoji,
        size: 18.0 + random.nextDouble() * 24.0,
      ));
    }

    _particleController.forward(from: 0.0);
  }
}

class _ChatParticle {
  double x;
  double y;
  double vx;
  double vy;
  String emoji;
  double size;
  double opacity = 1.0;
  int age = 0;
  final int maxAge = 90;

  _ChatParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.emoji,
    required this.size,
  });

  bool get isDead => age >= maxAge;

  void update() {
    x += vx;
    y += vy;
    age++;
    opacity = (1.0 - (age.toDouble() / maxAge)).clamp(0.0, 1.0);
  }
}

class _ChatParticlePainter extends CustomPainter {
  final List<_ChatParticle> particles;
  _ChatParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (var p in particles) {
      textPainter.text = TextSpan(
        text: p.emoji,
        style: TextStyle(
          fontSize: p.size,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(p.x - textPainter.width / 2, p.y - textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _CanvasPainter extends CustomPainter {
  final List<Offset?> points;
  final Color color;
  _CanvasPainter(this.points, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
