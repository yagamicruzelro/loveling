import 'package:flutter/material.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';

class SpecialDaysScreen extends StatefulWidget {
  const SpecialDaysScreen({super.key});

  @override
  State<SpecialDaysScreen> createState() => _SpecialDaysScreenState();
}

class _SpecialDaysScreenState extends State<SpecialDaysScreen> {
  final LovelingState _state = LovelingState();
  final TextEditingController _titleController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _showAddDialog(Color primaryColor, Color cardBg, Color textPrimary) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cardBg,
              title: Text(
                'Tambah Hari Spesial 📅',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textPrimary),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Hari Spesial (cth: First Date)',
                      labelStyle: TextStyle(fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tanggal: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              _selectedDate = picked;
                            });
                          }
                        },
                        child: const Text('Pilih', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () {
                    final title = _titleController.text.trim();
                    if (title.isNotEmpty) {
                      _state.addSpecialDay(title, _selectedDate);
                      _titleController.clear();
                      Navigator.pop(context);
                      setState(() {});
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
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

        // Find anniversary
        final anniversaryItem = _state.specialDays.firstWhere(
          (d) => d.id == 'anniversary',
          orElse: () => SpecialDayItem(id: 'anniversary', title: 'Hari Jadian', date: DateTime.now().subtract(const Duration(days: 324))),
        );

        final daysTogether = DateTime.now().difference(anniversaryItem.date).inDays;

        final items = _state.specialDays;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: cardBg,
            elevation: 0,
            shape: Border(bottom: BorderSide(color: border, width: 1.5)),
            title: Text(
              'Hari Spesial & Anniversary ⏳',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textPrimary),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => _showAddDialog(primaryColor, cardBg, textPrimary),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Together Countdown Box (Like screenshot 08)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryColor, primaryColor.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.35),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Together For',
                      style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '$daysTogether Days',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Georgia',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Ryo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        SizedBox(width: 8),
                        Icon(Icons.favorite, color: Colors.redAccent, size: 16),
                        SizedBox(width: 8),
                        Text('Naila', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Title Section
              Text(
                'Daftar Milestone Berdua ✨',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textPrimary),
              ),
              const SizedBox(height: 12),

              // List of special days
              ...items.map((item) {
                final daysDiff = DateTime.now().difference(item.date).inDays;
                final dateFormatted = "${item.date.day}/${item.date.month}/${item.date.year}";

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border, width: 1.5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textPrimary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            dateFormatted,
                            style: TextStyle(fontSize: 10, color: textMuted),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              daysDiff >= 0 ? '$daysDiff Hari Lalu' : '${daysDiff.abs()} Hari Lagi',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: primaryColor),
                            ),
                          ),
                          if (item.id != 'anniversary' && item.id != 'ryo_birthday' && item.id != 'naila_birthday')
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                              onPressed: () {
                                _state.deleteSpecialDay(item.id);
                                setState(() {});
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
