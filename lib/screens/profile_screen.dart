import 'package:flutter/material.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';
import 'package:loveling/screens/special_days_screen.dart';
import 'package:loveling/screens/widget_gallery_screen.dart';
import 'package:loveling/screens/pet_screen.dart';
import 'package:loveling/screens/daily_sync_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final LovelingState _state = LovelingState();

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

        final myName = _state.myName;
        final partnerName = _state.partnerName;

        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 20),
              // Profile Card
              _buildProfileCard(myName, partnerName, primaryColor, cardBg, border, textPrimary, textMuted),

              const SizedBox(height: 24),
              // Intimasi / "Naughty" Mode Card
              _buildIntimacySettings(primaryColor, cardBg, border, textPrimary, textMuted),

              const SizedBox(height: 24),
              // Live Activities Settings Section
              _buildLiveSettings(primaryColor, cardBg, border, textPrimary, textMuted),

              const SizedBox(height: 24),
              // App Shortcuts Section
              _buildShortcuts(primaryColor, cardBg, border, textPrimary, textMuted),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileCard(
    String myName,
    String partnerName,
    Color primaryColor,
    Color cardBg,
    Color border,
    Color textPrimary,
    Color textMuted,
  ) {
    final myEmoji = myName == 'Ryo' ? '👨‍💻' : '👩‍🎨';
    final partnerEmoji = partnerName == 'Ryo' ? '👨‍💻' : '👩‍🎨';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: primaryColor.withOpacity(0.1),
                    child: Text(myEmoji, style: const TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(height: 8),
                  Text(myName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textPrimary)),
                  Text('Saya', style: TextStyle(fontSize: 10, color: textMuted)),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Icon(Icons.favorite, color: Colors.redAccent, size: 24),
              ),
              Column(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.grey.shade100,
                    child: Text(partnerEmoji, style: const TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(height: 8),
                  Text(partnerName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textPrimary)),
                  Text('Pasangan', style: TextStyle(fontSize: 10, color: textMuted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Text(
            'Lovelings Terkoneksi Sejak ${_state.anniversaryDate.day}/${_state.anniversaryDate.month}/${_state.anniversaryDate.year} 💖',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: primaryColor),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              _state.devToggleRole();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor.withOpacity(0.1),
              foregroundColor: primaryColor,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Dev: Tukar Role', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildIntimacySettings(Color primaryColor, Color cardBg, Color border, Color textPrimary, Color textMuted) {
    final isHorny = _state.myMood.toLowerCase() == 'horny';
    final isNaughtyEnabled = _state.naughtyModeEnabled;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🌶 Intimate Mode Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.pink)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.pink.shade50, borderRadius: BorderRadius.circular(8)),
                child: const Text('LDR Naughty', style: TextStyle(fontSize: 8, color: Colors.pink, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Konfigurasi intimasi berdua, buat interaksi kangen lebih seru dengan mood khusus.',
            style: TextStyle(fontSize: 10, color: textMuted),
          ),
          const SizedBox(height: 14),
          SwitchListTile(
            title: const Text('Kirim status "Horny" ke Partner', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            subtitle: const Text('Menyalakan visual cinta & love overlay di layar partner', style: TextStyle(fontSize: 10)),
            value: isHorny,
            activeColor: Colors.pinkAccent,
            onChanged: (val) {
              _state.updateMyMood(val ? 'Horny' : 'Senang');
            },
          ),
          const Divider(height: 24),
          SwitchListTile(
            title: const Text('Aktifkan Naughty Zone', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            subtitle: const Text('Membuat tab khusus dilindungi PIN untuk obrolan & media privat', style: TextStyle(fontSize: 10)),
            value: isNaughtyEnabled,
            activeColor: Colors.pinkAccent,
            onChanged: (val) {
              _state.enableNaughtyMode(val);
            },
          ),
          if (isNaughtyEnabled) ...[
            const SizedBox(height: 10),
            ListTile(
              title: const Text('Ubah PIN Naughty Zone', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: _showPinSetupDialog,
            ),
          ],
        ],
      ),
    );
  }

  void _showPinSetupDialog() {
    final pinController = TextEditingController(text: _state.naughtyPin);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LovelingColors.intimateCard,
        title: const Text('Atur PIN 4-Angka', style: TextStyle(color: LovelingColors.intimateText)),
        content: TextField(
          controller: pinController,
          keyboardType: TextInputType.number,
          maxLength: 4,
          style: const TextStyle(color: LovelingColors.intimateText, fontSize: 24, letterSpacing: 8),
          decoration: const InputDecoration(
            counterText: '',
            hintText: 'PIN',
            hintStyle: TextStyle(color: Colors.white24),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              if (pinController.text.length == 4) {
                _state.setNaughtyPin(pinController.text);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN berhasil diperbarui! 🔐')),
                );
              }
            },
            child: const Text('Simpan', style: TextStyle(color: LovelingColors.intimateAccent)),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveSettings(Color primaryColor, Color cardBg, Color border, Color textPrimary, Color textMuted) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live Activities Settings 🔔',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'Atur jenis kustomisasi notifikasi yang ingin dikirim atau diterima secara real-time.',
            style: TextStyle(fontSize: 10, color: textMuted),
          ),
          const SizedBox(height: 14),
          SwitchListTile(
            title: const Text('Gunakan GPS Real-time', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            subtitle: const Text('Update lokasi aktual HP berdua ke peta utama', style: TextStyle(fontSize: 10)),
            value: _state.useRealGPS,
            activeColor: primaryColor,
            onChanged: (val) {
              _state.updateNotificationSettings(useGPS: val);
            },
          ),
          SwitchListTile(
            title: const Text('Peringatan Baterai Lemah', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            subtitle: const Text('Notifikasi saat baterai partner di bawah 20%', style: TextStyle(fontSize: 10)),
            value: _state.liveBatteryAlert,
            activeColor: primaryColor,
            onChanged: (val) {
              _state.updateNotificationSettings(batteryAlert: val);
            },
          ),
          SwitchListTile(
            title: const Text('Peringatan Berkendara Cepat', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            subtitle: const Text('Notifikasi partner berkendara di atas batas kecepatan', style: TextStyle(fontSize: 10)),
            value: _state.liveSpeedAlert,
            activeColor: primaryColor,
            onChanged: (val) {
              _state.updateNotificationSettings(speedAlert: val);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildShortcuts(Color primaryColor, Color cardBg, Color border, Color textPrimary, Color textMuted) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fitur Loveling 🌟', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textPrimary)),
          const SizedBox(height: 14),
          _buildShortcutRow(
            icon: Icons.sync_alt,
            label: 'Daily Sync Tracker',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const DailySyncScreen()));
            },
            primaryColor: primaryColor,
            textPrimary: textPrimary,
          ),
          _buildShortcutRow(
            icon: Icons.calendar_month,
            label: 'Hari Spesial & Countdown',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SpecialDaysScreen()));
            },
            primaryColor: primaryColor,
            textPrimary: textPrimary,
          ),
          _buildShortcutRow(
            icon: Icons.pets,
            label: 'Milo Pet Co-parenting',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const PetScreen()));
            },
            primaryColor: primaryColor,
            textPrimary: textPrimary,
          ),
          _buildShortcutRow(
            icon: Icons.widgets_outlined,
            label: 'Galeri Widget Home Screen',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const WidgetGalleryScreen()));
            },
            primaryColor: primaryColor,
            textPrimary: textPrimary,
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutRow({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color primaryColor,
    required Color textPrimary,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: primaryColor.withOpacity(0.1),
        foregroundColor: primaryColor,
        child: Icon(icon, size: 20),
      ),
      title: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
      onTap: onTap,
    );
  }
}
