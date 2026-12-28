import 'dart:io';

import 'mtaa_icon.dart';
import 'mtaa_cached_image_provider.dart';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:image_picker/image_picker.dart';

import 'reel_gallery_picker.dart';
import 'main.dart';
import 'external_video_preview.dart';

ColorFilter _reelColorFilter(String value) {
  switch (value) {
    case 'vivid':
      return const ColorFilter.matrix(<double>[
        1.22,
        -.08,
        -.08,
        0,
        5,
        -.05,
        1.18,
        -.05,
        0,
        4,
        -.05,
        -.05,
        1.20,
        0,
        5,
        0,
        0,
        0,
        1,
        0,
      ]);
    case 'warm':
      return const ColorFilter.matrix(<double>[
        1.10,
        .04,
        0,
        0,
        8,
        .02,
        1.02,
        0,
        0,
        2,
        0,
        0,
        .84,
        0,
        -2,
        0,
        0,
        0,
        1,
        0,
      ]);
    case 'cool':
      return const ColorFilter.matrix(<double>[
        .92,
        0,
        0,
        0,
        -2,
        0,
        1.02,
        .02,
        0,
        1,
        0,
        .04,
        1.16,
        0,
        5,
        0,
        0,
        0,
        1,
        0,
      ]);
    case 'mono':
      return const ColorFilter.matrix(<double>[
        .2126,
        .7152,
        .0722,
        0,
        0,
        .2126,
        .7152,
        .0722,
        0,
        0,
        .2126,
        .7152,
        .0722,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ]);
    case 'noir':
      return const ColorFilter.matrix(<double>[
        .30,
        .59,
        .11,
        0,
        -24,
        .30,
        .59,
        .11,
        0,
        -24,
        .30,
        .59,
        .11,
        0,
        -24,
        0,
        0,
        0,
        1,
        0,
      ]);
    case 'fade':
      return const ColorFilter.matrix(<double>[
        .88,
        .04,
        .04,
        0,
        22,
        .04,
        .88,
        .04,
        0,
        22,
        .04,
        .04,
        .88,
        0,
        22,
        0,
        0,
        0,
        1,
        0,
      ]);
    case 'vintage':
      return const ColorFilter.matrix(<double>[
        .92,
        .16,
        .04,
        0,
        12,
        .08,
        .88,
        .04,
        0,
        5,
        .02,
        .10,
        .72,
        0,
        -4,
        0,
        0,
        0,
        1,
        0,
      ]);
    default:
      return const ColorFilter.mode(Colors.transparent, BlendMode.dst);
  }
}

class TikTokReelsViewer extends StatefulWidget {
  final List<dynamic> reels;
  final int initialIndex;
  final Future<List<dynamic>> Function(List<dynamic> current)? loadMore;
  const TikTokReelsViewer({
    super.key,
    required this.reels,
    this.initialIndex = 0,
    this.loadMore,
  });
  @override
  State<TikTokReelsViewer> createState() => _TikTokReelsViewerState();
}

class _TikTokReelsViewerState extends State<TikTokReelsViewer> {
  late final PageController controller;
  late final List<dynamic> reels;
  final Map<String, PageController> creatorControllers = {};
  final Map<String, int> activeReelByCreator = {};
  int active = 0;
  bool hasMore = false,
      loadingMore = false,
      loadFailed = false,
      composerOpen = false;

  String _creatorKey(Map item) =>
      (item['user_id'] ?? item['creator_id'] ?? 'unknown').toString();

  List<MapEntry<String, List<dynamic>>> get creatorGroups {
    final grouped = <String, List<dynamic>>{};
    for (final reel in reels) {
      final item = reel as Map;
      grouped.putIfAbsent(_creatorKey(item), () => <dynamic>[]).add(reel);
    }
    return grouped.entries.toList();
  }

  String _initialCreatorKey() {
    if (reels.isEmpty ||
        widget.initialIndex < 0 ||
        widget.initialIndex >= reels.length) {
      return '';
    }
    return _creatorKey(reels[widget.initialIndex] as Map);
  }

  int _initialReelIndexFor(String key, List<dynamic> items) {
    if (key != _initialCreatorKey()) return activeReelByCreator[key] ?? 0;
    final id = (reels[widget.initialIndex] as Map)['id'].toString();
    final index = items.indexWhere(
      (item) => (item as Map)['id'].toString() == id,
    );
    return index < 0 ? 0 : index;
  }

  PageController _creatorController(String key, List<dynamic> items) =>
      creatorControllers.putIfAbsent(
        key,
        () => PageController(initialPage: _initialReelIndexFor(key, items)),
      );

  @override
  void initState() {
    super.initState();
    mtaaAtmosphereEnabled.value = false;
    mtaaChristmasIconDecorations.value = false;
    reels = List<dynamic>.from(widget.reels);
    final groups = creatorGroups;
    final key = _initialCreatorKey();
    active = groups.indexWhere((group) => group.key == key);
    if (active < 0) active = 0;
    hasMore = widget.loadMore != null && reels.length >= 30;
    controller = PageController(initialPage: active);
  }

  Future<void> _loadMore() async {
    if (loadingMore || !hasMore || widget.loadMore == null || reels.isEmpty) {
      return;
    }
    setState(() {
      loadingMore = true;
      loadFailed = false;
    });
    try {
      final next = await widget.loadMore!(List<dynamic>.unmodifiable(reels));
      if (!mounted) return;
      final known = reels.map((item) => (item as Map)['id'].toString()).toSet();
      final fresh = next
          .where((item) => known.add((item as Map)['id'].toString()))
          .toList();
      setState(() {
        reels.addAll(fresh);
        hasMore = next.length >= 30 && fresh.isNotEmpty;
        loadFailed = false;
      });
    } catch (_) {
      if (mounted) setState(() => loadFailed = true);
    } finally {
      if (mounted) setState(() => loadingMore = false);
    }
  }

  Future<void> _openComposer() async {
    if (composerOpen) return;
    setState(() => composerOpen = true);
    try {
      final selected = await ReelGalleryPicker.show(context);
      if (!mounted || selected == null) return;
      final posted = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => ReelComposerPage(initialMedia: selected),
        ),
      );
      if (posted != true || !mounted) return;
      try {
        final response = await Api.get('/api/reels?limit=30');
        final fresh = List<dynamic>.from(response['reels'] ?? []);
        if (!mounted || fresh.isEmpty) return;
        for (final page in creatorControllers.values) {
          page.dispose();
        }
        creatorControllers.clear();
        activeReelByCreator.clear();
        setState(() {
          reels
            ..clear()
            ..addAll(fresh);
          active = 0;
          hasMore = fresh.length >= 30;
          loadFailed = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && controller.hasClients) controller.jumpToPage(0);
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceFirst('Exception: ', '')),
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => composerOpen = false);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    for (final page in creatorControllers.values) {
      page.dispose();
    }
    mtaaAtmosphereEnabled.value = true;
    mtaaChristmasIconDecorations.value = activeMtaaPalette.name == 'Christmas';
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = creatorGroups;
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: controller,
        scrollDirection: Axis.vertical,
        reverse: true,
        itemCount: groups.length + (hasMore ? 1 : 0),
        onPageChanged: (index) {
          setState(() => active = index);
          if (hasMore && index >= groups.length - 2) _loadMore();
        },
        itemBuilder: (context, groupIndex) {
          if (groupIndex >= groups.length) {
            return Center(
              child: loadFailed
                  ? TextButton.icon(
                      onPressed: _loadMore,
                      icon: const MtaaIcon(Icons.refresh, color: Colors.white),
                      label: const Text(
                        'Tap to load more Reels',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : const CircularProgressIndicator(color: Colors.white),
            );
          }
          final group = groups[groupIndex];
          final creatorPage = _creatorController(group.key, group.value);
          return PageView.builder(
            key: PageStorageKey('creator-reels-${group.key}'),
            controller: creatorPage,
            scrollDirection: Axis.horizontal,
            reverse: true,
            itemCount: group.value.length,
            onPageChanged: (reelIndex) {
              activeReelByCreator[group.key] = reelIndex;
              setState(() {});
            },
            itemBuilder: (context, reelIndex) {
              final reel = Map<String, dynamic>.from(
                group.value[reelIndex] as Map,
              );
              final currentIndex =
                  activeReelByCreator[group.key] ??
                  _initialReelIndexFor(group.key, group.value);
              return _StoryReelPage(
                key: ValueKey('reel-${reel['id']}'),
                story: reel,
                isActive:
                    groupIndex == active &&
                    currentIndex == reelIndex &&
                    !composerOpen,
                isReel: true,
                onCreateReel: _openComposer,
              );
            },
          );
        },
      ),
    );
  }
}

class ReelVideoThumbnail extends StatefulWidget {
  final String url;
  const ReelVideoThumbnail({super.key, required this.url});
  @override
  State<ReelVideoThumbnail> createState() => _ReelVideoThumbnailState();
}

class _ReelVideoThumbnailState extends State<ReelVideoThumbnail> {
  VideoPlayerController? _controller;
  bool _ready = false;
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(Api.absolute(widget.url)),
      );
      _controller = controller;
      await controller.initialize();
      await controller.setVolume(0);
      await controller.setLooping(true);
      if (!mounted || !identical(_controller, controller)) {
        await controller.dispose();
        return;
      }
      setState(() => _ready = true);
      await controller.play();
    } catch (_) {
      if (mounted) setState(() => _ready = false);
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    _controller = null;
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (!_ready || controller == null || !controller.value.isInitialized) {
      return const ColoredBox(
        color: Colors.black12,
        child: Center(
          child: Icon(
            Icons.play_circle_fill_rounded,
            color: Colors.white70,
            size: 34,
          ),
        ),
      );
    }
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: controller.value.size.width,
        height: controller.value.size.height,
        child: VideoPlayer(controller),
      ),
    );
  }
}

class ReelComposerPage extends StatefulWidget {
  final XFile initialMedia;
  const ReelComposerPage({super.key, required this.initialMedia});
  @override
  State<ReelComposerPage> createState() => _ReelComposerPageState();
}

class _ReelComposerPageState extends State<ReelComposerPage> {
  XFile? media;
  String mediaType = 'video', effect = 'none';
  VideoPlayerController? previewController;
  bool previewReady = false, uploading = false;
  final caption = TextEditingController();
  final title = TextEditingController();
  final link = TextEditingController();
  bool showMoreOptions = false, showEffects = false, contentDisclosure = false;
  String privacy = 'public', commentPrivacy = 'everyone';
  List<int> audienceIds = [];
  static const effects = <String, String>{
    'none': 'Original',
    'vivid': 'Vivid',
    'warm': 'Warm',
    'cool': 'Cool',
    'mono': 'Mono',
    'noir': 'Noir',
    'fade': 'Fade',
    'vintage': 'Vintage',
  };

  ColorFilter filterFor(String key) {
    switch (key) {
      case 'vivid':
        return const ColorFilter.matrix(<double>[
          1.22,
          -.08,
          -.08,
          0,
          5,
          -.05,
          1.18,
          -.05,
          0,
          4,
          -.05,
          -.05,
          1.20,
          0,
          5,
          0,
          0,
          0,
          1,
          0,
        ]);
      case 'warm':
        return const ColorFilter.matrix(<double>[
          1.10,
          .04,
          0,
          0,
          8,
          .02,
          1.02,
          0,
          0,
          2,
          0,
          0,
          .84,
          0,
          -2,
          0,
          0,
          0,
          1,
          0,
        ]);
      case 'cool':
        return const ColorFilter.matrix(<double>[
          .92,
          0,
          0,
          0,
          -2,
          0,
          1.02,
          .02,
          0,
          1,
          0,
          .04,
          1.16,
          0,
          5,
          0,
          0,
          0,
          1,
          0,
        ]);
      case 'mono':
        return const ColorFilter.matrix(<double>[
          .2126,
          .7152,
          .0722,
          0,
          0,
          .2126,
          .7152,
          .0722,
          0,
          0,
          .2126,
          .7152,
          .0722,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);
      case 'noir':
        return const ColorFilter.matrix(<double>[
          .30,
          .59,
          .11,
          0,
          -24,
          .30,
          .59,
          .11,
          0,
          -24,
          .30,
          .59,
          .11,
          0,
          -24,
          0,
          0,
          0,
          1,
          0,
        ]);
      case 'fade':
        return const ColorFilter.matrix(<double>[
          .88,
          .04,
          .04,
          0,
          22,
          .04,
          .88,
          .04,
          0,
          22,
          .04,
          .04,
          .88,
          0,
          22,
          0,
          0,
          0,
          1,
          0,
        ]);
      case 'vintage':
        return const ColorFilter.matrix(<double>[
          .92,
          .16,
          .04,
          0,
          12,
          .08,
          .88,
          .04,
          0,
          5,
          .02,
          .10,
          .72,
          0,
          -4,
          0,
          0,
          0,
          1,
          0,
        ]);
      default:
        return const ColorFilter.mode(Colors.transparent, BlendMode.dst);
    }
  }

  ColorFilter get activeFilter => filterFor(effect);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setMedia(widget.initialMedia);
    });
  }

  @override
  void dispose() {
    previewController?.dispose();
    caption.dispose();
    title.dispose();
    link.dispose();
    super.dispose();
  }

  Future<void> setMedia(XFile? selected) async {
    if (selected == null) return;
    final old = previewController;
    previewController = null;
    previewReady = false;
    await old?.dispose();
    final ext = selected.path.toLowerCase().split('.').last;
    final image =
        (selected.mimeType ?? '').startsWith('image/') ||
        const {
          'jpg',
          'jpeg',
          'png',
          'webp',
          'gif',
          'avif',
          'heic',
          'heif',
          'bmp',
        }.contains(ext);
    if (!mounted) return;
    setState(() {
      media = selected;
      mediaType = image ? 'image' : 'video';
      effect = 'none';
    });
    if (!image) {
      try {
        final c = VideoPlayerController.file(File(selected.path));
        previewController = c;
        await c.initialize();
        await c.setLooping(true);
        await c.setVolume(0);
        if (mounted && identical(previewController, c)) {
          setState(() => previewReady = true);
          await c.play();
        }
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Could not preview this video. Please choose another.',
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> chooseGallery() async {
    final selected = await ReelGalleryPicker.show(context);
    if (!mounted || selected == null) return;
    await setMedia(selected);
  }

  Future<void> chooseCamera() async {
    final kind = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panel,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Create with camera',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            ListTile(
              leading: MtaaIcon(Icons.photo_camera, color: purple),
              title: Text('Take a photo', style: TextStyle(color: ink)),
              onTap: () => Navigator.pop(ctx, 'photo'),
            ),
            ListTile(
              leading: MtaaIcon(Icons.videocam, color: purple),
              title: Text('Record a video', style: TextStyle(color: ink)),
              onTap: () => Navigator.pop(ctx, 'video'),
            ),
          ],
        ),
      ),
    );
    if (kind == 'photo') {
      await setMedia(
        await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 94,
        ),
      );
    }
    if (kind == 'video') {
      await setMedia(
        await ImagePicker().pickVideo(
          source: ImageSource.camera,
          maxDuration: const Duration(minutes: 3),
        ),
      );
    }
  }

  Future<List<int>?> chooseAudience() async {
    try {
      final response = await Api.get('/api/story-audience');
      final people = List<Map<String, dynamic>>.from(
        (response['people'] ?? response['contacts'] ?? []).map(
          (person) => Map<String, dynamic>.from(person as Map),
        ),
      );
      if (!mounted) return null;
      if (people.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No contacts or followed accounts are available yet.',
            ),
          ),
        );
        return null;
      }
      int? selected = audienceIds.isEmpty ? null : audienceIds.first;
      return await showModalBottomSheet<List<int>>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: canvas,
        barrierColor: Colors.black54,
        builder: (sheetContext) => StatefulBuilder(
          builder: (sheetContext, refresh) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: .92,
            minChildSize: .72,
            maxChildSize: .96,
            builder: (context, scrollController) => Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: mutedInk.withValues(alpha: .45),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Who can watch this Reel?',
                              style: TextStyle(
                                color: ink,
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Choose one person from your contacts or people you follow.',
                              style: TextStyle(color: mutedInk, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: MtaaIcon(Icons.close, color: ink),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: mutedInk.withValues(alpha: .18)),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                    children: [
                      for (final group in ['contact', 'following']) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                          child: Text(
                            group == 'contact'
                                ? 'YOUR CONTACTS'
                                : 'PEOPLE YOU FOLLOW',
                            style: TextStyle(
                              color: mutedInk,
                              fontSize: 11,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        for (final person in people.where(
                          (person) =>
                              (person['sources'] is List
                                      ? List<String>.from(person['sources'])
                                      : [person['source']?.toString() ?? ''])
                                  .contains(group),
                        ))
                          Material(
                            color: selected == (person['id'] as num).toInt()
                                ? purple.withValues(alpha: .10)
                                : panel,
                            borderRadius: BorderRadius.circular(15),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              child: RadioListTile<int>(
                                value: (person['id'] as num).toInt(),
                                groupValue: selected,
                                activeColor: purple,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                secondary: CircleAvatar(
                                  backgroundColor: panelSoft,
                                  backgroundImage:
                                      (person['avatar_url'] ?? '')
                                          .toString()
                                          .isNotEmpty
                                      ? MtaaCachedImageProvider(
                                          person['avatar_url'].toString(),
                                        )
                                      : null,
                                  child:
                                      (person['avatar_url'] ?? '')
                                          .toString()
                                          .isEmpty
                                      ? MtaaIcon(
                                          Icons.person_rounded,
                                          color: mutedInk,
                                        )
                                      : null,
                                ),
                                title: Text(
                                  person['full_name']?.toString() ??
                                      'MTAA user',
                                  style: TextStyle(
                                    color: ink,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                subtitle: Text(
                                  (person['username'] ?? '').toString().isEmpty
                                      ? (group == 'contact'
                                            ? 'Saved contact'
                                            : 'Following')
                                      : '@${person['username']} Â· ${group == 'contact' ? 'Contact' : 'Following'}',
                                  style: TextStyle(color: mutedInk),
                                ),
                                onChanged: (value) =>
                                    refresh(() => selected = value),
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    12,
                    18,
                    MediaQuery.of(sheetContext).viewInsets.bottom + 16,
                  ),
                  decoration: BoxDecoration(
                    color: canvas,
                    border: Border(
                      top: BorderSide(color: mutedInk.withValues(alpha: .18)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: selected == null
                              ? null
                              : () => Navigator.pop(sheetContext, [selected!]),
                          child: const Text('Done'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
      return null;
    }
  }

  Future<void> publish() async {
    final chosen = media;
    if (chosen == null || uploading) return;
    setState(() => uploading = true);
    try {
      final f = await Api.uploadFile(chosen.path);
      final mime = (f['mimeType'] ?? '').toString();
      if (mediaType == 'image' && !mime.startsWith('image/')) {
        throw Exception('Select an image for this Reel.');
      }
      if (mediaType == 'video' && !mime.startsWith('video/')) {
        throw Exception('Select a video for this Reel.');
      }
      await Api.post('/api/reels', {
        'mediaUrl': f['url'],
        'mediaType': mediaType,
        'mediaEffect': effect,
        'caption': [
          title.text.trim(),
          caption.text.trim(),
        ].where((part) => part.isNotEmpty).join('\n\n'),
        'privacy': privacy,
        'commentPrivacy': commentPrivacy,
        'audienceIds': audienceIds,
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Your Reel is now live.')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  Widget preview() {
    final f = media;
    if (f == null) {
      return ColoredBox(
        color: panelSoft,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MtaaIcon(Icons.video_library_rounded, color: purple, size: 56),
              SizedBox(height: 12),
              Text(
                'Your Reel preview appears here',
                style: TextStyle(color: ink, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 6),
              Text(
                'Choose a photo or video to start',
                style: TextStyle(color: mutedInk),
              ),
            ],
          ),
        ),
      );
    }
    Widget content;
    if (mediaType == 'image') {
      content = Image.file(
        File(f.path),
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
      );
    } else if (previewController != null && previewReady) {
      content = FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: previewController!.value.size.width,
          height: previewController!.value.size.height,
          child: VideoPlayer(previewController!),
        ),
      );
    } else {
      content = const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ColorFiltered(colorFilter: activeFilter, child: content),
        if (mediaType == 'video')
          Center(
            child: IconButton.filledTonal(
              iconSize: 36,
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final c = previewController;
                if (c == null || !previewReady) return;
                setState(() => c.value.isPlaying ? c.pause() : c.play());
              },
              icon: MtaaIcon(
                (previewController?.value.isPlaying ?? false)
                    ? Icons.pause
                    : Icons.play_arrow,
              ),
            ),
          ),
        Positioned(
          top: 8,
          right: 8,
          child: IconButton.filledTonal(
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final old = previewController;
              previewController = null;
              previewReady = false;
              setState(() => media = null);
              await old?.dispose();
            },
            icon: const MtaaIcon(Icons.close),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      mtaaLightTheme,
      mtaaPaletteIndex,
      mtaaFontFamily,
      mtaaIconStyle,
    ]),
    builder: (context, _) => _buildComposer(context),
  );

  Widget _buildComposer(BuildContext context) {
    final selectedPrivacy = switch (privacy) {
      'contacts' => 'Friends',
      'selected' => 'Selected people',
      'contacts_except' => 'Friends exceptâ€¦',
      _ => 'Everyone can view this post',
    };
    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        backgroundColor: canvas,
        foregroundColor: ink,
        leading: IconButton(
          icon: MtaaIcon(Icons.arrow_back),
          onPressed: uploading ? null : () => Navigator.pop(context),
        ),
        title: Text(
          'Create Reel',
          style: TextStyle(
            color: ink,
            fontWeight: FontWeight.w800,
            fontSize: 19,
            fontFamily: mtaaFontFamily.value,
          ),
        ),
        actions: [
          TextButton(
            onPressed: media == null
                ? null
                : () => showDialog<void>(
                    context: context,
                    builder: (_) => Dialog(
                      backgroundColor: canvas,
                      insetPadding: const EdgeInsets.all(18),
                      child: AspectRatio(aspectRatio: 9 / 16, child: preview()),
                    ),
                  ),
            child: Text(
              'Preview',
              style: TextStyle(
                color: ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                children: [
                  Text(
                    'MEDIA',
                    style: TextStyle(
                      color: mutedInk,
                      fontSize: 11,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: SizedBox(
                          width: 116,
                          height: 150,
                          child: preview(),
                        ),
                      ),
                      const SizedBox(width: 16),
                      GestureDetector(
                        onTap: uploading ? null : chooseGallery,
                        child: Container(
                          width: 116,
                          height: 150,
                          decoration: BoxDecoration(
                            color: panel,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: purple.withValues(alpha: .42),
                              width: 1.2,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              MtaaIcon(
                                Icons.add_circle_outline_rounded,
                                color: purple,
                                size: 34,
                              ),
                              const SizedBox(height: 7),
                              Text(
                                'Add media',
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'DETAILS',
                    style: TextStyle(
                      color: mutedInk,
                      fontSize: 11,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: title,
                    maxLength: 80,
                    style: TextStyle(
                      color: ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'Add a title',
                      hintStyle: TextStyle(
                        color: mutedInk,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: purple, width: 1.6),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: mutedInk.withValues(alpha: .22)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: caption,
                    maxLength: 2000,
                    maxLines: 5,
                    minLines: 3,
                    style: TextStyle(color: ink, fontSize: 16, height: 1.45),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'Write a description. Add hashtags or mention people...',
                      hintStyle: TextStyle(
                        color: mutedInk,
                        fontSize: 16,
                        height: 1.45,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: purple, width: 1.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _editorAction(
                        Icons.tag,
                        'Hashtag',
                        () => caption.text = '${caption.text}#',
                      ),
                      _editorAction(
                        Icons.alternate_email,
                        'Mention',
                        () => caption.text = '${caption.text}@',
                      ),
                      _editorAction(
                        Icons.auto_awesome,
                        'Effects',
                        () => setState(() => showEffects = !showEffects),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (showEffects) ...[
                    Text(
                      'Choose a look',
                      style: TextStyle(color: ink, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 126,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        physics: const BouncingScrollPhysics(),
                        itemCount: effects.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final entry = effects.entries.elementAt(index);
                          final selected = effect == entry.key;
                          return GestureDetector(
                            onTap: () => setState(() => effect = entry.key),
                            child: SizedBox(
                              width: 82,
                              child: Column(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: 78,
                                    height: 88,
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: selected
                                            ? purple
                                            : mutedInk.withValues(alpha: .22),
                                        width: selected ? 2.4 : 1,
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: ColorFiltered(
                                        colorFilter: filterFor(entry.key),
                                        child:
                                            media != null &&
                                                mediaType == 'image'
                                            ? Image.file(
                                                File(media!.path),
                                                fit: BoxFit.cover,
                                                width: 78,
                                                height: 88,
                                              )
                                            : Container(
                                                decoration: const BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topLeft,
                                                    end: Alignment.bottomRight,
                                                    colors: [
                                                      Color(0xFFEF9A76),
                                                      Color(0xFF6D5A9C),
                                                      Color(0xFF243B55),
                                                    ],
                                                  ),
                                                ),
                                                child: const Center(
                                                  child: Text(
                                                    'Aa',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 29,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    entry.value,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: selected ? purple : ink,
                                      fontSize: 12,
                                      fontWeight: selected
                                          ? FontWeight.w900
                                          : FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Divider(color: mutedInk.withValues(alpha: .18), height: 20),
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    child: Text(
                      'POSTING PREFERENCES',
                      style: TextStyle(
                        color: mutedInk,
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _editorRow(
                    Icons.lock_open_outlined,
                    selectedPrivacy,
                    () async {
                      final v = await _showRadioChoice(
                        title: 'Who can watch your Reel?',
                        selected: privacy,
                        options: const [
                          ('public', 'Everyone'),
                          ('contacts', 'My contacts'),
                          ('selected', 'Selected people'),
                          ('contacts_except', 'My contacts exceptâ€¦'),
                        ],
                      );
                      if (v == null) return;
                      if (v == 'selected' || v == 'contacts_except') {
                        final ids = await chooseAudience();
                        if (ids == null) return;
                        setState(() {
                          privacy = v;
                          audienceIds = ids;
                        });
                      } else {
                        setState(() {
                          privacy = v;
                          audienceIds = [];
                        });
                      }
                    },
                  ),
                  _editorRow(Icons.link, 'Link', () async {
                    await showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: panel,
                      builder: (ctx) => Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          20,
                          20,
                          MediaQuery.of(ctx).viewInsets.bottom + 24,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Add a link',
                              style: TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: link,
                              style: TextStyle(color: ink),
                              decoration: InputDecoration(
                                hintText: 'https://',
                                hintStyle: TextStyle(color: mutedInk),
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text('Save link'),
                            ),
                          ],
                        ),
                      ),
                    );
                    if (context.mounted && link.text.trim().isNotEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Link saved in this editor. Link attachments are not yet supported when publishing Reels.',
                          ),
                        ),
                      );
                    }
                  }),
                  _editorRow(
                    Icons.campaign_outlined,
                    'Content disclosure and ads',
                    () {
                      setState(() => contentDisclosure = !contentDisclosure);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            contentDisclosure
                                ? 'Disclosure marked for this draft.'
                                : 'Disclosure turned off.',
                          ),
                        ),
                      );
                    },
                    trailing: Switch(
                      value: contentDisclosure,
                      onChanged: (v) => setState(() => contentDisclosure = v),
                    ),
                  ),
                  _editorRow(Icons.share_outlined, 'Share', () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Your Reel can be shared after it is published.',
                        ),
                      ),
                    );
                  }),
                  _editorRow(
                    Icons.more_horiz,
                    'More',
                    () => setState(() => showMoreOptions = !showMoreOptions),
                  ),
                  if (showMoreOptions) ...[
                    const SizedBox(height: 8),
                    _editorRow(
                      Icons.mode_comment_outlined,
                      'Who can comment',
                      () async {
                        final value = await _showRadioChoice(
                          title: 'Who can comment on your Reel?',
                          selected: commentPrivacy,
                          options: const [
                            ('everyone', 'Everyone'),
                            ('followers', 'Your followers'),
                            ('contacts', 'My contacts'),
                            ('nobody', 'No one'),
                          ],
                        );
                        if (value != null) {
                          setState(() => commentPrivacy = value);
                        }
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            switch (commentPrivacy) {
                              'followers' => 'Your followers',
                              'contacts' => 'My contacts',
                              'nobody' => 'No one',
                              _ => 'Everyone',
                            },
                            style: TextStyle(
                              color: mutedInk,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          MtaaIcon(Icons.chevron_right, color: mutedInk),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              decoration: BoxDecoration(
                color: canvas,
                border: Border(
                  top: BorderSide(color: mutedInk.withValues(alpha: .18)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isMtaaLight ? .04 : .12,
                    ),
                    blurRadius: 14,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 58,
                      child: OutlinedButton.icon(
                        onPressed: uploading
                            ? null
                            : () => ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Draft saving is coming soon. Your selected media remains on this screen.',
                                  ),
                                ),
                              ),
                        icon: MtaaIcon(Icons.inventory_2_outlined),
                        label: Text(
                          'Drafts',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ink,
                          backgroundColor: panelSoft,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 58,
                      child: FilledButton.icon(
                        onPressed: media == null || uploading ? null : publish,
                        icon: uploading
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: ink,
                                ),
                              )
                            : MtaaIcon(Icons.arrow_upward_rounded),
                        label: Text(
                          uploading ? 'Postingâ€¦' : 'Post',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: purple,
                          foregroundColor: purple.computeLuminance() > .42
                              ? const Color(0xFF17212B)
                              : Colors.white,
                          shape: const StadiumBorder(),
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

  Future<String?> _showRadioChoice({
    required String title,
    required String selected,
    required List<(String, String)> options,
  }) async {
    String current = selected;
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: canvas,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, refresh) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: .72,
          minChildSize: .55,
          maxChildSize: .92,
          builder: (context, controller) => Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: mutedInk.withValues(alpha: .45),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: ink,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: MtaaIcon(Icons.close, color: ink),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: mutedInk.withValues(alpha: .18)),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  children: [
                    for (final option in options)
                      RadioListTile<String>(
                        value: option.$1,
                        groupValue: current,
                        activeColor: purple,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                        title: Text(
                          option.$2,
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onChanged: (value) =>
                            refresh(() => current = value ?? current),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(sheetContext, current),
                    child: const Text('Done'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _editorAction(IconData icon, String label, VoidCallback onTap) =>
      Material(
        color: panelSoft,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MtaaIcon(icon, color: purple, size: 18),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _editorRow(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Widget? trailing,
  }) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: MtaaIcon(icon, color: ink, size: 25),
    title: Text(
      label,
      style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w700),
    ),
    trailing:
        trailing ?? MtaaIcon(Icons.chevron_right, color: mutedInk, size: 26),
    onTap: onTap,
  );
}

class StoryReelsViewer extends StatefulWidget {
  final List<dynamic> stories;
  final int initialIndex;
  const StoryReelsViewer({
    super.key,
    required this.stories,
    required this.initialIndex,
  });
  @override
  State<StoryReelsViewer> createState() => _StoryReelsViewerState();
}

class _StoryReelsViewerState extends State<StoryReelsViewer> {
  late final PageController controller;
  late final List<List<dynamic>> peopleStories;
  late final List<int> originalIndexes;
  int initialPerson = 0;
  int initialStory = 0;
  int activePerson = 0;

  @override
  void initState() {
    super.initState();
    final grouped = <String, List<dynamic>>{};
    final firstIndexes = <String, int>{};
    for (var i = 0; i < widget.stories.length; i++) {
      final story = Map<String, dynamic>.from(widget.stories[i] as Map);
      final key = story['user_id'].toString();
      grouped.putIfAbsent(key, () => []);
      firstIndexes.putIfAbsent(key, () => i);
      grouped[key]!.add(story);
    }
    peopleStories = grouped.values.toList();
    originalIndexes = grouped.keys.map((key) => firstIndexes[key]!).toList();
    for (var p = 0; p < peopleStories.length; p++) {
      final found = peopleStories[p].indexWhere(
        (story) =>
            story['id'].toString() ==
            (widget.stories[widget.initialIndex] as Map)['id'].toString(),
      );
      if (found >= 0) {
        initialPerson = p;
        initialStory = found;
        break;
      }
    }
    activePerson = initialPerson;
    controller = PageController(initialPage: initialPerson);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    backgroundColor: Colors.black,
    body: Stack(
      children: [
        PageView.builder(
          controller: controller,
          scrollDirection: Axis.vertical,
          reverse: true,
          itemCount: peopleStories.length,
          onPageChanged: (index) => setState(() => activePerson = index),
          itemBuilder: (c, i) => _StoryPersonPager(
            key: ValueKey('person-${peopleStories[i].first['user_id']}'),
            stories: peopleStories[i],
            initialIndex: i == initialPerson ? initialStory : 0,
            isActive: i == activePerson,
          ),
        ),
        Positioned(
          top: MediaQuery.of(c).padding.top + 8,
          left: 12,
          child: IconButton(
            onPressed: () => Navigator.pop(c),
            icon: const MtaaIcon(
              Icons.arrow_back,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ],
    ),
  );
}

class _StoryPersonPager extends StatefulWidget {
  final List<dynamic> stories;
  final int initialIndex;
  final bool isActive;
  const _StoryPersonPager({
    super.key,
    required this.stories,
    required this.initialIndex,
    required this.isActive,
  });
  @override
  State<_StoryPersonPager> createState() => _StoryPersonPagerState();
}

class _StoryPersonPagerState extends State<_StoryPersonPager> {
  late final PageController controller;
  int current = 0;
  DateTime pageStarted = DateTime.now();

  @override
  void initState() {
    super.initState();
    current = widget.initialIndex;
    controller = PageController(initialPage: current);
    WidgetsBinding.instance.addPostFrameCallback((_) => markViewed(current));
  }

  Future<void> markViewed(int index) async {
    if (index < 0 || index >= widget.stories.length) return;
    try {
      await Api.post('/api/stories/${widget.stories[index]['id']}/view', {});
    } catch (_) {}
  }

  Future<void> changed(int index) async {
    final previous = current;
    final elapsed = DateTime.now().difference(pageStarted).inMilliseconds;
    if (mounted) setState(() => current = index);
    pageStarted = DateTime.now();
    if (elapsed > 0 && previous < widget.stories.length) {
      Api.post('/api/stories/${widget.stories[previous]['id']}/engagement', {
        'eventType': 'watch',
        'watchMs': elapsed,
      }).catchError((_) => <String, dynamic>{});
    }
    await markViewed(index);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
    controller: controller,
    scrollDirection: Axis.horizontal,
    reverse: true,
    itemCount: widget.stories.length,
    onPageChanged: changed,
    itemBuilder: (context, index) => _StoryReelPage(
      story: Map<String, dynamic>.from(widget.stories[index] as Map),
      isActive: widget.isActive && index == current,
      isReel: false,
    ),
  );
}

class _StoryReelPage extends StatefulWidget {
  final Map<String, dynamic> story;
  final bool isActive;
  final bool isReel;
  final VoidCallback? onCreateReel;
  const _StoryReelPage({
    super.key,
    required this.story,
    required this.isActive,
    required this.isReel,
    this.onCreateReel,
  });
  @override
  State<_StoryReelPage> createState() => _StoryReelPageState();
}

class _StoryReelPageState extends State<_StoryReelPage> {
  void openCreatorProfile() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => SocialProfileSheet(
        userId: (widget.story['user_id'] as num).toInt(),
        initialName: widget.story['full_name']?.toString() ?? 'Mtaa user',
        initialAvatar: widget.story['avatar_url']?.toString(),
      ),
    );
  }

  bool liked = false;
  bool liking = false;
  bool following = false;
  bool deleting = false;
  int likesCount = 0, commentsCount = 0, resharesCount = 0;
  DateTime? _reelStartedAt;

  void _startReelAnalytics() {
    if (!widget.isReel || _reelStartedAt != null) return;
    _reelStartedAt = DateTime.now();
    Api.post(
      '/api/stories/${widget.story['id']}/view',
      {},
    ).catchError((_) => <String, dynamic>{});
  }

  void _finishReelAnalytics() {
    final started = _reelStartedAt;
    _reelStartedAt = null;
    if (!widget.isReel || started == null) return;
    final elapsed = DateTime.now().difference(started).inMilliseconds;
    if (elapsed < 500) return;
    Api.post('/api/stories/${widget.story['id']}/engagement', {
      'eventType': 'watch',
      'watchMs': elapsed,
    }).catchError((_) => <String, dynamic>{});
  }

  @override
  void initState() {
    super.initState();
    liked = widget.story['liked'] == true || widget.story['liked'] == 1;
    following =
        widget.story['followed'] == true || widget.story['followed'] == 1;
    likesCount = (widget.story['likes'] as num?)?.toInt() ?? 0;
    commentsCount = (widget.story['comments'] as num?)?.toInt() ?? 0;
    resharesCount = (widget.story['reshares'] as num?)?.toInt() ?? 0;
    if (widget.isReel && widget.isActive) _startReelAnalytics();
  }

  @override
  void didUpdateWidget(covariant _StoryReelPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive && !widget.isActive) _finishReelAnalytics();
    if (!oldWidget.isActive && widget.isActive) _startReelAnalytics();
  }

  @override
  void dispose() {
    _finishReelAnalytics();
    super.dispose();
  }

  Future<void> like() async {
    if (liking) return;
    final previous = liked;
    final previousCount = likesCount;
    final next = !previous;
    setState(() {
      liking = true;
      liked = next;
      likesCount = (previousCount + (next ? 1 : -1)).clamp(0, 1 << 30);
    });
    try {
      final r = await Api.post('/api/stories/${widget.story['id']}/like', {
        'reaction': 'heart',
      });
      if (mounted) {
        setState(() {
          liked = r['liked'] == true || r['liked'] == 1;
          likesCount = (r['likes'] as num?)?.toInt() ?? likesCount;
          liking = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          liked = previous;
          likesCount = previousCount;
          liking = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> toggleFollow() async {
    final id = widget.story['user_id'];
    try {
      if (following) {
        await Api.request('DELETE', '/api/users/$id/follow');
      } else {
        await Api.post('/api/users/$id/follow', {});
      }
      if (mounted) setState(() => following = !following);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> reshare() async {
    final caption = TextEditingController();
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: panel,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reshare video',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: caption,
                maxLength: 500,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add your own caption (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(sheetContext, true),
                  icon: const MtaaIcon(Icons.repeat_rounded),
                  label: const Text('Reshare to contacts'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true) {
      caption.dispose();
      return;
    }
    try {
      final result = await Api.post(
        '/api/stories/${widget.story['id']}/reshare',
        {
          'privacy': 'contacts',
          'audienceIds': [],
          'caption': caption.text.trim(),
        },
      );
      if (mounted) {
        setState(() {
          resharesCount =
              (result['reshares'] as num?)?.toInt() ?? resharesCount + 1;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Video reshared to your contacts.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      caption.dispose();
    }
  }

  Future<void> shareContent() async {
    final mediaUrl = (widget.story['media_url'] ?? '').toString();
    final mediaType = (widget.story['media_type'] ?? '').toString();
    final caption = (widget.story['caption'] ?? '').toString();
    final isText = mediaType == 'text' || mediaUrl.isEmpty;
    final mediaPath = mediaUrl.split('?').first.toLowerCase();
    final extension = mediaPath.contains('.') ? mediaPath.split('.').last : '';
    final chatMediaType = mediaType == 'video'
        ? (extension == 'mov'
              ? 'video/quicktime'
              : extension == 'webm'
              ? 'video/webm'
              : 'video/mp4')
        : mediaType == 'image'
        ? (extension == 'png'
              ? 'image/png'
              : extension == 'webp'
              ? 'image/webp'
              : extension == 'gif'
              ? 'image/gif'
              : extension == 'avif'
              ? 'image/avif'
              : 'image/jpeg')
        : '';
    final choice = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * .72,
          child: DefaultTabController(
            length: 2,
            child: Column(
              children: [
                const SizedBox(height: 14),
                Text(
                  'Share ${widget.isReel ? 'Reel' : 'status'}',
                  style: TextStyle(
                    color: ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () =>
                          Navigator.pop(sheetContext, {'type': 'status'}),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      label: const Text('Share to my status'),
                    ),
                  ),
                ),
                const TabBar(
                  tabs: [
                    Tab(text: 'Chats'),
                    Tab(text: 'Groups'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      FutureBuilder<Map<String, dynamic>>(
                        future: Api.get('/api/chats'),
                        builder: (context, snap) {
                          final rows = List<dynamic>.from(
                            snap.data?['chats'] ?? [],
                          );
                          if (snap.connectionState != ConnectionState.done) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (rows.isEmpty) {
                            return Center(
                              child: Text(
                                'No chats available',
                                style: TextStyle(color: mutedInk),
                              ),
                            );
                          }
                          return ListView.builder(
                            itemCount: rows.length,
                            itemBuilder: (context, i) {
                              final c = Map<String, dynamic>.from(
                                rows[i] as Map,
                              );
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: brandMint,
                                  child: Text(
                                    (c['full_name'] ?? '?').toString().isEmpty
                                        ? '?'
                                        : (c['full_name'] ?? '?')
                                              .toString()[0]
                                              .toUpperCase(),
                                  ),
                                ),
                                title: Text(
                                  (c['full_name'] ?? 'MTAA member').toString(),
                                  style: TextStyle(color: ink),
                                ),
                                subtitle: Text(
                                  'Chat',
                                  style: TextStyle(color: mutedInk),
                                ),
                                onTap: () => Navigator.pop(sheetContext, {
                                  'type': 'chat',
                                  'id': c['id'],
                                  'name': c['full_name'],
                                }),
                              );
                            },
                          );
                        },
                      ),
                      FutureBuilder<Map<String, dynamic>>(
                        future: Api.get('/api/groups'),
                        builder: (context, snap) {
                          final rows = List<dynamic>.from(
                            snap.data?['groups'] ?? [],
                          );
                          if (snap.connectionState != ConnectionState.done) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (rows.isEmpty) {
                            return Center(
                              child: Text(
                                'No groups available',
                                style: TextStyle(color: mutedInk),
                              ),
                            );
                          }
                          return ListView.builder(
                            itemCount: rows.length,
                            itemBuilder: (context, i) {
                              final g = Map<String, dynamic>.from(
                                rows[i] as Map,
                              );
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: brandMint,
                                  child: Icon(
                                    Icons.group_rounded,
                                    color: purple,
                                  ),
                                ),
                                title: Text(
                                  (g['name'] ?? 'Group').toString(),
                                  style: TextStyle(color: ink),
                                ),
                                subtitle: Text(
                                  'Group chat',
                                  style: TextStyle(color: mutedInk),
                                ),
                                onTap: () => Navigator.pop(sheetContext, {
                                  'type': 'group',
                                  'id': g['id'],
                                  'name': g['name'],
                                }),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    final destination = choice['type'] == 'status'
        ? 'your status'
        : (choice['name'] ?? (choice['type'] == 'group' ? 'group' : 'chat'))
              .toString();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: Text(
          'Confirm sharing',
          style: TextStyle(color: ink, fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Share this ${widget.isReel ? 'reel' : 'status'} to $destination?',
              style: TextStyle(color: ink),
            ),
            const SizedBox(height: 14),
            if (!isText && mediaType == 'image')
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image(
                  image: MtaaCachedImageProvider(Api.absolute(mediaUrl)),
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.broken_image_outlined, size: 42),
                ),
              )
            else if (!isText && mediaType == 'video')
              Container(
                height: 96,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.play_circle_fill_rounded, size: 48),
              )
            else
              Text(
                caption,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: mutedInk),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.send_rounded),
            label: const Text('Share'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      if (choice['type'] == 'status') {
        await Api.post('/api/stories', {
          'mediaUrl': isText ? '' : mediaUrl,
          'mediaType': isText ? 'text' : mediaType,
          'caption': isText
              ? (caption.isEmpty ? 'Shared from MTAA' : caption)
              : caption,
          'privacy': 'contacts',
          'audienceIds': [],
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Shared to your status.')),
          );
        }
      } else if (choice['type'] == 'chat') {
        await Api.post('/api/messages', {
          'recipientId': choice['id'],
          'body': isText
              ? caption
              : 'Shared a ${widget.isReel ? 'Reel' : 'status'}',
          'mediaUrl': isText ? '' : mediaUrl,
          'mediaType': isText ? '' : chatMediaType,
          'fileName': widget.isReel
              ? (mediaType == 'video' ? 'Shared Reel.mp4' : 'Shared Reel image')
              : (mediaType == 'video'
                    ? 'Shared status.mp4'
                    : 'Shared status image'),
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Shared with ${choice['name'] ?? 'chat'}.')),
          );
        }
      } else {
        await Api.post('/api/groups/${choice['id']}/messages', {
          'body': isText
              ? caption
              : 'Shared a ${widget.isReel ? 'Reel' : 'status'}',
          'mediaUrl': isText ? '' : mediaUrl,
          'mediaType': isText ? '' : chatMediaType,
          'fileName': widget.isReel
              ? (mediaType == 'video' ? 'Shared Reel.mp4' : 'Shared Reel image')
              : (mediaType == 'video'
                    ? 'Shared status.mp4'
                    : 'Shared status image'),
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Shared with ${choice['name'] ?? 'group'}.'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> comments() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: panel,
      builder: (_) => StoryCommentsSheet(
        storyId: (widget.story['id'] as num).toInt(),
        onCommentAdded: () {
          if (mounted) setState(() => commentsCount++);
        },
      ),
    );
  }

  Future<void> togglePinned() async {
    final was =
        widget.story['is_pinned'] == true || widget.story['is_pinned'] == 1;
    try {
      final r = await Api.post('/api/reels/${widget.story['id']}/pin', {
        'pinned': !was,
      });
      if (!mounted) return;
      setState(() => widget.story['is_pinned'] = r['pinned'] == true ? 1 : 0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            r['pinned'] == true
                ? 'Reel pinned to your profile.'
                : 'Reel unpinned.',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> deleteOwnedPost() async {
    if (deleting) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          widget.isReel ? 'Delete this Reel?' : 'Delete this status?',
        ),
        content: Text(
          widget.isReel
              ? 'This permanently removes the Reel, its comments and reactions. People will no longer be able to watch it.'
              : "This removes your status and its interactions from everyone's status feed.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(widget.isReel ? 'Delete Reel' : 'Delete Status'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => deleting = true);
    try {
      final endpoint = widget.isReel ? '/api/reels/' : '/api/stories/';
      await Api.request('DELETE', endpoint + widget.story['id'].toString());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isReel
                ? 'Reel deleted successfully.'
                : 'Status deleted successfully.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => deleting = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final type = widget.story['media_type'].toString();
    final caption = (widget.story['caption'] ?? '').toString();
    final reshareCaption = (widget.story['reshare_caption'] ?? '').toString();
    final original = widget.story['original_creator'];
    Widget media;
    if (type == 'image') {
      media = Image(
        image: MtaaCachedImageProvider(
          Api.absolute(widget.story['media_url'].toString()),
        ),
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => const Center(
          child: MtaaIcon(Icons.broken_image, color: Colors.white, size: 48),
        ),
      );
    } else if (type == 'video') {
      media = MtaaChatVideoTile(
        key: ValueKey('video-${widget.story['id']}'),
        url: Api.absolute(widget.story['media_url'].toString()),
        isActive: widget.isActive,
      );
    } else if (type == 'youtube' || type == 'tiktok') {
      media = ExternalVideoPreview(
        url: (widget.story['external_url'] ?? '').toString(),
        platform: type,
        fullScreen: true,
        onTap: () => native.invokeMethod('openUrl', {
          'url': widget.story['external_url'].toString(),
        }),
      );
    } else {
      final rawColor = (widget.story['background_color'] ?? '#075E54')
          .toString()
          .replaceFirst('#', '');
      final statusColor = Color(int.parse('FF$rawColor', radix: 16));
      media = Container(
        color: statusColor,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(28),
        child: Text(
          caption,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
      );
    }
    final reelEffect = (widget.story['media_effect'] ?? 'none').toString();
    if (reelEffect != 'none') {
      media = ColorFiltered(
        colorFilter: _reelColorFilter(reelEffect),
        child: media,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onDoubleTap: like,
          child: Container(color: Colors.black, child: media),
        ),
        if (widget.story['user_id'].toString() == Api.me?['id']?.toString())
          Positioned(
            top: MediaQuery.of(c).padding.top + 8,
            right: 8,
            child: Material(
              color: Colors.black45,
              shape: const CircleBorder(),
              child: PopupMenuButton<String>(
                tooltip: widget.isReel ? 'Reel options' : 'Status options',
                enabled: !deleting,
                icon: deleting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const MtaaIcon(Icons.more_vert, color: Colors.white),
                onSelected: (value) {
                  if (value == 'delete') deleteOwnedPost();
                  if (value == 'pin') togglePinned();
                },
                itemBuilder: (_) => [
                  if (widget.isReel)
                    PopupMenuItem<String>(
                      value: 'pin',
                      child: Row(
                        children: [
                          const MtaaIcon(
                            Icons.push_pin_outlined,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            (widget.story['is_pinned'] == true ||
                                    widget.story['is_pinned'] == 1)
                                ? 'Unpin Reel'
                                : 'Pin Reel',
                          ),
                        ],
                      ),
                    ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        const MtaaIcon(Icons.delete_outline, color: Colors.red),
                        const SizedBox(width: 10),
                        Text(widget.isReel ? 'Delete Reel' : 'Delete Status'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        Positioned(
          left: 16,
          right: 78,
          bottom: 34,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isReel)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const MtaaIcon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${widget.story['views'] ?? 0} views',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              Text(
                widget.story['full_name'].toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (original != null)
                Text(
                  'Reshared from $original',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              if (reshareCaption.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    reshareCaption,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (caption.isNotEmpty && type != 'text')
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    caption,
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
            ],
          ),
        ),
        if (widget.isReel && widget.onCreateReel != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.of(c).padding.bottom + 12,
            child: Center(
              child: Material(
                color: purple,
                shape: const CircleBorder(),
                elevation: 10,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: widget.onCreateReel,
                  child: const SizedBox(
                    width: 58,
                    height: 58,
                    child: MtaaIcon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          right: 12,
          bottom: 45,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: openCreatorProfile,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: panelSoft,
                      backgroundImage:
                          (widget.story['avatar_url'] != null &&
                              widget.story['avatar_url'].toString().isNotEmpty)
                          ? MtaaCachedImageProvider(
                              Api.absolute(
                                widget.story['avatar_url'].toString(),
                              ),
                            )
                          : null,
                      child:
                          (widget.story['avatar_url'] == null ||
                              widget.story['avatar_url'].toString().isEmpty)
                          ? const MtaaIcon(
                              Icons.person_rounded,
                              color: Colors.white,
                              size: 28,
                            )
                          : null,
                    ),
                    if (widget.story['user_id'].toString() !=
                        Api.me!['id'].toString())
                      Positioned(
                        bottom: -5,
                        right: -4,
                        child: Container(
                          decoration: BoxDecoration(
                            color: purple,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                          child: MtaaIcon(
                            following ? Icons.check : Icons.add,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              IconButton(
                onPressed: liking ? null : like,
                icon: MtaaIcon(
                  liked ? Icons.favorite : Icons.favorite_border,
                  color: liked ? Colors.pink : Colors.white,
                  size: 32,
                ),
              ),
              Text(
                likesCount.toString(),
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              IconButton(
                tooltip:
                    (widget.story['comment_privacy']?.toString() == 'nobody' &&
                        widget.story['user_id'].toString() !=
                            Api.me?['id']?.toString())
                    ? 'Comments disabled by creator'
                    : 'Comments',
                onPressed:
                    (widget.story['comment_privacy']?.toString() == 'nobody' &&
                        widget.story['user_id'].toString() !=
                            Api.me?['id']?.toString())
                    ? null
                    : comments,
                icon: MtaaIcon(
                  Icons.mode_comment_outlined,
                  color:
                      (widget.story['comment_privacy']?.toString() ==
                              'nobody' &&
                          widget.story['user_id'].toString() !=
                              Api.me?['id']?.toString())
                      ? Colors.white38
                      : Colors.white,
                  size: 30,
                ),
              ),
              Text(
                commentsCount.toString(),
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              if (widget.story['user_id'].toString() !=
                  Api.me!['id'].toString())
                IconButton(
                  onPressed: toggleFollow,
                  icon: MtaaIcon(
                    following
                        ? Icons.person_remove_alt_1_rounded
                        : Icons.person_add_alt_1_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              if (widget.story['user_id'].toString() !=
                  Api.me!['id'].toString())
                Text(
                  following ? 'Following' : 'Follow',
                  style: TextStyle(color: Colors.white),
                ),
              const SizedBox(height: 16),
              IconButton(
                tooltip: 'Share to a chat, group or status',
                onPressed: shareContent,
                icon: const MtaaIcon(
                  Icons.share_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const Text('Share', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }
}

class SocialProfileSheet extends StatefulWidget {
  final int userId;
  final String initialName;
  final String? initialAvatar;
  const SocialProfileSheet({
    super.key,
    required this.userId,
    required this.initialName,
    this.initialAvatar,
  });
  @override
  State<SocialProfileSheet> createState() => _SocialProfileSheetState();
}

class _SocialProfileSheetState extends State<SocialProfileSheet> {
  bool loading = true,
      loadingMore = false,
      isFollowing = false,
      hasMore = false;
  String contentTab = 'own', peopleTab = '';
  int followers = 0, following = 0, totalLikes = 0, totalReels = 0, offset = 0;
  Map<String, dynamic> account = {};
  List<dynamic> reels = [], people = [];
  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  bool get isOwn => widget.userId.toString() == Api.me?['id']?.toString();
  Future<void> loadProfile() async {
    setState(() => loading = true);
    try {
      final social = await Api.request(
        'GET',
        '/api/users/${widget.userId}/social?list=followers&limit=1&offset=0',
      );
      final page = await Api.get(
        '/api/users/${widget.userId}/reels?tab=$contentTab&limit=30&offset=0',
      );
      if (!mounted) return;
      final stats = Map<String, dynamic>.from(page['stats'] ?? {});
      setState(() {
        account = Map<String, dynamic>.from(
          page['profile'] ?? social['account'] ?? {},
        );
        followers =
            (social['followers'] as num?)?.toInt() ??
            (stats['followers'] as num?)?.toInt() ??
            0;
        following =
            (social['following'] as num?)?.toInt() ??
            (stats['following'] as num?)?.toInt() ??
            0;
        isFollowing =
            social['isFollowing'] == true || social['isFollowing'] == 1;
        totalLikes = (stats['totalLikes'] as num?)?.toInt() ?? 0;
        totalReels = (stats['totalReels'] as num?)?.toInt() ?? 0;
        reels = List<dynamic>.from(page['reels'] ?? []);
        offset = reels.length;
        hasMore = page['hasMore'] == true;
        loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> changeContent(String tab) async {
    if (contentTab == tab) return;
    setState(() => contentTab = tab);
    await loadProfile();
  }

  Future<void> loadMore() async {
    if (loadingMore || !hasMore) return;
    setState(() => loadingMore = true);
    try {
      final page = await Api.get(
        '/api/users/${widget.userId}/reels?tab=$contentTab&limit=30&offset=$offset',
      );
      if (!mounted) return;
      final next = List<dynamic>.from(page['reels'] ?? []);
      setState(() {
        reels.addAll(next);
        offset = reels.length;
        hasMore = page['hasMore'] == true;
        loadingMore = false;
      });
    } catch (e) {
      if (mounted) setState(() => loadingMore = false);
    }
  }

  Future<void> toggleFollow() async {
    try {
      if (isFollowing) {
        await Api.request('DELETE', '/api/users/${widget.userId}/follow');
      } else {
        await Api.post('/api/users/${widget.userId}/follow', {});
      }
      if (mounted) {
        setState(() => isFollowing = !isFollowing);
        await loadProfile();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> showPeople(String tab) async {
    setState(() => peopleTab = tab);
    try {
      final d = await Api.request(
        'GET',
        '/api/users/${widget.userId}/social?list=$tab&limit=60&offset=0',
      );
      if (!mounted) return;
      setState(() => people = List<dynamic>.from(d['people'] ?? []));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = account['full_name']?.toString() ?? widget.initialName;
    final avatar =
        account['avatar_url']?.toString() ?? widget.initialAvatar ?? '';
    final username = account['username']?.toString() ?? '';
    final about = account['about']?.toString() ?? '';
    final link = account['links']?.toString() ?? '';
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * .96,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: ink),
                  ),
                  const Spacer(),
                  Text(
                    'PROFILE',
                    style: TextStyle(
                      color: mutedInk,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: loading
                  ? Center(child: CircularProgressIndicator(color: purple))
                  : peopleTab.isNotEmpty
                  ? _peopleView(name)
                  : CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 94,
                                      height: 94,
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: purple,
                                          width: 2.5,
                                        ),
                                      ),
                                      child: CircleAvatar(
                                        backgroundColor: panelSoft,
                                        backgroundImage: avatar.isNotEmpty
                                            ? MtaaCachedImageProvider(
                                                Api.absolute(avatar),
                                              )
                                            : null,
                                        child: avatar.isEmpty
                                            ? MtaaIcon(
                                                Icons.person,
                                                color: ink,
                                                size: 42,
                                              )
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(width: 22),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            style: TextStyle(
                                              color: ink,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w900,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (username.isNotEmpty)
                                            Text(
                                              '@$username',
                                              style: TextStyle(
                                                color: mutedInk,
                                                fontSize: 13,
                                              ),
                                            ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              _stat(totalReels, 'Reels'),
                                              _stat(
                                                followers,
                                                'Followers',
                                                onTap: () =>
                                                    showPeople('followers'),
                                              ),
                                              _stat(
                                                following,
                                                'Following',
                                                onTap: () =>
                                                    showPeople('following'),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (about.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 16),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        about,
                                        style: TextStyle(
                                          color: ink,
                                          fontSize: 13,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (link.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        link,
                                        style: TextStyle(
                                          color: purple,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: panelSoft,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Center(
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.favorite_rounded,
                                                color: purple,
                                                size: 17,
                                              ),
                                              const SizedBox(width: 7),
                                              Text(
                                                '$totalLikes total likes',
                                                style: TextStyle(
                                                  color: ink,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (!isOwn) ...[
                                      const SizedBox(width: 9),
                                      Expanded(
                                        child: SizedBox(
                                          height: 42,
                                          child: FilledButton(
                                            onPressed: toggleFollow,
                                            style: FilledButton.styleFrom(
                                              backgroundColor: isFollowing
                                                  ? panelSoft
                                                  : purple,
                                              foregroundColor: ink,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                            child: Text(
                                              isFollowing
                                                  ? 'Following'
                                                  : 'Follow',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Container(
                            height: 54,
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: panelSoft),
                                bottom: BorderSide(color: panelSoft),
                              ),
                            ),
                            child: Row(
                              children: [
                                _contentTab(
                                  'grid_on_rounded',
                                  'Your Reels',
                                  'own',
                                ),
                                _contentTab(
                                  'repeat_rounded',
                                  'Shared Reels',
                                  'shared',
                                ),
                                if (isOwn)
                                  _contentTab(
                                    'favorite_rounded',
                                    'Liked Reels',
                                    'liked',
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (reels.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    contentTab == 'liked'
                                        ? Icons.favorite_border
                                        : contentTab == 'shared'
                                        ? Icons.repeat
                                        : Icons.video_library_outlined,
                                    color: mutedInk,
                                    size: 42,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    contentTab == 'liked'
                                        ? 'No liked Reels yet'
                                        : contentTab == 'shared'
                                        ? 'No shared Reels yet'
                                        : 'No Reels yet',
                                    style: TextStyle(
                                      color: mutedInk,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        SliverPadding(
                          padding: const EdgeInsets.all(2),
                          sliver: SliverGrid(
                            delegate: SliverChildBuilderDelegate((ctx, i) {
                              if (i >= reels.length) {
                                return Center(
                                  child: TextButton(
                                    onPressed: loadMore,
                                    child: Text(
                                      loadingMore ? 'Loading...' : 'Load more',
                                    ),
                                  ),
                                );
                              }
                              final reel = Map<String, dynamic>.from(
                                reels[i] as Map,
                              );
                              final isVideo =
                                  (reel['media_type'] ?? 'video').toString() ==
                                  'video';
                              return GestureDetector(
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TikTokReelsViewer(
                                        reels: reels,
                                        initialIndex: i,
                                        loadMore: (current) async {
                                          final page = await Api.get(
                                            '/api/users/${widget.userId}/reels?tab=$contentTab&limit=30&offset=${current.length}',
                                          );
                                          return List<dynamic>.from(
                                            page['reels'] ?? [],
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                  if (mounted) await loadProfile();
                                },
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Container(
                                      color: panelSoft,
                                      child:
                                          !isVideo && reel['media_url'] != null
                                          ? Image(
                                              image: MtaaCachedImageProvider(
                                                Api.absolute(
                                                  reel['media_url'].toString(),
                                                ),
                                              ),
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  const Center(
                                                    child: Icon(
                                                      Icons.image_not_supported,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                            )
                                          : Center(
                                              child: Icon(
                                                isVideo
                                                    ? Icons
                                                          .play_circle_fill_rounded
                                                    : Icons.image,
                                                color: Colors.white,
                                                size: 34,
                                              ),
                                            ),
                                    ),
                                    if (reel['is_pinned'] == true ||
                                        reel['is_pinned'] == 1)
                                      const Positioned(
                                        top: 5,
                                        right: 5,
                                        child: Icon(
                                          Icons.push_pin_rounded,
                                          color: Colors.white,
                                          size: 17,
                                        ),
                                      ),
                                    Positioned(
                                      bottom: 5,
                                      left: 6,
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.play_arrow_rounded,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                          Text(
                                            '${reel['views'] ?? 0}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (contentTab == 'shared')
                                      const Positioned(
                                        top: 5,
                                        left: 5,
                                        child: Icon(
                                          Icons.repeat_rounded,
                                          color: Colors.white,
                                          size: 17,
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            }, childCount: reels.length + (hasMore ? 1 : 0)),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  mainAxisSpacing: 2,
                                  crossAxisSpacing: 2,
                                  childAspectRatio: .72,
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

  Widget _stat(int n, String label, {VoidCallback? onTap}) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            '$n',
            style: TextStyle(
              color: ink,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: mutedInk,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
  Widget _contentTab(String icon, String label, String value) => Expanded(
    child: InkWell(
      onTap: () => changeContent(value),
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: contentTab == value ? purple : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon == 'grid_on_rounded'
                  ? Icons.grid_on_rounded
                  : icon == 'repeat_rounded'
                  ? Icons.repeat_rounded
                  : Icons.favorite_rounded,
              color: contentTab == value ? ink : mutedInk,
              size: 19,
            ),
            Text(
              label,
              style: TextStyle(
                color: contentTab == value ? ink : mutedInk,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    ),
  );
  Widget _peopleView(String name) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            IconButton(
              onPressed: () => setState(() => peopleTab = ''),
              icon: Icon(Icons.arrow_back, color: ink),
            ),
            Text(
              peopleTab == 'followers' ? 'Followers' : 'Following',
              style: TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: people.isEmpty
            ? Center(
                child: Text(
                  'No people to show',
                  style: TextStyle(color: mutedInk),
                ),
              )
            : ListView.builder(
                itemCount: people.length,
                itemBuilder: (ctx, i) {
                  final person = Map<String, dynamic>.from(people[i] as Map);
                  final a = person['avatar_url']?.toString() ?? '';
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: a.isNotEmpty
                          ? MtaaCachedImageProvider(Api.absolute(a))
                          : null,
                      child: a.isEmpty ? const Icon(Icons.person) : null,
                    ),
                    title: Text(
                      person['full_name']?.toString() ?? 'Mtaa user',
                      style: TextStyle(color: ink, fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      (person['username'] ?? '').toString().isNotEmpty
                          ? '@${person['username']}'
                          : '',
                      style: TextStyle(color: mutedInk),
                    ),
                  );
                },
              ),
      ),
    ],
  );
}

class MtaaChatVideoTile extends StatefulWidget {
  final String url;
  final bool isActive;
  final bool autoplay;
  final VoidCallback? onOpen;
  const MtaaChatVideoTile({
    super.key,
    required this.url,
    required this.isActive,
    this.autoplay = true,
    this.onOpen,
  });

  @override
  State<MtaaChatVideoTile> createState() => _MtaaChatVideoTileState();
}

class _MtaaChatVideoTileState extends State<MtaaChatVideoTile> {
  VideoPlayerController? _controller;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.isActive && widget.autoplay) _initialize();
  }

  @override
  void didUpdateWidget(covariant MtaaChatVideoTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _release();
      if (widget.isActive) _initialize();
    } else if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive) {
        _initialize();
      } else {
        _release();
      }
    }
  }

  Future<void> _initialize() async {
    if (_controller != null || _loading || !widget.isActive) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final absoluteUrl = Api.absolute(widget.url);
      if (!mounted || !widget.isActive) return;
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(absoluteUrl),
      );
      _controller = controller;
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(1);
      if (!mounted || !widget.isActive || _controller != controller) return;
      await controller.play();
      if (mounted) setState(() => _loading = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  void _release() {
    final old = _controller;
    _controller = null;
    _loading = false;
    if (old != null) old.dispose();
  }

  Future<void> _togglePlayback() async {
    if (widget.onOpen != null) {
      widget.onOpen!();
      return;
    }
    final controller = _controller;
    if (controller == null) {
      await _initialize();
      return;
    }
    if (!controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    final old = _controller;
    _controller = null;
    if (old != null) old.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _togglePlayback,
      child: Container(
        color: Colors.black,
        alignment: Alignment.center,
        child: _failed
            ? const MtaaIcon(
                Icons.error_outline_rounded,
                color: Colors.white70,
                size: 48,
              )
            : controller != null && controller.value.isInitialized
            ? Stack(
                fit: StackFit.expand,
                children: [
                  FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: controller.value.size.width,
                      height: controller.value.size.height,
                      child: VideoPlayer(controller),
                    ),
                  ),
                  if (!controller.value.isPlaying)
                    const Center(
                      child: MtaaIcon(
                        Icons.play_circle_fill_rounded,
                        color: Colors.white,
                        size: 72,
                      ),
                    ),
                ],
              )
            : const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              ),
      ),
    );
  }
}

class MtaaFullScreenVideoPage extends StatelessWidget {
  final String url;
  const MtaaFullScreenVideoPage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: MtaaChatVideoTile(
                    url: url,
                    isActive: true,
                    autoplay: true,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                style: IconButton.styleFrom(backgroundColor: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
