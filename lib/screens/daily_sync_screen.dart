import 'package:flutter/material.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';

class DailySyncScreen extends StatefulWidget {
  const DailySyncScreen({super.key});

  @override
  State<DailySyncScreen> createState() => _DailySyncScreenState();
}

class _DailySyncScreenState extends State<DailySyncScreen> with TickerProviderStateMixin {
  final LovelingState _state = LovelingState();
  late AnimationController _waveController;

  final List<String> _sleepOptions = ['Nyenyak 😴', 'Gelisah 😵', 'Insomnia 🥱', 'Tidur Siang 💤', 'Belum Tidur 🦉'];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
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

        return Scaffold(
          appBar: AppBar(
            backgroundColor: cardBg,
            elevation: 0,
            shape: Border(bottom: BorderSide(color: border, width: 1.5)),
            title: Text('Daily Sync 🔄', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textPrimary)),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Water Tracker
                _buildTrackerCard(
                  title: 'Minum Air 💧',
                  subtitle: 'Track berapa gelas air putih hari ini',
                  icon: '💧',
                  myValue: _state.currentRole == 'ryo' ? _state.ryoWater : _state.nailaWater,
                  partnerValue: _state.currentRole == 'ryo' ? _state.nailaWater : _state.ryoWater,
                  maxValue: 10,
                  color: Colors.blue,
                  onAdd: () => _state.addWater(),
                  primaryColor: primaryColor,
                  cardBg: cardBg,
                  border: border,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                ),
                const SizedBox(height: 16),

                // Poop Tracker
                _buildTrackerCard(
                  title: 'Buang Air 💩',
                  subtitle: 'Jangan malu, ini penting untuk kesehatan!',
                  icon: '💩',
                  myValue: _state.currentRole == 'ryo' ? _state.ryoPoop : _state.nailaPoop,
                  partnerValue: _state.currentRole == 'ryo' ? _state.nailaPoop : _state.ryoWater,
                  maxValue: 5,
                  color: Colors.brown,
                  onAdd: () => _state.addPoop(),
                  primaryColor: primaryColor,
                  cardBg: cardBg,
                  border: border,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                ),
                const SizedBox(height: 16),

                // Sleep Status
                _buildSleepCard(primaryColor, cardBg, border, textPrimary, textMuted),
                const SizedBox(height: 16),

                // Music Status
                _buildMusicCard(primaryColor, cardBg, border, textPrimary, textMuted),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrackerCard({
    required String title,
    required String subtitle,
    required String icon,
    required int myValue,
    required int partnerValue,
    required int maxValue,
    required Color color,
    required VoidCallback onAdd,
    required Color primaryColor,
    required Color cardBg,
    required Color border,
    required Color textPrimary,
    required Color textMuted,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border, width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textPrimary)),
              const Spacer(),
              GestureDetector(
                onTap: onAdd,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LovelingColors.getGradient(_state.currentRole),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                  ),
                  child: const Text('+ Tambah', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 10, color: textMuted)),
          const SizedBox(height: 16),

          // Side by side
          Row(
            children: [
              Expanded(
                child: _personTracker(_state.myName, myValue, maxValue, icon, color, primaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _personTracker(_state.partnerName, partnerValue, maxValue, icon, color, Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _personTracker(String name, int value, int max, String icon, Color color, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Text(name, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: accentColor)),
          const SizedBox(height: 10),
          // Emoji row
          Wrap(
            spacing: 4,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: List.generate(max, (i) {
              final isFilled = i < value;
              return AnimatedScale(
                scale: isFilled ? 1.0 : 0.6,
                duration: const Duration(milliseconds: 300),
                child: Opacity(
                  opacity: isFilled ? 1.0 : 0.2,
                  child: Text(icon, style: const TextStyle(fontSize: 18)),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Text(
            '$value/$max',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: accentColor),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepCard(Color primaryColor, Color cardBg, Color border, Color textPrimary, Color textMuted) {
    final mySleep = _state.currentRole == 'ryo' ? _state.ryoSleepStatus : _state.nailaSleepStatus;
    final partnerSleep = _state.currentRole == 'ryo' ? _state.nailaSleepStatus : _state.ryoSleepStatus;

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
          Text('Status Tidur 😴', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textPrimary)),
          const SizedBox(height: 4),
          Text('Bagaimana tidur kamu semalam?', style: TextStyle(fontSize: 10, color: textMuted)),
          const SizedBox(height: 16),

          // Current status
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: primaryColor.withOpacity(0.15)),
                  ),
                  child: Column(
                    children: [
                      Text(_state.myName, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primaryColor)),
                      const SizedBox(height: 6),
                      Text(mySleep, style: TextStyle(fontSize: 14, color: textPrimary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.withOpacity(0.15)),
                  ),
                  child: Column(
                    children: [
                      Text(_state.partnerName, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                      const SizedBox(height: 6),
                      Text(partnerSleep, style: TextStyle(fontSize: 14, color: textPrimary)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Options
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _sleepOptions.map((opt) {
              final isActive = mySleep == opt;
              return GestureDetector(
                onTap: () => _state.updateSleepStatus(opt),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive ? primaryColor.withOpacity(0.15) : Colors.grey.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isActive ? primaryColor : Colors.grey.shade300, width: isActive ? 2 : 1),
                  ),
                  child: Text(opt, style: TextStyle(fontSize: 11, fontWeight: isActive ? FontWeight.bold : FontWeight.normal, color: isActive ? primaryColor : textMuted)),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMusicCard(Color primaryColor, Color cardBg, Color border, Color textPrimary, Color textMuted) {
    final musicController = TextEditingController(text: _state.currentMusic);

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
          Text('Lagi Dengar Apa? 🎵', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textPrimary)),
          const SizedBox(height: 4),
          Text('Share lagu yang lagi kamu dengar', style: TextStyle(fontSize: 10, color: textMuted)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border),
                  ),
                  child: TextField(
                    controller: musicController,
                    style: TextStyle(fontSize: 13, color: textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Judul lagu...',
                      hintStyle: TextStyle(color: textMuted.withOpacity(0.5)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onSubmitted: (val) => _state.updateMusic(val),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => _state.updateMusic(musicController.text),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LovelingColors.getGradient(_state.currentRole),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.music_note, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
          if (_state.currentMusic.isNotEmpty) ...[
            const SizedBox(height: 12),
            AnimatedBuilder(
              animation: _waveController,
              builder: (context, _) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.05 + _waveController.value * 0.03),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Text('🎵', style: TextStyle(fontSize: 16 + _waveController.value * 2)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${_state.myName} sedang mendengarkan: ${_state.currentMusic}',
                          style: TextStyle(fontSize: 11, color: primaryColor, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
