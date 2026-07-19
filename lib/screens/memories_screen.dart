import 'dart:async' as async_timer;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> with TickerProviderStateMixin {
  final LovelingState _state = LovelingState();

  // Track playing states for mock audio players
  final Map<String, bool> _playingStates = {};
  final Map<String, double> _playProgress = {};
  
  // Track playing states for mock video players
  final Map<String, bool> _videoPlayingStates = {};

  // Cute particles animation state
  final List<_CuteEmojiParticle> _particles = [];
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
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
    _particleController.dispose();
    super.dispose();
  }

  void _triggerCuteBurst(double startX, double startY) {
    final cuteEmojis = ['🧸', '🐱', '🌸', '✨', '💖', '🍡', '🍦', '🍩', '🐰', '🐼', '🐣', '🎈', '🍬'];
    final math.Random rand = math.Random();
    
    for (int i = 0; i < 15; i++) {
      final emoji = cuteEmojis[rand.nextInt(cuteEmojis.length)];
      final angle = rand.nextDouble() * 2 * math.pi;
      final speed = 2.0 + rand.nextDouble() * 5.0;
      
      _particles.add(_CuteEmojiParticle(
        x: startX,
        y: startY,
        speedX: math.cos(angle) * speed,
        speedY: math.sin(angle) * speed - 3.0, // upward bias
        scale: 0.7 + rand.nextDouble() * 0.7,
        emoji: emoji,
        rotationSpeed: (rand.nextDouble() - 0.5) * 0.25,
      ));
    }
    _particleController.forward(from: 0.0);
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit yang lalu';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} jam yang lalu';
    } else {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year} • ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
  }

  void _simulateAudioPlayback(String postId) {
    if (_playingStates[postId] == true) {
      setState(() {
        _playingStates[postId] = false;
      });
    } else {
      setState(() {
        _playingStates[postId] = true;
        if (_playProgress[postId] == null || _playProgress[postId]! >= 1.0) {
          _playProgress[postId] = 0.0;
        }
      });

      async_timer.Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (!mounted || _playingStates[postId] != true) {
          timer.cancel();
          return;
        }

        setState(() {
          double current = _playProgress[postId] ?? 0.0;
          current += 0.05;
          if (current >= 1.0) {
            current = 1.0;
            _playingStates[postId] = false;
            timer.cancel();
          }
          _playProgress[postId] = current;
        });
      });
    }
  }

  void _tryUnlockPost(LdrPost post, Offset globalTapPosition) {
    // Validate unlock conditions
    bool isConditionMet = true;
    String errorMessage = '';

    if (post.unlockConditionType == 'mood' && post.unlockConditionValue != null) {
      final requiredMood = post.unlockConditionValue!;
      final currentMood = _state.myMood; // current user mood opening the app
      if (currentMood.toLowerCase() != requiredMood.toLowerCase()) {
        isConditionMet = false;
        final emoji = LovelingState.availableMoods.firstWhere(
          (m) => m['name'] == requiredMood,
          orElse: () => {'emoji': '😢'},
        )['emoji'];
        errorMessage = 'Ssst! Surat ini hanya boleh dibuka saat mood kamu sedang "$requiredMood" $emoji.\n\nMood kamu saat ini adalah "$currentMood". Coba perbarui mood kamu terlebih dahulu ya!';
      }
    } else if (post.unlockConditionType == 'time' && post.unlockConditionValue != null) {
      // Compare simple date 'day-month-year'
      try {
        final parts = post.unlockConditionValue!.split('-');
        if (parts.length == 3) {
          final reqDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          if (today.isBefore(reqDate)) {
            isConditionMet = false;
            errorMessage = 'Sabar ya cinta! Surat ini baru boleh dibuka setelah tanggal ${post.unlockConditionValue}.\n\nTetap semangat menjalani LDR hari ini! ❤';
          }
        }
      } catch (_) {}
    } else if (post.unlockConditionType == 'location' && post.unlockConditionValue != null) {
      final requiredLoc = post.unlockConditionValue!;
      final currentLoc = _state.myLocation;
      if (currentLoc.toLowerCase() != requiredLoc.toLowerCase()) {
        isConditionMet = false;
        errorMessage = 'Surat ini hanya boleh dibuka saat kamu berada di $requiredLoc 🏙.\n\nSaat ini kamu berada di $currentLoc. Cepat pulang/bertemu ya, ada rindu yang menunggu! 🥺';
      }
    }

    if (!isConditionMet) {
      // Show error overlay dialog
      showDialog(
        context: context,
        builder: (context) {
          final roleColor = LovelingColors.getPrimary(_state.currentRole);
          return AlertDialog(
            backgroundColor: LovelingColors.getCardBg(_state.currentRole),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: const Row(
              children: [
                Icon(Icons.lock_outline, color: Colors.redAccent, size: 28),
                SizedBox(width: 10),
                Text('Masih Terkunci! 🔒', style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
            content: Text(errorMessage),
            actions: [
              TextButton(
                style: TextButton.styleFrom(foregroundColor: roleColor),
                onPressed: () => Navigator.pop(context),
                child: const Text('Mengerti', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      );
      return;
    }

    // Condition met: Prompt confirmation
    showDialog(
      context: context,
      builder: (context) {
        final roleColor = LovelingColors.getPrimary(_state.currentRole);

        return AlertDialog(
          backgroundColor: LovelingColors.getCardBg(_state.currentRole),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              Icon(Icons.lock_open, color: roleColor),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Buka Surat Cinta',
                  style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ],
          ),
          content: Text(
            post.unlockPrompt != null && post.unlockPrompt!.isNotEmpty
                ? 'Syarat terpenuhi: "${post.unlockPrompt}". Apakah Anda yakin ingin membukanya sekarang?'
                : 'Apakah Anda yakin ingin membuka surat ini sekarang? 😊',
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.grey),
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: roleColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                _state.unlockPost(post.id);
                Navigator.pop(context);
                
                // Trigger burst animation
                _triggerCuteBurst(globalTapPosition.dx, globalTapPosition.dy - 100);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Surat cinta berhasil dibuka! ❤'),
                    backgroundColor: roleColor,
                  ),
                );
              },
              child: const Text('Buka Surat', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _triggerReply(LdrPost post) {
    _state.setReplyingToPost(post);
    // Switch to Send screen tab (Index 1)
    _state.setselectedTabIndex(1);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Membalas pesan ${post.senderName}... Silakan tulis balasan Anda.'),
        backgroundColor: LovelingColors.getPrimary(_state.currentRole),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final posts = _state.posts;
        final currentRole = _state.currentRole;
        final textPrimaryColor = LovelingColors.getTextPrimary(currentRole);
        final textMutedColor = LovelingColors.getTextMuted(currentRole);

        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Jurnal Cinta',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 32,
                      color: textPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kumpulan foto, video, suara, dan pesan manis perjalanan cinta Ryo & Naila.',
                    style: TextStyle(fontSize: 14, color: textMutedColor),
                  ),
                  const SizedBox(height: 24),

                  if (posts.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 80.0),
                        child: Column(
                          children: [
                            Icon(Icons.auto_stories_outlined, size: 64, color: textMutedColor.withOpacity(0.4)),
                            const SizedBox(height: 16),
                            Text(
                              'Jurnal masih kosong.\nMulai kirim pesan kejutan pertama Anda!',
                              style: TextStyle(color: textMutedColor, fontSize: 14),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: posts.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 24),
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return _BouncyCard(
                          onTap: () {},
                          onTapDown: (details) {
                            _triggerCuteBurst(details.globalPosition.dx, details.globalPosition.dy - 100);
                          },
                          child: _buildPostCard(post),
                        );
                      },
                    ),
                ],
              ),
            ),
            
            // Emoji Bursts Layer
            if (_particles.isNotEmpty)
              IgnorePointer(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _CuteParticlePainter(_particles),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildPostCard(LdrPost post) {
    final senderName = post.senderName;
    final isRyo = senderName.toLowerCase() == 'ryo';
    
    // Asymmetric color theme mapping based on post sender
    final senderPrimary = LovelingColors.getPrimary(isRyo ? 'ryo' : 'naila');
    final senderBg = LovelingColors.getBackground(isRyo ? 'ryo' : 'naila');
    final senderBorder = LovelingColors.getBorder(isRyo ? 'ryo' : 'naila');
    final senderText = LovelingColors.getTextPrimary(isRyo ? 'ryo' : 'naila');
    final senderTextMuted = LovelingColors.getTextMuted(isRyo ? 'ryo' : 'naila');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: senderBorder, width: 2),
        boxShadow: [
          BoxShadow(
            color: senderPrimary.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Sender icon + timestamp + role badge
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: senderPrimary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isRyo ? '👦 Ryo' : '👧 Naila',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: senderPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  _formatDateTime(post.timestamp),
                  style: TextStyle(fontSize: 11, color: senderTextMuted),
                ),
              ],
            ),
          ),
          const Divider(height: 24, thickness: 1, color: Colors.black12),

          // Main body content padding
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Replying to another post quote box
                if (post.repliedPostId != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: LovelingColors.getBackground(post.repliedPostSender ?? '').withOpacity(0.5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: LovelingColors.getBorder(post.repliedPostSender ?? '').withOpacity(0.6),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Membalas ${post.repliedPostSender}:',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: LovelingColors.getPrimary(post.repliedPostSender ?? ''),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          post.repliedPostContent ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            color: LovelingColors.getTextPrimary(post.repliedPostSender ?? '').withOpacity(0.8),
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],

                // Content logic: Locked vs Unlocked
                if (post.isLocked) ...[
                  // Locked Layout card
                  Builder(
                    builder: (context) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: senderBg.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: senderBorder.withOpacity(0.8)),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.lock, color: senderPrimary, size: 40),
                            const SizedBox(height: 12),
                            Text(
                              'Surat Cinta Tertutup',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: senderText),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Syarat: "${post.unlockPrompt ?? 'Momen Spesifik'}"',
                              style: TextStyle(fontSize: 12, color: senderPrimary, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: senderPrimary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                              ),
                              onPressed: () {
                                final box = context.findRenderObject() as RenderBox?;
                                final pos = box?.localToGlobal(Offset.zero) ?? Offset.zero;
                                _tryUnlockPost(post, pos);
                              },
                              icon: const Icon(Icons.lock_open, size: 16),
                              label: const Text('Buka Surat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            ),
                          ],
                        ),
                      );
                    }
                  )
                ] else ...[
                  // Text Content
                  Text(
                    post.content,
                    style: TextStyle(fontSize: 15, height: 1.5, color: senderText),
                  ),
                  
                  // Media Pen: Video vs Photo
                  if (post.mediaPath != null) ...[
                    const SizedBox(height: 16),
                    if (post.isVideo || post.mediaPath!.startsWith('simulated_video_')) ...[
                      // Video Mock player view
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _videoPlayingStates[post.id] = !(_videoPlayingStates[post.id] ?? false);
                          });
                          if (_videoPlayingStates[post.id] == true) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Memutar video simulasi... 🎥❤'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: senderBorder),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Visual mockup background
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _videoPlayingStates[post.id] == true ? Icons.pause_circle_outline : Icons.play_circle_outline,
                                      color: Colors.white,
                                      size: 56,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _videoPlayingStates[post.id] == true ? 'VIDEO MEMUTAR' : 'SIMULASI VIDEO',
                                      style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
                                    ),
                                    Text(
                                      'Mode stiker: ${post.mediaPath!.split('_').last.toUpperCase()}',
                                      style: TextStyle(color: senderPrimary.withOpacity(0.8), fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                              // Watermark / Timer overlay
                              Positioned(
                                bottom: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                                  child: const Text('00:05', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      // Photo display layout
                      Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          color: senderBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: senderBorder),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.auto_awesome, color: senderPrimary, size: 40),
                              const SizedBox(height: 8),
                              Text(
                                'SIMULASI FOTO LOVELING',
                                style: TextStyle(color: senderText.withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Stiker: ${post.mediaPath!.split('_').last.toUpperCase()}',
                                style: TextStyle(color: senderPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],

                  // Audio/Voice Note view player
                  if (post.audioPath != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: senderBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: senderBorder),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              _playingStates[post.id] == true ? Icons.pause_circle_filled : Icons.play_circle_filled,
                              color: senderPrimary,
                              size: 38,
                            ),
                            onPressed: () => _simulateAudioPlayback(post.id),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'VN dari $senderName',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: senderText),
                                ),
                                const SizedBox(height: 4),
                                LinearProgressIndicator(
                                  value: _playProgress[post.id] ?? 0.0,
                                  backgroundColor: senderBorder,
                                  valueColor: AlwaysStoppedAnimation<Color>(senderPrimary),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _playingStates[post.id] == true ? 'Memutar...' : '0:12',
                            style: TextStyle(fontSize: 11, color: senderTextMuted),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Visual Action Row: Balas (Reply) button
                  const Divider(height: 28, thickness: 1, color: Colors.black12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: senderPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _triggerReply(post),
                      icon: const Icon(Icons.reply, size: 16),
                      label: const Text('Balas pesan ini', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// scale scale animated bounce helper
class _BouncyCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final Function(TapDownDetails) onTapDown;

  const _BouncyCard({
    required this.child,
    required this.onTap,
    required this.onTapDown,
  });

  @override
  State<_BouncyCard> createState() => _BouncyCardState();
}

class _BouncyCardState extends State<_BouncyCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.96,
      upperBound: 1.0,
    );
    _scaleAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.value = 1.0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (details) {
        _controller.reverse();
        widget.onTapDown(details);
      },
      onTapUp: (_) {
        _controller.forward();
        widget.onTap();
      },
      onTapCancel: () {
        _controller.forward();
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}

// Cute emoji particle
class _CuteEmojiParticle {
  double x;
  double y;
  double speedX;
  double speedY;
  double scale;
  double opacity;
  final String emoji;
  double rotation;
  double rotationSpeed;

  _CuteEmojiParticle({
    required this.x,
    required this.y,
    required this.speedX,
    required this.speedY,
    required this.scale,
    required this.emoji,
    this.opacity = 1.0,
    this.rotation = 0.0,
    required this.rotationSpeed,
  });

  void update() {
    x += speedX;
    y += speedY;
    speedY += 0.15; // soft gravity pulling them down
    opacity -= 0.015; // slow drift fadeout
    rotation += rotationSpeed;
  }

  bool get isDead => opacity <= 0.0;
}

class _CuteParticlePainter extends CustomPainter {
  final List<_CuteEmojiParticle> particles;

  _CuteParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (var p in particles) {
      if (p.isDead) continue;
      
      final textPainter = TextPainter(
        text: TextSpan(
          text: p.emoji,
          style: TextStyle(
            fontSize: 24 * p.scale,
            color: Colors.white.withOpacity(p.opacity.clamp(0.0, 1.0)),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rotation);
      
      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
