import 'dart:convert';

import 'mtaa_icon.dart';

import 'dart:typed_data';
import 'dart:io';

import 'package:video_player/video_player.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:geolocator/geolocator.dart';

class MtaaChatAttachmentSelection {
  final XFile? file;
  final String? body;
  const MtaaChatAttachmentSelection.media(this.file) : body = null;
  const MtaaChatAttachmentSelection.text(this.body) : file = null;
}

class MtaaChatAttachmentPicker {
  static Future<MtaaChatAttachmentSelection?> show(
    BuildContext context, {
    required Future<List<dynamic>> Function() loadContacts,
  }) => showModalBottomSheet<MtaaChatAttachmentSelection>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xFF111B21),
    builder: (_) => _ChatAttachmentSheet(loadContacts: loadContacts),
  );
}

class _ChatAttachmentSheet extends StatefulWidget {
  final Future<List<dynamic>> Function() loadContacts;
  const _ChatAttachmentSheet({required this.loadContacts});
  @override
  State<_ChatAttachmentSheet> createState() => _ChatAttachmentSheetState();
}

class _ChatAttachmentSheetState extends State<_ChatAttachmentSheet> {
  List<AssetEntity> assets = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    try {
      final permission = await PhotoManager.requestPermissionExtend();
      if (!permission.isAuth && !permission.hasAccess) {
        if (mounted) {
          setState(() {
            loading = false;
            error = 'Allow photo access to see recent media.';
          });
        }
        return;
      }
      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.common,
        filterOption: FilterOptionGroup(
          orders: [
            const OrderOption(type: OrderOptionType.createDate, asc: false),
          ],
        ),
      );
      if (albums.isEmpty) {
        if (mounted) setState(() => loading = false);
        return;
      }
      final all = albums.firstWhere((a) => a.isAll, orElse: () => albums.first);
      final recent = await all.getAssetListPaged(page: 0, size: 80);
      if (mounted) {
        setState(() {
          assets = recent;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'Could not load recent media.';
        });
      }
    }
  }

  Future<void> _returnFile(XFile file) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF17242B),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 18, 18, 4),
              child: Text(
                'Send media',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.send_rounded, color: Color(0xFF20C997)),
              title: const Text(
                'Send now',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                'Send without opening a preview',
                style: TextStyle(color: Colors.white60),
              ),
              onTap: () => Navigator.pop(ctx, 'send'),
            ),
            ListTile(
              leading: const Icon(
                Icons.visibility_outlined,
                color: Color(0xFF8AB4F8),
              ),
              title: const Text(
                'Preview & send',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                'Review the media before sending',
                style: TextStyle(color: Colors.white60),
              ),
              onTap: () => Navigator.pop(ctx, 'preview'),
            ),
            ListTile(
              leading: const Icon(Icons.close, color: Colors.white60),
              title: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70),
              ),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'preview') {
      final approved = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => _MtaaMediaPreviewPage(file: file)),
      );
      if (approved != true || !mounted) return;
    }
    if (mounted) {
      Navigator.pop(context, MtaaChatAttachmentSelection.media(file));
    }
  }

  Future<void> _camera() async {
    final f = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
    );
    if (f != null && mounted) _returnFile(f);
  }

  Future<void> _gallery() async {
    final f = await ImagePicker().pickMedia(
      imageQuality: 90,
      maxWidth: 2048,
      maxHeight: 2048,
    );
    if (f != null && mounted) _returnFile(f);
  }

  Future<void> _document() async {
    final f = await FilePicker.pickFile();
    if (f?.path != null && mounted) _returnFile(XFile(f!.path!, name: f.name));
  }

  Future<void> _select(AssetEntity asset) async {
    final f = await asset.file;
    if (f != null && mounted) {
      _returnFile(XFile(f.path, name: asset.title ?? 'Media'));
    }
  }

  Future<void> _contact() async {
    try {
      final contacts = await widget.loadContacts();
      if (!mounted) return;
      if (contacts.isEmpty) {
        _message('No saved MTAA contacts found.');
        return;
      }
      final selected = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF17242B),
        builder: (ctx) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(ctx).height * .65,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text(
                    'Share a contact',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    children: contacts.map((x) {
                      final p = Map<String, dynamic>.from(x as Map);
                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            (p['full_name'] ?? '?')
                                .toString()
                                .substring(0, 1)
                                .toUpperCase(),
                          ),
                        ),
                        title: Text(
                          (p['full_name'] ?? 'MTAA contact').toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          (p['phone'] ?? '').toString(),
                          style: const TextStyle(color: Colors.white60),
                        ),
                        onTap: () => Navigator.pop(ctx, p),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (selected != null && mounted) {
        Navigator.pop(
          context,
          MtaaChatAttachmentSelection.text(
            'MTAA_CONTACT::${jsonEncode({'name': selected['full_name'] ?? 'MTAA contact', 'phone': selected['phone'] ?? '', 'userId': selected['id']})}',
          ),
        );
      }
    } catch (e) {
      _message('Could not load contacts: $e');
    }
  }

  Future<void> _location() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _message('Turn on location services and try again.');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _message('Allow location permission to share your location.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      Navigator.pop(
        context,
        MtaaChatAttachmentSelection.text(
          'MTAA_LOCATION::${jsonEncode({'latitude': pos.latitude, 'longitude': pos.longitude, 'mapsUrl': 'https://www.google.com/maps/search/?api=1&query=${pos.latitude},${pos.longitude}'})}',
        ),
      );
    } catch (e) {
      _message('Could not get your location: $e');
    }
  }

  Future<void> _poll() async {
    final q = TextEditingController();
    final options = [TextEditingController(), TextEditingController()];
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create a poll'),
        content: StatefulBuilder(
          builder: (ctx, refresh) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: q,
                  decoration: const InputDecoration(
                    labelText: 'Ask a question',
                  ),
                ),
                const SizedBox(height: 8),
                ...options.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: TextField(
                      controller: e.value,
                      decoration: InputDecoration(
                        labelText: 'Option ${e.key + 1}',
                        suffixIcon: options.length > 2
                            ? IconButton(
                                icon: const MtaaIcon(Icons.close),
                                onPressed: () =>
                                    refresh(() => options.removeAt(e.key)),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: options.length >= 6
                        ? null
                        : () => refresh(
                            () => options.add(TextEditingController()),
                          ),
                    icon: const MtaaIcon(Icons.add),
                    label: const Text('Add option'),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, {
              'question': q.text.trim(),
              'options': options
                  .map((x) => x.text.trim())
                  .where((x) => x.isNotEmpty)
                  .toList(),
            }),
            child: const Text('Create poll'),
          ),
        ],
      ),
    );
    for (final c in options) {
      c.dispose();
    }
    q.dispose();
    if (result == null) return;
    final question = (result['question'] ?? '').toString(),
        opts = List<String>.from(result['options'] ?? []);
    if (question.isEmpty || opts.length < 2) {
      _message('A poll needs a question and at least two options.');
      return;
    }
    if (mounted) {
      Navigator.pop(
        context,
        MtaaChatAttachmentSelection.text(
          'MTAA_POLL::${jsonEncode({'question': question, 'options': opts})}',
        ),
      );
    }
  }

  Future<void> _catalogue() async {
    final name = TextEditingController(),
        price = TextEditingController(),
        description = TextEditingController();
    final data = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Share catalogue item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Product / service name',
                ),
              ),
              TextField(
                controller: price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Price (optional)',
                ),
              ),
              TextField(
                controller: description,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, {
              'name': name.text.trim(),
              'price': price.text.trim(),
              'description': description.text.trim(),
            }),
            child: const Text('Share'),
          ),
        ],
      ),
    );
    name.dispose();
    price.dispose();
    description.dispose();
    if (data == null) return;
    if ((data['name'] ?? '').isEmpty) {
      _message('Enter an item name.');
      return;
    }
    if (mounted) {
      Navigator.pop(
        context,
        MtaaChatAttachmentSelection.text('MTAA_CATALOG::${jsonEncode(data)}'),
      );
    }
  }

  Future<void> _quickReply() async {
    const replies = [
      'Hello!',
      'Thank you.',
      'I will get back to you shortly.',
      'I am on my way.',
      'Please call me.',
      'Noted, thank you.',
    ];
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF17242B),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Quick replies',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
            ...replies.map(
              (x) => ListTile(
                title: Text(x, style: const TextStyle(color: Colors.white)),
                onTap: () => Navigator.pop(ctx, x),
              ),
            ),
            ListTile(
              leading: const MtaaIcon(Icons.edit, color: Colors.white),
              title: const Text(
                'Write a custom reply',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () async {
                final c = TextEditingController();
                final value = await showDialog<String>(
                  context: ctx,
                  builder: (d) => AlertDialog(
                    title: const Text('Custom quick reply'),
                    content: TextField(
                      controller: c,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Type your reply',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(d),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(d, c.text.trim()),
                        child: const Text('Use reply'),
                      ),
                    ],
                  ),
                );
                c.dispose();
                if (ctx.mounted && value != null) Navigator.pop(ctx, value);
              },
            ),
          ],
        ),
      ),
    );
    if (result != null && result.trim().isNotEmpty && mounted) {
      Navigator.pop(context, MtaaChatAttachmentSelection.text(result.trim()));
    }
  }

  void _message(String value) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
    }
  }

  Widget _action(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(15),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 58,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFF17242B),
            border: Border.all(color: Colors.white12),
            borderRadius: BorderRadius.circular(17),
          ),
          child: MtaaIcon(icon, color: color, size: 25),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 1,
          style: const TextStyle(color: Color(0xFFB7C3C9), fontSize: 11),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * .76,
    child: Column(
      children: [
        const SizedBox(height: 9),
        Container(
          width: 42,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white38,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 15, 12, 12),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Share with your chat',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const MtaaIcon(Icons.close, color: Colors.white70),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Expanded(
                child: _action(
                  Icons.description_outlined,
                  'Document',
                  const Color(0xFF9B82FF),
                  _document,
                ),
              ),
              Expanded(
                child: _action(
                  Icons.photo_library_outlined,
                  'Gallery',
                  const Color(0xFF1689E8),
                  _gallery,
                ),
              ),
              Expanded(
                child: _action(
                  Icons.storefront_outlined,
                  'Catalogue',
                  const Color(0xFF78909C),
                  _catalogue,
                ),
              ),
              Expanded(
                child: _action(
                  Icons.flash_on_rounded,
                  'Quick Reply',
                  const Color(0xFFFFC247),
                  _quickReply,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Expanded(
                child: _action(
                  Icons.location_on_rounded,
                  'Location',
                  const Color(0xFF00C99A),
                  _location,
                ),
              ),
              Expanded(
                child: _action(
                  Icons.person_rounded,
                  'Contact',
                  const Color(0xFF159BD7),
                  _contact,
                ),
              ),
              Expanded(
                child: _action(
                  Icons.poll_rounded,
                  'Poll',
                  const Color(0xFFFFB938),
                  _poll,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Recent media',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Expanded(
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF25D366)),
                )
              : error != null
              ? Center(
                  child: Text(
                    error!,
                    style: const TextStyle(color: Colors.white70),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(3, 0, 3, 8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 3,
                    mainAxisSpacing: 3,
                  ),
                  itemCount: assets.length + 1,
                  itemBuilder: (ctx, i) {
                    if (i == 0) {
                      return InkWell(
                        onTap: _camera,
                        child: Container(
                          color: const Color(0xFF080D11),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              MtaaIcon(
                                Icons.camera_alt_outlined,
                                color: Colors.white,
                                size: 29,
                              ),
                              SizedBox(height: 7),
                              Text(
                                'Camera',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final asset = assets[i - 1];
                    return InkWell(
                      onTap: () => _select(asset),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          FutureBuilder<Uint8List?>(
                            future: asset.thumbnailDataWithSize(
                              const ThumbnailSize(240, 240),
                            ),
                            builder: (ctx, s) => s.hasData
                                ? Image.memory(s.data!, fit: BoxFit.cover)
                                : Container(color: const Color(0xFF202C33)),
                          ),
                          if (asset.type == AssetType.video)
                            const Positioned(
                              right: 5,
                              top: 5,
                              child: MtaaIcon(
                                Icons.play_circle_fill,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    ),
  );
}

class _MtaaMediaPreviewPage extends StatefulWidget {
  final XFile file;
  const _MtaaMediaPreviewPage({required this.file});
  @override
  State<_MtaaMediaPreviewPage> createState() => _MtaaMediaPreviewPageState();
}

class _MtaaMediaPreviewPageState extends State<_MtaaMediaPreviewPage> {
  VideoPlayerController? video;
  bool videoFailed = false;
  bool get isVideo =>
      widget.file.mimeType?.startsWith('video/') == true ||
      widget.file.name.toLowerCase().endsWith('.mp4') ||
      widget.file.name.toLowerCase().endsWith('.mov') ||
      widget.file.name.toLowerCase().endsWith('.webm');
  @override
  void initState() {
    super.initState();
    if (isVideo) {
      video = VideoPlayerController.file(File(widget.file.path))
        ..initialize()
            .then((_) {
              if (mounted) setState(() {});
            })
            .catchError((_) {
              if (mounted) setState(() => videoFailed = true);
            });
    }
  }

  @override
  void dispose() {
    video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0B141A),
    appBar: AppBar(
      backgroundColor: const Color(0xFF111B21),
      foregroundColor: Colors.white,
      title: const Text('Preview media'),
    ),
    body: Column(
      children: [
        Expanded(
          child: Center(
            child: isVideo
                ? (videoFailed
                      ? const Icon(
                          Icons.video_file_outlined,
                          color: Colors.white70,
                          size: 80,
                        )
                      : video?.value.isInitialized == true
                      ? AspectRatio(
                          aspectRatio: video!.value.aspectRatio,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              VideoPlayer(video!),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    video!.value.isPlaying
                                        ? video!.pause()
                                        : video!.play();
                                  });
                                },
                                iconSize: 54,
                                color: Colors.white,
                                icon: Icon(
                                  video!.value.isPlaying
                                      ? Icons.pause_circle_filled
                                      : Icons.play_circle_fill,
                                ),
                              ),
                            ],
                          ),
                        )
                      : const CircularProgressIndicator())
                : Image.file(
                    File(widget.file.path),
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.insert_drive_file_outlined,
                      color: Colors.white70,
                      size: 80,
                    ),
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Back'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(Icons.send_rounded),
                label: const Text('Send'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
