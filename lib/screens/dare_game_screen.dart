import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';

class DareGameScreen extends StatefulWidget {
  const DareGameScreen({super.key});

  @override
  State<DareGameScreen> createState() => _DareGameScreenState();
}

class _DareGameScreenState extends State<DareGameScreen> with SingleTickerProviderStateMixin {
  final LovelingState _state = LovelingState();
  late AnimationController _spinController;
  String _selectedLevel = 'soft';
  DareItem? _currentDare;
  bool _isSpinning = false;

  static const Map<String, List<String>> _dares = {
    'soft': [
      'Kirim selfie paling goda kamu sekarang 📸',
      'Bisikkan sesuatu yang bikin aku senyum via VN 🎤',
      'Ceritakan mimpi nakal terakhir kamu 💭',
      'Kirim foto outfit tidur kamu malam ini 🌙',
      'Bilang 3 hal yang kamu suka dari tubuh pasangan 💕',
      'Rekam suara desahan kamu yang paling manis 🎧',
      'Ceritakan momen paling romantis kita berdua 🌹',
      'Kirim emoji yang menggambarkan mood kamu sekarang 😏',
    ],
    'medium': [
      'Kirim foto dari angle paling nakal 📸🔥',
      'VN: ceritakan apa yang ingin kamu lakukan saat ketemu 🎤',
      'Kirim video dance paling sensual kamu 💃',
      'Deskripsikan ciuman sempurna versi kamu 💋',
      'Kirim foto close-up bagian tubuh favorit kamu ✨',
      'Ceritakan fantasi kamu tentang kita berdua 💭🔥',
      'Rekam VN bisikan paling seduktif 🤫',
      'Rate bagian tubuh pasangan dari 1-10 😈',
    ],
    'extreme': [
      'Video call 1 menit, no filter, no hold back 📱🔥',
      'Kirim foto paling berani kamu (auto-delete 10 detik) 📸💣',
      'VN: ceritakan detail apa yang kamu mau malam ini 🎤🔥',
      'Challenge: 30 detik video paling sensual 🎬',
      'Strip satu layer dan kirim bukti 📸😈',
      'Bisikkan fantasi terliar kamu via VN 🤫🔥',
      'Deskripsikan momen paling panas kita 💭🔥🔥',
      'Rate diri sendiri sebagai pasangan intimate 1-10 💯',
    ],
  };

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  void _spinDare() {
    if (_isSpinning) return;
    setState(() => _isSpinning = true);
    _spinController.forward(from: 0);

    Future.delayed(const Duration(milliseconds: 1200), () {
      final dareList = _dares[_selectedLevel]!;
      final randomDare = dareList[math.Random().nextInt(dareList.length)];
      setState(() {
        _currentDare = DareItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          dare: randomDare,
          level: _selectedLevel,
        );
        _isSpinning = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LovelingColors.intimateBg,
      appBar: AppBar(
        backgroundColor: LovelingColors.intimateCard,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: LovelingColors.intimateText, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Row(
          children: [
            Text('🎲 ', style: TextStyle(fontSize: 16)),
            Text('Dare Games', style: TextStyle(color: LovelingColors.intimateText, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Level Selector
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: LovelingColors.intimateCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: LovelingColors.intimateBorder),
              ),
              child: Row(
                children: [
                  _levelTab('soft', '🌸 Soft', Colors.pink.shade300),
                  _levelTab('medium', '🌶️ Medium', Colors.orange),
                  _levelTab('extreme', '🔥 Extreme', Colors.redAccent),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Spin Button
            GestureDetector(
              onTap: _spinDare,
              child: AnimatedBuilder(
                animation: _spinController,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _spinController.value * math.pi * 4,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            _getLevelColor().withOpacity(0.8),
                            _getLevelColor().withOpacity(0.4),
                            LovelingColors.intimateCard,
                          ],
                        ),
                        border: Border.all(color: _getLevelColor(), width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: _getLevelColor().withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _isSpinning ? '🎲' : '🎯',
                          style: const TextStyle(fontSize: 56),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _isSpinning ? 'Memilih dare...' : 'Ketuk untuk spin!',
              style: TextStyle(color: LovelingColors.intimateMuted, fontSize: 13),
            ),
            const SizedBox(height: 30),

            // Current Dare Card
            if (_currentDare != null)
              AnimatedOpacity(
                opacity: _currentDare != null ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _getLevelColor().withOpacity(0.2),
                        LovelingColors.intimateCard,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _getLevelColor().withOpacity(0.5), width: 2),
                    boxShadow: [
                      BoxShadow(color: _getLevelColor().withOpacity(0.2), blurRadius: 16, offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getLevelColor().withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _selectedLevel == 'soft' ? '🌸 SOFT' : _selectedLevel == 'medium' ? '🌶️ MEDIUM' : '🔥 EXTREME',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _getLevelColor()),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _currentDare!.dare,
                        style: const TextStyle(color: LovelingColors.intimateText, fontSize: 18, fontWeight: FontWeight.w600, height: 1.4),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _dareActionButton('✅ Selesai!', LovelingColors.success, () {
                            _state.addSpicyMessage('🎲 Menyelesaikan dare: "${_currentDare!.dare}"');
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Dare selesai! 🎉'), backgroundColor: LovelingColors.intimatePrimary),
                            );
                          }),
                          const SizedBox(width: 12),
                          _dareActionButton('🔄 Skip', LovelingColors.intimateMuted, _spinDare),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            if (_currentDare == null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: LovelingColors.intimateCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: LovelingColors.intimateBorder),
                ),
                child: Column(
                  children: [
                    const Text('🎲', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    const Text(
                      'Pilih level dan spin!',
                      style: TextStyle(color: LovelingColors.intimateText, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tantangan seru untuk pasangan LDR',
                      style: TextStyle(color: LovelingColors.intimateMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _levelTab(String level, String label, Color color) {
    final isActive = _selectedLevel == level;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedLevel = level),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? color.withOpacity(0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isActive ? color : Colors.transparent, width: 1.5),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isActive ? color : LovelingColors.intimateMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _dareActionButton(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
      ),
    );
  }

  Color _getLevelColor() {
    switch (_selectedLevel) {
      case 'soft': return Colors.pink.shade300;
      case 'medium': return Colors.orange;
      case 'extreme': return Colors.redAccent;
      default: return Colors.pink;
    }
  }
}
