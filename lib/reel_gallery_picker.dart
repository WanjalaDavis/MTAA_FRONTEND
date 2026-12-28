import 'dart:typed_data';

import 'mtaa_icon.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';

class ReelGalleryPicker {
  static Future<XFile?> show(BuildContext context) =>
      Navigator.of(context).push<XFile>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const ReelGalleryPickerPage(),
        ),
      );
}

class ReelGalleryPickerPage extends StatefulWidget {
  const ReelGalleryPickerPage({super.key});

  @override
  State<ReelGalleryPickerPage> createState() => _ReelGalleryPickerPageState();
}

class _ReelGalleryPickerPageState extends State<ReelGalleryPickerPage> {
  List<AssetPathEntity> albums = [];
  List<AssetEntity> assets = [];
  AssetPathEntity? selectedAlbum;
  AssetEntity? selectedAsset;
  int tab = 0;
  bool loading = true;
  String? error;

  static const background = Color(0xFF101010);
  static const accent = Color(0xFFFF2458);

  List<AssetEntity> get visibleAssets => assets.where((asset) {
    if (tab == 1) return asset.type == AssetType.video;
    if (tab == 2) return asset.type == AssetType.image;
    return asset.type == AssetType.image || asset.type == AssetType.video;
  }).toList();

  @override
  void initState() {
    super.initState();
    _loadAlbums();
  }

  Future<void> _loadAlbums() async {
    try {
      final permission = await PhotoManager.requestPermissionExtend();
      if (!permission.isAuth && !permission.hasAccess) {
        if (!mounted) return;
        setState(() {
          loading = false;
          error = 'Allow MTAA to access your photos and videos.';
        });
        return;
      }
      final result = await PhotoManager.getAssetPathList(
        type: RequestType.common,
        filterOption: FilterOptionGroup(
          orders: [
            const OrderOption(type: OrderOptionType.createDate, asc: false),
          ],
        ),
      );
      if (!mounted) return;
      albums = result;
      if (result.isEmpty) {
        setState(() {
          loading = false;
          error = 'No photos or videos were found on this device.';
        });
        return;
      }
      selectedAlbum = result.firstWhere(
        (album) => album.isAll,
        orElse: () => result.first,
      );
      await _loadAssets();
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'Could not load your gallery. Please try again.';
        });
      }
    }
  }

  Future<void> _loadAssets() async {
    final album = selectedAlbum;
    if (album == null) return;
    setState(() {
      loading = true;
      error = null;
      selectedAsset = null;
    });
    try {
      final result = await album.getAssetListPaged(page: 0, size: 240);
      if (mounted) {
        setState(() {
          assets = result;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'Unable to read items in this album.';
        });
      }
    }
  }

  Future<void> _openCamera() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF242424),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const MtaaIcon(Icons.photo_camera, color: Colors.white),
              title: const Text(
                'Take a photo',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () => Navigator.pop(ctx, 'photo'),
            ),
            ListTile(
              leading: const MtaaIcon(Icons.videocam, color: Colors.white),
              title: const Text(
                'Record a video',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () => Navigator.pop(ctx, 'video'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    final picker = ImagePicker();
    final file = choice == 'photo'
        ? await picker.pickImage(source: ImageSource.camera, imageQuality: 94)
        : await picker.pickVideo(
            source: ImageSource.camera,
            maxDuration: const Duration(minutes: 3),
          );
    if (file != null && mounted) Navigator.pop(context, file);
  }

  Future<void> _next() async {
    final asset = selectedAsset;
    if (asset == null) return;
    try {
      final file = await asset.file;
      if (file != null && mounted) Navigator.pop(context, XFile(file.path));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open that media file.')),
        );
      }
    }
  }

  String _duration(int seconds) {
    final minutes = seconds ~/ 60;
    return '$minutes:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final items = visibleAssets;
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 62,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const MtaaIcon(
                      Icons.close,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: PopupMenuButton<AssetPathEntity>(
                        initialValue: selectedAlbum,
                        color: const Color(0xFF292929),
                        onSelected: (album) {
                          setState(() => selectedAlbum = album);
                          _loadAssets();
                        },
                        itemBuilder: (_) => albums
                            .map(
                              (album) => PopupMenuItem(
                                value: album,
                                child: Text(
                                  album.name,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            )
                            .toList(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF303030),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                selectedAlbum?.name ?? 'Recents',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const MtaaIcon(
                                Icons.keyboard_arrow_down,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Text-only Reels can be added from the editor.',
                        ),
                      ),
                    ),
                    icon: const MtaaIcon(
                      Icons.auto_awesome,
                      color: Colors.white70,
                      size: 17,
                    ),
                    label: const Text(
                      'Text',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
              ),
            ),
            SizedBox(
              height: 56,
              child: Row(
                children: [
                  _tab('All', 0),
                  _tab('Videos', 1),
                  _tab('Photos', 2),
                  _tab('AI gallery', 3, enabled: false),
                ],
              ),
            ),
            Expanded(
              child: loading
                  ? const Center(
                      child: CircularProgressIndicator(color: accent),
                    )
                  : error != null
                  ? Center(
                      child: Text(
                        error!,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(2),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 2,
                            mainAxisSpacing: 2,
                          ),
                      itemCount: items.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return GestureDetector(
                            onTap: _openCamera,
                            child: Container(
                              color: const Color(0xFF252525),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  MtaaIcon(
                                    Icons.camera_alt_outlined,
                                    color: Colors.white,
                                    size: 34,
                                  ),
                                  SizedBox(height: 7),
                                  Text(
                                    'Camera',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        final asset = items[index - 1];
                        final selected = selectedAsset?.id == asset.id;
                        return GestureDetector(
                          onTap: () => setState(() => selectedAsset = asset),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              FutureBuilder<Uint8List?>(
                                future: asset.thumbnailDataWithSize(
                                  const ThumbnailSize(420, 420),
                                ),
                                builder: (_, snapshot) => snapshot.hasData
                                    ? Image.memory(
                                        snapshot.data!,
                                        fit: BoxFit.cover,
                                      )
                                    : const ColoredBox(
                                        color: Color(0xFF252525),
                                      ),
                              ),
                              if (asset.type == AssetType.video)
                                Positioned(
                                  right: 7,
                                  bottom: 7,
                                  child: Text(
                                    _duration(asset.duration),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black,
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  width: 23,
                                  height: 23,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: selected ? accent : Colors.black26,
                                    border: Border.all(
                                      color: selected ? accent : Colors.white70,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: selected
                                      ? const MtaaIcon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : null,
                                ),
                              ),
                              if (selected)
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: accent, width: 4),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFF303030))),
              ),
              child: Row(
                children: [
                  const MtaaIcon(Icons.check_circle, color: accent, size: 25),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Select media',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    height: 48,
                    child: FilledButton(
                      onPressed: selectedAsset == null ? null : _next,
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        disabledBackgroundColor: const Color(0xFF54212F),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Next',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(String label, int index, {bool enabled = true}) {
    final selected = tab == index;
    return Expanded(
      child: InkWell(
        onTap: enabled
            ? () => setState(() => tab = index == 3 ? tab : index)
            : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Expanded(
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: enabled
                        ? (selected ? Colors.white : Colors.white60)
                        : Colors.white30,
                    fontSize: 16,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
            Container(
              height: 3,
              width: 42,
              decoration: BoxDecoration(
                color: selected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
