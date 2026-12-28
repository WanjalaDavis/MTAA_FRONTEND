import 'package:flutter/material.dart';

import 'mtaa_icon.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'main.dart';

class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key});

  Future<void> _openCustomizer(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: .48),
      builder: (_) => const _AppearanceSheet(),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvas,
    appBar: AppBar(
      title: Text(
        'Appearance',
        style: TextStyle(color: ink, fontWeight: FontWeight.w800),
      ),
      backgroundColor: canvas,
      foregroundColor: ink,
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeInOutCubic,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [activeMtaaPalette.accent, activeMtaaPalette.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: activeMtaaPalette.accent.withValues(alpha: .22),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  MtaaIcon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 25,
                  ),
                  SizedBox(width: 9),
                  Text(
                    'MAKE MTAA YOURS',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.1,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Your style.\nYour MTAA.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  height: 1.12,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Choose colours, typography and icon presentation that feel like you.',
                style: TextStyle(
                  color: Colors.white,
                  height: 1.45,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _previewPill(
                    isMtaaLight ? 'Light' : 'Dark',
                    Icons.brightness_6_rounded,
                  ),
                  const SizedBox(width: 8),
                  _previewPill(activeMtaaPalette.name, Icons.palette_rounded),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Material(
          color: panel,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => _openCustomizer(context),
            child: Padding(
              padding: const EdgeInsets.all(19),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: brandMint,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: MtaaIcon(
                      Icons.tune_rounded,
                      color: purple,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Customize appearance',
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Themes · Fonts · Icon styles',
                          style: TextStyle(color: mutedInk, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  MtaaIcon(
                    Icons.arrow_forward_ios_rounded,
                    color: mutedInk,
                    size: 17,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'LIVE PREVIEW',
          style: TextStyle(
            color: mutedInk,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 10),
        AnimatedContainer(
          duration: const Duration(milliseconds: 380),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: purple.withValues(alpha: .18)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: brandMint,
                child: MtaaIcon(Icons.person_rounded, color: purple),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MTAA Community',
                      style: TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w800,
                        fontFamily: mtaaFontFamily.value,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your conversations, your colours.',
                      style: TextStyle(
                        color: mutedInk,
                        fontSize: 12,
                        fontFamily: mtaaFontFamily.value,
                      ),
                    ),
                  ],
                ),
              ),
              MtaaIcon(Icons.favorite_rounded, color: purple),
            ],
          ),
        ),
      ],
    ),
  );

  static Widget _previewPill(String label, IconData icon) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .2),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white.withValues(alpha: .28)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MtaaIcon(icon, color: Colors.white, size: 15),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ],
    ),
  );
}

class _AppearanceSheet extends StatefulWidget {
  const _AppearanceSheet();

  @override
  State<_AppearanceSheet> createState() => _AppearanceSheetState();
}

class _AppearanceSheetState extends State<_AppearanceSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  bool _saving = false;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _save(String key, Object value) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value is bool) {
        await prefs.setBool(key, value);
        mtaaLightTheme.value = value;
      } else if (value is int) {
        await prefs.setInt(key, value);
        if (key == 'mtaa_palette') mtaaPaletteIndex.value = value;
        if (key == 'mtaa_icon_style') mtaaIconStyle.value = value;
      } else if (value is String) {
        await prefs.setString(key, value);
        if (key == 'mtaa_font_family') mtaaFontFamily.value = value;
      } else if (value is double) {
        await prefs.setDouble(key, value);
        if (key == 'mtaa_font_scale') mtaaFontScale.value = value;
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Container(
      height: height * .86,
      decoration: BoxDecoration(
        color: canvas,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border.all(color: purple.withValues(alpha: .16)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 11),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: mutedInk.withValues(alpha: .35),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 17, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Personalize MTAA',
                        style: TextStyle(
                          color: ink,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Changes preview instantly and are saved automatically.',
                        style: TextStyle(color: mutedInk, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: MtaaIcon(Icons.close_rounded, color: mutedInk),
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabs,
            labelColor: purple,
            unselectedLabelColor: mutedInk,
            indicatorColor: purple,
            indicatorWeight: 3,
            dividerColor: Colors.transparent,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
            tabs: const [
              Tab(
                icon: MtaaIcon(Icons.palette_outlined, size: 18),
                text: 'Themes',
              ),
              Tab(
                icon: MtaaIcon(Icons.text_fields_rounded, size: 18),
                text: 'Fonts',
              ),
              Tab(
                icon: MtaaIcon(Icons.widgets_rounded, size: 18),
                text: 'Icons',
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [_buildThemes(), _buildFonts(), _buildIcons()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemes() => ListView(
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
    children: [
      Text(
        'Choose your mode',
        style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 15),
      ),
      const SizedBox(height: 11),
      Row(
        children: [
          Expanded(child: _modeCard(true)),
          const SizedBox(width: 10),
          Expanded(child: _modeCard(false)),
        ],
      ),
      const SizedBox(height: 23),
      Text(
        'Colour collections',
        style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 15),
      ),
      const SizedBox(height: 5),
      Text(
        'A fresh accent colour, plus a moving atmosphere across every screen.',
        style: TextStyle(color: mutedInk, fontSize: 12),
      ),
      const SizedBox(height: 5),
      Text(
        'Current animation: $activeThemeMood',
        style: TextStyle(
          color: purple,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 13),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: mtaaPalettes.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 11,
          crossAxisSpacing: 11,
          childAspectRatio: 2.35,
        ),
        itemBuilder: (context, i) {
          final item = mtaaPalettes[i];
          final selected = mtaaPaletteIndex.value == i;
          return InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: () => _save('mtaa_palette', i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: selected
                      ? item.accent
                      : mutedInk.withValues(alpha: .17),
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [item.accent, item.secondary],
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _themeMood(item.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: mutedInk, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                  if (selected)
                    MtaaIcon(
                      Icons.check_circle_rounded,
                      color: item.accent,
                      size: 17,
                    ),
                ],
              ),
            ),
          );
        },
      ),
      const SizedBox(height: 15),
      Text(
        'You can combine any colour collection with either Light or Dark mode.',
        style: TextStyle(color: mutedInk, fontSize: 11, height: 1.4),
      ),
    ],
  );

  String _themeMood(String name) {
    switch (name) {
      case 'Rainy Day':
        return 'Clouds · Rain';
      case 'Sunshine':
        return 'Sunbeams · Sparkles';
      case 'Christmas':
        return 'Snow · Festive lights';
      case 'Hearts':
      case 'Rose':
        return 'Floating hearts';
      case 'Starlight':
      case 'Lavender':
      case 'Midnight':
        return 'Twinkling stars';
      case 'Spring Blossom':
        return 'Falling petals';
      case 'Autumn Glow':
      case 'Amber':
        return 'Autumn leaves';
      case 'Ocean':
      case 'Aqua':
        return 'Water bubbles';
      case 'Emerald':
        return 'Glowing fireflies';
      case 'Crystal':
      case 'Midnight Crystal':
      case 'Pearl Frost':
        return 'Crystal snow';
      default:
        return 'Animated glimmers';
    }
  }

  Widget _modeCard(bool light) {
    final selected = isMtaaLight == light;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _save('mtaa_light_theme', light),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: light ? const Color(0xFFF4F7F8) : const Color(0xFF111B21),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? purple : mutedInk.withValues(alpha: .2),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            MtaaIcon(
              light ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: light ? const Color(0xFFB47A19) : const Color(0xFF9CB8FF),
              size: 22,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                light ? 'Light' : 'Dark',
                style: TextStyle(
                  color: light
                      ? const Color(0xFF17212B)
                      : const Color(0xFFE9EDEF),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
            if (selected)
              MtaaIcon(Icons.check_circle_rounded, color: purple, size: 17),
          ],
        ),
      ),
    );
  }

  Widget _buildFonts() {
    const fonts = [
      ('MTAA Sans', 'MtaaSans', 'Our clean, balanced default'),
      ('Inter', 'Inter', 'Crisp and modern'),
      ('Poppins', 'Poppins', 'Friendly geometric style'),
      ('Roboto', 'Roboto', 'Familiar Android classic'),
      ('Open Sans', 'Open Sans', 'Highly readable everyday text'),
      ('Nunito', 'Nunito', 'Soft and rounded'),
      ('Lato', 'Lato', 'Warm and professional'),
      ('Montserrat', 'Montserrat', 'Bold and contemporary'),
      ('DM Sans', 'DM Sans', 'Minimal and elegant'),
      ('Ubuntu', 'Ubuntu', 'Distinctive and human'),
      ('Raleway', 'Raleway', 'Light and refined'),
      ('Playfair Display', 'Playfair Display', 'Editorial serif'),
      ('Merriweather', 'Merriweather', 'Comfortable reading serif'),
      ('Oswald', 'Oswald', 'Tall and strong headings'),
      ('Space Grotesk', 'Space Grotesk', 'Modern tech character'),
      ('Dancing Script', 'Dancing Script', 'Expressive handwritten style'),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        Text(
          'Choose your reading style',
          style: TextStyle(
            color: ink,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Text size · ${(mtaaFontScale.value * 100).round()}%',
          style: TextStyle(color: mutedInk, fontSize: 12),
        ),
        Slider(
          value: mtaaFontScale.value.clamp(.85, 1.25),
          min: .85,
          max: 1.25,
          divisions: 8,
          label: '${(mtaaFontScale.value * 100).round()}%',
          onChanged: (value) => _save('mtaa_font_scale', value),
        ),
        const SizedBox(height: 6),
        Text(
          'Your selected Google Font is applied app-wide to chats, menus, buttons, labels and screens. Fonts are cached after download.',
          style: TextStyle(color: mutedInk, fontSize: 12),
        ),
        const SizedBox(height: 15),
        for (final item in fonts)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _save('mtaa_font_family', item.$2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: mtaaFontFamily.value == item.$2
                        ? purple
                        : mutedInk.withValues(alpha: .16),
                    width: mtaaFontFamily.value == item.$2 ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$1,
                            style: TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            'The quick brown fox jumps over the lazy dog',
                            style: item.$2 == 'MtaaSans'
                                ? TextStyle(
                                    color: ink,
                                    fontFamily: 'MtaaSans',
                                    fontSize: 15,
                                  )
                                : GoogleFonts.getFont(
                                    item.$2,
                                    color: ink,
                                    fontSize: 15,
                                  ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.$3,
                            style: TextStyle(color: mutedInk, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    if (mtaaFontFamily.value == item.$2)
                      MtaaIcon(Icons.check_circle_rounded, color: purple),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildIcons() {
    const styles = [
      ('Classic', 'Balanced size and neutral colour', Icons.chat_rounded),
      (
        'Accent',
        'More colourful, expressive icons',
        Icons.auto_awesome_rounded,
      ),
      (
        'Compact',
        'Smaller icons and tighter controls',
        Icons.grid_view_rounded,
      ),
      ('Frosted', 'Icy blue crystal-style icon accents', Icons.ac_unit_rounded),
      (
        'Glass 3D',
        'Glossy pastel glass icons with soft depth and clean familiar shapes',
        Icons.diamond_rounded,
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        Text(
          'In-app icon presentation',
          style: TextStyle(
            color: ink,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'These settings affect interface icons and controls inside MTAA. They do not change your phone’s app launcher icon.',
          style: TextStyle(color: mutedInk, fontSize: 12, height: 1.4),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < styles.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _save('mtaa_icon_style', i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: mtaaIconStyle.value == i
                        ? purple
                        : mutedInk.withValues(alpha: .16),
                    width: mtaaIconStyle.value == i ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: brandMint,
                        borderRadius: BorderRadius.circular(i == 2 ? 12 : 16),
                      ),
                      child: MtaaIcon(
                        styles[i].$3,
                        color: i == 3
                            ? const Color(0xFF9EEBFF)
                            : (i == 1 ? purple : mutedInk),
                        size: i == 2 ? 20 : 25,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            styles[i].$1,
                            style: TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            styles[i].$2,
                            style: TextStyle(color: mutedInk, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    if (mtaaIconStyle.value == i)
                      MtaaIcon(Icons.check_circle_rounded, color: purple),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          'Icon presentation changes apply across MTAA. Glass 3D keeps familiar symbols clear and readable.',
          style: TextStyle(color: mutedInk, fontSize: 11, height: 1.4),
        ),
      ],
    );
  }
}
