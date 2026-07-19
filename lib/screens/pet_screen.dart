import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> with TickerProviderStateMixin {
  final LovelingState _state = LovelingState();
  late AnimationController _bounceController;
  late AnimationController _pulseController;
  late AnimationController _particleController;
  final List<_PetParticle> _particles = [];
  String? _lastAction;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..addStatusListener((status) { if (status == AnimationStatus.completed) _bounceController.reverse(); });
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
    _particleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 50))
      ..repeat()
      ..addListener(() {
        if (mounted) setState(() {
          _particles.removeWhere((p) => p.isDead);
          for (var p in _particles) p.update();
        });
      });
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  void _triggerAction(String action) {
    setState(() => _lastAction = action);
    _bounceController.forward(from: 0);
    _spawnParticles(action);

    switch (action) {
      case 'feed': _state.feedPet(); break;
      case 'play': _state.playWithPet(); break;
      case 'bath': _state.bathPet(); break;
      case 'nap': _state.napPet(); break;
      case 'love': _state.lovePet(); break;
    }

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _lastAction = null);
    });
  }

  void _spawnParticles(String action) {
    final rand = math.Random();
    final emojis = {
      'feed': ['🍖', '🐟', '🥛', '🍗', '✨'],
      'play': ['🎾', '🧶', '🎣', '⭐', '🎯'],
      'bath': ['🫧', '💧', '🚿', '✨', '🌊'],
      'nap': ['💤', '😴', '⭐', '🌙', '☁️'],
      'love': ['💕', '💖', '💗', '❤️', '😻'],
    };
    final particleEmojis = emojis[action] ?? ['✨'];
    for (int i = 0; i < 12; i++) {
      final angle = -math.pi / 2 + (rand.nextDouble() - 0.5) * 1.2;
      _particles.add(_PetParticle(
        x: 180 + (rand.nextDouble() - 0.5) * 60,
        y: 250,
        speedX: math.cos(angle) * (4 + rand.nextDouble() * 5),
        speedY: math.sin(angle) * (4 + rand.nextDouble() * 5),
        emoji: particleEmojis[rand.nextInt(particleEmojis.length)],
        scale: 0.6 + rand.nextDouble() * 0.6,
      ));
    }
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
        final pet = _state.pet;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: cardBg,
            elevation: 0,
            shape: Border(bottom: BorderSide(color: border, width: 1.5)),
            title: Row(
              children: [
                Text('${pet.name} ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textPrimary)),
                Text(pet.moodEmoji, style: const TextStyle(fontSize: 20)),
                if (pet.outfitEmoji.isNotEmpty) Text(' ${pet.outfitEmoji}', style: const TextStyle(fontSize: 16)),
              ],
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite, color: primaryColor, size: 14),
                    const SizedBox(width: 4),
                    Text('${pet.totalInteractions}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primaryColor)),
                  ],
                ),
              ),
            ],
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // ── Pet Visual ──
                    _buildPetVisual(pet, primaryColor, cardBg, border),
                    const SizedBox(height: 20),

                    // ── Action message ──
                    AnimatedOpacity(
                      opacity: _lastAction != null ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _getActionMessage(_lastAction),
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: primaryColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Stats Bars ──
                    _buildStatsBars(pet, primaryColor, cardBg, border, textPrimary, textMuted),
                    const SizedBox(height: 20),

                    // ── Action Buttons ──
                    _buildActionButtons(primaryColor, cardBg, border, textPrimary),
                    const SizedBox(height: 20),

                    // ── Outfit Selector ──
                    _buildOutfitSelector(pet, primaryColor, cardBg, border, textPrimary, textMuted),
                    const SizedBox(height: 20),

                    // ── Co-parenting Info ──
                    _buildCoParentingCard(pet, primaryColor, cardBg, border, textPrimary, textMuted),
                    const SizedBox(height: 40),
                  ],
                ),
              ),

              // Floating particles
              ..._particles.map((p) => Positioned(
                left: p.x,
                top: p.y,
                child: Opacity(
                  opacity: p.opacity,
                  child: Transform.scale(
                    scale: p.scale,
                    child: Text(p.emoji, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              )),
            ],
          ),
        );
      },
    );
  }

  String _getActionMessage(String? action) {
    switch (action) {
      case 'feed': return '🍖 Nyam nyam! Milo senang dikasih makan!';
      case 'play': return '🎾 Yaaay! Milo berlarian senang!';
      case 'bath': return '🫧 Splashhh! Milo jadi wangi!';
      case 'nap': return '💤 Zzzzz... Milo tidur pulas...';
      case 'love': return '💕 Purrrr... Milo merasakan cinta!';
      default: return '';
    }
  }

  Widget _buildPetVisual(PetState pet, Color primary, Color cardBg, Color border) {
    return AnimatedBuilder(
      animation: Listenable.merge([_bounceController, _pulseController]),
      builder: (context, child) {
        final bounce = _bounceController.isAnimating
            ? math.sin(_bounceController.value * math.pi) * 15
            : 0.0;
        final pulse = 1.0 + (_pulseController.value * 0.03);

        return Container(
          width: double.infinity,
          height: 280,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primary.withOpacity(0.05), primary.withOpacity(0.02)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Glow effect
              Positioned(
                bottom: 30,
                child: Container(
                  width: 120,
                  height: 20,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: primary.withOpacity(0.15),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              // Pet emoji
              Transform.translate(
                offset: Offset(0, -bounce),
                child: Transform.scale(
                  scale: pulse,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        alignment: Alignment.topRight,
                        children: [
                          Text(_getPetEmoji(pet), style: const TextStyle(fontSize: 100)),
                          if (pet.outfitEmoji.isNotEmpty)
                            Positioned(
                              right: -5,
                              top: -5,
                              child: Text(pet.outfitEmoji, style: const TextStyle(fontSize: 32)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pet.name,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primary),
                      ),
                      Text(
                        _getMoodText(pet),
                        style: TextStyle(fontSize: 12, color: primary.withOpacity(0.7)),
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

  String _getPetEmoji(PetState pet) {
    switch (pet.computeMood()) {
      case PetMood.happy: return '😸';
      case PetMood.sleepy: return '😴';
      case PetMood.hungry: return '😿';
      case PetMood.playful: return '😼';
      case PetMood.love: return '😻';
      case PetMood.sad: return '🙀';
    }
  }

  String _getMoodText(PetState pet) {
    switch (pet.computeMood()) {
      case PetMood.happy: return 'Milo sedang senang dan puas';
      case PetMood.sleepy: return 'Milo mengantuk... perlu istirahat';
      case PetMood.hungry: return 'Milo lapar! Kasih makan dong!';
      case PetMood.playful: return 'Milo ingin bermain! 🎾';
      case PetMood.love: return 'Milo penuh cinta! Purrrr...';
      case PetMood.sad: return 'Milo sedang sedih...';
    }
  }

  Widget _buildStatsBars(PetState pet, Color primary, Color cardBg, Color border, Color textPrimary, Color textMuted) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        children: [
          _statBar('❤️ Cinta', pet.loveLevel, Colors.redAccent, textPrimary),
          const SizedBox(height: 12),
          _statBar('😊 Kebahagiaan', pet.happiness, Colors.amber, textPrimary),
          const SizedBox(height: 12),
          _statBar('⚡ Energi', pet.energy, Colors.blue, textPrimary),
          const SizedBox(height: 12),
          _statBar('🍖 Lapar', pet.hunger, Colors.orange, textPrimary),
        ],
      ),
    );
  }

  Widget _statBar(String label, int value, Color color, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),
            Text('$value%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value / 100),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, val, _) {
              return LinearProgressIndicator(
                value: val,
                backgroundColor: color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 8,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(Color primary, Color cardBg, Color border, Color textPrimary) {
    final actions = [
      {'icon': '🍖', 'label': 'Makan', 'action': 'feed'},
      {'icon': '🎾', 'label': 'Main', 'action': 'play'},
      {'icon': '🚿', 'label': 'Mandi', 'action': 'bath'},
      {'icon': '💤', 'label': 'Tidur', 'action': 'nap'},
      {'icon': '💕', 'label': 'Sayang', 'action': 'love'},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Interaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textPrimary)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: actions.map((a) {
              final isActive = _lastAction == a['action'];
              return GestureDetector(
                onTap: () => _triggerAction(a['action']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: isActive ? primary.withOpacity(0.15) : primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isActive ? primary : Colors.transparent, width: 1.5),
                  ),
                  child: Column(
                    children: [
                      AnimatedScale(
                        scale: isActive ? 1.3 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: Text(a['icon']!, style: const TextStyle(fontSize: 28)),
                      ),
                      const SizedBox(height: 6),
                      Text(a['label']!, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: textPrimary)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOutfitSelector(PetState pet, Color primary, Color cardBg, Color border, Color textPrimary, Color textMuted) {
    final outfits = [
      {'id': 'none', 'emoji': '❌', 'label': 'Tanpa'},
      {'id': 'bow', 'emoji': '🎀', 'label': 'Pita'},
      {'id': 'hat', 'emoji': '🎩', 'label': 'Topi'},
      {'id': 'scarf', 'emoji': '🧣', 'label': 'Syal'},
      {'id': 'crown', 'emoji': '👑', 'label': 'Mahkota'},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dandani ${pet.name}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textPrimary)),
          const SizedBox(height: 4),
          Text('Pilih outfit untuk kucing kesayangan!', style: TextStyle(fontSize: 10, color: textMuted)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: outfits.map((o) {
              final isActive = pet.outfit == o['id'];
              return GestureDetector(
                onTap: () => _state.changePetOutfit(o['id']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isActive ? primary.withOpacity(0.15) : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isActive ? primary : border, width: isActive ? 2 : 1),
                  ),
                  child: Column(
                    children: [
                      Text(o['emoji']!, style: const TextStyle(fontSize: 24)),
                      const SizedBox(height: 4),
                      Text(o['label']!, style: TextStyle(fontSize: 9, color: isActive ? primary : textMuted, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCoParentingCard(PetState pet, Color primary, Color cardBg, Color border, Color textPrimary, Color textMuted) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Co-Parenting 👨‍👩‍👧', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textPrimary)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text('Berdua', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: primary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _parentCard('Ryo', '👨‍💻', 'Papa', LovelingColors.bluePrimary)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('❤️', style: TextStyle(fontSize: 20)),
              ),
              Expanded(child: _parentCard('Naila', '👩‍🎨', 'Mama', LovelingColors.pinkPrimary)),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _miniStat('Total Interaksi', '${pet.totalInteractions}', primary),
                _miniStat('Mood', pet.moodEmoji, primary),
                _miniStat('Outfit', pet.outfitEmoji.isEmpty ? '❌' : pet.outfitEmoji, primary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _parentCard(String name, String emoji, String role, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 4),
          Text(name, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          Text(role, style: TextStyle(fontSize: 9, color: color.withOpacity(0.7))),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 9, color: color.withOpacity(0.7))),
      ],
    );
  }
}

class _PetParticle {
  double x, y, speedX, speedY, scale;
  String emoji;
  int life = 60;
  double rotation = 0;

  _PetParticle({required this.x, required this.y, required this.speedX, required this.speedY, required this.emoji, this.scale = 1.0});

  void update() {
    x += speedX;
    y += speedY;
    speedY += 0.15; // gravity
    speedX *= 0.98;
    rotation += 0.05;
    life--;
  }

  bool get isDead => life <= 0;
  double get opacity => (life / 60).clamp(0, 1);
}
