import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loveling/theme/colors.dart';
import 'package:loveling/models/loveling_models.dart';
import 'package:loveling/services/media_service.dart';

class MomentsScreen extends StatefulWidget {
  const MomentsScreen({super.key});

  @override
  State<MomentsScreen> createState() => _MomentsScreenState();
}

class _MomentsScreenState extends State<MomentsScreen> with SingleTickerProviderStateMixin {
  final LovelingState _state = LovelingState();
  final TextEditingController _momentController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _momentController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _postNewMoment({String? mediaPath}) {
    final text = _momentController.text.trim();
    if (text.isEmpty && mediaPath == null) return;

    _state.addPost(
      text,
      mediaPath: mediaPath,
    );
    _momentController.clear();
    setState(() {});
  }

  void _takeMomentPhoto() async {
    final path = await MediaService().pickImage(source: ImageSource.camera);
    if (path != null) {
      _postNewMoment(mediaPath: path);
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

        // Filter posts to show text posts or photos
        final posts = _state.posts;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: cardBg,
            elevation: 0,
            shape: Border(bottom: BorderSide(color: border, width: 1.5)),
            title: Text(
              'Moments & Jurnal 📖',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textPrimary),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: primaryColor,
              labelColor: primaryColor,
              unselectedLabelColor: textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              tabs: const [
                Tab(text: 'Timeline'),
                Tab(text: 'ShareNow'),
                Tab(text: 'Stories'),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.camera_alt_outlined),
                onPressed: _takeMomentPhoto,
                tooltip: 'Ambil Snap',
              ),
            ],
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              // 1. Timeline Tab
              _buildTimelineList(posts, primaryColor, cardBg, border, textPrimary, textMuted),

              // 2. ShareNow Tab
              _buildShareNowGallery(posts, primaryColor, cardBg, border, textPrimary, textMuted),

              // 3. Stories Tab
              _buildStoriesList(posts, primaryColor, cardBg, border, textPrimary, textMuted),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineList(
    List<LdrPost> posts,
    Color primaryColor,
    Color cardBg,
    Color border,
    Color textPrimary,
    Color textMuted,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Share Moment Composer Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ada kabar menarik buat partner-mu? 🧸',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _momentController,
                maxLines: 3,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
                decoration: const InputDecoration(
                  hintText: 'Tulis moment manismu di sini...',
                  hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
                  border: InputBorder.none,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.photo_library_outlined, color: primaryColor, size: 20),
                    onPressed: () async {
                      final path = await MediaService().pickImage(source: ImageSource.gallery);
                      if (path != null) {
                        _postNewMoment(mediaPath: path);
                      }
                    },
                  ),
                  ElevatedButton(
                    onPressed: () => _postNewMoment(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    ),
                    child: const Text('Post', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Timeline Feed Items
        if (posts.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Text('Belum ada moment hari ini 🌸', style: TextStyle(color: textMuted, fontSize: 13)),
            ),
          )
        else
          ...posts.map((post) => _buildTimelineCard(post, primaryColor, cardBg, border, textPrimary, textMuted)),
      ],
    );
  }

  Widget _buildTimelineCard(
    LdrPost post,
    Color primaryColor,
    Color cardBg,
    Color border,
    Color textPrimary,
    Color textMuted,
  ) {
    final dateStr = "${post.timestamp.day}/${post.timestamp.month} ${post.timestamp.hour.toString().padLeft(2, '0')}:${post.timestamp.minute.toString().padLeft(2, '0')}";
    final hasMedia = post.mediaPath != null;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Avatar, Name, Date
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: primaryColor.withOpacity(0.1),
                child: Text(post.senderName == 'Ryo' ? '👨‍💻' : '👩‍🎨'),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.senderName,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textPrimary),
                  ),
                  Text(
                    dateStr,
                    style: TextStyle(fontSize: 10, color: textMuted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Render Image if present
          if (hasMedia)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  File(post.mediaPath!).existsSync()
                      ? Image.file(File(post.mediaPath!), fit: BoxFit.cover)
                      : Container(color: Colors.grey.shade300, child: const Icon(Icons.image, size: 40)),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.download, color: Colors.white, size: 18),
                        onPressed: () async {
                          final p = await MediaService().saveFileToDevice(post.mediaPath!, 'moments');
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(p != null ? 'Tersimpan ke folder Downloads! 💾' : 'Gagal menyimpan')),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Message Content
          Text(
            post.content,
            style: TextStyle(fontSize: 13, color: textPrimary, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildShareNowGallery(
    List<LdrPost> posts,
    Color primaryColor,
    Color cardBg,
    Color border,
    Color textPrimary,
    Color textMuted,
  ) {
    // Filter posts that contain media
    final mediaPosts = posts.where((p) => p.mediaPath != null).toList();

    if (mediaPosts.isEmpty) {
      return Center(
        child: Text('Belum ada foto ShareNow yang dibagikan 📷', style: TextStyle(color: textMuted, fontSize: 13)),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: mediaPosts.length,
      itemBuilder: (context, index) {
        final post = mediaPosts[index];
        final mediaFile = File(post.mediaPath!);
        return Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              mediaFile.existsSync()
                  ? Image.file(mediaFile, fit: BoxFit.cover)
                  : Container(color: Colors.grey.shade300, child: const Icon(Icons.image)),
              // Sender banner overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.black54,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        post.senderName,
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                      GestureDetector(
                        onTap: () async {
                          final p = await MediaService().saveFileToDevice(post.mediaPath!, 'share_now');
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(p != null ? 'Tersimpan ke folder Downloads! 💾' : 'Gagal')),
                            );
                          }
                        },
                        child: const Icon(Icons.download, color: Colors.white, size: 14),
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

  Widget _buildStoriesList(
    List<LdrPost> posts,
    Color primaryColor,
    Color cardBg,
    Color border,
    Color textPrimary,
    Color textMuted,
  ) {
    // Stories are recent posts formatted in a horizontal list bubble style
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Stories & Coretan Manis 🌟',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textPrimary),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return Container(
                width: 90,
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: border, width: 1.5),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: primaryColor.withOpacity(0.1),
                      child: Text(post.senderName == 'Ryo' ? '👨‍💻' : '👩‍🎨'),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      post.content.isNotEmpty ? post.content : 'Snap Foto',
                      style: TextStyle(fontSize: 8, color: textPrimary, overflow: TextOverflow.ellipsis),
                      maxLines: 2,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
