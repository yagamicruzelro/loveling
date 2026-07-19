import 'package:flutter/material.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';

class PrivateVaultScreen extends StatefulWidget {
  const PrivateVaultScreen({super.key});

  @override
  State<PrivateVaultScreen> createState() => _PrivateVaultScreenState();
}

class _PrivateVaultScreenState extends State<PrivateVaultScreen> {
  final LovelingState _state = LovelingState();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final items = _state.vaultItems;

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
                Text('🔐 ', style: TextStyle(fontSize: 16)),
                Text('Private Vault', style: TextStyle(color: LovelingColors.intimateText, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_photo_alternate, color: LovelingColors.intimateAccent, size: 22),
                onPressed: () {
                  _state.addToVault('simulated_vault_${DateTime.now().millisecondsSinceEpoch}');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Foto ditambahkan ke vault! 📸'), backgroundColor: LovelingColors.intimatePrimary),
                  );
                },
              ),
            ],
          ),
          body: items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🔐', style: TextStyle(fontSize: 64)),
                      const SizedBox(height: 16),
                      const Text('Vault Kosong', style: TextStyle(color: LovelingColors.intimateText, fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 8),
                      Text('Tambahkan foto & video privat berdua', style: TextStyle(color: LovelingColors.intimateMuted, fontSize: 12)),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add_a_photo, size: 18),
                        label: const Text('Tambah Foto'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: LovelingColors.intimatePrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () {
                          _state.addToVault('simulated_vault_${DateTime.now().millisecondsSinceEpoch}');
                        },
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return GestureDetector(
                      onLongPress: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: LovelingColors.intimateCard,
                            title: const Text('Hapus dari Vault?', style: TextStyle(color: LovelingColors.intimateText)),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                              TextButton(
                                onPressed: () {
                                  _state.removeFromVault(item.id);
                                  Navigator.pop(ctx);
                                },
                                child: const Text('Hapus', style: TextStyle(color: Colors.redAccent)),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: LovelingColors.intimateCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: LovelingColors.intimateBorder),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      LovelingColors.intimatePrimary.withOpacity(0.3),
                                      LovelingColors.intimateCard,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    item.isVideo ? '🎥' : '📸',
                                    style: const TextStyle(fontSize: 32),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              left: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${item.timestamp.day}/${item.timestamp.month} • ${item.addedBy}',
                                  style: const TextStyle(color: Colors.white70, fontSize: 8),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            if (item.isFavorite)
                              const Positioned(
                                top: 6, right: 6,
                                child: Icon(Icons.favorite, color: LovelingColors.intimateAccent, size: 16),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
