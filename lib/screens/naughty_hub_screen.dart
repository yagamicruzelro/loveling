import 'package:flutter/material.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';
import 'package:loveling/screens/spicy_chat_screen.dart';
import 'package:loveling/screens/private_vault_screen.dart';
import 'package:loveling/screens/dare_game_screen.dart';

class NaughtyHubScreen extends StatefulWidget {
  const NaughtyHubScreen({super.key});

  @override
  State<NaughtyHubScreen> createState() => _NaughtyHubScreenState();
}

class _NaughtyHubScreenState extends State<NaughtyHubScreen> with TickerProviderStateMixin {
  final LovelingState _state = LovelingState();
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        // Check if PIN verified
        if (!_state.naughtyUnlocked) {
          return _buildPinGate();
        }
        return _buildHub();
      },
    );
  }

  Widget _buildPinGate() {
    final pinController = TextEditingController();

    return Scaffold(
      backgroundColor: LovelingColors.intimateBg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _glowController,
                  builder: (context, child) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: LovelingColors.intimateGlow.withOpacity(0.3 + _glowController.value * 0.3),
                            blurRadius: 30 + _glowController.value * 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: const Text('🔐', style: TextStyle(fontSize: 64)),
                    );
                  },
                ),
                const SizedBox(height: 32),
                const Text(
                  'Private Zone',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: LovelingColors.intimateText, letterSpacing: -0.5),
                ),
                const SizedBox(height: 8),
                Text(
                  'Masukkan PIN untuk mengakses ruang privat',
                  style: TextStyle(fontSize: 13, color: LovelingColors.intimateMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Container(
                  decoration: BoxDecoration(
                    color: LovelingColors.intimateCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: LovelingColors.intimateBorder, width: 1.5),
                  ),
                  child: TextField(
                    controller: pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28, color: LovelingColors.intimateText,
                      fontWeight: FontWeight.bold, letterSpacing: 12,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      hintText: '• • • •',
                      hintStyle: TextStyle(color: LovelingColors.intimateMuted.withOpacity(0.5), letterSpacing: 12),
                      contentPadding: const EdgeInsets.all(20),
                    ),
                    onSubmitted: (val) {
                      if (_state.verifyNaughtyPin(val)) {
                        setState(() {});
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('PIN salah! ❌'), backgroundColor: Colors.redAccent),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LovelingColors.intimatePrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      if (_state.verifyNaughtyPin(pinController.text)) {
                        setState(() {});
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('PIN salah! ❌'), backgroundColor: Colors.redAccent),
                        );
                      }
                    },
                    child: const Text('Masuk 🔓', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Kembali', style: TextStyle(color: LovelingColors.intimateMuted)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHub() {
    final partnerMood = _state.partnerMood.toLowerCase();
    final bothHorny = _state.myMood.toLowerCase() == 'horny' && partnerMood == 'horny';

    return Scaffold(
      backgroundColor: LovelingColors.intimateBg,
      appBar: AppBar(
        backgroundColor: LovelingColors.intimateCard,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: LovelingColors.intimateText),
          onPressed: () {
            _state.lockNaughtyMode();
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            const Text('🔥 ', style: TextStyle(fontSize: 18)),
            const Text('Naughty Zone', style: TextStyle(color: LovelingColors.intimateText, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline, color: LovelingColors.intimateAccent, size: 20),
            onPressed: () {
              _state.lockNaughtyMode();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Both Horny Banner
            if (bothHorny)
              AnimatedBuilder(
                animation: _glowController,
                builder: (context, _) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          LovelingColors.intimatePrimary.withOpacity(0.3 + _glowController.value * 0.2),
                          LovelingColors.intimateGlow.withOpacity(0.2 + _glowController.value * 0.2),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: LovelingColors.intimateGlow.withOpacity(0.5)),
                    ),
                    child: const Column(
                      children: [
                        Text('🔥🔥🔥', style: TextStyle(fontSize: 28)),
                        SizedBox(height: 8),
                        Text(
                          'Kalian berdua sedang dalam\nmood yang sama...',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: LovelingColors.intimateText, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                  );
                },
              ),

            // Menu Cards
            _buildMenuCard(
              emoji: '💬',
              title: 'Spicy Chat',
              subtitle: 'Ruang obrolan privat, hanya kalian berdua',
              gradient: const LinearGradient(colors: [Color(0xFF831843), Color(0xFF500724)]),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SpicyChatScreen())),
            ),
            const SizedBox(height: 14),
            _buildMenuCard(
              emoji: '🔐',
              title: 'Private Vault',
              subtitle: 'Galeri rahasia foto & video berdua',
              gradient: const LinearGradient(colors: [Color(0xFF4A1942), Color(0xFF2D1233)]),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivateVaultScreen())),
            ),
            const SizedBox(height: 14),
            _buildMenuCard(
              emoji: '🎲',
              title: 'Dare Games',
              subtitle: 'Tantangan nakal untuk pasangan LDR',
              gradient: const LinearGradient(colors: [Color(0xFF7F1D1D), Color(0xFF450A0A)]),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DareGameScreen())),
            ),
            const SizedBox(height: 14),
            _buildMenuCard(
              emoji: '📸',
              title: 'Spicy Snap',
              subtitle: 'Kirim foto/video dengan timer auto-delete',
              gradient: const LinearGradient(colors: [Color(0xFF78350F), Color(0xFF451A03)]),
              onTap: () {
                _state.addSpicyMessage('📸 Mengirim Spicy Snap! Buka cepat sebelum hilang...');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Spicy Snap terkirim! 🔥'), backgroundColor: LovelingColors.intimatePrimary),
                );
              },
            ),
            const SizedBox(height: 30),

            // Quick Mood
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: LovelingColors.intimateCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: LovelingColors.intimateBorder),
              ),
              child: Column(
                children: [
                  const Text('Status Mood Intimate', style: TextStyle(color: LovelingColors.intimateText, fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _moodChip('😏', 'Horny', _state.myMood == 'Horny'),
                      _moodChip('🥵', 'Hot', false),
                      _moodChip('😈', 'Naughty', false),
                      _moodChip('🫦', 'Flirty', false),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required String emoji,
    required String title,
    required String subtitle,
    required LinearGradient gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: LovelingColors.intimateBorder),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6)),
          ],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: LovelingColors.intimateText, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: LovelingColors.intimateMuted, fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: LovelingColors.intimateMuted, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _moodChip(String emoji, String label, bool isActive) {
    return GestureDetector(
      onTap: () {
        _state.updateMyMood(label);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? LovelingColors.intimatePrimary.withOpacity(0.3) : LovelingColors.intimateBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? LovelingColors.intimateGlow : LovelingColors.intimateBorder,
            width: isActive ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 9, color: isActive ? LovelingColors.intimateGlow : LovelingColors.intimateMuted, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
