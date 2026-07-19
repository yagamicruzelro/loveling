import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';

class WidgetGalleryScreen extends StatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> with SingleTickerProviderStateMixin {
  final LovelingState _state = LovelingState();
  late TabController _tabController;
  String _activeWidgetTitle = 'Live Message Widget'; // default active

  final List<Map<String, String>> _widgets = [
    {
      'title': 'Live Message Widget',
      'desc': 'Tampilkan pesan romantis terbaru langsung di home screen tanpa buka aplikasi.',
      'emoji': '💬',
    },
    {
      'title': '📍 Location Widget',
      'desc': 'Tampilkan posisi real-time partner, kecepatan berkendara, level baterai, dan waktu aktif.',
      'emoji': '🗺️',
    },
    {
      'title': '📏 Distance Widget',
      'desc': 'Hitung jarak romantis berdua Bandung-Cirebon dengan animasi bubble cinta.',
      'emoji': '💞',
    },
    {
      'title': '📸 ShareNow Album',
      'desc': 'Foto instan partner langsung muncul live di layar home screen HP kamu.',
      'emoji': '📷',
    },
    {
      'title': '🕐 Special Days Countdown',
      'desc': 'Hitung mundur hari spesial (Anniversary & Ulang Tahun) dengan hitungan detik.',
      'emoji': '📅',
    },
    {
      'title': '🐾 Baby Milo Widget',
      'desc': 'Pantau kebahagiaan, kasih sayang, dan tingkat energi Milo kucing kesayangan.',
      'emoji': '🐱',
    },
    {
      'title': '😴 Sleep status',
      'desc': 'Ketahui apakah partner sedang tertidur pulas atau sudah bangun.',
      'emoji': '😴',
    },
    {
      'title': '🥤 Drink tracker',
      'desc': 'Tracker minum harian berdua agar partner tetap terhidrasi.',
      'emoji': '💧',
    },
    {
      'title': '💩 Poop tracking',
      'desc': 'Tracker unik buang air besar untuk interaksi humor sehari-hari.',
      'emoji': '💩',
    },
    {
      'title': '💗 Miss U Nudge',
      'desc': 'Kirim getaran cinta instan langsung ke home screen partner.',
      'emoji': '💖',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadActiveWidget();
  }

  Future<void> _loadActiveWidget() async {
    final title = await HomeWidget.getWidgetData<String>('activeWidgetTitle');
    if (title != null) {
      setState(() {
        _activeWidgetTitle = title;
      });
    }
  }

  Future<void> _activateWidget(String title, String emoji) async {
    setState(() {
      _activeWidgetTitle = title;
    });
    await HomeWidget.saveWidgetData<String>('activeWidgetTitle', title);
    await HomeWidget.saveWidgetData<String>('activeWidgetEmoji', emoji);
    
    // Trigger widget refresh
    await HomeWidget.updateWidget(
      name: 'LovelingWidgetProvider',
      androidName: 'LovelingWidgetProvider',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Widget "$title $emoji" berhasil diaktifkan di Home Screen! 📲'),
          backgroundColor: LovelingColors.getPrimary(_state.currentRole),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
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
            title: Text(
              'Widget Gallery 📱',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textPrimary),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: primaryColor,
              labelColor: primaryColor,
              unselectedLabelColor: textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              tabs: const [
                Tab(text: 'Daftar Widget'),
                Tab(text: 'Cara Pasang'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              // 1. Daftar Widget List
              ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _widgets.length,
                itemBuilder: (context, index) {
                  final w = _widgets[index];
                  final isCurrentlyActive = _activeWidgetTitle == w['title'];

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isCurrentlyActive ? primaryColor : border,
                        width: isCurrentlyActive ? 2.0 : 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isCurrentlyActive ? primaryColor.withOpacity(0.05) : Colors.black.withOpacity(0.01),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isCurrentlyActive ? primaryColor.withOpacity(0.2) : primaryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Text(w['emoji']!, style: const TextStyle(fontSize: 20)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      w['title']!,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (isCurrentlyActive)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: primaryColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'Aktif',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                w['desc']!,
                                style: TextStyle(fontSize: 10, color: textMuted, height: 1.4),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: isCurrentlyActive
                                    ? null
                                    : () => _activateWidget(w['title']!, w['emoji']!),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isCurrentlyActive ? Colors.grey.shade300 : primaryColor,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: Colors.grey.shade100,
                                  disabledForegroundColor: Colors.grey.shade400,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                ),
                                child: Text(
                                  isCurrentlyActive ? 'Aktif' : 'Aktifkan',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // 2. Cara Pasang instruction guide
              ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(
                    'Cara Memasang Widget Loveling Space di Home Screen 📱',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  _buildStepRow(step: '1', text: 'Pergi ke Home Screen (layar utama) HP Android Anda.'),
                  _buildStepRow(step: '2', text: 'Tekan dan tahan area kosong di layar utama selama 2 detik.'),
                  _buildStepRow(step: '3', text: 'Pilih menu "Widgets" atau "Widget" yang muncul.'),
                  _buildStepRow(step: '4', text: 'Cari aplikasi "Loveling" dari daftar widget.'),
                  _buildStepRow(step: '5', text: 'Tarik widget "Loveling Space" ke layar utama dan atur ukurannya.'),
                  _buildStepRow(step: '6', text: 'Widget siap menampilkan kabar ter-realtime pasangan Anda! 🎉'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStepRow({required String step, required String text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: Colors.blue.shade100,
            child: Text(step, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, height: 1.4))),
        ],
      ),
    );
  }
}
