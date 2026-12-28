import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mtaa_icon.dart';
import 'mtaa_cached_image_provider.dart';
import 'mtaa_chat_composer.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'firebase_options.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'status_media_picker.dart';
import 'story_reels_viewer.dart';
import 'reel_gallery_picker.dart';
import 'appearance_page.dart';
import 'chat_attachment_picker.dart';

import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

const defaultApiBase = String.fromEnvironment(
  'MTAA_API',
  defaultValue: 'http://192.168.137.1:4000',
);

class MtaaPalette {
  final String name;
  final Color accent;
  final Color secondary;
  final Color lightTint;
  final Color darkTint;
  const MtaaPalette(
    this.name,
    this.accent,
    this.secondary,
    this.lightTint,
    this.darkTint,
  );
}

const mtaaPalettes = <MtaaPalette>[
  MtaaPalette(
    'Emerald',
    Color(0xFF18B978),
    Color(0xFF72D6A8),
    Color(0xFFEAF8F1),
    Color(0xFF123B2D),
  ),
  MtaaPalette(
    'Ocean',
    Color(0xFF278BEA),
    Color(0xFF75C7F5),
    Color(0xFFEAF4FF),
    Color(0xFF132E49),
  ),
  MtaaPalette(
    'Sunset',
    Color(0xFFFF8757),
    Color(0xFFFFC078),
    Color(0xFFFFF1E9),
    Color(0xFF48271F),
  ),
  MtaaPalette(
    'Rose',
    Color(0xFFE65B91),
    Color(0xFFF39BB8),
    Color(0xFFFFEFF5),
    Color(0xFF472438),
  ),
  MtaaPalette(
    'Lavender',
    Color(0xFF9270E8),
    Color(0xFFC0A8FF),
    Color(0xFFF3EEFF),
    Color(0xFF30264D),
  ),
  MtaaPalette(
    'Aqua',
    Color(0xFF12AEB3),
    Color(0xFF69D8D2),
    Color(0xFFE8FAF9),
    Color(0xFF123B3D),
  ),
  MtaaPalette(
    'Amber',
    Color(0xFFD99A24),
    Color(0xFFF1C56D),
    Color(0xFFFFF7E6),
    Color(0xFF453719),
  ),
  MtaaPalette(
    'Midnight',
    Color(0xFF7B8DA8),
    Color(0xFFB2C1D5),
    Color(0xFFEEF2F8),
    Color(0xFF263447),
  ),
  MtaaPalette(
    'Crystal',
    Color(0xFF79DDF4),
    Color(0xFFC9F5FF),
    Color(0xFFEAFBFF),
    Color(0xFF142D3C),
  ),
  MtaaPalette(
    'Midnight Crystal',
    Color(0xFF62C9F1),
    Color(0xFF9CEBFF),
    Color(0xFFE6F7FF),
    Color(0xFF10263A),
  ),
  MtaaPalette(
    'Pearl Frost',
    Color(0xFF9CB9C8),
    Color(0xFFE5F4F8),
    Color(0xFFF4FBFD),
    Color(0xFF263B49),
  ),
  MtaaPalette(
    'Starlight',
    Color(0xFF8D8CF5),
    Color(0xFFD0CFFF),
    Color(0xFFF1F0FF),
    Color(0xFF211F49),
  ),
  MtaaPalette(
    'Hearts',
    Color(0xFFE75E91),
    Color(0xFFFFB0C9),
    Color(0xFFFFF0F5),
    Color(0xFF48243A),
  ),
  MtaaPalette(
    'Rainy Day',
    Color(0xFF668DAF),
    Color(0xFF9CC5E5),
    Color(0xFFEAF2F8),
    Color(0xFF1B3043),
  ),
  MtaaPalette(
    'Sunshine',
    Color(0xFFE9A62D),
    Color(0xFFFFD978),
    Color(0xFFFFF8E6),
    Color(0xFF463719),
  ),
  MtaaPalette(
    'Christmas',
    Color(0xFFB82F43),
    Color(0xFF2CBF83),
    Color(0xFFFFF0F0),
    Color(0xFF2A202B),
  ),
  MtaaPalette(
    'Spring Blossom',
    Color(0xFFE58BB7),
    Color(0xFFFFD2E5),
    Color(0xFFFFF1F7),
    Color(0xFF42293C),
  ),
  MtaaPalette(
    'Autumn Glow',
    Color(0xFFC77736),
    Color(0xFFE8B65E),
    Color(0xFFFFF3E5),
    Color(0xFF402B20),
  ),
];

final ValueNotifier<bool> mtaaLightTheme = ValueNotifier<bool>(true);
final ValueNotifier<int> mtaaPaletteIndex = ValueNotifier<int>(0);
final ValueNotifier<bool> mtaaAtmosphereEnabled = ValueNotifier<bool>(true);
final ValueNotifier<String> mtaaFontFamily = ValueNotifier<String>('MtaaSans');
final ValueNotifier<double> mtaaFontScale = ValueNotifier<double>(1.0);
bool get isMtaaLight => mtaaLightTheme.value;
MtaaPalette get activeMtaaPalette =>
    mtaaPalettes[mtaaPaletteIndex.value.clamp(0, mtaaPalettes.length - 1)];
Color get purple => activeMtaaPalette.accent;
Color get ink =>
    isMtaaLight ? const Color(0xFF17212B) : const Color(0xFFE9EDEF);
Color get canvas => Color.lerp(
  isMtaaLight ? const Color(0xFFF4F7F8) : const Color(0xFF0B141A),
  isMtaaLight ? activeMtaaPalette.lightTint : activeMtaaPalette.darkTint,
  .16,
)!;
Color get brandMint => Color.lerp(
  isMtaaLight ? const Color(0xFFE5F4EC) : const Color(0xFF123B32),
  activeMtaaPalette.accent,
  .13,
)!;
Color get mutedInk =>
    isMtaaLight ? const Color(0xFF667781) : const Color(0xFF8696A0);
Color get panel =>
    isMtaaLight ? const Color(0xFFFFFFFF) : const Color(0xFF111B21);
Color get panelSoft => Color.lerp(
  isMtaaLight ? const Color(0xFFEEF2F4) : const Color(0xFF202C33),
  isMtaaLight ? activeMtaaPalette.lightTint : activeMtaaPalette.darkTint,
  .12,
)!;
String get activeThemeMood {
  switch (activeMtaaPalette.name) {
    case 'Rainy Day':
      return 'Clouds and gentle rain';
    case 'Sunshine':
      return 'Warm sunbeams and sparkles';
    case 'Christmas':
      return 'Christmas lights, stars and snow';
    case 'Hearts':
    case 'Rose':
      return 'Floating hearts';
    case 'Starlight':
    case 'Lavender':
    case 'Midnight':
      return 'Twinkling stars';
    case 'Spring Blossom':
      return 'Falling flower petals';
    case 'Autumn Glow':
    case 'Amber':
      return 'Drifting autumn leaves';
    case 'Ocean':
    case 'Aqua':
      return 'Floating water bubbles';
    case 'Emerald':
      return 'Soft glowing fireflies';
    default:
      return 'Gentle crystal snow and glimmers';
  }
}

TextTheme _mtaaSelectedTextTheme(Brightness brightness) {
  final base = ThemeData(brightness: brightness).textTheme;
  final family = mtaaFontFamily.value.trim();
  final normalized = family.toLowerCase();
  if (family == 'MtaaSans') return base.apply(fontFamily: 'MtaaSans');

  TextStyle? applySelectedFont(TextStyle? style) {
    if (style == null) return null;
    if (normalized == 'monospace' ||
        normalized == 'serif' ||
        normalized == 'sans-serif' ||
        normalized == 'sans serif' ||
        normalized == 'system') {
      return style.copyWith(fontFamily: normalized == 'system' ? null : family);
    }
    try {
      return GoogleFonts.getFont(family, textStyle: style);
    } catch (_) {
      return style;
    }
  }

  return base.copyWith(
    displayLarge: applySelectedFont(base.displayLarge),
    displayMedium: applySelectedFont(base.displayMedium),
    displaySmall: applySelectedFont(base.displaySmall),
    headlineLarge: applySelectedFont(base.headlineLarge),
    headlineMedium: applySelectedFont(base.headlineMedium),
    headlineSmall: applySelectedFont(base.headlineSmall),
    titleLarge: applySelectedFont(base.titleLarge),
    titleMedium: applySelectedFont(base.titleMedium),
    titleSmall: applySelectedFont(base.titleSmall),
    bodyLarge: applySelectedFont(base.bodyLarge),
    bodyMedium: applySelectedFont(base.bodyMedium),
    bodySmall: applySelectedFont(base.bodySmall),
    labelLarge: applySelectedFont(base.labelLarge),
    labelMedium: applySelectedFont(base.labelMedium),
    labelSmall: applySelectedFont(base.labelSmall),
  );
}

class AnimatedStreakFlame extends StatefulWidget {
  final double size;
  const AnimatedStreakFlame({super.key, this.size = 18});
  @override
  State<AnimatedStreakFlame> createState() => _AnimatedStreakFlameState();
}

class _AnimatedStreakFlameState extends State<AnimatedStreakFlame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fire = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  )..repeat(reverse: true);
  @override
  void dispose() {
    _fire.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _fire,
    builder: (context, _) => Transform.translate(
      offset: Offset(
        math.sin(_fire.value * math.pi * 2) * 1.1,
        -_fire.value * 1.8,
      ),
      child: Transform.scale(
        scale: .94 + _fire.value * .12,
        child: Icon(
          Icons.local_fire_department_rounded,
          size: widget.size,
          color: Color.lerp(
            const Color(0xFFFFA52F),
            const Color(0xFFFF3D18),
            _fire.value,
          )!,
          shadows: [
            Shadow(
              color: Colors.deepOrange.withValues(alpha: .45),
              blurRadius: 7 + _fire.value * 5,
            ),
          ],
        ),
      ),
    ),
  );
}

class StreakBurningWallpaper extends StatefulWidget {
  const StreakBurningWallpaper({super.key});
  @override
  State<StreakBurningWallpaper> createState() => _StreakBurningWallpaperState();
}

class _StreakBurningWallpaperState extends State<StreakBurningWallpaper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..repeat();
  @override
  void dispose() {
    _burn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _burn,
      builder: (context, _) {
        final t = _burn.value * math.pi * 2;
        return Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, .82),
                    radius: .95,
                    colors: [
                      const Color(0xFFFF6B24)
                          .withValues(alpha: .075 + .035 * math.sin(t)),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            for (var i = 0; i < 9; i++)
              Positioned(
                left: (i * 37.0) % (MediaQuery.sizeOf(context).width - 24),
                bottom: 8 + (i % 3) * 7 + 13 * (0.5 + 0.5 * math.sin(t + i)),
                child: Opacity(
                  opacity: .12 + .10 * (0.5 + 0.5 * math.sin(t + i * .8)),
                  child: Transform.rotate(
                    angle: math.sin(t + i) * .16,
                    child: Icon(
                      Icons.local_fire_department_rounded,
                      size: 18 + (i % 3) * 7,
                      color: i.isEven
                          ? const Color(0xFFFF6A24)
                          : const Color(0xFFFFB347),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class MtaaAtmosphere extends StatefulWidget {
  final Widget child;
  const MtaaAtmosphere({super.key, required this.child});

  @override
  State<MtaaAtmosphere> createState() => _MtaaAtmosphereState();
}

class _MtaaAtmosphereState extends State<MtaaAtmosphere>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 22),
  )..repeat();

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      _motion,
      mtaaPaletteIndex,
      mtaaAtmosphereEnabled,
    ]),
    builder: (context, _) => Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (mtaaAtmosphereEnabled.value)
          IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _ThemeAtmospherePainter(
                  progress: _motion.value,
                  themeName: activeMtaaPalette.name,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
      ],
    ),
  );
}

class _ThemeAtmospherePainter extends CustomPainter {
  final double progress;
  final String themeName;
  const _ThemeAtmospherePainter({
    required this.progress,
    required this.themeName,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final isRain = themeName == 'Rainy Day';
    final isSun = themeName == 'Sunshine';
    final isChristmas = themeName == 'Christmas';
    final isHearts = themeName == 'Hearts' || themeName == 'Rose';
    final isBlossom = themeName == 'Spring Blossom';
    final isAutumn = themeName == 'Autumn Glow' || themeName == 'Amber';
    final isWater = themeName == 'Ocean' || themeName == 'Aqua';
    final isFirefly = themeName == 'Emerald';
    final paint = Paint()..style = PaintingStyle.fill;

    if (isSun) {
      final center = Offset(size.width * .86, size.height * .12);
      paint.color = const Color(0xFFFFD56A).withValues(alpha: .13);
      canvas.drawCircle(center, 42, paint);
      paint.color = const Color(0xFFFFD56A).withValues(alpha: .34);
      canvas.drawCircle(center, 25, paint);
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFFFD56A).withValues(alpha: .35);
      for (var i = 0; i < 12; i++) {
        final a = i * 3.1415926535 / 6;
        canvas.drawLine(
          center + Offset(math.cos(a) * 32, math.sin(a) * 32),
          center + Offset(math.cos(a) * 43, math.sin(a) * 43),
          paint,
        );
      }
    }

    if (isRain) {
      paint.color = const Color(0xFF9FC5E4).withValues(alpha: .15);
      for (var c = 0; c < 3; c++) {
        final x = size.width * (.18 + c * .31);
        final y = 28.0 + (c % 2) * 14;
        canvas.drawCircle(Offset(x, y), 20, paint);
        canvas.drawCircle(Offset(x + 18, y + 4), 25, paint);
        canvas.drawCircle(Offset(x + 38, y + 1), 18, paint);
      }
    }

    if (isChristmas) {
      final tx = size.width * .88, ty = size.height * .79;
      paint
        ..style = PaintingStyle.fill
        ..color = const Color(0xFF16784C).withValues(alpha: .13);
      final tree = Path()
        ..moveTo(tx, ty - 116)
        ..lineTo(tx - 58, ty - 28)
        ..lineTo(tx - 34, ty - 28)
        ..lineTo(tx - 72, ty + 26)
        ..lineTo(tx - 39, ty + 26)
        ..lineTo(tx - 88, ty + 82)
        ..lineTo(tx + 88, ty + 82)
        ..lineTo(tx + 39, ty + 26)
        ..lineTo(tx + 72, ty + 26)
        ..lineTo(tx + 34, ty - 28)
        ..lineTo(tx + 58, ty - 28)
        ..close();
      canvas.drawPath(tree, paint);
      paint.color = const Color(0xFF8B552F).withValues(alpha: .16);
      canvas.drawRect(Rect.fromLTWH(tx - 12, ty + 80, 24, 30), paint);
      paint.color = const Color(0xFFFFD36A).withValues(alpha: .35);
      canvas.drawCircle(Offset(tx, ty - 119), 7, paint);
      for (var j = 0; j < 9; j++) {
        final ox = tx + math.sin(j * 2.1) * (15 + j * 5);
        final oy = ty - 68 + j * 15.5;
        paint.color = j.isEven
            ? const Color(0xFFFFD36A).withValues(alpha: .32)
            : const Color(0xFFB82F43).withValues(alpha: .34);
        canvas.drawCircle(Offset(ox, oy), 3.2, paint);
      }
      for (var j = 0; j < 2; j++) {
        final gx = size.width * (.12 + j * .17), gy = size.height * .88;
        paint.color =
            (j.isEven ? const Color(0xFFB82F43) : const Color(0xFF16784C))
                .withValues(alpha: .15);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(gx, gy, 37, 31),
            const Radius.circular(3),
          ),
          paint,
        );
        paint.color = const Color(0xFFFFD36A).withValues(alpha: .24);
        canvas.drawRect(Rect.fromLTWH(gx + 16, gy, 5, 31), paint);
        canvas.drawRect(Rect.fromLTWH(gx, gy + 12, 37, 4), paint);
      }
    }
    final tau = progress * math.pi * 2;
    for (var i = 0; i < 28; i++) {
      final seed = i * 2.3999632297;
      final x = ((i * 37) % 97) / 97 * size.width;
      final y = ((i * 61) % 89) / 89 * size.height;
      final pulse = .5 + .5 * math.sin(tau * (1.2 + (i % 4) * .18) + seed);
      final point = Offset(
        (x + math.sin(tau + seed) * 9 + size.width) % size.width,
        isChristmas
            ? (y + progress * size.height * .48 + seed * 2 + size.height) %
                  size.height
            : (y + math.cos(tau * .45 + seed) * 7 + size.height) % size.height,
      );
      final color = isRain
          ? const Color(0xFF8DBDE5)
          : isSun
          ? const Color(0xFFFFD56A)
          : isChristmas
          ? Colors.white
          : isHearts
          ? const Color(0xFFFF78A8)
          : isBlossom
          ? const Color(0xFFFFB4D5)
          : isAutumn
          ? const Color(0xFFE6A04D)
          : isWater
          ? const Color(0xFF8DD9F2)
          : isFirefly
          ? const Color(0xFFB8F28B)
          : const Color(0xFFDCD8FF);
      paint
        ..style = PaintingStyle.fill
        ..color = color.withValues(alpha: .08 + pulse * .20);
      if (isRain) {
        paint.color = color.withValues(alpha: .10 + pulse * .18);
        canvas.drawCircle(point, 2 + pulse * 2, paint);
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1;
        canvas.drawLine(
          point + const Offset(0, 3),
          point + Offset(-1, 12 + pulse * 8),
          paint,
        );
      } else if (isHearts) {
        final orbit =
            point + Offset(math.cos(tau + seed) * 5, math.sin(tau + seed) * 5);
        _drawHeart(canvas, orbit, 2.4 + pulse * 2.2, paint);
      } else if (isAutumn) {
        canvas.save();
        canvas.translate(point.dx, point.dy);
        canvas.rotate(seed + math.sin(tau + seed) * .7);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 5, height: 9),
          paint,
        );
        canvas.restore();
      } else if (isBlossom) {
        final radius = 1.5 + pulse * 2.8;
        for (var petal = 0; petal < 5; petal++) {
          final a = petal * math.pi * 2 / 5 + tau * .04;
          canvas.drawCircle(
            point + Offset(math.cos(a) * radius, math.sin(a) * radius),
            2.1,
            paint,
          );
        }
        paint.color = const Color(0xFFFFE8A6).withValues(alpha: .5);
        canvas.drawCircle(point, 1.8, paint);
      } else if (isChristmas) {
        paint.color = Colors.white.withValues(alpha: .22 + pulse * .46);
        canvas.drawCircle(point, 1.2 + pulse * 2.2, paint);
      } else if (isSun) {
        final center = Offset(size.width * .86, size.height * .12);
        final a = seed + tau * .025;
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color.withValues(alpha: .10 + pulse * .16);
        canvas.drawLine(
          center + Offset(math.cos(a) * 48, math.sin(a) * 48),
          center + Offset(math.cos(a) * 62, math.sin(a) * 62),
          paint,
        );
      } else if (isWater) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1;
        canvas.drawCircle(point, 3 + pulse * 5, paint);
      } else if (isFirefly) {
        paint.color = color.withValues(alpha: .08 + pulse * .58);
        canvas.drawCircle(point, 2 + pulse * 2.5, paint);
        paint.color = color.withValues(alpha: .08 + pulse * .14);
        canvas.drawCircle(point, 5 + pulse * 5, paint);
      } else {
        canvas.drawCircle(point, 1 + pulse * 1.8, paint);
        if (i % 5 == 0 && pulse > .82) {
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = .8
            ..color = color.withValues(alpha: .28);
          canvas.drawLine(
            point - const Offset(5, 0),
            point + const Offset(5, 0),
            paint,
          );
          canvas.drawLine(
            point - const Offset(0, 5),
            point + const Offset(0, 5),
            paint,
          );
        }
      }
    }
  }

  void _drawHeart(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy + radius)
      ..cubicTo(
        center.dx - radius * 2.1,
        center.dy - radius * .3,
        center.dx - radius,
        center.dy - radius * 1.7,
        center.dx,
        center.dy - radius * .55,
      )
      ..cubicTo(
        center.dx + radius,
        center.dy - radius * 1.7,
        center.dx + radius * 2.1,
        center.dy - radius * .3,
        center.dx,
        center.dy + radius,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ThemeAtmospherePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.themeName != themeName;
}

const native = MethodChannel('mtaa/native');
final GlobalKey<NavigatorState> mtaaNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<_StoriesPageState> _storiesPageKey =
    GlobalKey<_StoriesPageState>();

class Api {
  static String baseUrl = defaultApiBase;
  static String? token;
  static Map<String, dynamic>? me;
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedBase = prefs.getString('mtaa_api_base');
    final normalizedSaved = savedBase?.replaceAll(RegExp(r'/+$'), '');
    for (final key in prefs.getKeys()) {
      if (key.startsWith('mtaa_api_cache_') ||
          key == 'mtaa_reels_feed_v1' ||
          key == 'mtaa_calls_history' ||
          key.startsWith('mtaa_private_messages_') ||
          key.startsWith('mtaa_private_calls_') ||
          key.startsWith('mtaa_group_messages_') ||
          key.startsWith('mtaa_auto_download_') ||
          key.startsWith('mtaa_offline_')) {
        await prefs.remove(key);
      }
    }
    // Remove the old persistent media files created by offline-first builds.
    try {
      final support = await getApplicationSupportDirectory();
      for (final name in ['mtaa_media_cache', 'mtaa_video_cache']) {
        final directory = Directory(
          support.path + Platform.pathSeparator + name,
        );
        if (await directory.exists()) {
          await directory.delete(recursive: true);
        }
      }
    } catch (_) {}
    // Migrate the previous development default when the laptop hotspot IP changes.
    if (normalizedSaved == 'http://10.0.6.195:4000') {
      baseUrl = defaultApiBase;
      await prefs.setString('mtaa_api_base', defaultApiBase);
    } else {
      baseUrl = normalizedSaved ?? defaultApiBase;
    }
  }

  static Future<void> setBaseUrl(String value) async {
    final v = value.trim().replaceAll(RegExp(r'/+$'), '');
    final u = Uri.tryParse(v);
    if (u == null ||
        !u.hasScheme ||
        u.host.isEmpty ||
        (u.scheme != 'https' && u.scheme != 'http')) {
      throw Exception('Enter a valid http:// or https:// server URL.');
    }
    if (u.path.isNotEmpty && u.path != '/') {
      throw Exception(
        'Enter only the server address, without /api or another path.',
      );
    }
    baseUrl = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mtaa_api_base', v);
  }

  static final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 8)
    ..idleTimeout = const Duration(seconds: 30);

  static Future<Map<String, dynamic>> request(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final req = await _client
        .openUrl(method.toUpperCase(), Uri.parse('$baseUrl$path'))
        .timeout(const Duration(seconds: 12));
    req.headers.set('ngrok-skip-browser-warning', 'true');
    if (token != null) {
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (body != null) {
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(body));
    }
    final res = await req.close().timeout(const Duration(seconds: 20));
    final responseText = await res
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 20));
    final data = responseText.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(responseText) as Map<String, dynamic>;
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(data['error'] ?? 'Request failed (${res.statusCode}).');
    }
    return data;
  }

  static Future<Map<String, dynamic>> post(String p, Map<String, dynamic> b) =>
      request('POST', p, b);

  static String absolute(String value) =>
      value.startsWith('http') ? value : '$baseUrl$value';

  static Future<Map<String, dynamic>> uploadFile(String path) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/media/upload'),
    );
    req.headers['ngrok-skip-browser-warning'] = 'true';
    if (token != null) {
      req.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
    }
    req.files.add(await http.MultipartFile.fromPath('file', path));
    final streamed = await req.send().timeout(const Duration(minutes: 3));
    final response = await http.Response.fromStream(streamed);
    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        data['error'] ?? 'Upload failed (${response.statusCode}).',
      );
    }
    return Map<String, dynamic>.from(data['file'] as Map);
  }

  static Future<Map<String, dynamic>> patch(String p, Map<String, dynamic> b) =>
      request('PATCH', p, b);

  static Future<Map<String, dynamic>> get(String p) => request('GET', p);
  static Future<Map<String, dynamic>> delete(String p) => request('DELETE', p);
  static Future<void> playTone(String category) async {
    final prefs = await SharedPreferences.getInstance();
    if (category == 'message' &&
        !(prefs.getBool('mtaa_conversation_tones') ?? true)) {
      return;
    }
    final selected = prefs.getString('mtaa_${category}_tone') ?? 'default';
    if (selected != 'off') {
      await native.invokeMethod('playTone', {'tone': selected});
    }
  }

  static Future<void> saveSession(Map<String, dynamic> d) async {
    token = d['token'] as String;
    me = Map<String, dynamic>.from(d['user'] as Map);
    await native.invokeMethod('saveSession', {
      'token': token,
      'user': jsonEncode(me),
    });
  }

  static Future<bool> restore() async {
    try {
      final s = await native.invokeMapMethod<String, dynamic>('getSession');
      token = s?['token'] as String?;
      if (token == null || token!.isEmpty) return false;
      final cached = s?['user'];
      if (cached is String && cached.isNotEmpty) {
        try {
          me = Map<String, dynamic>.from(jsonDecode(cached) as Map);
        } catch (_) {}
      }
      try {
        final r = await get('/api/me');
        if (r['user'] is Map) {
          me = Map<String, dynamic>.from(r['user'] as Map);
          await native.invokeMethod('saveSession', {
            'token': token,
            'user': jsonEncode(me),
          });
        }
        return me != null;
      } catch (e) {
        final message = e.toString().toLowerCase();
        if (message.contains('401') ||
            message.contains('session expired') ||
            message.contains('authentication required')) {
          await logout();
        }
        return false;
      }
    } catch (_) {
      return false;
    }
  }

  static Future<void> logout() async {
    try {
      await PushNotifications.unregisterDevice();
    } catch (_) {}
    token = null;
    me = null;
    try {
      await native.invokeMethod('clearSession');
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('mtaa_session');
    } catch (_) {}
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class PushNotifications {
  static bool _initialized = false;
  static bool _refreshListenerAdded = false;
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  static String? _lastNoticeKey;
  static DateTime? _lastNoticeAt;

  static Future<void> initialize() async {
    if (_initialized) return;
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    const initialization = InitializationSettings(
      android: AndroidInitializationSettings('mtaa_notification'),
    );
    await _local.initialize(initialization);
    const channel = AndroidNotificationChannel(
      'mtaa_updates',
      'MTAA updates',
      description: 'Messages, calls, statuses and Reels from MTAA.',
      importance: Importance.max,
      playSound: true,
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      final title =
          notification?.title ?? (message.data['title']?.toString() ?? 'MTAA');
      final body =
          notification?.body ??
          (message.data['body']?.toString() ?? 'You have a new update.');
      showLocal(title, body, payload: message.data['type']?.toString());
    });
    _initialized = true;
  }

  static Future<void> showLocal(
    String title,
    String body, {
    String? payload,
  }) async {
    if (!_initialized || !Platform.isAndroid) return;
    final key = '$title|$body';
    final now = DateTime.now();
    if (_lastNoticeKey == key &&
        _lastNoticeAt != null &&
        now.difference(_lastNoticeAt!) < const Duration(seconds: 3)) {
      return;
    }
    _lastNoticeKey = key;
    _lastNoticeAt = now;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'mtaa_updates',
        'MTAA updates',
        channelDescription: 'Messages, calls, statuses and Reels from MTAA.',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        icon: 'mtaa_notification',
        category: AndroidNotificationCategory.message,
      ),
    );
    await _local.show(
      now.millisecondsSinceEpoch.remainder(2147483647),
      title,
      body,
      details,
      payload: payload,
    );
  }

  static Future<void> registerDevice() async {
    if (!_initialized || Api.token == null) return;
    final messaging = FirebaseMessaging.instance;
    final permission = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (permission.authorizationStatus == AuthorizationStatus.denied) return;
    final token = await messaging.getToken();
    if (token != null) {
      await Api.post('/api/push/register', {
        'token': token,
        'platform': 'android',
      });
    }
    if (!_refreshListenerAdded) {
      messaging.onTokenRefresh.listen((freshToken) async {
        if (Api.token == null) return;
        try {
          await Api.post('/api/push/register', {
            'token': freshToken,
            'platform': 'android',
          });
        } catch (_) {}
      });
      _refreshListenerAdded = true;
    }
  }

  static Future<void> unregisterDevice() async {
    if (!_initialized || Api.token == null) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await Api.request('DELETE', '/api/push/register', {'token': token});
      }
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final startupPrefs = await SharedPreferences.getInstance();
  mtaaLightTheme.value = startupPrefs.getBool('mtaa_light_theme') ?? true;
  mtaaPaletteIndex.value = (startupPrefs.getInt('mtaa_palette') ?? 15).clamp(
    0,
    mtaaPalettes.length - 1,
  );
  mtaaFontFamily.value =
      startupPrefs.getString('mtaa_font_family') ?? 'MtaaSans';
  mtaaIconStyle.value = (startupPrefs.getInt('mtaa_icon_style') ?? 0).clamp(
    0,
    4,
  );
  mtaaFontScale.value = startupPrefs.getDouble('mtaa_font_scale') ?? 1.0;
  try {
    await PushNotifications.initialize();
  } catch (e) {
    debugPrint('MTAA push initialization failed: $e');
  }
  runApp(const MtaaApp());
}

class MtaaApp extends StatefulWidget {
  const MtaaApp({super.key});
  @override
  State<MtaaApp> createState() => _MtaaAppState();
}

class _MtaaAppState extends State<MtaaApp> {
  bool ready = false, signedIn = false;
  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    await Api.init();
    final prefs = await SharedPreferences.getInstance();
    mtaaLightTheme.value = prefs.getBool('mtaa_light_theme') ?? true;
    mtaaPaletteIndex.value = (prefs.getInt('mtaa_palette') ?? 15).clamp(
      0,
      mtaaPalettes.length - 1,
    );
    mtaaFontFamily.value = prefs.getString('mtaa_font_family') ?? 'MtaaSans';
    mtaaIconStyle.value = (prefs.getInt('mtaa_icon_style') ?? 0).clamp(0, 4);
    mtaaFontScale.value = prefs.getDouble('mtaa_font_scale') ?? 1.0;
    final ok = await Api.restore();
    if (ok) {
      try {
        await PushNotifications.registerDevice();
      } catch (_) {}
    }
    if (mounted) {
      setState(() {
        signedIn = ok;
        ready = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      mtaaLightTheme,
      mtaaPaletteIndex,
      mtaaFontFamily,
      mtaaIconStyle,
      mtaaFontScale,
    ]),
    builder: (context, child) {
      mtaaChristmasIconDecorations.value =
          activeMtaaPalette.name == 'Christmas';
      final lightMode = isMtaaLight;
      final accent = purple;
      final bg = canvas;
      final surface = lightMode ? Colors.white : const Color(0xFF111B21);
      final soft = lightMode
          ? const Color(0xFFEEF2F4)
          : const Color(0xFF202C33);
      final muted = lightMode
          ? const Color(0xFF667781)
          : const Color(0xFF8696A0);
      final border = lightMode
          ? const Color(0xFFDCE4E8)
          : const Color(0xFF26343B);
      final fg = lightMode ? const Color(0xFF17212B) : const Color(0xFFE9EDEF);
      return MaterialApp(
        navigatorKey: mtaaNavigatorKey,
        debugShowCheckedModeBanner: false,
        themeAnimationDuration: const Duration(milliseconds: 420),
        themeAnimationCurve: Curves.easeInOutCubic,
        title: 'MTAA',
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(mtaaFontScale.value)),
          child: MtaaAtmosphere(
            child: Column(
              children: [Expanded(child: child ?? const SizedBox.shrink())],
            ),
          ),
        ),
        theme: ThemeData(
          useMaterial3: true,
          brightness: lightMode ? Brightness.light : Brightness.dark,
          scaffoldBackgroundColor: bg,
          colorScheme:
              ColorScheme.fromSeed(
                seedColor: accent,
                brightness: lightMode ? Brightness.light : Brightness.dark,
                surface: surface,
              ).copyWith(
                onSurface: fg,
                onSurfaceVariant: muted,
                primary: accent,
                onPrimary: const Color(0xFF062B1B),
              ),
          fontFamily: mtaaFontFamily.value == 'MtaaSans' ? 'MtaaSans' : null,
          splashFactory: InkSparkle.splashFactory,
          appBarTheme: AppBarTheme(
            backgroundColor: bg,
            foregroundColor: fg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: surface,
            indicatorColor: accent.withValues(alpha: .18),
            elevation: 10,
            height: 72,
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                fontSize: 11,
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.w800
                    : FontWeight.w500,
                color: states.contains(WidgetState.selected) ? accent : muted,
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: soft,
            hintStyle: TextStyle(color: muted, fontSize: 14),
            prefixIconColor: muted,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 17,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: BorderSide(color: border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: BorderSide(color: accent, width: 1.5),
            ),
          ),
          cardTheme: CardThemeData(
            color: surface,
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(color: border),
            ),
          ),
          textTheme: _mtaaSelectedTextTheme(
            lightMode ? Brightness.light : Brightness.dark,
          ).apply(bodyColor: fg, displayColor: fg),
          iconTheme: IconThemeData(
            color: mtaaIconStyle.value == 3
                ? const Color(0xFF9EEBFF)
                : (mtaaIconStyle.value == 1 ? accent : muted),
            size: mtaaIconStyle.value == 2
                ? 20
                : (mtaaIconStyle.value == 1 ? 25 : 23),
          ),
          iconButtonTheme: IconButtonThemeData(
            style: IconButton.styleFrom(
              foregroundColor: mtaaIconStyle.value == 3
                  ? const Color(0xFF9EEBFF)
                  : (mtaaIconStyle.value == 1 ? accent : muted),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  mtaaIconStyle.value == 2 ? 12 : 16,
                ),
              ),
              visualDensity: mtaaIconStyle.value == 2
                  ? VisualDensity.compact
                  : VisualDensity.standard,
            ),
          ),
          dividerColor: border,
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: const Color(0xFF062B1B),
              minimumSize: const Size(0, 54),
              elevation: 0,
              textStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
            ),
          ),
        ),
        home: !ready
            ? const Splash()
            : signedIn
            ? Home(onLogout: () => setState(() => signedIn = false))
            : AuthPage(onSignedIn: () => setState(() => signedIn = true)),
      );
    },
  );
}

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final light = Theme.of(context).brightness == Brightness.light;
    final background = light
        ? const Color(0xFFF4F7F8)
        : const Color(0xFF123B32);
    final foreground = light ? const Color(0xFF17212B) : Colors.white;
    final secondary = light ? const Color(0xFF667781) : const Color(0xFFD5E9DF);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Opacity(
                  opacity: 0.88 + (_controller.value * 0.12),
                  child: Transform.scale(
                    scale: 0.96 + (_controller.value * 0.04),
                    child: child,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF25D366), Color(0xFF0F9D58)],
                        ),
                        borderRadius: BorderRadius.circular(34),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF25D366)
                                .withValues(alpha: 0.25),
                            blurRadius: 32,
                            spreadRadius: 2,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const MtaaIcon(
                            Icons.forum_rounded,
                            color: Color(0xFF062B1B),
                            size: 72,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    Text(
                      'MTAA',
                      style: TextStyle(
                        color: foreground,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Stay connected with your people.',
                      style: TextStyle(
                        color: secondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 30,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: light ? const Color(0xFF159B57) : Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthPage extends StatefulWidget {
  final VoidCallback onSignedIn;
  const AuthPage({super.key, required this.onSignedIn});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool register = false, busy = false, otpStage = false;
  String challenge = '', destination = '';
  final name = TextEditingController(),
      phone = TextEditingController(),
      email = TextEditingController(),
      identifier = TextEditingController(),
      phoneCode = TextEditingController(),
      emailCode = TextEditingController(),
      loginCode = TextEditingController();
  @override
  void dispose() {
    for (final c in [
      name,
      phone,
      email,
      identifier,
      phoneCode,
      emailCode,
      loginCode,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void msg(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  Future<void> run(Future<void> Function() f) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await f();
    } catch (e) {
      msg(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> startRegister() => run(() async {
    final n = name.text.trim(),
        p = normalizePhone(phone.text),
        e = email.text.trim().toLowerCase();
    if (n.length < 2 ||
        !RegExp(r'^\+?[1-9]\d{7,14}$').hasMatch(p) ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      throw Exception('Enter your full name, valid phone number and email.');
    }
    final r = await Api.post('/api/auth/register', {
      'fullName': n,
      'phone': p,
      'email': e,
    });
    challenge = r['challengeId'];
    setState(() => otpStage = true);
    msg('Verification code sent to your email.');
  });
  Future<void> startLogin() => run(() async {
    final id = identifier.text.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(id)) {
      throw Exception('Enter your registered email address.');
    }
    final r = await Api.post('/api/auth/login', {'email': id});
    challenge = r['challengeId'];
    destination = id;
    setState(() => otpStage = true);
    msg('Verification code sent to your email.');
  });
  Future<void> verify() => run(() async {
    final r = register
        ? await Api.post('/api/auth/register/verify', {
            'challengeId': challenge,
            'code': emailCode.text.trim(),
          })
        : await Api.post('/api/auth/login/verify', {
            'challengeId': challenge,
            'code': loginCode.text.trim(),
          });
    await Api.saveSession(r);
    try {
      await PushNotifications.registerDevice();
    } catch (e) {
      debugPrint('MTAA push registration failed: $e');
    }
    widget.onSignedIn();
  });
  Widget field(
    String label,
    TextEditingController c,
    String hint,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 7, left: 2),
          child: Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w700, color: ink),
          ),
        ),
        TextField(
          controller: c,
          keyboardType: keyboard,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: MtaaIcon(icon),
          ),
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext c) => Scaffold(
    body: Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0B141A), Color(0xFF101B22), Color(0xFF0B141A)],
            ),
          ),
        ),
        Positioned(
          top: -95,
          right: -75,
          child: Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(
              color: const Color(0xFF123B32).withValues(alpha: .65),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -80,
          child: Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(
              color: const Color(0xFF123B32).withValues(alpha: .55),
              shape: BoxShape.circle,
            ),
          ),
        ),
        SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12, top: 6),
                  child: IconButton.filledTonal(
                    tooltip: 'Server connection',
                    onPressed: () => Navigator.push(
                      c,
                      MaterialPageRoute(
                        builder: (_) => const ApiSettingsPage(),
                      ),
                    ),
                    icon: const MtaaIcon(Icons.tune_rounded),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 650),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) => Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 22 * (1 - value)),
                            child: child,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(23, 27, 23, 22),
                          decoration: BoxDecoration(
                            color: panel,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: const Color(0xFF26343B),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: .28),
                                blurRadius: 35,
                                offset: const Offset(0, 18),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 260),
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween(
                                          begin: const Offset(0, .12),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    ),
                                child: Text(
                                  otpStage
                                      ? 'Verify your account'
                                      : register
                                      ? 'Join MTAA'
                                      : 'Welcome to MTAA',
                                  key: ValueKey('$otpStage-$register'),
                                  style: TextStyle(
                                    fontSize: 29,
                                    height: 1.15,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -.7,
                                    color: ink,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                otpStage
                                    ? (register
                                          ? 'Enter the code sent to your email.'
                                          : 'Enter the code sent to $destination.')
                                    : register
                                    ? 'A better way to stay close to the people who matter.'
                                    : 'Sign in and stay connected with your people.',
                                style: TextStyle(
                                  color: mutedInk,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 27),
                              if (!otpStage) ...[
                                if (register) ...[
                                  field(
                                    'Full name',
                                    name,
                                    'Your full name',
                                    Icons.person_outline_rounded,
                                  ),
                                  field(
                                    'Phone number',
                                    phone,
                                    '+254 7XX XXX XXX',
                                    Icons.phone_iphone_rounded,
                                    keyboard: TextInputType.phone,
                                  ),
                                  field(
                                    'Email address',
                                    email,
                                    'you@example.com',
                                    Icons.mail_outline_rounded,
                                    keyboard: TextInputType.emailAddress,
                                  ),
                                ] else
                                  field(
                                    'Email address',
                                    identifier,
                                    'you@example.com',
                                    Icons.alternate_email_rounded,
                                    keyboard: TextInputType.emailAddress,
                                  ),
                              ],
                              if (otpStage) ...[
                                if (register)
                                  field(
                                    'Email verification code',
                                    emailCode,
                                    'Enter the 6-digit code',
                                    Icons.mark_email_read_outlined,
                                    keyboard: TextInputType.number,
                                  )
                                else
                                  field(
                                    'Verification code',
                                    loginCode,
                                    '6-digit code',
                                    Icons.lock_outline_rounded,
                                    keyboard: TextInputType.number,
                                  ),
                              ],
                              const SizedBox(height: 5),
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: FilledButton(
                                  onPressed: busy
                                      ? null
                                      : otpStage
                                      ? verify
                                      : register
                                      ? startRegister
                                      : startLogin,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 180),
                                    child: busy
                                        ? const SizedBox(
                                            key: ValueKey('busy'),
                                            width: 21,
                                            height: 21,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Row(
                                            key: ValueKey(
                                              '$otpStage-$register-button',
                                            ),
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                otpStage
                                                    ? 'Verify and continue'
                                                    : register
                                                    ? 'Create account'
                                                    : 'Continue',
                                              ),
                                              const SizedBox(width: 9),
                                              const MtaaIcon(
                                                Icons.arrow_forward_rounded,
                                                size: 19,
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Center(
                                child: TextButton(
                                  onPressed: () => setState(() {
                                    if (otpStage) {
                                      otpStage = false;
                                    } else {
                                      register = !register;
                                    }
                                  }),
                                  child: Text(
                                    otpStage
                                        ? 'Back'
                                        : register
                                        ? 'Already have an account? Sign in'
                                        : 'New to MTAA? Create account',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Center(
                                child: Text(
                                  'PRIVATE | SIMPLE | CONNECTED',
                                  style: TextStyle(
                                    fontSize: 9,
                                    letterSpacing: 1.4,
                                    color: Color(0xFF9AABAA),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

String normalizePhone(String input) {
  var p = input.replaceAll(RegExp(r'[^0-9+]'), '');
  if (p.startsWith('00')) p = '+${p.substring(2)}';
  if (p.startsWith('0') && p.length == 10) p = '+254${p.substring(1)}';
  if (p.startsWith('254')) p = '+$p';
  if (RegExp(r'^[17][0-9]{8}$').hasMatch(p)) p = '+254$p';
  return p;
}

class MtaaContact {
  final int id;
  final String name, phone;
  final String? avatarUrl;
  const MtaaContact(this.id, this.name, this.phone, {this.avatarUrl});
}

class Home extends StatefulWidget {
  final VoidCallback onLogout;
  const Home({super.key, required this.onLogout});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String? avatarUrl;
  int tab = 0;
  bool loading = false;
  String? error;
  List<MtaaContact> contacts = [];
  List<MtaaContact> usernameResults = [];
  List<dynamic> chatPreviews = [];
  List<dynamic> groupPreviews = [];
  int groupPreviewRevision = 0;
  String chatFilter = 'All';
  bool searchingUsername = false;
  final search = TextEditingController();
  io.Socket? callSocket;
  @override
  void initState() {
    super.initState();
    _loadHomeProfile();
    _loadChatPreviews();
    _loadGroupPreviews();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkPendingStreaks());
    callSocket = io.io(
      Api.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': Api.token})
          .build(),
    );
    callSocket!.on('call:incoming', (data) {
      if (data is Map) {
        final kind = data['mediaType'] == 'video' ? 'video' : 'voice';
        final caller = (data['name'] ?? 'MTAA contact').toString();
        PushNotifications.showLocal(
          '$caller is calling',
          'Incoming $kind call. Tap to answer.',
          payload: 'incoming_call',
        );
      }
      _incomingCall(data);
    });
    callSocket!.on('streak:activated', (data) {
      _checkPendingStreaks();
      _loadChatPreviews();
    });
    callSocket!.on('chat:preview:update', (_) => _loadChatPreviews());
    callSocket!.on('message:new', (data) {
      _loadChatPreviews();
      Api.playTone('message');
      final sender = data is Map
          ? (data['sender_name'] ?? 'New message').toString()
          : 'New message';
      final preview = data is Map ? (data['body'] ?? '').toString().trim() : '';
      PushNotifications.showLocal(
        sender.isEmpty ? 'New message' : sender,
        preview.isEmpty
            ? 'Sent you an attachment.'
            : (preview.length > 150
                  ? '${preview.substring(0, 147)}...'
                  : preview),
        payload: 'message',
      );
    });
    callSocket!.on('groups:changed', (_) => _loadGroupPreviews());
    callSocket!.on('group:preview:update', (_) {
      _loadGroupPreviews();
      if (mounted) setState(() => groupPreviewRevision++);
    });
    callSocket!.on('group:message', (data) {
      Api.playTone('group');
      PushNotifications.showLocal(
        'New group message',
        data is Map && (data['body'] ?? '').toString().isNotEmpty
            ? data['body'].toString()
            : 'A group member shared an update.',
        payload: 'group_message',
      );
    });
    callSocket!.on('story:new', (data) {
      Api.playTone('status');
      if (data is Map &&
          data['user_id']?.toString() != Api.me?['id']?.toString()) {
        final isReel =
            data['is_reel'] == true ||
            data['is_reel'] == 1 ||
            data['is_reel']?.toString() == '1';
        final creator = (data['full_name'] ?? 'Someone you follow').toString();
        PushNotifications.showLocal(
          isReel ? 'New Reel from $creator' : 'New status from $creator',
          isReel
              ? '$creator shared a new Reel.'
              : '$creator shared a new status.',
          payload: isReel ? 'new_reel' : 'new_status',
        );
      }
    });
    callSocket!.connect();
  }

  bool _showingStreakCelebration = false;
  Future<void> _checkPendingStreaks() async {
    try {
      final result = await Api.get('/api/streaks/pending');
      final items = List<dynamic>.from(result['notifications'] ?? []);
      for (final item in items) {
        if (!mounted) return;
        final notice = Map<String, dynamic>.from(item as Map);
        await _showStreakCelebration({
          'id': notice['id'],
          'peerId': notice['peer_id'],
          'days': notice['streak_days'],
          'name': notice['full_name'],
        });
      }
    } catch (_) {}
  }

  Future<void> _showStreakCelebration(Map<dynamic, dynamic> data) async {
    if (!mounted || _showingStreakCelebration) return;
    _showingStreakCelebration = true;
    final name = (data['name'] ?? 'You and your friend').toString();
    final days = (data['days'] ?? 3).toString();
    try {
      final action = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF21113D),
                  Color(0xFF64245D),
                  Color(0xFFB43D32),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: .25)),
              boxShadow: [
                BoxShadow(
                  color: Colors.deepOrange.withValues(alpha: .35),
                  blurRadius: 34,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: .7, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.elasticOut,
                  builder: (_, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: const MtaaIcon(
                    Icons.local_fire_department_rounded,
                    size: 82,
                    color: Color(0xFFFFD166),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$days-DAY STREAK!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$name and you have kept the conversation alive for $days days!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    height: 1.4,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your friendship is on fire. Keep it burning!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFFFD166),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD166),
                      foregroundColor: const Color(0xFF35163E),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: () => Navigator.of(dialogContext).pop('share'),
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text(
                      'Share streak to status',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop('cancel'),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (action == 'share' && mounted) {
        final summary = await Api.get(
          '/api/streaks/summary?peerId=${data['peerId']}',
        );
        final username = (summary['username'] ?? '').toString().trim();
        final tag = username.isNotEmpty
            ? '@$username'
            : '@${(summary['name'] ?? name).toString().replaceAll(RegExp(r'\s+'), '')}';
        final totalDays = summary['days'] ?? data['days'] ?? 3;
        final messages = summary['messages'] ?? 0;
        final caption =
            '🔥 MTAA CHAT STREAK 🔥\n$tag and I have been chatting for $totalDays days!\n💬 $messages messages exchanged.\nOur flame is still burning! ❤️';
        await Api.post('/api/stories', {
          'mediaUrl': '',
          'mediaType': 'text',
          'caption': caption,
          'privacy': 'contacts',
          'audienceIds': [],
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Your streak was shared to status!')),
          );
        }
      }
      if (data['id'] != null) {
        await Api.post('/api/streaks/seen', {'id': data['id']});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      _showingStreakCelebration = false;
    }
  }

  Future<void> _loadChatPreviews() async {
    try {
      final r = await Api.get('/api/chats');
      if (mounted) {
        setState(() => chatPreviews = List<dynamic>.from(r['chats'] ?? []));
      }
    } catch (_) {}
  }

  Future<void> _loadGroupPreviews() async {
    try {
      final r = await Api.get('/api/groups');
      final rows = r['groups'];
      if (rows is List && mounted) {
        setState(() => groupPreviews = List<dynamic>.from(rows));
      }
    } catch (_) {}
  }

  Future<void> _loadHomeProfile() async {
    try {
      final result = await Api.get('/api/profile');
      final profile = Map<String, dynamic>.from(result['profile'] as Map);
      if (mounted) {
        setState(() => avatarUrl = profile['avatar_url']?.toString());
      }
    } catch (_) {}
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MtaaProfilePage()),
    );
    await _loadHomeProfile();
  }

  Future<void> _incomingCall(dynamic data) async {
    if (data is! Map) return;
    final ctx = mtaaNavigatorKey.currentContext;
    if (ctx == null) return;
    final id = data['callId'].toString();
    Api.playTone('call');
    final accept = await showDialog<bool>(
      context: ctx,
      barrierDismissible: false,
      builder: (dialog) => AlertDialog(
        title: Text(
          'Incoming ${data['mediaType'] == 'video' ? 'video' : 'voice'} call',
        ),
        content: Text('${data['name'] ?? 'MTAA contact'} is calling you.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Decline'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Answer'),
          ),
        ],
      ),
    );
    if (accept == true) {
      callSocket?.emit('call:accept', {'callId': id});
      mtaaNavigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => CallPage(
            peerId: (data['from'] as num).toInt(),
            peerName: data['name'].toString(),
            mediaType: data['mediaType'].toString(),
            incoming: true,
            callId: id,
          ),
        ),
      );
    } else {
      callSocket?.emit('call:end', {'callId': id});
    }
  }

  @override
  void dispose() {
    callSocket?.dispose();
    search.dispose();
    super.dispose();
  }

  Future<void> _openStatusComposer() async {
    if (!mounted) return;
    setState(() => tab = 2);
    await WidgetsBinding.instance.endOfFrame;
    await _storiesPageKey.currentState?.addMediaStatus();
  }

  Widget _chatFilterChip(String label, int? count) {
    final active = chatFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(count == null ? label : '$label $count'),
        selected: active,
        showCheckmark: false,
        onSelected: (_) => setState(() => chatFilter = label),
        labelStyle: TextStyle(
          color: active ? ink : mutedInk,
          fontWeight: active ? FontWeight.w800 : FontWeight.w600,
          fontSize: 12,
        ),
        backgroundColor: Colors.transparent,
        selectedColor: panel,
        side: BorderSide(
          color: active
              ? mutedInk.withValues(alpha: .45)
              : mutedInk.withValues(alpha: .25),
        ),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      ),
    );
  }

  Future<void> loadContacts() async {
    setState(() {
      loading = true;
      error = null;
      contacts = <MtaaContact>[];
    });
    try {
      final raw = await native.invokeListMethod<dynamic>('getContacts') ?? [];
      final byPhone = <String, Map<String, String>>{};
      for (final item in raw) {
        final m = Map<String, String>.from(item as Map);
        final n = normalizePhone(m['phone'] ?? '');
        if (n.isNotEmpty) {
          byPhone.putIfAbsent(n, () => {'name': m['name'] ?? '', 'phone': n});
        }
      }
      if (byPhone.isEmpty) {
        if (mounted) setState(() => contacts = []);
        return;
      }
      final r = await Api.post('/api/contacts/match', {
        'phones': byPhone.keys.toList(),
      });
      final found = <MtaaContact>[];
      for (final row in r['matches'] as List) {
        final m = Map<String, dynamic>.from(row as Map);
        final p = normalizePhone(m['phone'].toString());
        final local = byPhone[p];
        if (local != null) {
          final nm = local['name']!.trim();
          found.add(
            MtaaContact(
              (m['id'] as num).toInt(),
              nm.isEmpty ? m['full_name'].toString() : nm,
              p,
              avatarUrl: m['avatar_url']?.toString(),
            ),
          );
        }
      }
      found.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      if (mounted) setState(() => contacts = found);
    } catch (e) {
      if (mounted) {
        setState(() => error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> searchUsername() async {
    final value = search.text
        .trim()
        .replaceFirst(RegExp(r'^@'), '')
        .toLowerCase();
    if (value.isEmpty) return;
    setState(() => searchingUsername = true);
    try {
      final r = await Api.get(
        '/api/users/search?username=${Uri.encodeComponent(value)}',
      );
      final rows = List<dynamic>.from(r['users'] ?? []);
      if (!mounted) return;
      setState(
        () => usernameResults = rows.map((raw) {
          final m = Map<String, dynamic>.from(raw as Map);
          return MtaaContact(
            (m['id'] as num).toInt(),
            m['full_name'].toString(),
            '@${m['username']}',
            avatarUrl: m['avatar_url']?.toString(),
          );
        }).toList(),
      );
      if (usernameResults.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No MTAA account found with that username.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => searchingUsername = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    const titles = ['Chats', 'Calls', 'Updates', 'Tools'];
    Widget page;
    if (tab == 3) {
      page = SettingsPage(
        onLogout: widget.onLogout,
        contacts: contacts,
        onRefreshContacts: loadContacts,
      );
    } else if (tab == 2) {
      page = StoriesPage(key: _storiesPageKey);
    } else if (tab == 1) {
      page = const CallsPage();
    } else {
      final allPeople = <MtaaContact>[
        ...contacts,
        ...usernameResults.where((u) => !contacts.any((c) => c.id == u.id)),
      ];
      final previewById = <int, Map<String, dynamic>>{
        for (final raw in chatPreviews)
          (raw as Map)['id'] as int: Map<String, dynamic>.from(raw),
      };
      final filteredPeople = allPeople.where((x) {
        final q = search.text.trim().toLowerCase();
        final matchesSearch =
            x.name.toLowerCase().contains(q) ||
            x.phone.toLowerCase().contains(q);
        return matchesSearch && chatFilter != 'Groups';
      }).toList();
      final chatItems = <Map<String, dynamic>>[];
      if (chatFilter == 'All' || chatFilter == 'People') {
        for (final person in filteredPeople) {
          chatItems.add({
            'kind': 'person',
            'contact': person,
            'sortAt': previewById[person.id]?['last_message_at'],
          });
        }
      }
      if (chatFilter == 'All' || chatFilter == 'Groups') {
        final q = search.text.trim().toLowerCase();
        for (final raw in groupPreviews) {
          final group = Map<String, dynamic>.from(raw as Map);
          if ((group['name'] ?? '').toString().toLowerCase().contains(q)) {
            chatItems.add({
              'kind': 'group',
              'group': group,
              'sortAt': group['last_message_at'],
            });
          }
        }
      }
      chatItems.sort((a, b) {
        final aDate = DateTime.tryParse(a['sortAt']?.toString() ?? '');
        final bDate = DateTime.tryParse(b['sortAt']?.toString() ?? '');
        if (aDate == null && bDate == null) {
          final aName = a['kind'] == 'group'
              ? (a['group'] as Map)['name'].toString()
              : (a['contact'] as MtaaContact).name;
          final bName = b['kind'] == 'group'
              ? (b['group'] as Map)['name'].toString()
              : (b['contact'] as MtaaContact).name;
          return aName.toLowerCase().compareTo(bName.toLowerCase());
        }
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });
      page = Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 13),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(purple, canvas, .10)!,
                  Color.lerp(purple, activeMtaaPalette.lightTint, .28)!,
                  Color.lerp(purple, activeMtaaPalette.darkTint, .22)!,
                ],
              ),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        "Let's Stay Connected",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          height: 1.04,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.7,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: _openProfile,
                      borderRadius: BorderRadius.circular(30),
                      child: CircleAvatar(
                        radius: 19,
                        backgroundColor: Colors.white24,
                        backgroundImage:
                            avatarUrl != null && avatarUrl!.isNotEmpty
                            ? MtaaCachedImageProvider(Api.absolute(avatarUrl!))
                            : null,
                        child: avatarUrl == null || avatarUrl!.isEmpty
                            ? const Icon(
                                Icons.person_rounded,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: search,
                  onChanged: (_) => setState(() => usernameResults = []),
                  onSubmitted: (_) => searchUsername(),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Colors.white70,
                    ),
                    hintText: 'Search...',
                    hintStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.black.withValues(alpha: .13),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 11,
                      horizontal: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: .5),
                      ),
                    ),
                    suffixIcon: searchingUsername
                        ? const Padding(
                            padding: EdgeInsets.all(13),
                            child: SizedBox(
                              width: 17,
                              height: 17,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                ChatStatusesStrip(onAddStatus: _openStatusComposer),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 0, 10),
            child: SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _chatFilterChip('All', null),
                  _chatFilterChip('Groups', groupPreviews.length),
                  _chatFilterChip('People', contacts.length),
                ],
              ),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(26),
                      child: Text(error!, textAlign: TextAlign.center),
                    ),
                  )
                : chatItems.isEmpty && usernameResults.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 104,
                            height: 104,
                            decoration: BoxDecoration(
                              color: brandMint,
                              borderRadius: BorderRadius.circular(32),
                            ),
                            child: MtaaIcon(
                              Icons.people_alt_rounded,
                              color: purple,
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Your conversations start here',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            'Chat with people saved in your phone, or find anyone using their MTAA username.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: mutedInk, height: 1.5),
                          ),
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            onPressed: loadContacts,
                            icon: const MtaaIcon(Icons.person_search_rounded),
                            label: const Text('Find my contacts'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                    itemCount: chatItems.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final item = chatItems[i];
                      if (item['kind'] == 'group') {
                        return GroupConversationTile(
                          group: Map<String, dynamic>.from(
                            item['group'] as Map,
                          ),
                          onOpened: _loadGroupPreviews,
                        );
                      }
                      final x = item['contact'] as MtaaContact;
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: Duration(
                          milliseconds: 260 + (i.clamp(0, 8) * 35),
                        ),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) => Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 12 * (1 - value)),
                            child: child,
                          ),
                        ),
                        child: Material(
                          color: panel,
                          borderRadius: BorderRadius.circular(19),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(19),
                            onTap: () async {
                              await Navigator.push(
                                c,
                                MaterialPageRoute(
                                  builder: (_) => ChatPage(contact: x),
                                ),
                              );
                              await _loadChatPreviews();
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundColor: brandMint,
                                    backgroundImage:
                                        x.avatarUrl != null &&
                                            x.avatarUrl!.isNotEmpty
                                        ? MtaaCachedImageProvider(
                                            Api.absolute(x.avatarUrl!),
                                          )
                                        : null,
                                    child:
                                        x.avatarUrl == null ||
                                            x.avatarUrl!.isEmpty
                                        ? Text(
                                            x.name.isEmpty
                                                ? '?'
                                                : x.name[0].toUpperCase(),
                                            style: TextStyle(
                                              color: purple,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 18,
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 13),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (previewById[x.id]?['nickname']
                                                      ?.toString()
                                                      .trim()
                                                      .isNotEmpty ==
                                                  true
                                              ? previewById[x.id]!['nickname']
                                                    .toString()
                                              : x.name),
                                          style: TextStyle(
                                            fontWeight:
                                                ((previewById[x.id]?['unread_count']
                                                                as num?)
                                                            ?.toInt() ??
                                                        0) >
                                                    0
                                                ? FontWeight.w900
                                                : FontWeight.w700,
                                            color: ink,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          (previewById[x.id]?['last_message'] ??
                                                  'No messages yet')
                                              .toString()
                                              .replaceAll('\n', ' '),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: mutedInk,
                                            fontSize: 12,
                                            fontWeight:
                                                ((previewById[x.id]?['unread_count']
                                                                as num?)
                                                            ?.toInt() ??
                                                        0) >
                                                    0
                                                ? FontWeight.w800
                                                : FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (((previewById[x.id]?['unread_count']
                                                      as num?)
                                                  ?.toInt() ??
                                              0) >
                                          0)
                                        Container(
                                          constraints: const BoxConstraints(
                                            minWidth: 21,
                                            minHeight: 21,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 3,
                                          ),
                                          margin: const EdgeInsets.only(
                                            right: 6,
                                          ),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: purple,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            (((previewById[x.id]?['unread_count']
                                                                as num?)
                                                            ?.toInt() ??
                                                        0) >
                                                    99)
                                                ? '99+'
                                                : '${(previewById[x.id]?['unread_count'] as num?)?.toInt() ?? 0}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                      if (previewById[x.id]?['streak_active'] ==
                                          true)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            right: 5,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const AnimatedStreakFlame(
                                                size: 19,
                                              ),
                                              const SizedBox(width: 2),
                                              Text(
                                                '${previewById[x.id]?['streak_days'] ?? 3}',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.deepOrange,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      if ((previewById[x.id]?['last_sender_id']
                                                      ?.toString() ??
                                                  '') ==
                                              (Api.me?['id']?.toString() ??
                                                  '') &&
                                          previewById[x.id]?['last_message'] !=
                                              null)
                                        MtaaIcon(
                                          previewById[x.id]?['last_read_at'] !=
                                                  null
                                              ? Icons.done_all_rounded
                                              : Icons.done_rounded,
                                          size: 16,
                                          color:
                                              previewById[x
                                                      .id]?['last_read_at'] !=
                                                  null
                                              ? const Color(0xFF34A9E8)
                                              : mutedInk,
                                        ),
                                      const MtaaIcon(
                                        Icons.chevron_right_rounded,
                                        color: Color(0xFF9AAEAD),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 66,
        title: Text(
          titles[tab],
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: ink,
            letterSpacing: -.4,
          ),
        ),
        actions: [
          if (tab == 0 || tab == 2)
            IconButton(
              tooltip: 'Search',
              onPressed: () {
                if (tab == 0) loadContacts();
              },
              icon: const MtaaIcon(Icons.search_rounded),
            ),
          if (tab == 0)
            IconButton(
              tooltip: 'Create a group or find contacts',
              onPressed: () => showModalBottomSheet<void>(
                context: c,
                backgroundColor: panel,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                ),
                builder: (sheet) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.groups_rounded),
                        title: const Text('Create a group'),
                        subtitle: const Text('Start a group conversation'),
                        onTap: () async {
                          Navigator.pop(sheet);
                          final result =
                              await Navigator.push<Map<String, dynamic>>(
                                c,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      CreateGroupPage(contacts: contacts),
                                ),
                              );
                          if (result != null) {
                            try {
                              await Api.post('/api/groups', {
                                'name': result['name'],
                                'memberIds': result['memberIds'],
                              });
                              await _loadGroupPreviews();
                              if (mounted) setState(() {});
                            } catch (e) {
                              if (c.mounted) {
                                ScaffoldMessenger.of(c).showSnackBar(
                                  SnackBar(content: Text(e.toString())),
                                );
                              }
                            }
                          }
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.person_add_alt_1_rounded),
                        title: const Text('Find contacts'),
                        onTap: () {
                          Navigator.pop(sheet);
                          loadContacts();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              icon: const MtaaIcon(Icons.add_circle_outline_rounded),
            ),
          if (tab == 2)
            IconButton(
              tooltip: 'More Reels',
              onPressed: () => showModalBottomSheet(
                context: c,
                backgroundColor: panel,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (sheetContext) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const MtaaIcon(Icons.video_call_outlined),
                        title: const Text('Add Reel'),
                        subtitle: const Text(
                          'Share a short video with everyone.',
                        ),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _storiesPageKey.currentState?.createReel();
                          });
                        },
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
              ),
              icon: const MtaaIcon(Icons.more_vert_rounded),
            ),
          if (tab == 3)
            IconButton(
              tooltip: 'Search settings',
              onPressed: () {},
              icon: const MtaaIcon(Icons.search_rounded),
            ),
          const SizedBox(width: 5),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, .025),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(tab), child: page),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) {
              setState(() => tab = i);
              if (i == 3 && contacts.isEmpty) loadContacts();
            },
            destinations: [
              NavigationDestination(
                icon: MtaaIcon(Icons.chat_bubble_outline_rounded),
                selectedIcon: MtaaIcon(Icons.chat_bubble_rounded),
                label: 'Chats',
              ),
              NavigationDestination(
                icon: MtaaIcon(Icons.call_outlined),
                selectedIcon: MtaaIcon(Icons.call_rounded),
                label: 'Calls',
              ),
              NavigationDestination(
                icon: MtaaIcon(Icons.circle_outlined),
                selectedIcon: MtaaIcon(Icons.circle, color: purple),
                label: 'Updates',
              ),
              NavigationDestination(
                icon: MtaaIcon(Icons.storefront_outlined),
                selectedIcon: MtaaIcon(Icons.storefront_rounded),
                label: 'Tools',
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: tab == 2
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FloatingActionButton.small(
                  heroTag: 'mtaa-reel-create-text',
                  onPressed: () => _storiesPageKey.currentState?.createReel(),
                  backgroundColor: panelSoft,
                  foregroundColor: ink,
                  child: const MtaaIcon(Icons.video_call_rounded),
                ),
                const SizedBox(height: 12),
                FloatingActionButton(
                  heroTag: 'mtaa-reel-create-camera',
                  onPressed: () => _storiesPageKey.currentState?.createReel(),
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF062B1B),
                  child: const MtaaIcon(Icons.add_rounded),
                ),
              ],
            )
          : tab == 0 && contacts.isNotEmpty
          ? FloatingActionButton(
              onPressed: loadContacts,
              backgroundColor: purple,
              foregroundColor: const Color(0xFF062B1B),
              elevation: 3,
              child: const MtaaIcon(Icons.sync_rounded),
            )
          : null,
    );
  }
}

class ChatStatusesStrip extends StatefulWidget {
  final Future<void> Function() onAddStatus;
  const ChatStatusesStrip({super.key, required this.onAddStatus});
  @override
  State<ChatStatusesStrip> createState() => _ChatStatusesStripState();
}

class _ChatStatusesStripState extends State<ChatStatusesStrip> {
  final ScrollController _scroll = ScrollController();
  List<Map<String, dynamic>> _people = [];
  bool _loading = true;
  bool _expanded = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final response = await Api.get('/api/stories?limit=50');
      final statuses = List<dynamic>.from(response['stories'] ?? []);
      final grouped = <String, Map<String, dynamic>>{};
      for (final raw in statuses) {
        final status = Map<String, dynamic>.from(raw as Map);
        final id = (status['user_id'] ?? '').toString();
        if (id.isEmpty) continue;
        grouped.putIfAbsent(
          id,
          () => {
            'user_id': status['user_id'],
            'full_name': status['full_name'] ?? 'MTAA user',
            'avatar_url': status['avatar_url'],
            'statuses': <dynamic>[],
          },
        );
        (grouped[id]!['statuses'] as List).add(status);
      }
      if (mounted) setState(() => _people = grouped.values.toList());
    } catch (_) {
      // Keep Chats available if the status feed is temporarily unreachable.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createStatus() async {
    await widget.onAddStatus();
    if (mounted) await _load();
  }

  void _openPerson(Map<String, dynamic> person) {
    final statuses = List<dynamic>.from(person['statuses'] as List? ?? []);
    if (statuses.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StoryReelsViewer(stories: statuses, initialIndex: 0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Expanded(
            child: Text(
              'Statuses from people',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (_loading)
            const SizedBox(
              width: 13,
              height: 13,
              child: CircularProgressIndicator(
                strokeWidth: 1.6,
                color: Colors.white70,
              ),
            ),
          IconButton(
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            padding: EdgeInsets.zero,
            tooltip: 'Show or hide statuses',
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: Icon(
              _expanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
        ],
      ),
      AnimatedSize(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeInOutCubic,
        alignment: Alignment.topCenter,
        child: _expanded
            ? SizedBox(
                height: 91,
                child: ListView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  children: [
                    _bubble(
                      name: 'Add Status',
                      isAdd: true,
                      onTap: _createStatus,
                    ),
                    ..._people.map(
                      (person) => _bubble(
                        name: (person['full_name'] ?? 'MTAA user')
                            .toString()
                            .split(' ')
                            .first,
                        avatar: person['avatar_url']?.toString(),
                        statusCount:
                            (person['statuses'] as List? ?? const []).length,
                        hasUnseen: (person['statuses'] as List? ?? const [])
                            .any((item) {
                              final status = item as Map;
                              final viewed =
                                  status['viewed'] == true ||
                                  status['is_viewed'] == true ||
                                  status['seen'] == true ||
                                  status['viewed_by_me'] == true;
                              return !viewed;
                            }),
                        onTap: () => _openPerson(person),
                      ),
                    ),
                  ],
                ),
              )
            : const SizedBox(width: double.infinity, height: 0),
      ),
    ],
  );

  Widget _bubble({
    required String name,
    String? avatar,
    bool isAdd = false,
    int statusCount = 0,
    bool hasUnseen = false,
    required VoidCallback onTap,
  }) => SizedBox(
    width: 70,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          CustomPaint(
            size: const Size(65, 65),
            painter: isAdd || statusCount == 0
                ? null
                : _StatusSegmentsPainter(
                    count: statusCount,
                    color: hasUnseen ? const Color(0xFF38BDF8) : Colors.white70,
                  ),
            child: Container(
              width: 59,
              height: 59,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .12),
              ),
              child: ClipOval(
                child: isAdd
                    ? const Center(
                        child: Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 27,
                        ),
                      )
                    : avatar != null && avatar.isNotEmpty
                    ? Image(
                        image: MtaaCachedImageProvider(Api.absolute(avatar)),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.person_rounded, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _StatusSegmentsPainter extends CustomPainter {
  final int count;
  final Color color;
  const _StatusSegmentsPainter({required this.count, required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    if (count <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.8
      ..strokeCap = StrokeCap.round;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2.8;
    final gap = count == 1
        ? 0.0
        : (count <= 4 ? 0.20 : (count <= 8 ? 0.14 : 0.10));
    final sweep = (6.283185307179586 / count) - gap;
    for (var i = 0; i < count; i++) {
      final start =
          -1.5707963267948966 + i * 6.283185307179586 / count + gap / 2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StatusSegmentsPainter oldDelegate) =>
      oldDelegate.count != count || oldDelegate.color != color;
}

class AudioMessageTile extends StatefulWidget {
  final String url, label;
  const AudioMessageTile({super.key, required this.url, required this.label});
  @override
  State<AudioMessageTile> createState() => _AudioMessageTileState();
}

class _AudioMessageTileState extends State<AudioMessageTile> {
  final AudioPlayer player = AudioPlayer();
  bool playing = false;
  StreamSubscription<PlayerState>? subscription;
  @override
  void initState() {
    super.initState();
    subscription = player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => playing = s == PlayerState.playing);
    });
  }

  String stamp(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> toggle() async {
    if (playing) {
      await player.pause();
    } else {
      await player.play(UrlSource(widget.url));
    }
  }

  @override
  void dispose() {
    subscription?.cancel();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 238,
    child: Row(
      children: [
        IconButton.filled(
          onPressed: toggle,
          style: IconButton.styleFrom(
            backgroundColor: purple,
            foregroundColor: Colors.white,
          ),
          icon: MtaaIcon(
            playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              StreamBuilder<Duration>(
                stream: player.onDurationChanged,
                builder: (context, durationSnapshot) {
                  final duration = durationSnapshot.data ?? Duration.zero;
                  return StreamBuilder<Duration>(
                    stream: player.onPositionChanged,
                    builder: (context, positionSnapshot) {
                      final position = positionSnapshot.data ?? Duration.zero;
                      final max = duration.inMilliseconds.toDouble();
                      final value = max <= 0
                          ? 0.0
                          : position.inMilliseconds
                                .clamp(0, duration.inMilliseconds)
                                .toDouble();
                      return Column(
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 3,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 5,
                              ),
                              overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 10,
                              ),
                            ),
                            child: Slider(
                              min: 0,
                              max: max <= 0 ? 1 : max,
                              value: max <= 0 ? 0 : value,
                              onChanged: max <= 0
                                  ? null
                                  : (v) => player.seek(
                                      Duration(milliseconds: v.round()),
                                    ),
                              activeColor: purple,
                              inactiveColor: const Color(0xFFD8E7E3),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                stamp(position),
                                style: TextStyle(fontSize: 10, color: mutedInk),
                              ),
                              Text(
                                stamp(duration),
                                style: TextStyle(fontSize: 10, color: mutedInk),
                              ),
                            ],
                          ),
                        ],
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
  );
}

class CallPage extends StatefulWidget {
  final int peerId;
  final String peerName, mediaType;
  final bool incoming;
  final String? callId;
  const CallPage({
    super.key,
    required this.peerId,
    required this.peerName,
    required this.mediaType,
    this.incoming = false,
    this.callId,
  });
  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  io.Socket? socket;
  RTCPeerConnection? peer;
  MediaStream? localStream;
  final localRenderer = RTCVideoRenderer();
  final remoteRenderer = RTCVideoRenderer();
  final List<dynamic> pendingSignals = [];
  final List<RTCIceCandidate> pendingCandidates = [];
  String? activeCallId;
  String status = 'Connecting...';
  bool micEnabled = true,
      cameraEnabled = true,
      speakerEnabled = true,
      starting = false,
      ended = false;
  bool localIsMain = false, cameraPreparing = false;
  bool get video => widget.mediaType == 'video';

  Future<void> _prepareLocalMedia() async {
    if (!video || localStream != null || cameraPreparing || ended) return;
    cameraPreparing = true;
    try {
      localStream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': {'facingMode': 'user', 'width': 640, 'height': 480},
      });
      if (!mounted || ended) return;
      localRenderer.srcObject = localStream;
      setState(() => status = 'Camera ready · Calling...');
    } catch (e) {
      if (mounted) {
        setState(() => status = 'Camera unavailable: ${e.toString()}');
      }
    } finally {
      cameraPreparing = false;
    }
  }

  @override
  void initState() {
    super.initState();
    activeCallId = widget.callId;
    _connect();
  }

  Future<void> _connect() async {
    await localRenderer.initialize();
    await remoteRenderer.initialize();
    socket = io.io(
      Api.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': Api.token})
          .build(),
    );
    socket!.onConnect((_) async {
      if (widget.incoming) {
        setState(() => status = 'Connecting call...');
        _startPeer(false);
      } else {
        if (video) await _prepareLocalMedia();
        socket!.emit('call:invite', {
          'to': widget.peerId,
          'mediaType': widget.mediaType,
        });
        setState(
          () => status = video ? 'Starting camera · Calling...' : 'Calling...',
        );
      }
    });
    socket!.on('call:ringing', (d) {
      if (mounted && d is Map) {
        setState(() {
          activeCallId = d['callId'].toString();
          status = 'Ringing...';
        });
      }
    });
    socket!.on('call:accepted', (d) {
      if (!widget.incoming &&
          d is Map &&
          d['callId'].toString() == activeCallId) {
        _startPeer(true);
      }
    });
    socket!.on('call:signal', (d) {
      if (d is Map && d['callId'].toString() == activeCallId) {
        _handleSignal(d['signal']);
      }
    });
    socket!.on('call:ended', (d) {
      if (d is Map && d['callId'].toString() == activeCallId) _remoteEnded();
    });
    socket!.on('call:error', (d) {
      if (mounted) {
        setState(
          () => status = d is Map
              ? (d['message'] ?? 'Call failed').toString()
              : 'Call failed',
        );
      }
    });
    socket!.connect();
  }

  Future<void> _startPeer(bool makeOffer) async {
    if (starting || peer != null || ended) return;
    starting = true;
    try {
      setState(() => status = 'Preparing ${video ? 'video' : 'voice'} call...');
      localStream ??= await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': video
            ? {'facingMode': 'user', 'width': 640, 'height': 480}
            : false,
      });
      final pc = await createPeerConnection({
        'iceServers': [
          {'urls': 'stun:stun.l.google.com:19302'},
        ],
        'sdpSemantics': 'unified-plan',
      });
      peer = pc;
      for (final track in localStream!.getTracks()) {
        await pc.addTrack(track, localStream!);
      }
      pc.onIceCandidate = (candidate) {
        if (candidate.candidate != null && activeCallId != null) {
          socket?.emit('call:signal', {
            'callId': activeCallId,
            'signal': {
              'candidate': candidate.candidate,
              'sdpMid': candidate.sdpMid,
              'sdpMLineIndex': candidate.sdpMLineIndex,
            },
          });
        }
      };
      pc.onTrack = (event) {
        if (event.streams.isNotEmpty && mounted) {
          setState(() {
            remoteRenderer.srcObject = event.streams.first;
            status = 'Connected';
          });
        }
      };
      pc.onConnectionState = (state) {
        if (mounted) {
          setState(
            () => status =
                state == RTCPeerConnectionState.RTCPeerConnectionStateConnected
                ? 'Connected'
                : state.toString().split('.').last,
          );
        }
      };
      if (mounted) {
        setState(() {
          localRenderer.srcObject = localStream;
          status = 'Waiting for the other person...';
        });
      }
      if (makeOffer) {
        final offer = await pc.createOffer();
        await pc.setLocalDescription(offer);
        socket?.emit('call:signal', {
          'callId': activeCallId,
          'signal': {'type': offer.type, 'sdp': offer.sdp},
        });
      }
      final queued = List<dynamic>.from(pendingSignals);
      pendingSignals.clear();
      for (final signal in queued) {
        await _handleSignal(signal);
      }
    } catch (e) {
      if (mounted) {
        setState(() => status = 'Call setup failed: ${e.toString()}');
      }
    } finally {
      starting = false;
    }
  }

  Future<void> _handleSignal(dynamic signal) async {
    if (signal is! Map || ended) return;
    if (peer == null) {
      pendingSignals.add(signal);
      if (widget.incoming) await _startPeer(false);
      return;
    }
    try {
      if (signal['type'] == 'offer') {
        await peer!.setRemoteDescription(
          RTCSessionDescription(signal['sdp']?.toString(), 'offer'),
        );
        await _flushCandidates();
        final answer = await peer!.createAnswer();
        await peer!.setLocalDescription(answer);
        socket?.emit('call:signal', {
          'callId': activeCallId,
          'signal': {'type': answer.type, 'sdp': answer.sdp},
        });
      } else if (signal['type'] == 'answer') {
        await peer!.setRemoteDescription(
          RTCSessionDescription(signal['sdp']?.toString(), 'answer'),
        );
        await _flushCandidates();
      } else if (signal['candidate'] != null) {
        final candidate = RTCIceCandidate(
          signal['candidate'].toString(),
          signal['sdpMid']?.toString(),
          (signal['sdpMLineIndex'] as num?)?.toInt(),
        );
        final remote = await peer!.getRemoteDescription();
        if (remote == null) {
          pendingCandidates.add(candidate);
        } else {
          await peer!.addCandidate(candidate);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => status = 'Call connection issue: ${e.toString()}');
      }
    }
  }

  Future<void> _flushCandidates() async {
    if (peer == null) return;
    final queued = List<RTCIceCandidate>.from(pendingCandidates);
    pendingCandidates.clear();
    for (final candidate in queued) {
      await peer!.addCandidate(candidate);
    }
  }

  Future<void> toggleMic() async {
    final next = !micEnabled;
    for (final track in localStream?.getAudioTracks() ?? <MediaStreamTrack>[]) {
      track.enabled = next;
    }
    if (mounted) setState(() => micEnabled = next);
  }

  Future<void> switchCamera() async {
    final tracks = localStream?.getVideoTracks() ?? <MediaStreamTrack>[];
    if (tracks.isEmpty) return;
    try {
      await Helper.switchCamera(tracks.first);
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera switch unavailable: $e')),
        );
      }
    }
  }

  Future<void> toggleCamera() async {
    final next = !cameraEnabled;
    for (final track in localStream?.getVideoTracks() ?? <MediaStreamTrack>[]) {
      track.enabled = next;
    }
    if (mounted) setState(() => cameraEnabled = next);
  }

  Future<void> toggleSpeaker() async {
    final next = !speakerEnabled;
    await Helper.setSpeakerphoneOn(next);
    if (mounted) setState(() => speakerEnabled = next);
  }

  Future<void> _cleanup() async {
    ended = true;
    try {
      for (final t in localStream?.getTracks() ?? <MediaStreamTrack>[]) {
        await t.stop();
      }
      await localStream?.dispose();
      await peer?.close();
      await peer?.dispose();
    } catch (_) {}
    localRenderer.srcObject = null;
    remoteRenderer.srcObject = null;
    await localRenderer.dispose();
    await remoteRenderer.dispose();
    socket?.dispose();
  }

  Future<void> _remoteEnded() async {
    if (ended) return;
    if (mounted) setState(() => status = 'Call ended');
    await _cleanup();
    if (mounted && Navigator.canPop(context)) Navigator.pop(context);
  }

  Future<void> hangUp() async {
    if (!ended && activeCallId != null) {
      socket?.emit('call:end', {'callId': activeCallId});
    }
    await _cleanup();
    if (mounted && Navigator.canPop(context)) Navigator.pop(context);
  }

  @override
  void dispose() {
    if (!ended && activeCallId != null) {
      socket?.emit('call:end', {'callId': activeCallId});
    }
    _cleanup();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF080D12),
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.peerName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: mtaaFontFamily.value == 'MtaaSans'
                  ? 'MtaaSans'
                  : mtaaFontFamily.value,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            status,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: mtaaFontFamily.value == 'MtaaSans'
                  ? 'MtaaSans'
                  : mtaaFontFamily.value,
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    ),
    body: Stack(
      children: [
        if (video)
          Positioned.fill(
            child: GestureDetector(
              onTap: () => setState(() => localIsMain = !localIsMain),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: (localIsMain || remoteRenderer.srcObject == null)
                    ? RTCVideoView(
                        localRenderer,
                        key: const ValueKey('self-main'),
                        mirror: true,
                        objectFit:
                            RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      )
                    : RTCVideoView(
                        remoteRenderer,
                        key: const ValueKey('remote-main'),
                        objectFit:
                            RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      ),
              ),
            ),
          )
        else
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 54,
                  backgroundColor: purple,
                  child: Text(
                    widget.peerName.isEmpty
                        ? '?'
                        : widget.peerName[0].toUpperCase(),
                    style: TextStyle(
                      fontFamily: mtaaFontFamily.value == 'MtaaSans'
                          ? 'MtaaSans'
                          : mtaaFontFamily.value,
                      fontSize: 42,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  widget.peerName,
                  style: TextStyle(
                    fontFamily: mtaaFontFamily.value == 'MtaaSans'
                        ? 'MtaaSans'
                        : mtaaFontFamily.value,
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  status,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: mtaaFontFamily.value == 'MtaaSans'
                        ? 'MtaaSans'
                        : mtaaFontFamily.value,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        if (video)
          Positioned(
            right: 16,
            top: 16,
            width: 112,
            height: 160,
            child: GestureDetector(
              onTap: () => setState(() => localIsMain = !localIsMain),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white70, width: 1.5),
                  boxShadow: const [
                    BoxShadow(color: Colors.black45, blurRadius: 12),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: (localIsMain && remoteRenderer.srcObject != null)
                    ? RTCVideoView(
                        remoteRenderer,
                        objectFit:
                            RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      )
                    : RTCVideoView(
                        localRenderer,
                        mirror: true,
                        objectFit:
                            RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      ),
              ),
            ),
          ),
        Positioned(
          bottom: 28,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FloatingActionButton.small(
                heroTag: 'mic',
                backgroundColor: micEnabled ? Colors.white24 : Colors.red,
                onPressed: toggleMic,
                child: MtaaIcon(
                  micEnabled ? Icons.mic : Icons.mic_off,
                  color: Colors.white,
                ),
              ),
              if (video) ...[
                FloatingActionButton.small(
                  heroTag: 'flip-camera',
                  backgroundColor: Colors.white24,
                  onPressed: switchCamera,
                  child: const MtaaIcon(
                    Icons.flip_camera_android,
                    color: Colors.white,
                  ),
                ),
                FloatingActionButton.small(
                  heroTag: 'camera',
                  backgroundColor: cameraEnabled ? Colors.white24 : Colors.red,
                  onPressed: toggleCamera,
                  child: MtaaIcon(
                    cameraEnabled ? Icons.videocam : Icons.videocam_off,
                    color: Colors.white,
                  ),
                ),
              ],
              FloatingActionButton.small(
                heroTag: 'speaker',
                backgroundColor: Colors.white24,
                onPressed: toggleSpeaker,
                child: MtaaIcon(
                  speakerEnabled ? Icons.volume_up : Icons.hearing,
                  color: Colors.white,
                ),
              ),
              FloatingActionButton(
                heroTag: 'hangup',
                backgroundColor: Colors.red,
                onPressed: hangUp,
                child: const MtaaIcon(Icons.call_end, color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class CallsPage extends StatefulWidget {
  const CallsPage({super.key});
  @override
  State<CallsPage> createState() => _CallsPageState();
}

class _CallsPageState extends State<CallsPage> {
  List<dynamic> calls = [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await Api.get('/api/calls');
      if (mounted)
        setState(() => calls = List<dynamic>.from(r['calls'] as List));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => loading
      ? const Center(child: CircularProgressIndicator())
      : calls.isEmpty
      ? const Center(
          child: Text('Your voice and video call history will appear here.'),
        )
      : RefreshIndicator(
          onRefresh: load,
          child: ListView.builder(
            itemCount: calls.length,
            itemBuilder: (context, i) {
              final c = Map<String, dynamic>.from(calls[i] as Map);
              final video = c['media_type'] == 'video';
              final missed = c['status'] == 'missed';
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: brandMint,
                  child: MtaaIcon(
                    video ? Icons.videocam_outlined : Icons.call_outlined,
                    color: missed ? Colors.red : purple,
                  ),
                ),
                title: Text(c['contact_name']?.toString() ?? 'MTAA contact'),
                subtitle: Text('${c['status']} | ${c['started_at']}'),
                trailing: MtaaIcon(
                  missed ? Icons.call_missed_outgoing : Icons.call_made,
                  color: missed ? Colors.red : Colors.green,
                ),
              );
            },
          ),
        );
}

class StoriesPage extends StatefulWidget {
  const StoriesPage({super.key});
  @override
  State<StoriesPage> createState() => _StoriesPageState();
}

class _StoriesPageState extends State<StoriesPage> {
  List<dynamic> stories = [];
  bool loading = true, posting = false, reelsLoading = false;
  String feed = 'following';
  io.Socket? socket;
  @override
  void initState() {
    super.initState();
    load();
    socket = io.io(
      Api.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': Api.token})
          .build(),
    );
    socket!.on('story:new', (_) => load());
    socket!.connect();
  }

  @override
  void dispose() {
    socket?.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final response = await Api.get('/api/reels?limit=60');
      final fresh = List<dynamic>.from(response['reels'] ?? []);
      if (mounted) setState(() => stories = fresh);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<Map<String, dynamic>?> chooseAudience() async {
    List<dynamic> contacts = [];
    String? contactsError;
    try {
      final raw = await native.invokeListMethod<dynamic>('getContacts') ?? [];
      final phones = <String>{};
      for (final item in raw) {
        final entry = Map<String, String>.from(item as Map);
        final phone = normalizePhone(entry['phone'] ?? '');
        if (phone.isNotEmpty) phones.add(phone);
      }
      if (phones.isNotEmpty) {
        await Api.post('/api/contacts/match', {'phones': phones.toList()});
      }
      final result = await Api.get('/api/story-audience');
      contacts = result['contacts'] as List? ?? [];
      if (contacts.isEmpty) contactsError = 'No MTAA users were found in your saved phone contacts. Sync contacts or save an MTAA user first.';
    } catch (e) {
      contactsError = e.toString().replaceFirst('Exception: ', '');
    }
    String privacy = 'contacts';
    try {
      final saved = await Api.get('/api/privacy');
      privacy = (saved['settings']?['status_visibility'] ?? 'contacts')
          .toString();
    } catch (_) {}
    final selected = <int>{};
    if (!mounted) return null;
    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          backgroundColor: panel,
          title: Text('Who can see this status?', style: TextStyle(color: ink)),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    value: 'contacts',
                    groupValue: privacy,
                    onChanged: (v) => refresh(() => privacy = v!),
                    title: Text('My contacts', style: TextStyle(color: ink)),
                    subtitle: Text(
                      'People saved in your MTAA contacts',
                      style: TextStyle(color: mutedInk),
                    ),
                  ),
                  RadioListTile<String>(
                    value: 'public',
                    groupValue: privacy,
                    onChanged: (v) => refresh(() => privacy = v!),
                    title: Text('Public', style: TextStyle(color: ink)),
                    subtitle: Text(
                      'Anyone on MTAA can discover it',
                      style: TextStyle(color: mutedInk),
                    ),
                  ),
                  RadioListTile<String>(
                    value: 'selected',
                    groupValue: privacy,
                    onChanged: (v) => refresh(() => privacy = v!),
                    title: Text(
                      'Only share with...',
                      style: TextStyle(color: ink),
                    ),
                  ),
                  RadioListTile<String>(
                    value: 'contacts_except',
                    groupValue: privacy,
                    onChanged: (v) => refresh(() => privacy = v!),
                    title: Text(
                      'My contacts except...',
                      style: TextStyle(color: ink),
                    ),
                  ),
                  if (privacy == 'selected' ||
                      privacy == 'contacts_except') ...[
                    Divider(color: mutedInk),
                    if (contacts.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          contactsError ?? 'No matched contacts found. Sync your phone contacts first.',
                          style: TextStyle(color: mutedInk),
                        ),
                      ),
                    for (final person in contacts)
                      CheckboxListTile(
                        dense: true,
                        value: selected.contains((person['id'] as num).toInt()),
                        onChanged: (v) => refresh(() {
                          final id = (person['id'] as num).toInt();
                          if (v == true) {
                            selected.add(id);
                          } else {
                            selected.remove(id);
                          }
                        }),
                        title: Text(
                          person['full_name'].toString(),
                          style: TextStyle(color: ink),
                        ),
                      ),
                  ],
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
              onPressed: () {
                if ((privacy == 'selected' || privacy == 'contacts_except') &&
                    selected.isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Select at least one contact.'),
                    ),
                  );
                  return;
                }
                Navigator.pop(ctx, {
                  'privacy': privacy,
                  'audienceIds': selected.toList(),
                });
              },
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> addMediaStatus() async {
    final selection = await MtaaStatusMediaPicker.show(context);
    if (selection == null || !mounted) return;
    final audience = await chooseAudience();
    if (audience == null || !mounted) return;
    if (selection.text != null) {
      setState(() => posting = true);
      try {
        await Api.post('/api/stories', {
          'mediaUrl': '',
          'mediaType': 'text',
          'caption': selection.text!,
          'backgroundColor': selection.backgroundColor,
          ...audience,
        });
        await load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceFirst('Exception: ', '')),
            ),
          );
        }
      } finally {
        if (mounted) setState(() => posting = false);
      }
      return;
    }
    final picked = selection.file!;
    final caption = TextEditingController();
    final isVideo =
        picked.path.toLowerCase().endsWith('.mp4') ||
        picked.path.toLowerCase().endsWith('.mov');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Preview your status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: isVideo
                  ? Container(
                      height: 160,
                      color: panelSoft,
                      child: const MtaaIcon(Icons.play_circle_fill, size: 56),
                    )
                  : Image.file(
                      File(picked.path),
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: caption,
              maxLength: 500,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Write a caption (optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Share status'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      caption.dispose();
      return;
    }
    setState(() => posting = true);
    try {
      final file = await Api.uploadFile(picked.path);
      final mime = file['mimeType'].toString();
      final type = mime.startsWith('video/') ? 'video' : 'image';
      await Api.post('/api/stories', {
        'mediaUrl': file['url'],
        'mediaType': type,
        'caption': caption.text.trim(),
        ...audience,
      });
      await load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      caption.dispose();
      if (mounted) setState(() => posting = false);
    }
  }

  Future<void> addSocialLink() async {
    final link = TextEditingController();
    final caption = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Share a YouTube or TikTok video'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: link,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Video link',
                hintText: 'Paste YouTube or TikTok URL',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: caption,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Caption (optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Share link'),
          ),
        ],
      ),
    );
    if (ok != true) {
      link.dispose();
      caption.dispose();
      return;
    }
    final u = Uri.tryParse(link.text.trim());
    final host = u?.host.toLowerCase() ?? '';
    final type =
        (host == 'youtube.com' ||
            host == 'www.youtube.com' ||
            host == 'youtu.be')
        ? 'youtube'
        : (host == 'tiktok.com' ||
              host == 'www.tiktok.com' ||
              host == 'vm.tiktok.com')
        ? 'tiktok'
        : '';
    if (type.isEmpty || u?.hasScheme != true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Paste a valid YouTube or TikTok video link.'),
        ),
      );
      link.dispose();
      caption.dispose();
      return;
    }
    final audience = await chooseAudience();
    if (audience == null || !mounted) {
      link.dispose();
      caption.dispose();
      return;
    }
    setState(() => posting = true);
    try {
      await Api.post('/api/stories', {
        'mediaUrl': '',
        'mediaType': type,
        'externalUrl': u.toString(),
        'caption': caption.text.trim(),
        ...audience,
      });
      await load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      link.dispose();
      caption.dispose();
      if (mounted) setState(() => posting = false);
    }
  }

  Future<void> openComments(dynamic story) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StoryCommentsSheet(storyId: (story['id'] as num).toInt()),
    );
    await load();
  }

  Future<void> react(dynamic story) async {
    try {
      await Api.post('/api/stories/${story['id']}/like', {'reaction': 'heart'});
      await load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> toggleFollow(dynamic story) async {
    final id = story['user_id'];
    final following = story['followed'] == true || story['followed'] == 1;
    try {
      if (following) {
        await Api.request('DELETE', '/api/users/$id/follow');
      } else {
        await Api.post('/api/users/$id/follow', {});
      }
      await load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              following ? 'Unfollowed account.' : 'Following account.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> reshare(dynamic story) async {
    final caption = TextEditingController();
    final addCaption = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reshare status'),
        content: TextField(
          controller: caption,
          maxLength: 500,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Add your own caption (optional)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (addCaption != true || !mounted) {
      caption.dispose();
      return;
    }
    final audience = await chooseAudience();
    if (audience == null || !mounted) {
      caption.dispose();
      return;
    }
    try {
      await Api.post('/api/stories/${story['id']}/reshare', {
        ...audience,
        'caption': caption.text.trim(),
      });
      await load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status reshared with your caption.')),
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

  Future<void> createReel() async {
    final selected = await ReelGalleryPicker.show(context);
    if (selected == null || !mounted) return;
    final posted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ReelComposerPage(initialMedia: selected),
      ),
    );
    if (posted == true && mounted) await openReelsFeed();
  }

  Future<void> openReelsFeed() async {
    if (reelsLoading) return;
    setState(() => reelsLoading = true);
    Future<List<dynamic>> loadMore(List<dynamic> current) async {
      if (current.isEmpty) return [];
      final last = current.last as Map;
      final page = await Api.get(
        '/api/reels?limit=30&before=' + last['id'].toString(),
      );
      return List<dynamic>.from(page['reels'] ?? []);
    }

    try {
      final response = await Api.get('/api/reels?limit=30');
      final items = List<dynamic>.from(response['reels'] ?? []);
      if (!mounted) return;
      if (items.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No Reels are available yet. Be the first to create one.',
            ),
          ),
        );
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TikTokReelsViewer(
            reels: items,
            initialIndex: 0,
            loadMore: loadMore,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => reelsLoading = false);
    }
  }

  void openStatus(int index) {
    if (index < 0 || index >= stories.length) return;
    final statuses = stories.where((item) {
      final m = Map<String, dynamic>.from(item as Map);
      return m['is_reel'] != true && m['is_reel']?.toString() != '1';
    }).toList();
    final selectedId = (stories[index] as Map)['id'].toString();
    final selectedIndex = statuses.indexWhere(
      (item) => (item as Map)['id'].toString() == selectedId,
    );
    if (selectedIndex < 0) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            StoryReelsViewer(stories: statuses, initialIndex: selectedIndex),
      ),
    );
  }

  List<Map<String, dynamic>> get peopleWithStories {
    final grouped = <String, Map<String, dynamic>>{};
    for (var i = 0; i < stories.length; i++) {
      final story = Map<String, dynamic>.from(stories[i] as Map);
      final key = story['user_id'].toString();
      if (!grouped.containsKey(key)) {
        grouped[key] = {'story': story, 'index': i, 'items': <dynamic>[]};
      }
      (grouped[key]!['items'] as List).add(story);
    }
    return grouped.values.toList();
  }

  void openReelAt(int index) {
    if (index < 0 || index >= stories.length) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TikTokReelsViewer(
          reels: stories,
          initialIndex: index,
          loadMore: (current) async {
            if (current.isEmpty) return <dynamic>[];
            final last = current.last as Map;
            final response = await Api.get(
              '/api/reels?limit=30&before=${last['id']}',
            );
            return List<dynamic>.from(response['reels'] ?? []);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reels',
                    style: TextStyle(
                      color: ink,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Discover short videos from your community.',
                    style: TextStyle(color: mutedInk, fontSize: 12),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: posting ? null : createReel,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Reel'),
              style: FilledButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : stories.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.video_library_outlined,
                        size: 54,
                        color: mutedInk,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No Reels yet',
                        style: TextStyle(
                          color: ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Be the first to share a Reel with your community.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: mutedInk),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: createReel,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add Reel'),
                      ),
                    ],
                  ),
                ),
              )
            : RefreshIndicator(
                onRefresh: load,
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 2, 12, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 7,
                    mainAxisSpacing: 7,
                    childAspectRatio: .68,
                  ),
                  itemCount: stories.length,
                  itemBuilder: (context, index) {
                    final reel = Map<String, dynamic>.from(
                      stories[index] as Map,
                    );
                    final media = (reel['media_url'] ?? '').toString();
                    final caption = (reel['caption'] ?? '').toString();
                    return InkWell(
                      borderRadius: BorderRadius.circular(13),
                      onTap: () => openReelAt(index),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Container(color: panelSoft),
                            if (media.isNotEmpty)
                              (reel['media_type']?.toString() == 'video'
                                  ? ReelVideoThumbnail(url: media)
                                  : Image(
                                      image: MtaaCachedImageProvider(
                                        Api.absolute(media),
                                      ),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Center(
                                        child: Icon(
                                          Icons.play_circle_fill_rounded,
                                          color: purple,
                                          size: 38,
                                        ),
                                      ),
                                    )),
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Color(0xAA000000),
                                  ],
                                ),
                              ),
                            ),
                            const Positioned(
                              right: 6,
                              top: 6,
                              child: Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 21,
                              ),
                            ),
                            Positioned(
                              left: 6,
                              right: 6,
                              bottom: 7,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (reel['full_name'] ?? 'MTAA creator')
                                        .toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (caption.isNotEmpty)
                                    Text(
                                      caption,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    ],
  );
}

class MtaaStorageMediaPage extends StatelessWidget {
  const MtaaStorageMediaPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvas,
    appBar: AppBar(
      title: const Text('Media & storage'),
      backgroundColor: canvas,
      foregroundColor: ink,
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.cloud_done_rounded, color: purple, size: 32),
              const SizedBox(height: 14),
              Text(
                'Always up to date',
                style: TextStyle(
                  color: ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Photos, videos, Reels and conversations load directly from Mtaa. Media is not stored for offline viewing, so you always see the latest version from the server.',
                style: TextStyle(color: mutedInk, height: 1.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class PublicProfilePage extends StatefulWidget {
  final int userId;
  const PublicProfilePage({super.key, required this.userId});
  @override
  State<PublicProfilePage> createState() => _PublicProfilePageState();
}

class _PublicProfilePageState extends State<PublicProfilePage> {
  Map<String, dynamic> account = {};
  List<dynamic> reels = [];
  int followers = 0, following = 0;
  bool isFollowing = false, loading = true, busy = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final results = await Future.wait([
        Api.get('/api/users/${widget.userId}/social'),
        Api.get('/api/users/${widget.userId}/reels?limit=30'),
      ]);
      final social = results[0];
      if (!mounted) return;
      setState(() {
        account = Map<String, dynamic>.from(social['account'] as Map);
        followers = (social['followers'] as num?)?.toInt() ?? 0;
        following = (social['following'] as num?)?.toInt() ?? 0;
        isFollowing =
            social['isFollowing'] == true || social['isFollowing'] == 1;
        reels = List<dynamic>.from(results[1]['reels'] ?? []);
        loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> toggleFollow() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (isFollowing) {
        await Api.request('DELETE', '/api/users/${widget.userId}/follow');
      } else {
        await Api.post('/api/users/${widget.userId}/follow', {});
      }
      await load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void openPeople(String list) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SocialPeoplePage(userId: widget.userId, list: list),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = (account['full_name'] ?? 'MTAA member').toString();
    final avatar = (account['avatar_url'] ?? '').toString();
    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        title: const SizedBox.shrink(),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: load,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 48,
                            backgroundColor: panelSoft,
                            backgroundImage: avatar.isEmpty
                                ? null
                                : MtaaCachedImageProvider(Api.absolute(avatar)),
                            child: avatar.isEmpty
                                ? MtaaIcon(
                                    Icons.person,
                                    size: 48,
                                    color: mutedInk,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            name,
                            style: TextStyle(
                              color: ink,
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if ((account['username'] ?? '').toString().isNotEmpty)
                            Text(
                              '@${account['username']}',
                              style: TextStyle(color: mutedInk),
                            ),
                          if ((account['about'] ?? '')
                              .toString()
                              .isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              account['about'].toString(),
                              textAlign: TextAlign.center,
                              style: TextStyle(color: ink),
                            ),
                          ],
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _profileCount('Reels', reels.length, null),
                              const SizedBox(width: 28),
                              _profileCount(
                                'Followers',
                                followers,
                                () => openPeople('followers'),
                              ),
                              const SizedBox(width: 28),
                              _profileCount(
                                'Following',
                                following,
                                () => openPeople('following'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (widget.userId.toString() !=
                              Api.me?['id']?.toString())
                            SizedBox(
                              width: 220,
                              child: FilledButton(
                                onPressed: busy ? null : toggleFollow,
                                child: busy
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        isFollowing ? 'Following' : 'Follow',
                                      ),
                              ),
                            ),
                          const SizedBox(height: 22),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Reels',
                              style: TextStyle(
                                color: ink,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (reels.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'No Reels shared yet.',
                          style: TextStyle(color: mutedInk),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 7,
                              mainAxisSpacing: 7,
                              childAspectRatio: .72,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final reel = Map<String, dynamic>.from(
                            reels[index] as Map,
                          );
                          final caption = (reel['caption'] ?? '').toString();
                          return InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StoryReelsViewer(
                                  stories: reels,
                                  initialIndex: index,
                                ),
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Container(
                                    color: panelSoft,
                                    child: MtaaIcon(
                                      Icons.play_circle_fill_rounded,
                                      size: 38,
                                      color: purple,
                                    ),
                                  ),
                                  if (caption.isNotEmpty)
                                    Positioned(
                                      left: 6,
                                      right: 6,
                                      bottom: 6,
                                      child: Text(
                                        caption,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          shadows: [
                                            Shadow(
                                              blurRadius: 4,
                                              color: Colors.black,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  const Positioned(
                                    right: 6,
                                    top: 6,
                                    child: MtaaIcon(
                                      Icons.play_arrow_rounded,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }, childCount: reels.length),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _profileCount(String label, int value, VoidCallback? onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              color: ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(label, style: TextStyle(color: mutedInk, fontSize: 12)),
        ],
      ),
    ),
  );
}

class SocialPeoplePage extends StatefulWidget {
  final int userId;
  final String list;
  const SocialPeoplePage({super.key, required this.userId, required this.list});
  @override
  State<SocialPeoplePage> createState() => _SocialPeoplePageState();
}

class _SocialPeoplePageState extends State<SocialPeoplePage> {
  List<dynamic> people = [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await Api.get(
        '/api/users/${widget.userId}/social?list=${widget.list}&limit=50&offset=0',
      );
      if (mounted) {
        setState(() {
          people = List<dynamic>.from(r['people'] ?? []);
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvas,
    appBar: AppBar(
      backgroundColor: canvas,
      foregroundColor: ink,
      elevation: 0,
      title: Text(widget.list == 'followers' ? 'Followers' : 'Following'),
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : people.isEmpty
        ? Center(
            child: Text(
              'No ${widget.list} yet.',
              style: TextStyle(color: mutedInk),
            ),
          )
        : ListView.separated(
            itemCount: people.length,
            separatorBuilder: (_, _) =>
                Divider(height: 1, color: mutedInk.withValues(alpha: .12)),
            itemBuilder: (context, index) {
              final person = Map<String, dynamic>.from(people[index] as Map);
              final avatar = (person['avatar_url'] ?? '').toString();
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: panelSoft,
                  backgroundImage: avatar.isEmpty
                      ? null
                      : MtaaCachedImageProvider(Api.absolute(avatar)),
                  child: avatar.isEmpty
                      ? MtaaIcon(Icons.person, color: mutedInk)
                      : null,
                ),
                title: Text(
                  person['full_name'].toString(),
                  style: TextStyle(color: ink, fontWeight: FontWeight.w700),
                ),
                subtitle: (person['username'] ?? '').toString().isEmpty
                    ? null
                    : Text('@${person['username']}'),
                trailing: const MtaaIcon(Icons.chevron_right_rounded),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PublicProfilePage(
                      userId: (person['id'] as num).toInt(),
                    ),
                  ),
                ),
              );
            },
          ),
  );
}

class StoryCommentsSheet extends StatefulWidget {
  final int storyId;
  final VoidCallback? onCommentAdded;
  const StoryCommentsSheet({
    super.key,
    required this.storyId,
    this.onCommentAdded,
  });
  @override
  State<StoryCommentsSheet> createState() => _StoryCommentsSheetState();
}

class _StoryCommentsSheetState extends State<StoryCommentsSheet> {
  final controller = TextEditingController();
  List<dynamic> comments = [];
  int? replyingTo;
  bool loading = true, sending = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String? get replyingToName {
    if (replyingTo == null) return null;
    for (final entry in comments) {
      final comment = entry as Map;
      if (comment['id']?.toString() == replyingTo.toString()) {
        return comment['full_name']?.toString() ?? 'comment';
      }
    }
    return 'comment';
  }

  Future<void> load() async {
    try {
      final r = await Api.get('/api/stories/${widget.storyId}/comments');
      if (mounted) {
        setState(() {
          comments = List<dynamic>.from(r['comments'] ?? []);
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> send() async {
    final body = controller.text.trim();
    if (body.isEmpty || sending || body.length > 200) return;
    final parentId = replyingTo;
    String? pendingId;
    setState(() => sending = true);
    try {
      final payload = <String, dynamic>{'body': body};
      if (parentId != null) payload['parentCommentId'] = parentId;
      pendingId = 'pending-${DateTime.now().microsecondsSinceEpoch}';
      setState(() {
        comments.add({
          'id': pendingId,
          'story_id': widget.storyId,
          'user_id': Api.me?['id'],
          'avatar_url': Api.me?['avatar_url'],
          'parent_comment_id': parentId,
          'full_name': Api.me?['full_name'] ?? 'You',
          'body': body,
          'created_at': DateTime.now().toIso8601String(),
        });
      });
      final result = await Api.post(
        '/api/stories/${widget.storyId}/comments',
        payload,
      );
      if (!mounted) return;
      if (result['comment'] is Map) {
        setState(() {
          comments.removeWhere((x) => x['id'] == pendingId);
          comments.add(Map<String, dynamic>.from(result['comment'] as Map));
          replyingTo = null;
        });
        widget.onCommentAdded?.call();
      }
      controller.clear();
      await load();
    } catch (e) {
      if (mounted) {
        if (pendingId != null) {
          setState(() {
            comments.removeWhere((x) => (x as Map)['id'] == pendingId);
          });
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  List<Map<String, dynamic>> _repliesFor(Object? parentId) => comments
      .where(
        (entry) =>
            (entry as Map)['parent_comment_id']?.toString() ==
            parentId?.toString(),
      )
      .map((entry) => Map<String, dynamic>.from(entry as Map))
      .toList();

  final Set<int> likingCommentIds = <int>{};

  Future<void> _toggleCommentLike(Map<String, dynamic> comment) async {
    final rawId = comment['id'];
    if (rawId is! num) return;
    final id = rawId.toInt();
    if (!likingCommentIds.add(id)) return;
    final source = comments.cast<Map>().firstWhere(
      (item) => item['id'].toString() == id.toString(),
      orElse: () => <String, dynamic>{},
    );
    if (source.isEmpty) {
      likingCommentIds.remove(id);
      return;
    }
    final wasLiked = source['liked'] == true || source['liked'] == 1;
    final oldCount = (source['likes'] as num?)?.toInt() ?? 0;
    setState(() {
      source['liked'] = !wasLiked;
      source['likes'] = (oldCount + (wasLiked ? -1 : 1)).clamp(0, 999999);
    });
    try {
      final result = await Api.post(
        '/api/stories/${widget.storyId}/comments/$id/like',
        {},
      );
      if (mounted) {
        setState(() {
          source['liked'] = result['liked'] == true;
          source['likes'] = result['likes'] ?? source['likes'];
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          source['liked'] = wasLiked;
          source['likes'] = oldCount;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      likingCommentIds.remove(id);
    }
  }

  Widget _commentNode(Map<String, dynamic> comment, int depth) {
    final replies = _repliesFor(comment['id']);
    final name = comment['full_name']?.toString() ?? 'MTAA user';
    final avatar = comment['avatar_url']?.toString() ?? '';
    final id = comment['id'];
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    return Padding(
      padding: EdgeInsets.only(left: (depth * 16).clamp(0, 64).toDouble()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            dense: depth > 0,
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              radius: depth > 0 ? 16 : 20,
              backgroundColor: brandMint,
              backgroundImage: avatar.isNotEmpty
                  ? MtaaCachedImageProvider(Api.absolute(avatar))
                  : null,
              child: avatar.isEmpty
                  ? Text(initial, style: TextStyle(color: purple))
                  : null,
            ),
            title: Text(
              name,
              style: TextStyle(color: ink, fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              comment['body']?.toString() ?? '',
              style: TextStyle(color: ink),
            ),
            trailing: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 2,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Like comment',
                  onPressed: id is! num || likingCommentIds.contains(id.toInt())
                      ? null
                      : () => _toggleCommentLike(comment),
                  icon: Icon(
                    comment['liked'] == true || comment['liked'] == 1
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: comment['liked'] == true || comment['liked'] == 1
                        ? Colors.pinkAccent
                        : mutedInk,
                    size: 19,
                  ),
                ),
                Text(
                  (comment['likes'] ?? 0).toString(),
                  style: TextStyle(color: mutedInk, fontSize: 12),
                ),
                TextButton(
                  onPressed: sending || id is! num
                      ? null
                      : () => setState(() => replyingTo = id.toInt()),
                  child: const Text('Reply'),
                ),
              ],
            ),
          ),
          if (replies.isNotEmpty)
            ExpansionTile(
              key: PageStorageKey('comment-replies-${comment['id']}'),
              tilePadding: const EdgeInsets.only(left: 48),
              childrenPadding: EdgeInsets.zero,
              title: Text(
                replies.length.toString() +
                    (replies.length == 1 ? ' reply' : ' replies'),
                style: TextStyle(
                  color: mutedInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              children: replies
                  .map((reply) => _commentNode(reply, depth + 1))
                  .toList(),
            ),
          const Divider(height: 8),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roots = comments
        .where((entry) => (entry as Map)['parent_comment_id'] == null)
        .map((entry) => Map<String, dynamic>.from(entry as Map))
        .toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * .72,
          child: Column(
            children: [
              const SizedBox(height: 14),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: mutedInk,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Comments',
                  style: TextStyle(
                    color: ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : roots.isEmpty
                    ? Center(
                        child: Text(
                          'Be the first to comment.',
                          style: TextStyle(color: mutedInk),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: roots.length,
                        itemBuilder: (_, index) =>
                            _commentNode(roots[index], 0),
                      ),
              ),
              if (replyingTo != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Replying to ${replyingToName ?? 'comment'}',
                          style: TextStyle(color: mutedInk, fontSize: 12),
                        ),
                      ),
                      TextButton(
                        onPressed: sending
                            ? null
                            : () => setState(() => replyingTo = null),
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 200,
                        decoration: InputDecoration(
                          hintText: replyingTo == null
                              ? 'Write a comment'
                              : 'Write a reply',
                          counterText: '',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: sending ? null : send,
                      icon: sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const MtaaIcon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GroupsPage extends StatefulWidget {
  final List<MtaaContact> contacts;
  final Future<void> Function() onRefreshContacts;
  const GroupsPage({
    super.key,
    required this.contacts,
    required this.onRefreshContacts,
  });
  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  List<dynamic> groups = [];
  bool loading = true, creating = false;
  String? error;
  io.Socket? socket;
  @override
  void initState() {
    super.initState();
    load();
    socket = io.io(
      Api.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': Api.token})
          .build(),
    );
    socket!.on('groups:changed', (_) => load());
    socket!.connect();
  }

  @override
  void dispose() {
    socket?.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final r = await Api.get('/api/groups');
      if (mounted) {
        setState(() {
          groups = r['groups'] as List;
          error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> createGroup() async {
    if (widget.contacts.isEmpty) await widget.onRefreshContacts();
    if (!mounted) return;
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, animation, secondary) =>
            CreateGroupPage(contacts: widget.contacts),
        transitionsBuilder: (_, animation, secondary, child) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
              .animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                  reverseCurve: Curves.easeInCubic,
                ),
              ),
          child: child,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() => creating = true);
    try {
      await Api.post('/api/groups', {
        'name': result['name'],
        'memberIds': result['memberIds'],
      });
      await load();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Your group is ready.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => creating = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(child: Text(error!, textAlign: TextAlign.center))
        : groups.isEmpty
        ? const Center(
            child: Text(
              'Create a group and chat with several saved MTAA contacts together.',
            ),
          )
        : RefreshIndicator(
            onRefresh: load,
            child: ListView.builder(
              itemCount: groups.length,
              itemBuilder: (context, index) {
                final g = Map<String, dynamic>.from(groups[index] as Map);
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: brandMint,
                    backgroundImage:
                        (g['avatar_url'] ?? '').toString().isNotEmpty
                        ? MtaaCachedImageProvider(
                            Api.absolute(g['avatar_url'].toString()),
                          )
                        : null,
                    child: (g['avatar_url'] ?? '').toString().isEmpty
                        ? MtaaIcon(Icons.groups, color: purple)
                        : null,
                  ),
                  title: Text(
                    g['name'].toString(),
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    (g['last_message'] ?? 'No messages yet').toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${g['member_count']} members',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      if ((g['streak_days'] as num?)?.toInt() case final days?
                          when days > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AnimatedStreakFlame(size: 17),
                            Text(
                              '$days',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => GroupChatPage(group: g)),
                  ),
                );
              },
            ),
          ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: creating ? null : createGroup,
      backgroundColor: purple,
      icon: creating
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const MtaaIcon(Icons.group_add, color: Colors.white),
      label: const Text('New group', style: TextStyle(color: Colors.white)),
    ),
  );
}

class GroupConversationTile extends StatelessWidget {
  final Map<String, dynamic> group;
  final Future<void> Function() onOpened;
  const GroupConversationTile({
    super.key,
    required this.group,
    required this.onOpened,
  });
  Future<void> _open(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GroupChatPage(group: group)),
    );
    await onOpened();
  }

  @override
  Widget build(BuildContext context) {
    final name = (group['name'] ?? 'Group').toString();
    final photo = (group['avatar_url'] ?? '').toString();
    final count = (group['member_count'] as num?)?.toInt() ?? 0;
    final raw = (group['last_message'] ?? '').toString().trim();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: panel,
        borderRadius: BorderRadius.circular(19),
        child: InkWell(
          borderRadius: BorderRadius.circular(19),
          onTap: () => _open(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: brandMint,
                  backgroundImage: photo.isNotEmpty
                      ? MtaaCachedImageProvider(Api.absolute(photo))
                      : null,
                  child: photo.isEmpty
                      ? Icon(Icons.groups_rounded, color: purple)
                      : null,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        raw.isEmpty ? 'No messages yet' : raw,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: mutedInk, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$count',
                      style: TextStyle(
                        color: mutedInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      count == 1 ? 'member' : 'members',
                      style: TextStyle(color: mutedInk, fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(width: 5),
                const MtaaIcon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF9AAEAD),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GroupsInlineSection extends StatefulWidget {
  final List<MtaaContact> contacts;
  const GroupsInlineSection({super.key, required this.contacts});
  @override
  State<GroupsInlineSection> createState() => _GroupsInlineSectionState();
}

class _GroupsInlineSectionState extends State<GroupsInlineSection> {
  List<dynamic> groups = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await Api.get('/api/groups');
      if (mounted) {
        setState(() => groups = List<dynamic>.from(r['groups'] ?? []));
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading && groups.isEmpty) return const SizedBox.shrink();
    if (groups.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4, top: 2),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Group conversations',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
                Text(
                  groups.length.toString(),
                  style: TextStyle(color: mutedInk, fontSize: 12),
                ),
              ],
            ),
          ),
          ...groups.map((raw) {
            final g = Map<String, dynamic>.from(raw as Map);
            final photo = (g['avatar_url'] ?? '').toString();
            final count = (g['member_count'] as num?)?.toInt() ?? 0;
            final rawPreview = (g['last_message'] ?? '').toString().trim();
            final preview = rawPreview.isNotEmpty
                ? rawPreview
                : 'No messages yet';
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => GroupChatPage(group: g)),
                  ).then((_) => load()),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: brandMint,
                          backgroundImage: photo.isNotEmpty
                              ? MtaaCachedImageProvider(Api.absolute(photo))
                              : null,
                          child: photo.isEmpty
                              ? Icon(Icons.groups_rounded, color: purple)
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (g['name'] ?? 'Group').toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                preview,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: mutedInk,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '$count ${count == 1 ? 'member' : 'members'}',
                                maxLines: 1,
                                style: TextStyle(
                                  color: mutedInk.withValues(alpha: .82),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              count.toString(),
                              style: TextStyle(
                                color: mutedInk,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              count == 1 ? 'member' : 'members',
                              style: TextStyle(color: mutedInk, fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class CreateGroupPage extends StatefulWidget {
  final List<MtaaContact> contacts;
  const CreateGroupPage({super.key, required this.contacts});
  @override
  State<CreateGroupPage> createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  final name = TextEditingController();
  final search = TextEditingController();
  final selected = <int>{};
  @override
  void dispose() {
    name.dispose();
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = search.text.trim().toLowerCase();
    final contacts = widget.contacts
        .where(
          (c) =>
              q.isEmpty ||
              c.name.toLowerCase().contains(q) ||
              c.phone.contains(q),
        )
        .toList();
    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        title: const Text(
          'New group',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: selected.isEmpty || name.text.trim().length < 2
                ? null
                : () => Navigator.pop(context, {
                    'name': name.text.trim(),
                    'memberIds': selected.toList(),
                  }),
            child: const Text('Create'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
            child: TextField(
              controller: name,
              maxLength: 60,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                prefixIcon: const MtaaIcon(Icons.groups_rounded),
                labelText: 'Group name',
                hintText: 'e.g. Campus friends',
                filled: true,
                fillColor: panel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const MtaaIcon(Icons.search_rounded),
                hintText: 'Search saved contacts',
                filled: true,
                fillColor: panel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              children: [
                Text(
                  'Add members',
                  style: TextStyle(color: ink, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Text(
                  '${selected.length} selected',
                  style: TextStyle(color: mutedInk, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            child: contacts.isEmpty
                ? Center(
                    child: Text(
                      widget.contacts.isEmpty
                          ? 'No saved MTAA contacts yet. Add contacts first.'
                          : 'No contacts match your search.',
                      style: TextStyle(color: mutedInk),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                    itemCount: contacts.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      color: mutedInk.withValues(alpha: .12),
                    ),
                    itemBuilder: (context, index) {
                      final c = contacts[index];
                      final checked = selected.contains(c.id);
                      return ListTile(
                        onTap: () => setState(() {
                          if (checked) {
                            selected.remove(c.id);
                          } else {
                            selected.add(c.id);
                          }
                        }),
                        leading: CircleAvatar(
                          backgroundColor: brandMint,
                          backgroundImage:
                              c.avatarUrl == null || c.avatarUrl!.isEmpty
                              ? null
                              : MtaaCachedImageProvider(
                                  Api.absolute(c.avatarUrl!),
                                ),
                          child: c.avatarUrl == null || c.avatarUrl!.isEmpty
                              ? Text(
                                  c.name.isEmpty
                                      ? '?'
                                      : c.name[0].toUpperCase(),
                                  style: TextStyle(
                                    color: purple,
                                    fontWeight: FontWeight.w800,
                                  ),
                                )
                              : null,
                        ),
                        title: Text(
                          c.name,
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          c.phone,
                          style: TextStyle(color: mutedInk),
                        ),
                        trailing: Checkbox(
                          value: checked,
                          activeColor: purple,
                          onChanged: (v) => setState(() {
                            if (v == true) {
                              selected.add(c.id);
                            } else {
                              selected.remove(c.id);
                            }
                          }),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: selected.isEmpty || name.text.trim().length < 2
                      ? null
                      : () => Navigator.pop(context, {
                          'name': name.text.trim(),
                          'memberIds': selected.toList(),
                        }),
                  icon: const MtaaIcon(Icons.group_add_rounded),
                  label: Text('Create group | ${selected.length} members'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GroupTextEditorPage extends StatefulWidget {
  final String title, initialValue;
  final int maxLength;
  const GroupTextEditorPage({
    super.key,
    required this.title,
    required this.initialValue,
    required this.maxLength,
  });
  @override
  State<GroupTextEditorPage> createState() => _GroupTextEditorPageState();
}

class _GroupTextEditorPageState extends State<GroupTextEditorPage> {
  late final TextEditingController controller = TextEditingController(
    text: widget.initialValue,
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvas,
    appBar: AppBar(
      backgroundColor: canvas,
      foregroundColor: ink,
      title: Text(widget.title),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    ),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: TextField(
        controller: controller,
        autofocus: true,
        maxLength: widget.maxLength,
        maxLines: widget.maxLength > 100 ? 5 : 2,
        decoration: InputDecoration(
          hintText: widget.title == 'Group name'
              ? 'Enter group name'
              : 'Add a group description',
          filled: true,
          fillColor: panel,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    ),
  );
}

class GroupAddMembersPage extends StatefulWidget {
  final List<Map<String, dynamic>> contacts;
  const GroupAddMembersPage({super.key, required this.contacts});
  @override
  State<GroupAddMembersPage> createState() => _GroupAddMembersPageState();
}

class _GroupAddMembersPageState extends State<GroupAddMembersPage> {
  final Set<int> selected = {};
  final TextEditingController search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.contacts
        .where(
          (c) =>
              (c['full_name'] ?? '').toString().toLowerCase().contains(
                search.text.toLowerCase(),
              ) ||
              (c['phone'] ?? '').toString().contains(search.text),
        )
        .toList();
    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        backgroundColor: canvas,
        foregroundColor: ink,
        title: const Text('Add members'),
        actions: [
          TextButton(
            onPressed: selected.isEmpty
                ? null
                : () => Navigator.pop(context, selected.toList()),
            child: Text('Add (${selected.length})'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search contacts',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: panel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'No contacts available to add',
                      style: TextStyle(color: mutedInk),
                    ),
                  )
                : ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 72),
                    itemBuilder: (_, i) {
                      final c = filtered[i],
                          uid = (c['user_id'] as num).toInt();
                      final checked = selected.contains(uid);
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: brandMint,
                          child: Text(
                            (c['full_name'] ?? '?')
                                .toString()
                                .characters
                                .first
                                .toUpperCase(),
                            style: TextStyle(color: purple),
                          ),
                        ),
                        title: Text(c['full_name'].toString()),
                        subtitle: Text((c['phone'] ?? '').toString()),
                        trailing: Checkbox(
                          value: checked,
                          onChanged: (v) => setState(() {
                            if (v == true) {
                              selected.add(uid);
                            } else {
                              selected.remove(uid);
                            }
                          }),
                        ),
                        onTap: () => setState(() {
                          if (checked) {
                            selected.remove(uid);
                          } else {
                            selected.add(uid);
                          }
                        }),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: selected.isEmpty
                      ? null
                      : () => Navigator.pop(context, selected.toList()),
                  child: Text('Add selected members (${selected.length})'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupPermissionChoice extends StatelessWidget {
  final String value, firstLabel, secondLabel, firstValue, secondValue, title;
  final ValueChanged<String> onChanged;
  const _GroupPermissionChoice({
    required this.value,
    required this.firstLabel,
    required this.secondLabel,
    required this.firstValue,
    required this.secondValue,
    required this.title,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selectedLabel = value == firstValue ? firstLabel : secondLabel;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final choice = await showModalBottomSheet<String>(
          context: context,
          backgroundColor: panel,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (sheetContext) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: mutedInk.withValues(alpha: .35),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    style: TextStyle(
                      color: ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: purple,
                    value: firstValue,
                    groupValue: value,
                    title: Text(
                      firstLabel,
                      style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                    ),
                    onChanged: (next) => Navigator.pop(sheetContext, next),
                  ),
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: purple,
                    value: secondValue,
                    groupValue: value,
                    title: Text(
                      secondLabel,
                      style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                    ),
                    onChanged: (next) => Navigator.pop(sheetContext, next),
                  ),
                ],
              ),
            ),
          ),
        );
        if (choice != null && choice != value) onChanged(choice);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: brandMint,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selectedLabel,
              style: TextStyle(
                color: purple,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 4),
            MtaaIcon(
              Icons.keyboard_arrow_down_rounded,
              color: purple,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class GroupInfoPage extends StatefulWidget {
  final Map<String, dynamic> group;
  const GroupInfoPage({super.key, required this.group});
  @override
  State<GroupInfoPage> createState() => _GroupInfoPageState();
}

class _GroupInfoPageState extends State<GroupInfoPage> {
  Map<String, dynamic> data = {};
  bool loading = true, busy = false;
  bool descriptionExpanded = false;
  int selectedTab = 0;
  String memberQuery = '';
  String? loadError;
  final picker = ImagePicker();
  int get myId => (Api.me?['id'] as num?)?.toInt() ?? -1;
  bool get isAdmin => data['role'] == 'admin';
  Future<void> load() async {
    try {
      final r = await Api.get('/api/groups/${widget.group['id']}/details');
      if (mounted) {
        setState(() {
          data = r;
          loadError = null;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loadError = e.toString().replaceFirst('Exception: ', '');
          loading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
      await load();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Group updated.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> choosePhoto() async {
    final f = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 86,
      maxWidth: 1200,
    );
    if (f == null) return;
    await run(() async {
      final up = await Api.uploadFile(f.path);
      await Api.patch('/api/groups/${widget.group['id']}/settings', {
        'avatarUrl': up['url'],
      });
    });
  }

  Future<void> editText(String key, String label, String current) async {
    final value = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => GroupTextEditorPage(
          title: label,
          initialValue: current,
          maxLength: key == 'name' ? 60 : 500,
        ),
      ),
    );
    if (value == null) return;
    await run(() async {
      await Api.patch('/api/groups/${widget.group['id']}/settings', {
        key: value,
      });
    });
  }

  Future<bool> confirmMemberAction(
    String title,
    String message,
    String action,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> addMembers() async {
    final contacts = List<Map<String, dynamic>>.from(
      (data['contacts'] as List? ?? []).map(
        (x) => Map<String, dynamic>.from(x),
      ),
    );
    final chosen = await Navigator.push<List<int>>(
      context,
      MaterialPageRoute(
        builder: (_) => GroupAddMembersPage(contacts: contacts),
      ),
    );
    if (chosen == null || chosen.isEmpty) return;
    await run(() async {
      await Api.post('/api/groups/${widget.group['id']}/members', {
        'memberIds': chosen,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final g = Map<String, dynamic>.from(data['group'] as Map? ?? widget.group);
    final members = List<Map<String, dynamic>>.from(
      (data['members'] as List? ?? []).map((x) => Map<String, dynamic>.from(x)),
    );
    final streak = Map<String, dynamic>.from(data['streak'] as Map? ?? {});
    final groupName = (g['name'] ?? 'Group').toString();
    final description = (g['description'] ?? '').toString();
    final filteredMembers =
        members.where((m) {
          final q = memberQuery.trim().toLowerCase();
          if (q.isEmpty) return true;
          return (m['full_name'] ?? '').toString().toLowerCase().contains(q) ||
              (m['username'] ?? '').toString().toLowerCase().contains(q);
        }).toList()..sort((a, b) {
          final aMe = (a['user_id'] as num?)?.toInt() == myId;
          final bMe = (b['user_id'] as num?)?.toInt() == myId;
          if (aMe != bMe) return aMe ? -1 : 1;
          final aAdmin = a['role'] == 'admin';
          final bAdmin = b['role'] == 'admin';
          if (aAdmin != bAdmin) return aAdmin ? -1 : 1;
          return (a['full_name'] ?? '').toString().compareTo(
            (b['full_name'] ?? '').toString(),
          );
        });

    Widget tabButton(String label, int index) {
      final active = selectedTab == index;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => selectedTab = index),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              color: active
                  ? purple.withValues(alpha: .12)
                  : Colors.transparent,
              border: Border(
                bottom: BorderSide(
                  color: active ? purple : Colors.transparent,
                  width: 2.5,
                ),
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: active ? purple : mutedInk,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    Widget memberTile(Map<String, dynamic> m) {
      final uid = (m['user_id'] as num?)?.toInt() ?? -1;
      final admin = m['role'] == 'admin';
      final isMe = uid == myId;
      final name = (m['full_name'] ?? 'MTAA member').toString();
      final username = (m['username'] ?? '').toString();
      final canOpenChat =
          !isMe && (m['is_saved_contact'] == true || username.isNotEmpty);
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        leading: CircleAvatar(
          radius: 23,
          backgroundColor: brandMint,
          backgroundImage: (m['avatar_url'] ?? '').toString().isNotEmpty
              ? MtaaCachedImageProvider(
                  Api.absolute(m['avatar_url'].toString()),
                )
              : null,
          child: (m['avatar_url'] ?? '').toString().isEmpty
              ? Text(
                  name.characters.first.toUpperCase(),
                  style: TextStyle(color: purple, fontWeight: FontWeight.w800),
                )
              : null,
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: ink, fontWeight: FontWeight.w700),
              ),
            ),
            if (isMe) ...[
              const SizedBox(width: 6),
              Text('(You)', style: TextStyle(color: mutedInk, fontSize: 12)),
            ],
          ],
        ),
        subtitle: Text(
          [
            if (admin) 'Group admin' else 'Member',
            if (username.isNotEmpty) '@$username',
          ].join(' • '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: mutedInk, fontSize: 12),
        ),
        onTap: canOpenChat
            ? () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatPage(
                    contact: MtaaContact(
                      uid,
                      name,
                      (m['is_saved_contact'] == true
                              ? (m['phone'] ?? '')
                              : '@$username')
                          .toString(),
                      avatarUrl: m['avatar_url']?.toString(),
                    ),
                  ),
                ),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (admin)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: purple.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Group Admin',
                  style: TextStyle(
                    color: purple,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            if (isAdmin && !isMe)
              PopupMenuButton<String>(
                icon: Icon(Icons.more_horiz, color: mutedInk),
                onSelected: (value) async {
                  if (value == 'role') {
                    final promote = !admin;
                    final ok = await confirmMemberAction(
                      promote ? 'Make group admin?' : 'Revoke admin rights?',
                      promote
                          ? 'This member will be able to manage group settings and members.'
                          : 'This admin will become a regular group member and lose admin permissions.',
                      promote ? 'Make admin' : 'Revoke rights',
                    );
                    if (!ok || !mounted) return;
                    await run(
                      () async => Api.patch(
                        '/api/groups/${widget.group['id']}/members/$uid/role',
                        {'role': promote ? 'admin' : 'member'},
                      ),
                    );
                  } else if (value == 'remove') {
                    final ok = await confirmMemberAction(
                      'Remove member?',
                      'This person will be removed from the group and will no longer receive group messages.',
                      'Remove member',
                    );
                    if (!ok || !mounted) return;
                    await run(
                      () async => Api.delete(
                        '/api/groups/${widget.group['id']}/members/$uid',
                      ),
                    );
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'role',
                    child: Text(
                      admin ? 'Revoke admin rights' : 'Make group admin',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'remove',
                    child: Text('Remove from group'),
                  ),
                ],
              ),
          ],
        ),
      );
    }

    Widget settingsContent() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: panel,
          elevation: 0,
          child: ListTile(
            leading: const AnimatedStreakFlame(size: 30),
            title: Text(
              '${streak['current_days'] ?? 0} days',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: const Text(
              'At least two members need to send a message each day.',
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: panel,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                  child: Row(
                    children: [
                      Icon(Icons.admin_panel_settings_outlined, color: purple),
                      const SizedBox(width: 9),
                      const Text(
                        'Group permissions',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                ListTile(
                  dense: true,
                  title: const Text('Who can send messages'),
                  subtitle: Text(
                    g['messages_permission'] == 'admins'
                        ? 'Only admins'
                        : 'All participants',
                  ),
                  trailing: isAdmin
                      ? _GroupPermissionChoice(
                          value: (g['messages_permission'] ?? 'everyone')
                              .toString(),
                          firstLabel: 'Everyone',
                          secondLabel: 'Admins',
                          title: 'Who can send messages',
                          firstValue: 'everyone',
                          secondValue: 'admins',
                          onChanged: (v) => run(
                            () async => Api.patch(
                              '/api/groups/${widget.group['id']}/settings',
                              {'messagesPermission': v},
                            ),
                          ),
                        )
                      : null,
                ),
                ListTile(
                  dense: true,
                  title: const Text('Who can edit group info'),
                  subtitle: Text(
                    g['info_permission'] == 'everyone'
                        ? 'All participants'
                        : 'Only admins',
                  ),
                  trailing: isAdmin
                      ? _GroupPermissionChoice(
                          value: (g['info_permission'] ?? 'admins').toString(),
                          firstLabel: 'Everyone',
                          secondLabel: 'Admins',
                          title: 'Who can edit group info',
                          firstValue: 'everyone',
                          secondValue: 'admins',
                          onChanged: (v) => run(
                            () async => Api.patch(
                              '/api/groups/${widget.group['id']}/settings',
                              {'infoPermission': v},
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
        if (isAdmin) ...[
          const SizedBox(height: 12),
          Card(
            color: panel,
            elevation: 0,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.edit_outlined, color: purple),
                  title: const Text('Edit group name'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => editText('name', 'Group name', groupName),
                ),
                ListTile(
                  leading: Icon(Icons.description_outlined, color: purple),
                  title: const Text('Edit group description'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      editText('description', 'Group description', description),
                ),
                ListTile(
                  leading: Icon(Icons.person_add_alt_1, color: purple),
                  title: const Text('Add members'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: addMembers,
                ),
              ],
            ),
          ),
        ],
        if (!isAdmin) ...[
          const SizedBox(height: 16),
          Card(
            color: panel,
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Exit group',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () async {
                final ok = await confirmMemberAction(
                  'Exit group?',
                  'You will stop receiving messages from this group.',
                  'Exit group',
                );
                if (!ok || !mounted) return;
                await run(
                  () async => Api.delete(
                    '/api/groups/${widget.group['id']}/members/$myId',
                  ),
                );
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ),
        ],
      ],
    );

    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        backgroundColor: canvas,
        foregroundColor: ink,
        title: const Text('Group profile'),
        actions: [
          IconButton(
            tooltip: 'Members',
            onPressed: () => setState(() => selectedTab = 0),
            icon: const Icon(Icons.people_outline),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'add') addMembers();
              if (v == 'name') editText('name', 'Group name', groupName);
              if (v == 'description') {
                editText('description', 'Group description', description);
              }
              if (v == 'settings') setState(() => selectedTab = 2);
            },
            itemBuilder: (_) => [
              if (isAdmin)
                const PopupMenuItem(value: 'add', child: Text('Add members')),
              if (isAdmin)
                const PopupMenuItem(
                  value: 'name',
                  child: Text('Edit group name'),
                ),
              if (isAdmin)
                const PopupMenuItem(
                  value: 'description',
                  child: Text('Edit description'),
                ),
              const PopupMenuItem(
                value: 'settings',
                child: Text('Group settings'),
              ),
            ],
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 42),
                    const SizedBox(height: 12),
                    Text(loadError!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () {
                        setState(() => loading = true);
                        load();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                    children: [
                      Center(
                        child: Column(
                          children: [
                            Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                CircleAvatar(
                                  radius: 48,
                                  backgroundColor: brandMint,
                                  backgroundImage:
                                      (g['avatar_url'] ?? '')
                                          .toString()
                                          .isNotEmpty
                                      ? MtaaCachedImageProvider(
                                          Api.absolute(
                                            g['avatar_url'].toString(),
                                          ),
                                        )
                                      : null,
                                  child:
                                      (g['avatar_url'] ?? '').toString().isEmpty
                                      ? Icon(
                                          Icons.groups_rounded,
                                          size: 42,
                                          color: purple,
                                        )
                                      : null,
                                ),
                                if (isAdmin)
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: CircleAvatar(
                                      radius: 17,
                                      backgroundColor: purple,
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        onPressed: busy ? null : choosePhoto,
                                        icon: const Icon(
                                          Icons.camera_alt,
                                          size: 17,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              groupName,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ink,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Group • ${members.length} members',
                              style: TextStyle(color: mutedInk, fontSize: 13),
                            ),
                            if (description.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                description,
                                textAlign: TextAlign.center,
                                maxLines: descriptionExpanded ? null : 2,
                                overflow: descriptionExpanded
                                    ? TextOverflow.visible
                                    : TextOverflow.ellipsis,
                                style: TextStyle(color: mutedInk),
                              ),
                              if (description.length > 90)
                                TextButton(
                                  onPressed: () => setState(
                                    () => descriptionExpanded =
                                        !descriptionExpanded,
                                  ),
                                  child: Text(
                                    descriptionExpanded
                                        ? 'Read less'
                                        : 'Read more',
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _GroupQuickAction(
                              icon: Icons.mic_none_rounded,
                              label: 'Voice chat',
                              onTap: () => ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Group voice rooms are not available yet. You can send voice messages in the group chat.',
                                      ),
                                    ),
                                  ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _GroupQuickAction(
                              icon: Icons.auto_awesome_outlined,
                              label: 'Status',
                              onTap: () => ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Group status is not available yet.',
                                      ),
                                    ),
                                  ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _GroupQuickAction(
                              icon: Icons.search,
                              label: 'Search',
                              onTap: () {
                                setState(() => selectedTab = 0);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          tabButton('Members', 0),
                          tabButton('Media', 1),
                          tabButton('Settings', 2),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (selectedTab == 0) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Members (${members.length})',
                                style: TextStyle(
                                  color: ink,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (isAdmin)
                              TextButton.icon(
                                onPressed: addMembers,
                                icon: const Icon(Icons.person_add_alt_1),
                                label: const Text('Add'),
                              ),
                          ],
                        ),
                        TextField(
                          onChanged: (v) => setState(() => memberQuery = v),
                          decoration: InputDecoration(
                            hintText: 'Search members',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: panel,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (filteredMembers.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: Text(
                                'No members found',
                                style: TextStyle(color: mutedInk),
                              ),
                            ),
                          )
                        else
                          ...filteredMembers.map(memberTile),
                      ] else if (selectedTab == 1) ...[
                        FutureBuilder<Map<String, dynamic>>(
                          future: Api.get(
                            '/api/groups/${widget.group['id']}/messages',
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Padding(
                                padding: EdgeInsets.all(28),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            if (snapshot.hasError) {
                              return Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  'Could not load group media.',
                                  style: TextStyle(color: mutedInk),
                                ),
                              );
                            }
                            final all =
                                (snapshot.data?['messages'] as List? ?? [])
                                    .whereType<Map>()
                                    .map((x) => Map<String, dynamic>.from(x))
                                    .where((m) {
                                      final url = (m['media_url'] ?? '')
                                          .toString();
                                      final type =
                                          (m['media_type'] ??
                                                  m['message_type'] ??
                                                  m['type'] ??
                                                  '')
                                              .toString()
                                              .toLowerCase();
                                      return url.isNotEmpty &&
                                          (type.startsWith('image/') ||
                                              type.startsWith('video/') ||
                                              type.startsWith('audio/') ||
                                              [
                                                'image',
                                                'video',
                                                'file',
                                              ].contains(type));
                                    })
                                    .toList();
                            if (all.isEmpty) {
                              return Padding(
                                padding: const EdgeInsets.all(28),
                                child: Center(
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.perm_media_outlined,
                                        size: 42,
                                        color: mutedInk,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'No shared media yet',
                                        style: TextStyle(color: mutedInk),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: all.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 6,
                                    mainAxisSpacing: 6,
                                  ),
                              itemBuilder: (context, index) {
                                final item = all[index];
                                final rawType =
                                    (item['media_type'] ??
                                            item['message_type'] ??
                                            item['type'] ??
                                            '')
                                        .toString()
                                        .toLowerCase();
                                final type = rawType.startsWith('image/')
                                    ? 'image'
                                    : rawType.startsWith('video/')
                                    ? 'video'
                                    : rawType;
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    color: panel,
                                    child: type == 'image'
                                        ? Image(
                                            image: MtaaCachedImageProvider(
                                              Api.absolute(
                                                item['media_url'].toString(),
                                              ),
                                            ),
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                                  Icons.broken_image_outlined,
                                                ),
                                          )
                                        : Center(
                                            child: Icon(
                                              type == 'video'
                                                  ? Icons.play_circle_outline
                                                  : Icons
                                                        .insert_drive_file_outlined,
                                              size: 34,
                                              color: purple,
                                            ),
                                          ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ] else ...[
                        settingsContent(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _GroupQuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _GroupQuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: panel,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        child: Column(
          children: [
            Icon(icon, color: purple, size: 22),
            const SizedBox(height: 7),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ink,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class MtaaVoiceRecordingPanel extends StatelessWidget {
  final Color background, accent, foreground, muted, danger;
  final int seconds;
  final List<double> levels;
  final bool paused, sending, playOnce;
  final VoidCallback onPause, onDelete, onSend, onPlayOnce;
  const MtaaVoiceRecordingPanel({
    super.key,
    required this.background,
    required this.accent,
    required this.foreground,
    required this.muted,
    required this.danger,
    required this.seconds,
    required this.levels,
    required this.paused,
    required this.sending,
    required this.playOnce,
    required this.onPause,
    required this.onDelete,
    required this.onSend,
    required this.onPlayOnce,
  });
  String get clock =>
      '${(seconds ~/ 60).toString()}:${(seconds % 60).toString().padLeft(2, '0')}';
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: accent.withValues(alpha: .24)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: paused ? muted : accent,
                shape: BoxShape.circle,
                boxShadow: paused
                    ? const []
                    : [
                        BoxShadow(
                          color: accent.withValues(alpha: .35),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
              ),
            ),
            const SizedBox(width: 7),
            Text(
              paused ? 'PAUSED' : 'RECORDING',
              style: TextStyle(
                color: paused ? muted : accent,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
            const Spacer(),
            Text(
              clock,
              style: TextStyle(
                color: foreground,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SizedBox(
                height: 42,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: List.generate(forty, (i) {
                    final level = i < levels.length ? levels[i] : .08;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 110),
                      curve: Curves.easeOut,
                      width: 3,
                      height: 4.0 + level.clamp(.04, 1.0) * 32,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: paused ? .34 : .92),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    );
                  }),
                ),
              ),
            ),
            IconButton(
              onPressed: onPlayOnce,
              tooltip: 'Play once',
              icon: Icon(
                Icons.looks_one_rounded,
                color: playOnce ? accent : muted,
                size: 28,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _round(
              Icon(Icons.delete_outline_rounded, color: danger),
              danger.withValues(alpha: .14),
              onDelete,
              'Delete recording',
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 54,
                child: FilledButton.tonal(
                  onPressed: sending ? null : onPause,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent.withValues(alpha: .16),
                    foregroundColor: foreground,
                    shape: const StadiumBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        paused ? 'Resume' : 'Pause',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _round(
              Icon(Icons.send_rounded, color: foreground),
              accent,
              onSend,
              'Send voice message',
            ),
          ],
        ),
      ],
    ),
  );
  static const int forty = 40;
  Widget _round(
    Widget child,
    Color color,
    VoidCallback action,
    String tooltip,
  ) => Tooltip(
    message: tooltip,
    child: SizedBox(
      width: 54,
      height: 54,
      child: Material(
        color: color,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: sending ? null : action,
          child: Center(child: child),
        ),
      ),
    ),
  );
}

class GroupChatPage extends StatefulWidget {
  final Map<String, dynamic> group;
  const GroupChatPage({super.key, required this.group});
  @override
  State<GroupChatPage> createState() => _GroupChatPageState();
}

class _GroupChatPageState extends State<GroupChatPage> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final AudioRecorder recorder = AudioRecorder();
  List<dynamic> messages = [];
  Map<String, dynamic> groupData = {};
  io.Socket? socket;
  bool loading = true, sending = false, recordingVoice = false;
  bool voicePaused = false, voicePlayOnce = false;
  Map<String, dynamic>? editingGroupMessage, replyingGroupMessage;
  double groupSwipeOffset = 0;
  int? groupSwipeMessageId;
  int voiceSeconds = 0;
  Timer? voiceClock;
  StreamSubscription<Amplitude>? voiceAmplitudeSub;
  List<double> voiceLevels = List<double>.filled(40, .08);
  bool get canSend =>
      groupData['role'] == 'admin' ||
      (groupData['group']?['messages_permission'] ??
              widget.group['messages_permission'] ??
              'everyone') !=
          'admins';
  @override
  void initState() {
    super.initState();
    load();
    loadGroupDetails();
    socket = io.io(
      Api.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': Api.token})
          .build(),
    );
    socket!.on(
      'connect',
      (_) => socket!.emit('groups:join', {'id': widget.group['id']}),
    );
    socket!.on('group:message', (data) {
      if (!mounted ||
          data is! Map ||
          data['group_id'].toString() != widget.group['id'].toString()) {
        return;
      }
      if (!messages.any(
        (x) => (x as Map)['id'].toString() == data['id'].toString(),
      )) {
        setState(() => messages.add(Map<String, dynamic>.from(data)));
      }
    });
    socket!.on('group:message:updated', (data) {
      if (!mounted ||
          data is! Map ||
          data['group_id'].toString() != widget.group['id'].toString()) {
        return;
      }
      final i = messages.indexWhere(
        (x) => (x as Map)['id'].toString() == data['id'].toString(),
      );
      if (i >= 0) {
        setState(
          () => messages[i] = {
            ...Map<String, dynamic>.from(messages[i] as Map),
            ...Map<String, dynamic>.from(data),
          },
        );
      }
    });
    socket!.on('group:message:deleted', (data) {
      if (!mounted ||
          data is! Map ||
          data['group_id'].toString() != widget.group['id'].toString()) {
        return;
      }
      final i = messages.indexWhere(
        (x) => (x as Map)['id'].toString() == data['id'].toString(),
      );
      if (i >= 0) {
        setState(
          () => messages[i] = {
            ...Map<String, dynamic>.from(messages[i] as Map),
            'body': '',
            'media_url': null,
            'deleted_at': data['deleted_at'],
          },
        );
      }
    });
    socket!.connect();
  }

  Future<void> loadGroupDetails() async {
    try {
      final r = await Api.get('/api/groups/${widget.group['id']}/details');
      if (mounted) setState(() => groupData = r);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load group permissions: $e')),
        );
      }
    }
  }

  Future<void> load() async {
    try {
      final r = await Api.get(
        '/api/groups/' + widget.group['id'].toString() + '/messages',
      );
      final fresh = (r['messages'] as List).reversed.toList();
      if (mounted) setState(() => messages = fresh);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> send() async {
    final body = input.text.trim();
    if (body.isEmpty || sending) return;
    final editing = editingGroupMessage;
    setState(() => sending = true);
    try {
      final r = editing != null
          ? await Api.patch(
              '/api/groups/${widget.group['id']}/messages/${editing['id']}',
              {'body': body},
            )
          : await Api.post('/api/groups/${widget.group['id']}/messages', {
              'body': body,
              if (replyingGroupMessage != null)
                'replyToId': replyingGroupMessage!['id'],
            });
      final m = Map<String, dynamic>.from(r['message']);
      if (mounted) {
        setState(() {
          final i = messages.indexWhere(
            (x) => (x as Map)['id'].toString() == m['id'].toString(),
          );
          if (i >= 0) {
            messages[i] = {
              ...Map<String, dynamic>.from(messages[i] as Map),
              ...m,
            };
          } else {
            messages.add(m);
          }
          input.clear();
          editingGroupMessage = null;
          replyingGroupMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  void openGroupSenderProfile(Map<String, dynamic> message) {
    if (message['is_saved_contact'] != true) return;
    final id = int.tryParse(message['sender_id'].toString());
    if (id == null) return;
    final name =
        (message['display_name'] ?? message['full_name'] ?? 'MTAA contact')
            .toString();
    final contact = MtaaContact(
      id,
      name,
      (message['phone'] ?? '').toString(),
      avatarUrl: message['avatar_url']?.toString(),
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatContactProfilePage(contact: contact),
      ),
    );
  }

  Future<void> showGroupMessageActions(Map<String, dynamic> message) async {
    if (message['deleted_at'] != null) return;
    final mine = message['sender_id'].toString() == Api.me!['id'].toString();
    final canDelete = mine || groupData['role'] == 'admin';
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panel,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.reply, color: purple),
              title: Text('Reply', style: TextStyle(color: ink)),
              onTap: () => Navigator.pop(ctx, 'reply'),
            ),
            if (mine &&
                (message['body'] ?? '').toString().isNotEmpty &&
                message['media_url'] == null)
              ListTile(
                leading: Icon(Icons.edit_outlined, color: purple),
                title: Text('Edit message', style: TextStyle(color: ink)),
                onTap: () => Navigator.pop(ctx, 'edit'),
              ),
            if (canDelete)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text(
                  'Delete message',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () => Navigator.pop(ctx, 'delete'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'reply') {
      setState(() => replyingGroupMessage = message);
    }
    if (choice == 'edit') {
      setState(() {
        editingGroupMessage = message;
        replyingGroupMessage = null;
        input.text = (message['body'] ?? '').toString();
        input.selection = TextSelection.collapsed(offset: input.text.length);
      });
    }
    if (choice == 'delete') {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete message?'),
          content: const Text(
            'This message and its attachment will be removed for everyone in this group.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
      try {
        await Api.delete(
          '/api/groups/${widget.group['id']}/messages/${message['id']}',
        );
        final i = messages.indexWhere(
          (x) => (x as Map)['id'].toString() == message['id'].toString(),
        );
        if (mounted && i >= 0) {
          setState(
            () => messages[i] = {
              ...Map<String, dynamic>.from(messages[i] as Map),
              'body': '',
              'media_url': null,
              'deleted_at': DateTime.now().toIso8601String(),
            },
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceFirst('Exception: ', '')),
            ),
          );
        }
      }
    }
  }

  Future<void> showGroupEmojiPicker() async {
    const choices = [
      '\u{1F600}',
      '\u{1F602}',
      '\u{1F970}',
      '\u{1F60D}',
      '\u{1F60A}',
      '\u{1F609}',
      '\u{1F62D}',
      '\u{1F60E}',
      '\u{1F64F}',
      '\u{2764}\u{FE0F}',
      '\u{1F44D}',
      '\u{1F389}',
      '\u{1F525}',
      '\u{1F91D}',
      '\u{1F622}',
      '\u{1F618}',
    ];
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panel,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: choices
                .map(
                  (value) => InkWell(
                    onTap: () => Navigator.pop(context, value),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(value, style: const TextStyle(fontSize: 25)),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
    if (selected != null && mounted) {
      final old = input.value;
      final next = old.text + selected;
      input.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }
  }

  Future<void> chooseGroupAttachment() async {
    if (sending) return;
    final selection = await MtaaChatAttachmentPicker.show(
      context,
      loadContacts: () async {
        final r = await Api.get('/api/contacts');
        return List<dynamic>.from(r['contacts'] ?? []);
      },
    );
    if (selection == null || !mounted) return;
    try {
      setState(() => sending = true);
      String body = selection.body ?? '';
      String? mediaUrl, mediaType, fileName;
      if (selection.file != null) {
        final f = selection.file!;
        final up = await Api.uploadFile(f.path);
        mediaUrl = up['url']?.toString();
        mediaType = up['mimeType']?.toString();
        fileName = f.name;
      }
      final r = await Api.post('/api/groups/${widget.group['id']}/messages', {
        'body': body,
        'mediaUrl': mediaUrl,
        'mediaType': mediaType,
        'fileName': fileName,
      });
      if (mounted) {
        setState(() {
          if (!messages.any(
            (x) => (x as Map)['id'].toString() == r['message']['id'].toString(),
          )) {
            messages.add(r['message']);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> cancelGroupVoiceRecording() async {
    if (!recordingVoice) return;
    try {
      await recorder.cancel();
      await voiceAmplitudeSub?.cancel();
      voiceAmplitudeSub = null;
      voiceClock?.cancel();
      if (mounted) {
        setState(() {
          recordingVoice = false;
          voicePaused = false;
          voiceSeconds = 0;
          voiceLevels = List<double>.filled(40, .08);
        });
        HapticFeedback.lightImpact();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not cancel recording: $e')),
        );
      }
    }
  }

  Future<void> toggleGroupVoicePause() async {
    if (!recordingVoice) return;
    try {
      if (voicePaused) {
        await recorder.resume();
      } else {
        await recorder.pause();
      }
      if (mounted) setState(() => voicePaused = !voicePaused);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not ${voicePaused ? 'resume' : 'pause'} recording: $e',
            ),
          ),
        );
      }
    }
  }

  Future<void> toggleGroupVoice() async {
    try {
      if (!recordingVoice) {
        if (!await recorder.hasPermission()) {
          throw Exception('Microphone permission is required.');
        }
        final dir = await getTemporaryDirectory();
        final path =
            '${dir.path}/mtaa_group_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 64000,
            sampleRate: 44100,
          ),
          path: path,
        );
        voiceSeconds = 0;
        voicePaused = false;
        voicePlayOnce = false;
        voiceLevels = List<double>.filled(40, .08);
        voiceClock?.cancel();
        await voiceAmplitudeSub?.cancel();
        voiceClock = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted && !voicePaused) setState(() => voiceSeconds++);
        });
        voiceAmplitudeSub = recorder
            .onAmplitudeChanged(const Duration(milliseconds: 90))
            .listen((a) {
              if (!mounted || voicePaused) return;
              final level = ((a.current + 55) / 55).clamp(.05, 1.0).toDouble();
              setState(() => voiceLevels = [...voiceLevels.skip(1), level]);
            });
        if (mounted) setState(() => recordingVoice = true);
      } else {
        final path = await recorder.stop();
        voiceClock?.cancel();
        await voiceAmplitudeSub?.cancel();
        voiceAmplitudeSub = null;
        if (mounted) {
          setState(() {
            recordingVoice = false;
            voicePaused = false;
          });
        }
        if (path == null) return;
        setState(() => sending = true);
        final up = await Api.uploadFile(path);
        final r = await Api.post('/api/groups/${widget.group['id']}/messages', {
          'body': '',
          'mediaUrl': up['url'],
          'mediaType': up['mimeType'],
          'fileName': 'Voice message.m4a',
        });
        if (mounted) setState(() => messages.add(r['message']));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
      if (recordingVoice) {
        await recorder.cancel();
        if (mounted) setState(() => recordingVoice = false);
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  void dispose() {
    voiceClock?.cancel();
    voiceAmplitudeSub?.cancel();
    recorder.dispose();
    socket?.dispose();
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      mtaaLightTheme,
      mtaaPaletteIndex,
      mtaaFontFamily,
      mtaaFontScale,
    ]),
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.group['name'].toString()),
            Text(
              '${widget.group['member_count']} members',
              style: TextStyle(fontSize: 11, color: mutedInk),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Group info and settings',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GroupInfoPage(group: widget.group),
              ),
            ),
          ),
        ],
      ),
      backgroundColor: canvas,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              canvas,
              Color.lerp(
                canvas,
                isMtaaLight
                    ? activeMtaaPalette.lightTint
                    : activeMtaaPalette.darkTint,
                .48,
              )!,
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      controller: scroll,
                      padding: const EdgeInsets.all(14),
                      itemCount: messages.length,
                      itemBuilder: (context, i) {
                        final m = Map<String, dynamic>.from(messages[i] as Map);
                        final mine =
                            (m['sender_id'] as num).toInt() ==
                            (Api.me!['id'] as num).toInt();
                        final groupMessageId = int.tryParse(m['id'].toString());
                        return GestureDetector(
                          onLongPress: () => showGroupMessageActions(m),
                          onHorizontalDragUpdate: (details) {
                            if (m['deleted_at'] == null) {
                              setState(() {
                                groupSwipeMessageId = groupMessageId;
                                groupSwipeOffset =
                                    (groupSwipeOffset + details.delta.dx).clamp(
                                      -76.0,
                                      76.0,
                                    );
                              });
                            }
                          },
                          onHorizontalDragEnd: (_) {
                            final shouldReply =
                                groupSwipeOffset.abs() >= 52 &&
                                m['deleted_at'] == null;
                            setState(() {
                              groupSwipeOffset = 0;
                              groupSwipeMessageId = null;
                            });
                            if (shouldReply) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                replyingGroupMessage =
                                    Map<String, dynamic>.from(m);
                                editingGroupMessage = null;
                              });
                            }
                          },
                          onHorizontalDragCancel: () {
                            if (groupSwipeOffset != 0) {
                              setState(() {
                                groupSwipeOffset = 0;
                                groupSwipeMessageId = null;
                              });
                            }
                          },
                          child: Align(
                            alignment: mine
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              transform: Matrix4.translationValues(
                                groupSwipeMessageId == groupMessageId
                                    ? groupSwipeOffset
                                    : 0,
                                0,
                                0,
                              ),
                              margin: const EdgeInsets.only(bottom: 9),
                              padding: const EdgeInsets.all(12),
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.sizeOf(context).width * .8,
                              ),
                              decoration: BoxDecoration(
                                color: mine ? brandMint : panelSoft,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: (mine ? purple : mutedInk).withValues(
                                    alpha: .10,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: m['is_saved_contact'] == true
                                            ? () => openGroupSenderProfile(m)
                                            : null,
                                        child: CircleAvatar(
                                          radius: 13,
                                          backgroundColor: brandMint,
                                          backgroundImage:
                                              (m['avatar_url'] ?? '')
                                                  .toString()
                                                  .isNotEmpty
                                              ? MtaaCachedImageProvider(
                                                  Api.absolute(
                                                    m['avatar_url'].toString(),
                                                  ),
                                                )
                                              : null,
                                          child:
                                              (m['avatar_url'] ?? '')
                                                  .toString()
                                                  .isEmpty
                                              ? Text(
                                                  ((m['display_name'] ??
                                                                  m['full_name'] ??
                                                                  '?')
                                                              .toString()
                                                              .trim()
                                                              .isEmpty
                                                          ? '?'
                                                          : (m['display_name'] ??
                                                                    m['full_name'])
                                                                .toString()
                                                                .trim()[0])
                                                      .toUpperCase(),
                                                  style: TextStyle(
                                                    color: purple,
                                                    fontSize: 11,
                                                  ),
                                                )
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        (m['display_name'] ??
                                                m['full_name'] ??
                                                'MTAA member')
                                            .toString(),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: purple,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (m['deleted_at'] != null)
                                    Text(
                                      'This message was deleted',
                                      style: TextStyle(
                                        color: mutedInk,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  if (m['reply_body'] != null)
                                    Container(
                                      margin: const EdgeInsets.only(
                                        top: 5,
                                        bottom: 6,
                                      ),
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: mutedInk.withValues(alpha: .10),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border(
                                          left: BorderSide(
                                            color: purple,
                                            width: 3,
                                          ),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            (m['reply_sender_name'] ?? 'Reply')
                                                .toString(),
                                            style: TextStyle(
                                              color: purple,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            m['reply_body'].toString(),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: ink,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (m['deleted_at'] == null &&
                                      m['media_url'] != null &&
                                      (m['media_type'] ?? '')
                                          .toString()
                                          .startsWith('image/'))
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () {
                                          final imageUrl = Api.absolute(
                                            m['media_url'].toString(),
                                          );
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  MtaaFullScreenImagePage(
                                                    url: imageUrl,
                                                  ),
                                            ),
                                          );
                                        },
                                        child: Image(
                                          image: MtaaCachedImageProvider(
                                            Api.absolute(
                                              m['media_url'].toString(),
                                            ),
                                          ),
                                          width: 220,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => const Icon(
                                            Icons.broken_image_outlined,
                                          ),
                                        ),
                                      ),
                                    )
                                  else if (m['media_url'] != null &&
                                      (m['media_type'] ?? '')
                                          .toString()
                                          .startsWith('video/'))
                                    SizedBox(
                                      width: 220,
                                      height: 150,
                                      child: MtaaChatVideoTile(
                                        url: Api.absolute(
                                          m['media_url'].toString(),
                                        ),
                                        isActive: true,
                                        autoplay: false,
                                        onOpen: () {
                                          final videoUrl = Api.absolute(
                                            m['media_url'].toString(),
                                          );
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  MtaaFullScreenVideoPage(
                                                    url: videoUrl,
                                                  ),
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                  else if (m['media_url'] != null &&
                                      (m['media_type'] ?? '')
                                          .toString()
                                          .startsWith('audio/'))
                                    AudioMessageTile(
                                      url: Api.absolute(
                                        m['media_url'].toString(),
                                      ),
                                      label: (m['file_name'] ?? 'Voice message')
                                          .toString(),
                                    )
                                  else if (m['media_url'] != null)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.insert_drive_file_outlined,
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            (m['file_name'] ?? 'Attachment')
                                                .toString(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  if (m['edited_at'] != null &&
                                      m['deleted_at'] == null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Text(
                                        'Edited',
                                        style: TextStyle(
                                          color: mutedInk,
                                          fontSize: 10,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                  if (m['deleted_at'] == null &&
                                      m['body'].toString().isNotEmpty)
                                    Text(
                                      m['body'].toString().replaceFirst(
                                        RegExp(
                                          r'^Hello[.!]?\s*Please note this is an automated response generated by EchoSoul on behalf of the account owner\.\s*',
                                          caseSensitive: false,
                                        ),
                                        '',
                                      ),
                                      style: TextStyle(
                                        color: ink,
                                        fontSize: 16.5 * mtaaFontScale.value,
                                        height: 1.42,
                                        letterSpacing: .05,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (editingGroupMessage != null || replyingGroupMessage != null)
              Container(
                margin: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(12),
                  border: Border(left: BorderSide(color: purple, width: 3)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        editingGroupMessage != null
                            ? 'Editing message'
                            : 'Replying to ${(replyingGroupMessage?['display_name'] ?? replyingGroupMessage?['full_name'] ?? 'group member')}',
                        style: TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() {
                        editingGroupMessage = null;
                        replyingGroupMessage = null;
                        input.clear();
                      }),
                      icon: Icon(Icons.close, color: mutedInk, size: 18),
                    ),
                  ],
                ),
              ),
            if (canSend)
              SafeArea(
                top: false,
                child: recordingVoice
                    ? Padding(
                        padding: const EdgeInsets.all(10),
                        child: MtaaVoiceRecordingPanel(
                          background: panel,
                          accent: purple,
                          foreground: ink,
                          muted: mutedInk,
                          danger: activeMtaaPalette.secondary,
                          seconds: voiceSeconds,
                          levels: voiceLevels,
                          paused: voicePaused,
                          sending: sending,
                          playOnce: voicePlayOnce,
                          onPause: toggleGroupVoicePause,
                          onDelete: cancelGroupVoiceRecording,
                          onSend: toggleGroupVoice,
                          onPlayOnce: () =>
                              setState(() => voicePlayOnce = !voicePlayOnce),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(7, 8, 7, 8),
                        child: MtaaChatComposer(
                          controller: input,
                          sending: sending,
                          disabled: !canSend,
                          hasDraft: input.text.trim().isNotEmpty,
                          hintText: 'Message the group',
                          onSend: send,
                          onVoice: toggleGroupVoice,
                          onAttachment: chooseGroupAttachment,
                          onCamera: chooseGroupAttachment,
                          onEmoji: showGroupEmojiPicker,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
              )
            else
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Only group admins can send messages.',
                  style: TextStyle(color: mutedInk),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class ApiSettingsPage extends StatefulWidget {
  const ApiSettingsPage({super.key});
  @override
  State<ApiSettingsPage> createState() => _ApiSettingsPageState();
}

class _ApiSettingsPageState extends State<ApiSettingsPage> {
  late final TextEditingController url;
  bool saving = false;
  String? status;
  @override
  void initState() {
    super.initState();
    url = TextEditingController(text: Api.baseUrl);
  }

  @override
  void dispose() {
    url.dispose();
    super.dispose();
  }

  Future<void> save() async {
    setState(() => saving = true);
    try {
      await Api.setBaseUrl(url.text);
      if (mounted) {
        setState(
          () => status = 'Server address saved. Reopen the app or sign in again if you changed servers.',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => status = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Server connection')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Connect to MTAA backend',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: ink,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Paste the HTTPS ngrok forwarding address supplied by the person hosting MTAA. Do not add /api at the end.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 22),
        TextField(
          controller: url,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            prefixIcon: MtaaIcon(Icons.link),
            hintText: 'https://your-address.ngrok-free.app',
            labelText: 'Backend URL',
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: saving ? null : save,
            style: FilledButton.styleFrom(backgroundColor: purple),
            child: saving
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Save server address'),
          ),
        ),
        if (status != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              status!,
              style: TextStyle(
                color: status!.startsWith('Server address saved')
                    ? Colors.green
                    : Colors.red,
              ),
            ),
          ),
        const SizedBox(height: 22),
        const Text(
          'Current server',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        SelectableText(Api.baseUrl, style: TextStyle(color: ink)),
      ],
    ),
  );
}

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvas,
    appBar: AppBar(
      backgroundColor: canvas,
      foregroundColor: ink,
      elevation: 0,
      title: const Text('Notifications'),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: const [SoundPreferences()],
    ),
  );
}

class SoundPreferences extends StatefulWidget {
  const SoundPreferences({super.key});
  @override
  State<SoundPreferences> createState() => _SoundPreferencesState();
}

class _SoundPreferencesState extends State<SoundPreferences> {
  final Map<String, String> tones = {};
  final Map<String, bool> switches = {};
  static const toneTypes = [
    'message',
    'group',
    'call',
    'status',
    'notification',
  ];
  static const switchTypes = [
    'conversation_tones',
    'reminders',
    'high_priority',
    'reaction_notifications',
    'group_high_priority',
    'group_reactions',
    'status_high_priority',
    'status_reactions',
  ];
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      for (final k in toneTypes) {
        tones[k] = p.getString('mtaa_${k}_tone') ?? 'default';
      }
      for (final k in switchTypes) {
        switches[k] = p.getBool('mtaa_$k') ?? true;
      }
    });
  }

  Future<void> saveTone(String key, String value) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('mtaa_${key}_tone', value);
    if (mounted) setState(() => tones[key] = value);
  }

  Future<void> saveSwitch(String key, bool value) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('mtaa_$key', value);
    if (mounted) setState(() => switches[key] = value);
  }

  Widget section(String title) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(
      title.toUpperCase(),
      style: TextStyle(
        color: mutedInk,
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
      ),
    ),
  );

  Widget toggle(String key, String title, String subtitle) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    activeThumbColor: purple,
    title: Text(title, style: TextStyle(color: ink, fontSize: 15)),
    subtitle: Text(subtitle, style: TextStyle(color: mutedInk, fontSize: 12)),
    value: switches[key] ?? true,
    onChanged: (v) => saveSwitch(key, v),
  );

  Widget soundRow(String key, String label, {bool call = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: TextStyle(color: ink)),
          subtitle: Text(
            tones[key] == 'off'
                ? 'Silent'
                : (tones[key] ?? 'default') == 'default'
                ? 'Default'
                : tones[key] == 'classic'
                ? 'Classic themes'
                : 'Nature',
            style: TextStyle(color: mutedInk),
          ),
          trailing: MtaaIcon(Icons.chevron_right, color: mutedInk),
          onTap: () async {
            final selected = await showModalBottomSheet<String>(
              context: context,
              backgroundColor: panel,
              builder: (ctx) => SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      title: Text(
                        'Notification tone',
                        style: TextStyle(
                          color: ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    for (final item in const [
                      ('default', 'Default'),
                      ('classic', 'Classic themes'),
                      ('nature', 'Nature'),
                      ('off', 'Silent'),
                    ])
                      RadioListTile<String>(
                        value: item.$1,
                        groupValue: tones[key] ?? 'default',
                        activeColor: purple,
                        title: Text(item.$2, style: TextStyle(color: ink)),
                        onChanged: (v) => Navigator.pop(ctx, v),
                      ),
                  ],
                ),
              ),
            );
            if (selected != null) await saveTone(key, selected);
          },
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      section('General'),
      toggle(
        'conversation_tones',
        'Conversation tones',
        'Play sounds for incoming and outgoing messages.',
      ),
      toggle(
        'reminders',
        'Reminders',
        'Remind me about messages, calls and status updates I have not seen.',
      ),
      section('Messages'),
      soundRow('message', 'Notification tone'),
      toggle(
        'high_priority',
        'Use high priority notifications',
        'Show message previews at the top of the screen.',
      ),
      toggle(
        'reaction_notifications',
        'Reaction notifications',
        'Notify me when someone reacts to my messages.',
      ),
      section('Groups'),
      soundRow('group', 'Notification tone'),
      toggle(
        'group_high_priority',
        'Use high priority notifications',
        'Show group message previews at the top of the screen.',
      ),
      toggle(
        'group_reactions',
        'Reaction notifications',
        'Notify me about reactions in groups.',
      ),
      section('Calls'),
      soundRow('call', 'Ringtone', call: true),
      section('Status'),
      soundRow('status', 'Notification tone'),
      toggle(
        'status_high_priority',
        'Use high priority notifications',
        'Show status notifications at the top of the screen.',
      ),
      toggle(
        'status_reactions',
        'Reactions',
        'Notify me when someone likes my status.',
      ),
    ],
  );
}

class ChatPage extends StatefulWidget {
  final MtaaContact contact;
  const ChatPage({super.key, required this.contact});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final input = TextEditingController();
  final inputFocus = FocusNode();
  final searchInput = TextEditingController();
  bool searchingMessages = false;
  final AudioRecorder recorder = AudioRecorder();
  bool recordingVoice = false;
  bool voicePaused = false, voicePlayOnce = false;
  int voiceSeconds = 0;
  Timer? voiceClock;
  StreamSubscription<Amplitude>? voiceAmplitudeSub;
  List<double> voiceLevels = List<double>.filled(40, .08);
  double replyDragOffset = 0;
  int? replyDragMessageId;
  List<dynamic> callHistory = [];
  List<dynamic> messages = [];
  bool loading = true, sending = false, peerTyping = false;
  bool hasDraft = false;
  String echoSoulGhostSuggestion = '';
  Map<String, dynamic>? editingMessage;
  Map<String, dynamic>? replyingToMessage;
  String? error;
  String? peerNickname;
  bool peerOnline = false, peerBlocked = false, blockedByPeer = false;
  String chatTheme = 'default';
  String chatWallpaper = 'none';
  String? customWallpaperPath;
  bool streakWallpaperActive = false;
  Future<void> loadChatLook() async {
    final p = await SharedPreferences.getInstance();
    final k = 'mtaa_chat_${widget.contact.id}_';
    if (!mounted) return;
    setState(() {
      chatTheme =
          p.getString('${k}theme') ??
          p.getString('mtaa_default_chat_theme') ??
          'default';
      chatWallpaper =
          p.getString('${k}wallpaper') ??
          p.getString('mtaa_default_chat_wallpaper') ??
          'none';
      customWallpaperPath = p.getString('${k}custom');
    });
  }

  Future<void> saveChatLook() async {
    final p = await SharedPreferences.getInstance();
    final k = 'mtaa_chat_${widget.contact.id}_';
    await p.setString('${k}theme', chatTheme);
    await p.setString('${k}wallpaper', chatWallpaper);
    if (customWallpaperPath == null) {
      await p.remove('${k}custom');
    } else {
      await p.setString('${k}custom', customWallpaperPath!);
    }
  }

  // Conversation surfaces always inherit the active app-wide appearance.
  Color get chatMineColor => brandMint;
  Color get chatReceivedColor => panelSoft;
  Color get chatMineTextColor => ink;
  Color get chatReceivedTextColor => ink;

  Future<void> openChatSettings() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panel,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chat settings',
                      style: TextStyle(
                        color: ink,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Personal settings for $chatTitle',
                      style: TextStyle(color: mutedInk, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: MtaaIcon(Icons.history_rounded, color: purple),
              title: Text('Chat history', style: TextStyle(color: ink)),
              subtitle: Text(
                'Export or clear this conversation',
                style: TextStyle(color: mutedInk),
              ),
              onTap: () => Navigator.pop(ctx, 'history'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'wallpaper') await chooseChatWallpaper();
    if (choice == 'theme') await chooseChatTheme();
    if (choice == 'history') await openChatHistory();
  }

  Future<void> chooseChatWallpaper() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panel,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Choose wallpaper',
                style: TextStyle(
                  color: ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final item in <(String, String, Color)>[
              ('none', 'Default', canvas),
              ('emerald', 'Soft emerald', Color(0xFFE7F4EE)),
              ('ocean', 'Ocean mist', Color(0xFFE8F1FA)),
              ('sunset', 'Warm sunset', Color(0xFFFFF0E7)),
              ('midnight', 'Midnight', Color(0xFF202A39)),
            ])
              ListTile(
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: item.$3,
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                title: Text(item.$2, style: TextStyle(color: ink)),
                trailing: chatWallpaper == item.$1
                    ? MtaaIcon(Icons.check_circle, color: purple)
                    : null,
                onTap: () => Navigator.pop(ctx, item.$1),
              ),
            ListTile(
              leading: MtaaIcon(Icons.photo_library_outlined, color: purple),
              title: Text('Choose from gallery', style: TextStyle(color: ink)),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'gallery') {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
      );
      if (picked == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final f = await File(picked.path)
          .copy('${dir.path}/mtaa_chat_wallpaper_${widget.contact.id}.jpg');
      setState(() {
        chatWallpaper = 'custom';
        customWallpaperPath = f.path;
      });
    } else {
      setState(() {
        chatWallpaper = choice;
        customWallpaperPath = null;
      });
    }
    await saveChatLook();
  }

  Future<void> chooseChatTheme() async {
    const items = <(String, String, Color)>[
      ('default', 'MTAA default', Color(0xFF18B978)),
      ('emerald', 'Emerald', Color(0xFF18B978)),
      ('ocean', 'Ocean', Color(0xFF278BEA)),
      ('sunset', 'Sunset', Color(0xFFFF8757)),
      ('rose', 'Rose', Color(0xFFE65B91)),
      ('lavender', 'Lavender', Color(0xFF9270E8)),
      ('midnight', 'Midnight', Color(0xFF52698F)),
    ];
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panel,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose chat theme',
                style: TextStyle(
                  color: ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: items
                    .map(
                      (v) => InkWell(
                        onTap: () => Navigator.pop(ctx, v.$1),
                        child: SizedBox(
                          width: 86,
                          child: Column(
                            children: [
                              Container(
                                width: 70,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: v.$3.withValues(alpha: .16),
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: chatTheme == v.$1
                                        ? v.$3
                                        : mutedInk.withValues(alpha: .2),
                                    width: chatTheme == v.$1 ? 2 : 1,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 7,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Container(
                                          width: 29,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: v.$1 == 'midnight'
                                                ? const Color(0xFF29384D)
                                                : v.$1 == 'default'
                                                ? const Color(0xFFE5E9E8)
                                                : v.$3.withValues(alpha: .18),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              'Hi',
                                              style: TextStyle(
                                                fontSize: 6,
                                                color: v.$1 == 'midnight'
                                                    ? Colors.white
                                                    : const Color(0xFF18242B),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Container(
                                          width: 31,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: v.$1 == 'default'
                                                ? const Color(0xFF167A59)
                                                : v.$3,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: const Center(
                                            child: Text(
                                              'Hello',
                                              style: TextStyle(
                                                fontSize: 6,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                v.$2,
                                style: TextStyle(color: ink, fontSize: 11),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    setState(() => chatTheme = selected);
    await saveChatLook();
  }

  Future<void> openChatHistory() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panel,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Chat history',
                  style: TextStyle(
                    color: ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: MtaaIcon(Icons.ios_share_rounded, color: purple),
              title: Text('Export conversation', style: TextStyle(color: ink)),
              subtitle: Text(
                'Copy loaded messages to clipboard',
                style: TextStyle(color: mutedInk),
              ),
              onTap: () => Navigator.pop(ctx, 'export'),
            ),
            ListTile(
              leading: const MtaaIcon(
                Icons.delete_sweep_outlined,
                color: Colors.red,
              ),
              title: const Text(
                'Clear chat history',
                style: TextStyle(color: Colors.red),
              ),
              subtitle: Text(
                'Clear your view of this conversation',
                style: TextStyle(color: mutedInk),
              ),
              onTap: () => Navigator.pop(ctx, 'clear'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'export') {
      final rows = messages
          .map((raw) {
            final m = Map<String, dynamic>.from(raw as Map);
            final mine =
                (m['sender_id'] as num).toInt() ==
                (Api.me!['id'] as num).toInt();
            final who = mine ? 'You' : chatTitle;
            final body =
                m['body']?.toString() ??
                m['file_name']?.toString() ??
                'Attachment';
            return '[${m['created_at']?.toString() ?? ''}] $who: $body';
          })
          .join(String.fromCharCode(10));
      await Clipboard.setData(
        ClipboardData(
          text:
              'MTAA chat with $chatTitle${String.fromCharCode(10)}${String.fromCharCode(10)}$rows',
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Loaded conversation copied to clipboard.'),
          ),
        );
      }
    } else {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Clear chat history?'),
          content: const Text(
            'This hides the existing conversation from your chat view. The other person keeps their copy.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Clear history'),
            ),
          ],
        ),
      );
      if (yes == true) {
        try {
          await Api.request('DELETE', '/api/chats/${widget.contact.id}');
          if (mounted) setState(() => messages.clear());
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(e.toString())));
          }
        }
      }
    }
  }

  List<dynamic> get visibleMessages {
    final query = searchInput.text.trim().toLowerCase();
    if (!searchingMessages || query.isEmpty) return messages;
    return messages.where((raw) {
      final m = Map<String, dynamic>.from(raw as Map);
      return (m['body'] ?? '').toString().toLowerCase().contains(query) ||
          (m['file_name'] ?? '').toString().toLowerCase().contains(query) ||
          (m['reply_body'] ?? '').toString().toLowerCase().contains(query);
    }).toList();
  }

  String get chatTitle => peerNickname?.trim().isNotEmpty == true
      ? peerNickname!.trim()
      : widget.contact.name;
  io.Socket? socket;
  @override
  void initState() {
    super.initState();
    loadChatLook();
    loadStreakWallpaper();
    refreshPeerDetails();
    refresh();
    connectLive();
  }

  Future<void> loadStreakWallpaper() async {
    try {
      final response = await Api.get('/api/chats');
      final rows = List<dynamic>.from(response['chats'] ?? []);
      final matches = rows.whereType<Map>().where(
        (item) => item['id'].toString() == widget.contact.id.toString(),
      );
      final chat = matches.isEmpty
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(matches.first);
      if (!mounted) return;
      setState(
        () => streakWallpaperActive =
            chat['streak_active'] == true ||
            chat['streak_active'] == 1 ||
            chat['streak_active'] == '1',
      );
    } catch (_) {}
  }

  void connectLive() {
    socket = io.io(
      Api.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': Api.token})
          .build(),
    );
    socket!.onConnect((_) {});
    socket!.onConnectError((e) {
      if (mounted) {
        setState(
          () => error =
              'Live connection unavailable. Messages can still be sent.',
        );
      }
    });
    socket!.on('message:new', (data) {
      if (!mounted || data is! Map) return;
      final m = Map<String, dynamic>.from(data);
      final meId = (Api.me!['id'] as num).toInt();
      final from = (m['sender_id'] as num).toInt();
      final to = (m['recipient_id'] as num).toInt();
      if ((from == widget.contact.id && to == meId) ||
          (from == meId && to == widget.contact.id)) {
        if (!messages.any((x) => (x as Map)['id'] == m['id'])) {
          setState(() => messages.add(m));
          if (from == widget.contact.id) refreshEchoSoulSuggestion();
        }
      }
    });
    socket!.on('presence:update', (data) {
      if (!mounted ||
          data is! Map ||
          data['userId'].toString() != widget.contact.id.toString()) {
        return;
      }
      setState(() => peerOnline = data['online'] == true);
    });
    socket!.on('chat:blocked', (data) {
      if (!mounted ||
          data is! Map ||
          data['by'].toString() != widget.contact.id.toString()) {
        return;
      }
      setState(() => blockedByPeer = true);
    });
    socket!.on('typing', (data) {
      if (!mounted || data is! Map) return;
      if (data['from'].toString() == widget.contact.id.toString()) {
        setState(() => peerTyping = data['active'] == true);
      }
    });
    socket!.on('message:updated', (data) {
      if (!mounted || data is! Map) return;
      final m = Map<String, dynamic>.from(data);
      setState(() {
        final i = messages.indexWhere(
          (x) => (x as Map)['id'].toString() == m['id'].toString(),
        );
        if (i >= 0) {
          messages[i] = {
            ...Map<String, dynamic>.from(messages[i] as Map),
            ...m,
          };
        }
      });
    });
    socket!.on('message:read', (data) {
      if (!mounted || data is! Map || data['ids'] is! List) return;
      final ids = (data['ids'] as List).map((x) => x.toString()).toSet();
      setState(() {
        for (var i = 0; i < messages.length; i++) {
          final m = Map<String, dynamic>.from(messages[i] as Map);
          if (ids.contains(m['id'].toString())) {
            m['read_at'] = DateTime.now().toIso8601String();
            messages[i] = m;
          }
        }
      });
    });
    socket!.on('message:deleted', (data) {
      if (!mounted || data is! Map) return;
      final id = data['id'].toString();
      setState(() {
        final i = messages.indexWhere((x) => (x as Map)['id'].toString() == id);
        if (i >= 0) {
          messages[i] = {
            ...Map<String, dynamic>.from(messages[i] as Map),
            'body': '',
            'deleted_at':
                data['deleted_at'] ?? DateTime.now().toIso8601String(),
          };
        }
      });
    });
    socket!.connect();
  }

  @override
  void dispose() {
    voiceClock?.cancel();
    voiceAmplitudeSub?.cancel();
    socket?.dispose();
    recorder.dispose();
    input.dispose();
    inputFocus.dispose();
    searchInput.dispose();
    super.dispose();
  }

  Future<void> cancelVoiceRecording() async {
    if (!recordingVoice) return;
    try {
      await recorder.cancel();
      await voiceAmplitudeSub?.cancel();
      voiceAmplitudeSub = null;
      voiceClock?.cancel();
      if (mounted) {
        setState(() {
          recordingVoice = false;
          voicePaused = false;
          voiceSeconds = 0;
          voiceLevels = List<double>.filled(40, .08);
        });
        HapticFeedback.lightImpact();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not cancel recording: $e')),
        );
      }
    }
  }

  Future<void> toggleVoicePause() async {
    if (!recordingVoice) return;
    try {
      if (voicePaused) {
        await recorder.resume();
      } else {
        await recorder.pause();
      }
      if (mounted) setState(() => voicePaused = !voicePaused);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not ${voicePaused ? 'resume' : 'pause'} recording: $e',
            ),
          ),
        );
      }
    }
  }

  Future<void> toggleVoiceRecording() async {
    try {
      if (!recordingVoice) {
        if (!await recorder.hasPermission()) {
          throw Exception(
            'Microphone permission is required to record a voice message.',
          );
        }
        final dir = await getTemporaryDirectory();
        final path =
            '${dir.path}/mtaa_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 64000,
            sampleRate: 44100,
          ),
          path: path,
        );
        voiceSeconds = 0;
        voicePaused = false;
        voicePlayOnce = false;
        voiceLevels = List<double>.filled(40, .08);
        voiceClock?.cancel();
        await voiceAmplitudeSub?.cancel();
        voiceClock = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted && !voicePaused) setState(() => voiceSeconds++);
        });
        voiceAmplitudeSub = recorder
            .onAmplitudeChanged(const Duration(milliseconds: 90))
            .listen((a) {
              if (!mounted || voicePaused) return;
              final level = ((a.current + 55) / 55).clamp(.05, 1.0).toDouble();
              setState(() => voiceLevels = [...voiceLevels.skip(1), level]);
            });
        if (mounted) setState(() => recordingVoice = true);
      } else {
        final path = await recorder.stop();
        voiceClock?.cancel();
        await voiceAmplitudeSub?.cancel();
        voiceAmplitudeSub = null;
        if (mounted) {
          setState(() {
            recordingVoice = false;
            voicePaused = false;
          });
        }
        if (path == null) return;
        setState(() => sending = true);
        final uploaded = await Api.uploadFile(path);
        final result = await Api.post('/api/messages', {
          'recipientId': widget.contact.id,
          'body': '',
          'mediaUrl': uploaded['url'],
          'mediaType': uploaded['mimeType'],
          'fileName': 'Voice message.m4a',
        });
        if (mounted) setState(() => messages.add(result['message']));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
      if (recordingVoice) {
        await recorder.cancel();
        if (mounted) setState(() => recordingVoice = false);
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> refreshPeerDetails() async {
    try {
      final r = await Api.get('/api/chats/${widget.contact.id}');
      if (!mounted) return;
      setState(() {
        peerNickname = r['nickname']?.toString();
        peerOnline = r['online'] == true;
        peerBlocked = r['blocked'] == true;
        blockedByPeer = r['blockedBy'] == true;
      });
    } catch (_) {}
  }

  Future<void> refresh() async {
    try {
      final r = await Api.get('/api/messages/' + widget.contact.id.toString());
      if (mounted) {
        setState(() {
          messages = List<dynamic>.from(r['messages'] as List);
          error = null;
        });
      }
      unawaited(refreshEchoSoulSuggestion());
      unawaited(refreshCallHistory());
      unawaited(
        Api.post(
          '/api/messages/' + widget.contact.id.toString() + '/read',
          {},
        ).then((_) {}).catchError((_) {}),
      );
    } catch (e) {
      if (mounted)
        setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> refreshCallHistory() async {
    try {
      final cr = await Api.get('/api/calls');
      final all = List<dynamic>.from(cr['calls'] as List);
      final peer = all.where((raw) {
        final c = Map<String, dynamic>.from(raw as Map);
        return (c['caller_id'] as num).toInt() == widget.contact.id ||
            (c['callee_id'] as num).toInt() == widget.contact.id;
      }).toList();
      if (mounted) setState(() => callHistory = peer);
    } catch (_) {}
  }

  Future<void> refreshEchoSoulSuggestion() async {
    if (!mounted || input.text.trim().isNotEmpty || messages.isEmpty) return;
    final latest = Map<String, dynamic>.from(messages.last as Map);
    final isIncomingText =
        latest['sender_id']?.toString() == widget.contact.id.toString() &&
        latest['deleted_at'] == null &&
        latest['media_url'] == null &&
        (latest['body'] ?? '').toString().trim().isNotEmpty;
    if (!isIncomingText) return;
    try {
      final result = await Api.post(
        '/api/echosoul/suggest/${widget.contact.id}',
        {'incomingMessage': latest['body'].toString()},
      );
      if (!mounted || input.text.trim().isNotEmpty) return;
      final suggestion = (result['suggestion'] ?? '').toString().trim();
      if (suggestion.isNotEmpty) {
        setState(() => echoSoulGhostSuggestion = suggestion);
      }
    } catch (_) {
      // No trained EchoSoul profile or service available: keep the normal hint.
    }
  }

  Future<void> send() async {
    final body = input.text.trim();
    if (body.isEmpty || sending) return;
    final editing = editingMessage;
    if (editing != null) {
      setState(() => sending = true);
      try {
        final r = await Api.request('PATCH', '/api/messages/${editing['id']}', {
          'body': body,
        });
        final updated = Map<String, dynamic>.from(r['message']);
        if (!mounted) return;
        setState(() {
          final i = messages.indexWhere(
            (x) => (x as Map)['id'].toString() == editing['id'].toString(),
          );
          if (i >= 0) {
            messages[i] = {
              ...Map<String, dynamic>.from(messages[i] as Map),
              ...updated,
            };
          }
          editingMessage = null;
          input.clear();
          hasDraft = false;
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceFirst('Exception: ', '')),
            ),
          );
        }
      } finally {
        if (mounted) setState(() => sending = false);
      }
      return;
    }
    final pendingId = 'pending-${DateTime.now().microsecondsSinceEpoch}';
    final pending = {
      'id': pendingId,
      'sender_id': Api.me!['id'],
      'recipient_id': widget.contact.id,
      'body': body,
      'created_at': DateTime.now().toIso8601String(),
      'pending': true,
    };
    setState(() {
      sending = true;
      messages.add(pending);
    });
    input.clear();
    if (mounted) setState(() => hasDraft = false);
    socket?.emit('typing:stop', {'to': widget.contact.id});
    try {
      final r = await Api.post('/api/messages', {
        'recipientId': widget.contact.id,
        'body': body,
        if (replyingToMessage != null) 'replyToId': replyingToMessage!['id'],
      });
      if (mounted) {
        final m = r['message'];
        setState(() {
          messages.removeWhere(
            (x) => x['id'] == pendingId || x['id'] == m['id'],
          );
          messages.add(m);
          replyingToMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => messages.removeWhere((x) => (x as Map)['id'] == pendingId),
        );
        input.text = body;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<bool> requestGalleryAccess() async {
    if (!Platform.isAndroid && !Platform.isIOS) return true;
    final permissions = await [Permission.photos, Permission.videos].request();
    final photo = permissions[Permission.photos];
    final video = permissions[Permission.videos];
    final allowed =
        (photo?.isGranted ?? false) ||
        (photo?.isLimited ?? false) ||
        (video?.isGranted ?? false) ||
        (video?.isLimited ?? false);
    if (allowed) return true;
    if (!mounted) return false;
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: MtaaIcon(Icons.photo_library_outlined, color: purple, size: 34),
        title: const Text('Allow photo and video access'),
        content: const Text(
          'MTAA needs permission to access the photos and videos you choose to share. You can allow access to selected items or your full gallery in system settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (openSettings == true) await openAppSettings();
    return false;
  }

  Future<void> chooseCameraPhoto() async {
    if (sending) return;
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 90,
        maxWidth: 2048,
      );
      if (file == null || !mounted) return;
      setState(() => sending = true);
      final uploaded = await Api.uploadFile(file.path);
      final result = await Api.post('/api/messages', {
        'recipientId': widget.contact.id,
        'body': '',
        'mediaUrl': uploaded['url'],
        'mediaType': uploaded['mimeType'],
        'fileName': file.name,
      });
      if (mounted) setState(() => messages.add(result['message']));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> showChatEmojiPicker() async {
    const emojis = [
      '\u{1F600}',
      '\u{1F602}',
      '\u{1F970}',
      '\u{1F60D}',
      '\u{1F60A}',
      '\u{1F609}',
      '\u{1F62D}',
      '\u{1F605}',
      '\u{1F60E}',
      '\u{1F92D}',
      '\u{1F64F}',
      '\u{2764}\u{FE0F}',
      '\u{1F525}',
      '\u{1F44D}',
      '\u{1F44F}',
      '\u{1F389}',
      '\u{1F60F}',
      '\u{1F979}',
      '\u{1F622}',
      '\u{1F64C}',
      '\u{1F4AF}',
      '\u{2728}',
      '\u{1F91D}',
      '\u{1F4AA}',
      '\u{1F923}',
      '\u{1F634}',
      '\u{1F914}',
      '\u{1F607}',
      '\u{1F60B}',
      '\u{1F929}',
      '\u{1F61D}',
      '\u{1F4AC}',
      '\u{1F338}',
      '\u{2600}\u{FE0F}',
      '\u{1F3A8}',
      '\u{1F44B}',
      '\u{1F4AA}',
      '\u{1F44C}',
      '\u{1FAF6}',
    ];
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panel,
      isScrollControlled: false,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: emojis
                .map(
                  (emoji) => InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.pop(ctx, emoji),
                    child: SizedBox(
                      width: 42,
                      height: 42,
                      child: Center(
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 27),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
    if (selected == null || !mounted) return;
    final value = input.value;
    final start = value.selection.start < 0
        ? value.text.length
        : value.selection.start;
    final end = value.selection.end < 0 ? start : value.selection.end;
    final text = value.text.replaceRange(start, end, selected);
    input.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: start + selected.length),
    );
    setState(() => hasDraft = text.trim().isNotEmpty);
    inputFocus.requestFocus();
  }

  Future<void> chooseAttachment() async {
    if (sending) return;
    final selection = await MtaaChatAttachmentPicker.show(
      context,
      loadContacts: () async {
        final result = await Api.get('/api/contacts');
        return List<dynamic>.from(result['contacts'] ?? []);
      },
    );
    if (selection == null || !mounted) return;
    try {
      setState(() => sending = true);
      Map<String, dynamic> result;
      if (selection.file != null) {
        final file = selection.file!;
        final uploaded = await Api.uploadFile(file.path);
        result = await Api.post('/api/messages', {
          'recipientId': widget.contact.id,
          'body': '',
          'mediaUrl': uploaded['url'],
          'mediaType': uploaded['mimeType'],
          'fileName': file.name,
        });
      } else {
        final body = selection.body ?? '';
        if (body.startsWith('MTAA_POLL::')) {
          final poll = Map<String, dynamic>.from(
            jsonDecode(body.substring(11)) as Map,
          );
          result = await Api.post('/api/polls', {
            'recipientId': widget.contact.id,
            'question': poll['question'],
            'options': poll['options'],
          });
        } else {
          result = await Api.post('/api/messages', {
            'recipientId': widget.contact.id,
            'body': body,
          });
        }
      }
      if (mounted) setState(() => messages.add(result['message']));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> messageActions(Map<String, dynamic> m) async {
    if (m['deleted_at'] != null ||
        (m['sender_id'] as num).toInt() != (Api.me!['id'] as num).toInt()) {
      return;
    }
    final createdAt = DateTime.tryParse(m['created_at']?.toString() ?? '');
    final age = createdAt == null
        ? null
        : DateTime.now().difference(createdAt.toLocal());
    final canEdit =
        age != null && !age.isNegative && age <= const Duration(minutes: 10);
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canEdit)
              ListTile(
                leading: const MtaaIcon(Icons.edit_outlined),
                title: const Text('Edit message'),
                subtitle: const Text('Available for 10 minutes after sending'),
                onTap: () => Navigator.pop(ctx, 'edit'),
              ),
            ListTile(
              leading: const MtaaIcon(Icons.delete_outline, color: Colors.red),
              title: const Text('Delete message'),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'edit') {
      setState(() {
        editingMessage = Map<String, dynamic>.from(m);
        input.text = m['body'].toString();
        input.selection = TextSelection.collapsed(offset: input.text.length);
      });
      FocusScope.of(context).requestFocus(inputFocus);
    } else {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete message?'),
          content: const Text('This removes the message for both people.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
      if (yes != true) return;
      try {
        await Api.request('DELETE', '/api/messages/${m['id']}');
        if (mounted) {
          setState(
            () =>
                messages[messages.indexWhere(
                  (x) => (x as Map)['id'].toString() == m['id'].toString(),
                )] = {
                  ...m,
                  'body': '',
                  'deleted_at': DateTime.now().toIso8601String(),
                },
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceFirst('Exception: ', '')),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 68,
      backgroundColor: canvas,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 0,
      title: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatContactProfilePage(
                contact: widget.contact,
                onSearch: () {
                  Navigator.pop(context);
                  setState(() {
                    searchingMessages = true;
                    searchInput.clear();
                  });
                },
                onRefresh: () {
                  Navigator.pop(context);
                  refresh();
                },
                onChatSettings: () {
                  Navigator.pop(context);
                  openChatSettings();
                },
              ),
            ),
          );
          await refreshPeerDetails();
        },
        child: Row(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: brandMint,
                  backgroundImage:
                      widget.contact.avatarUrl != null &&
                          widget.contact.avatarUrl!.isNotEmpty
                      ? MtaaCachedImageProvider(
                          Api.absolute(widget.contact.avatarUrl!),
                        )
                      : null,
                  child:
                      widget.contact.avatarUrl == null ||
                          widget.contact.avatarUrl!.isEmpty
                      ? Text(
                          widget.contact.name.isEmpty
                              ? '?'
                              : widget.contact.name[0].toUpperCase(),
                          style: TextStyle(
                            color: purple,
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      : null,
                ),
                if (peerOnline)
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF20C86B),
                      shape: BoxShape.circle,
                      border: Border.all(color: canvas, width: 2),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    chatTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    peerTyping
                        ? 'typing...'
                        : (peerOnline ? 'online' : 'tap for contact info'),
                    style: TextStyle(
                      fontSize: 11,
                      color: mutedInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Voice call',
          icon: const MtaaIcon(Icons.call_outlined),
          onPressed: peerBlocked || blockedByPeer
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CallPage(
                      peerId: widget.contact.id,
                      peerName: widget.contact.name,
                      mediaType: 'audio',
                    ),
                  ),
                ),
        ),
        IconButton(
          tooltip: 'Video call',
          icon: const MtaaIcon(Icons.videocam_outlined),
          onPressed: peerBlocked || blockedByPeer
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CallPage(
                      peerId: widget.contact.id,
                      peerName: widget.contact.name,
                      mediaType: 'video',
                    ),
                  ),
                ),
        ),
      ],
    ),
    backgroundColor: canvas,
    body: Container(
      color: canvas,
      child: Column(
        children: [
          if (callHistory.isNotEmpty)
            SizedBox(
              height: 78,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: callHistory.length.clamp(0, 8),
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final call = Map<String, dynamic>.from(
                    callHistory[index] as Map,
                  );
                  final video = call['media_type'] == 'video';
                  final missed =
                      call['status'] == 'missed' ||
                      call['status'] == 'rejected';
                  final date = DateTime.tryParse(
                    (call['started_at'] ?? '').toString(),
                  );
                  final label = missed
                      ? 'Missed ${video ? 'video' : 'voice'} call'
                      : '${video ? 'Video' : 'Voice'} call';
                  return Container(
                    width: 235,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: mutedInk.withValues(alpha: .13),
                      ),
                    ),
                    child: Row(
                      children: [
                        MtaaIcon(
                          missed
                              ? Icons.call_missed_rounded
                              : (video
                                    ? Icons.videocam_rounded
                                    : Icons.call_rounded),
                          color: missed ? Colors.red : purple,
                          size: 21,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                date == null
                                    ? ''
                                    : TimeOfDay.fromDateTime(date.toLocal())
                                          .format(context),
                                style: TextStyle(color: mutedInk, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Call back',
                          visualDensity: VisualDensity.compact,
                          onPressed: peerBlocked || blockedByPeer
                              ? null
                              : () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CallPage(
                                      peerId: widget.contact.id,
                                      peerName: chatTitle,
                                      mediaType: video ? 'video' : 'audio',
                                    ),
                                  ),
                                ),
                          icon: MtaaIcon(
                            video
                                ? Icons.video_call_rounded
                                : Icons.call_rounded,
                            color: purple,
                            size: 21,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          if (searchingMessages)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
              child: TextField(
                controller: searchInput,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: ink),
                decoration: InputDecoration(
                  hintText: 'Search messages and attachments',
                  prefixIcon: const MtaaIcon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    onPressed: () {
                      searchInput.clear();
                      setState(() {});
                    },
                    icon: const MtaaIcon(Icons.close_rounded),
                  ),
                  filled: true,
                  fillColor: panelSoft,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : error != null && messages.isEmpty
                ? Center(child: Text(error!))
                : Stack(
                    children: [
                      if (streakWallpaperActive)
                        const Positioned.fill(child: StreakBurningWallpaper()),
                      ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: visibleMessages.length,
                        itemBuilder: (c, i) {
                          final m = Map<String, dynamic>.from(
                            visibleMessages[i] as Map,
                          );
                          final mine =
                              (m['sender_id'] as num).toInt() ==
                              (Api.me!['id'] as num).toInt();
                          final bubbleTextColor = mine
                              ? chatMineTextColor
                              : chatReceivedTextColor;
                          return GestureDetector(
                            onLongPress: mine && m['deleted_at'] == null
                                ? () => messageActions(m)
                                : null,
                            onHorizontalDragUpdate: (details) {
                              if (m['deleted_at'] == null) {
                                setState(() {
                                  replyDragMessageId = int.tryParse(
                                    m['id'].toString(),
                                  );
                                  replyDragOffset =
                                      (replyDragOffset + details.delta.dx)
                                          .clamp(-76.0, 76.0);
                                });
                              }
                            },
                            onHorizontalDragEnd: (details) {
                              final shouldReply =
                                  replyDragOffset.abs() >= 52 &&
                                  m['deleted_at'] == null;
                              setState(() {
                                replyDragOffset = 0;
                                replyDragMessageId = null;
                              });
                              if (shouldReply) {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  replyingToMessage = Map<String, dynamic>.from(
                                    m,
                                  );
                                  editingMessage = null;
                                });
                                inputFocus.requestFocus();
                              }
                            },
                            onHorizontalDragCancel: () {
                              if (replyDragOffset != 0) {
                                setState(() {
                                  replyDragOffset = 0;
                                  replyDragMessageId = null;
                                });
                              }
                            },
                            child: Align(
                              alignment: mine
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                transform: Matrix4.translationValues(
                                  replyDragMessageId ==
                                          int.tryParse(m['id'].toString())
                                      ? replyDragOffset
                                      : 0,
                                  0,
                                  0,
                                ),
                                margin: const EdgeInsets.only(bottom: 11),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 12,
                                ),
                                constraints: BoxConstraints(
                                  maxWidth: MediaQuery.sizeOf(c).width * .78,
                                ),
                                decoration: BoxDecoration(
                                  color: mine
                                      ? chatMineColor
                                      : chatReceivedColor,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(19),
                                    topRight: const Radius.circular(19),
                                    bottomLeft: Radius.circular(mine ? 19 : 5),
                                    bottomRight: Radius.circular(mine ? 5 : 19),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF173B35)
                                          .withValues(alpha: .045),
                                      blurRadius: 12,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (m['is_ai_generated'] == true ||
                                        m['is_ai_generated'] == 1 ||
                                        m['is_ai_generated'] == '1')
                                      Align(
                                        alignment: Alignment.topRight,
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 4,
                                          ),
                                          child: Tooltip(
                                            message: 'AI-generated by EchoSoul',
                                            child: const Icon(
                                              Icons.auto_awesome_rounded,
                                              size: 15,
                                              color: Color(0xFFB58CFF),
                                            ),
                                          ),
                                        ),
                                      ),
                                    if (m['deleted_at'] != null)
                                      Text(
                                        'This message was deleted',
                                        style: TextStyle(
                                          color: bubbleTextColor,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      )
                                    else ...[
                                      if (m['reply_to_id'] != null)
                                        Container(
                                          width: double.infinity,
                                          margin: const EdgeInsets.only(
                                            bottom: 7,
                                          ),
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: purple.withValues(
                                              alpha: .08,
                                            ),
                                            border: Border(
                                              left: BorderSide(
                                                color: bubbleTextColor,
                                                width: 3,
                                              ),
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                m['reply_sender_id']
                                                            ?.toString() ==
                                                        Api.me!['id'].toString()
                                                    ? 'You'
                                                    : widget.contact.name,
                                                style: TextStyle(
                                                  color: bubbleTextColor,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              Text(
                                                (m['reply_body'] ??
                                                        'Attachment')
                                                    .toString(),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: bubbleTextColor,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      if (m['media_url'] != null &&
                                          (m['media_type'] ?? '')
                                              .toString()
                                              .startsWith('image/'))
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: Image(
                                            image: MtaaCachedImageProvider(
                                              Api.absolute(
                                                m['media_url'].toString(),
                                              ),
                                            ),
                                            width: 220,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                const MtaaIcon(
                                                  Icons.broken_image_outlined,
                                                ),
                                          ),
                                        )
                                      else if (m['media_url'] != null &&
                                          (m['media_type'] ?? '')
                                              .toString()
                                              .startsWith('video/'))
                                        SizedBox(
                                          width: 220,
                                          height: 150,
                                          child: MtaaChatVideoTile(
                                            url: Api.absolute(
                                              m['media_url'].toString(),
                                            ),
                                            isActive: true,
                                            autoplay: false,
                                            onOpen: () {
                                              final videoUrl = Api.absolute(
                                                m['media_url'].toString(),
                                              );
                                              Navigator.of(context).push(
                                                MaterialPageRoute<void>(
                                                  builder: (_) =>
                                                      MtaaFullScreenVideoPage(
                                                        url: videoUrl,
                                                      ),
                                                ),
                                              );
                                            },
                                          ),
                                        )
                                      else if (m['media_url'] != null &&
                                          (m['media_type'] ?? '')
                                              .toString()
                                              .startsWith('audio/'))
                                        AudioMessageTile(
                                          url: Api.absolute(
                                            m['media_url'].toString(),
                                          ),
                                          label:
                                              (m['file_name'] ??
                                                      'Voice message')
                                                  .toString(),
                                        )
                                      else if (m['media_url'] != null)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            MtaaIcon(
                                              (m['media_type'] ?? '')
                                                      .toString()
                                                      .startsWith('video/')
                                                  ? Icons.play_circle_outline
                                                  : (m['media_type'] ?? '')
                                                        .toString()
                                                        .startsWith('audio/')
                                                  ? Icons.audiotrack
                                                  : Icons
                                                        .insert_drive_file_outlined,
                                              color: bubbleTextColor,
                                              size: 30,
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: Text(
                                                (m['file_name'] ?? 'Attachment')
                                                    .toString(),
                                                style: TextStyle(color: ink),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (m['body'].toString().startsWith(
                                        'MTAA_POLL::',
                                      ))
                                        PollMessageCard(
                                          messageId: (m['id'] as num).toInt(),
                                          raw: m['body'].toString().substring(
                                            11,
                                          ),
                                        )
                                      else if (m['body'].toString().startsWith(
                                        'MTAA_CONTACT::',
                                      ))
                                        _SharedInfoCard(
                                          title: 'Contact',
                                          icon: Icons.person_rounded,
                                          data: m['body'].toString().substring(
                                            14,
                                          ),
                                        )
                                      else if (m['body'].toString().startsWith(
                                        'MTAA_LOCATION::',
                                      ))
                                        _SharedInfoCard(
                                          title: 'Live location',
                                          icon: Icons.location_on_rounded,
                                          data: m['body'].toString().substring(
                                            15,
                                          ),
                                        )
                                      else if (m['body'].toString().startsWith(
                                        'MTAA_CATALOG::',
                                      ))
                                        _SharedInfoCard(
                                          title: 'Catalogue item',
                                          icon: Icons.storefront_rounded,
                                          data: m['body'].toString().substring(
                                            14,
                                          ),
                                        )
                                      else if (m['body'].toString().isNotEmpty)
                                        Text(
                                          m['body'].toString().replaceFirst(
                                            RegExp(
                                              r'^Hello[.!]?\s*Please note this is an automated response generated by EchoSoul on behalf of the account owner\.\s*',
                                              caseSensitive: false,
                                            ),
                                            '',
                                          ),
                                          style: TextStyle(
                                            color: ink,
                                            fontSize:
                                                16.5 * mtaaFontScale.value,
                                            height: 1.42,
                                            letterSpacing: .05,
                                          ),
                                        ),
                                    ],
                                    if (m['edited_at'] != null &&
                                        m['deleted_at'] == null)
                                      const Text(
                                        'edited',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    if (mine && m['deleted_at'] == null)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text(
                                            ' ',
                                            style: TextStyle(fontSize: 10),
                                          ),
                                          MtaaIcon(
                                            m['read_at'] != null
                                                ? Icons.done_all
                                                : Icons.done,
                                            size: 14,
                                            color: m['read_at'] != null
                                                ? Colors.blue
                                                : Colors.grey,
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
              decoration: BoxDecoration(
                color: panel,
                border: Border(
                  top: BorderSide(
                    color: isMtaaLight
                        ? const Color(0xFFE7EFEC)
                        : const Color(0xFF26343B),
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (replyingToMessage != null && editingMessage == null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 7),
                      padding: const EdgeInsets.fromLTRB(10, 5, 4, 5),
                      decoration: BoxDecoration(
                        color: brandMint,
                        borderRadius: BorderRadius.circular(11),
                        border: Border(
                          left: BorderSide(color: purple, width: 3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  replyingToMessage!['sender_id']?.toString() ==
                                          Api.me!['id'].toString()
                                      ? 'Replying to yourself'
                                      : 'Replying to ${widget.contact.name}',
                                  style: TextStyle(
                                    color: purple,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                  ),
                                ),
                                Text(
                                  (replyingToMessage!['body'] ??
                                          replyingToMessage!['file_name'] ??
                                          'Attachment')
                                      .toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: ink, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                setState(() => replyingToMessage = null),
                            icon: MtaaIcon(
                              Icons.close,
                              color: mutedInk,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (editingMessage != null)
                    Row(
                      children: [
                        const MtaaIcon(
                          Icons.edit_rounded,
                          size: 16,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Editing message',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Cancel edit',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(() {
                            editingMessage = null;
                            input.clear();
                          }),
                          icon: const MtaaIcon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                  if (recordingVoice)
                    MtaaVoiceRecordingPanel(
                      background: panel,
                      accent: purple,
                      foreground: ink,
                      muted: mutedInk,
                      danger: activeMtaaPalette.secondary,
                      seconds: voiceSeconds,
                      levels: voiceLevels,
                      paused: voicePaused,
                      sending: sending,
                      playOnce: voicePlayOnce,
                      onPause: toggleVoicePause,
                      onDelete: cancelVoiceRecording,
                      onSend: toggleVoiceRecording,
                      onPlayOnce: () =>
                          setState(() => voicePlayOnce = !voicePlayOnce),
                    )
                  else
                    MtaaChatComposer(
                      controller: input,
                      focusNode: inputFocus,
                      sending: sending,
                      disabled: peerBlocked || blockedByPeer,
                      hasDraft: hasDraft,
                      editing: editingMessage != null,
                      hintText: editingMessage != null
                          ? 'Edit message'
                          : (echoSoulGhostSuggestion.isNotEmpty &&
                                    input.text.isEmpty
                                ? echoSoulGhostSuggestion
                                : 'Message'),
                      onSend: send,
                      onVoice: toggleVoiceRecording,
                      onAttachment: chooseAttachment,
                      onCamera: chooseCameraPhoto,
                      onEmoji: showChatEmojiPicker,
                      onTap: () {
                        if (input.text.isEmpty &&
                            echoSoulGhostSuggestion.isNotEmpty) {
                          input.value = TextEditingValue(
                            text: echoSoulGhostSuggestion,
                            selection: TextSelection.collapsed(
                              offset: echoSoulGhostSuggestion.length,
                            ),
                          );
                          setState(() => hasDraft = true);
                        }
                      },
                      onChanged: (v) {
                        final nextDraft = v.trim().isNotEmpty;
                        if (hasDraft != nextDraft) {
                          setState(() => hasDraft = nextDraft);
                        }
                        if (nextDraft) {
                          socket?.emit('typing:start', {
                            'to': widget.contact.id,
                          });
                        } else {
                          socket?.emit('typing:stop', {
                            'to': widget.contact.id,
                          });
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class ChatContactProfilePage extends StatefulWidget {
  final MtaaContact contact;
  final VoidCallback? onSearch;
  final VoidCallback? onRefresh;
  final VoidCallback? onChatSettings;
  const ChatContactProfilePage({
    super.key,
    required this.contact,
    this.onSearch,
    this.onRefresh,
    this.onChatSettings,
  });
  @override
  State<ChatContactProfilePage> createState() => _ChatContactProfilePageState();
}

class _ChatContactProfilePageState extends State<ChatContactProfilePage> {
  Map<String, dynamic> details = {};
  bool loading = true, busy = false;
  final nickname = TextEditingController();
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    nickname.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final r = await Api.get('/api/chats/${widget.contact.id}');
      if (!mounted) return;
      setState(() => details = r);
      nickname.text = (r['nickname'] ?? '').toString();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> saveNickname() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final r = await Api.patch('/api/chats/${widget.contact.id}', {
        'nickname': nickname.text.trim(),
      });
      if (!mounted) return;
      setState(() => details['nickname'] = r['nickname']);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nickname saved. Only you can see it.')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> toggleBlock() async {
    if (busy) return;
    final blocked = details['blocked'] == true;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          blocked
              ? 'Unblock ${widget.contact.name}?'
              : 'Block ${widget.contact.name}?',
        ),
        content: Text(
          blocked ? 'They will be able to message and call you again.' : 'They will no longer be able to message or call you, and you will not be able to message or call them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(blocked ? 'Unblock' : 'Block'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    setState(() => busy = true);
    try {
      if (blocked) {
        await Api.request('DELETE', '/api/chats/${widget.contact.id}/block');
      } else {
        await Api.post('/api/chats/${widget.contact.id}/block', {});
      }
      await load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> deleteChat() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this chat?'),
        content: const Text(
          'This removes the conversation from your chat view only. The other person keeps their copy. New messages can make the chat appear again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete chat',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (yes != true) return;
    setState(() => busy = true);
    try {
      await Api.request('DELETE', '/api/chats/${widget.contact.id}');
      if (!mounted) return;
      final nav = Navigator.of(context);
      nav.pop();
      nav.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocked = details['blocked'] == true;
    final blockedBy = details['blockedBy'] == true;
    final online = details['online'] == true;
    final about =
        (details['contact'] is Map ? details['contact']['about'] : null)
            ?.toString();
    Widget actionButton(
      IconData icon,
      String label,
      VoidCallback? onTap,
    ) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: panel, shape: BoxShape.circle),
                child: MtaaIcon(icon, color: onTap == null ? mutedInk : purple),
              ),
              const SizedBox(height: 6),
              Text(label, style: TextStyle(color: ink, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
    Widget row(
      IconData icon,
      String title, {
      String? subtitle,
      VoidCallback? onTap,
      Color? color,
      Widget? trailing,
    }) => ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: MtaaIcon(icon, color: color ?? mutedInk, size: 21),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? ink,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, style: TextStyle(color: mutedInk, fontSize: 11)),
      trailing: trailing,
      onTap: onTap,
    );
    Widget heading(String value) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        value,
        style: TextStyle(
          color: mutedInk,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        backgroundColor: canvas,
        elevation: 0,
        title: const Text('Contact info'),
        actions: [
          IconButton(
            tooltip: 'Edit nickname',
            onPressed: () async {
              final saved = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Set nickname'),
                  content: TextField(
                    controller: nickname,
                    autofocus: true,
                    maxLength: 40,
                    decoration: const InputDecoration(hintText: 'Nickname'),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              );
              if (saved == true) await saveNickname();
            },
            icon: const MtaaIcon(Icons.edit_outlined),
          ),
        ],
      ),
      body: loading
          ? Center(child: CircularProgressIndicator(color: purple))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                const SizedBox(height: 10),
                Center(
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: brandMint,
                        backgroundImage:
                            widget.contact.avatarUrl != null &&
                                widget.contact.avatarUrl!.isNotEmpty
                            ? MtaaCachedImageProvider(
                                Api.absolute(widget.contact.avatarUrl!),
                              )
                            : null,
                        child:
                            widget.contact.avatarUrl == null ||
                                widget.contact.avatarUrl!.isEmpty
                            ? Text(
                                widget.contact.name.isEmpty
                                    ? '?'
                                    : widget.contact.name[0].toUpperCase(),
                                style: TextStyle(
                                  fontSize: 36,
                                  color: purple,
                                  fontWeight: FontWeight.w900,
                                ),
                              )
                            : null,
                      ),
                      if (online)
                        Container(
                          width: 17,
                          height: 17,
                          decoration: BoxDecoration(
                            color: const Color(0xFF20C86B),
                            shape: BoxShape.circle,
                            border: Border.all(color: canvas, width: 3),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    widget.contact.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    online ? 'online' : widget.contact.phone,
                    style: TextStyle(
                      color: online ? const Color(0xFF20A65A) : mutedInk,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    actionButton(
                      Icons.call_outlined,
                      'Voice',
                      blocked || blockedBy
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CallPage(
                                  peerId: widget.contact.id,
                                  peerName: widget.contact.name,
                                  mediaType: 'audio',
                                ),
                              ),
                            ),
                    ),
                    actionButton(
                      Icons.videocam_outlined,
                      'Video',
                      blocked || blockedBy
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CallPage(
                                  peerId: widget.contact.id,
                                  peerName: widget.contact.name,
                                  mediaType: 'video',
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
                if (about != null && about.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: mutedInk.withValues(alpha: .18),
                        ),
                      ),
                    ),
                    child: Text(
                      about,
                      style: TextStyle(color: mutedInk, fontSize: 13),
                    ),
                  ),
                ],
                Divider(color: mutedInk.withValues(alpha: .22)),
                heading('PERSONAL DETAILS'),
                row(
                  Icons.edit_outlined,
                  'Nickname',
                  subtitle: nickname.text.trim().isEmpty
                      ? 'Set a name only you can see'
                      : nickname.text.trim(),
                  trailing: const MtaaIcon(Icons.chevron_right),
                  onTap: busy
                      ? null
                      : () async {
                          final saved = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Set nickname'),
                              content: TextField(
                                controller: nickname,
                                autofocus: true,
                                maxLength: 40,
                                decoration: const InputDecoration(
                                  hintText: 'Nickname',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Save'),
                                ),
                              ],
                            ),
                          );
                          if (saved == true) await saveNickname();
                        },
                ),
                Divider(color: mutedInk.withValues(alpha: .22)),
                heading('CHAT CONTROLS'),
                row(
                  Icons.tune_rounded,
                  'Chat settings',
                  subtitle: 'Conversation history and personal controls',
                  onTap: widget.onChatSettings,
                ),
                row(
                  Icons.search_rounded,
                  'Search messages',
                  subtitle: 'Find messages and shared attachments',
                  onTap: widget.onSearch,
                ),
                row(
                  Icons.refresh_rounded,
                  'Refresh conversation',
                  subtitle: 'Reload messages and contact status',
                  onTap: widget.onRefresh,
                ),
                Divider(color: mutedInk.withValues(alpha: .22)),
                heading('SAFETY'),
                row(
                  blocked ? Icons.lock_open_outlined : Icons.block,
                  blocked ? 'Unblock contact' : 'Block contact',
                  subtitle: blocked
                      ? 'Allow messages and calls again'
                      : 'Block messages and calls in both directions',
                  color: blocked ? ink : Colors.red,
                  onTap: busy ? null : toggleBlock,
                ),
                if (blockedBy)
                  row(
                    Icons.info_outline,
                    'This person has blocked you',
                    subtitle: 'You cannot message or call them.',
                  ),
                row(
                  Icons.delete_outline,
                  'Delete chat',
                  subtitle: 'Remove this conversation from your chat view',
                  color: Colors.red,
                  onTap: busy ? null : deleteChat,
                ),
                if (busy)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Center(
                      child: CircularProgressIndicator(color: purple),
                    ),
                  ),
              ],
            ),
    );
  }
}

class PrivacySettingsPage extends StatefulWidget {
  const PrivacySettingsPage({super.key});
  @override
  State<PrivacySettingsPage> createState() => _PrivacySettingsPageState();
}

class _PrivacySettingsPageState extends State<PrivacySettingsPage> {
  final Map<String, dynamic> values = {
    'status_visibility': 'contacts',
    'last_seen': 'contacts',
    'online_status': 'same_as_last_seen',
    'profile_photo': 'contacts',
    'about_visibility': 'contacts',
    'group_add': 'contacts',
    'read_receipts': 1,
    'silence_unknown_callers': 0,
    'default_disappearing': 'off',
    'protect_ip_calls': 0,
  };
  bool loading = true;
  final Set<String> saving = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final result = await Api.get('/api/privacy');
      if (mounted) {
        setState(() {
          values.addAll(Map<String, dynamic>.from(result['settings'] as Map));
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> _save(String key, dynamic value) async {
    final previous = values[key];
    setState(() {
      values[key] = value;
      saving.add(key);
    });
    try {
      final result = await Api.patch('/api/privacy', {key: value});
      if (mounted) {
        setState(
          () => values.addAll(
            Map<String, dynamic>.from(result['settings'] as Map),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => values[key] = previous);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => saving.remove(key));
    }
  }

  Widget _section(String title, String subtitle, IconData icon) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: brandMint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: MtaaIcon(icon, color: purple, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(color: mutedInk, fontSize: 11, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _choice(
    String key,
    String title,
    String description,
    Map<String, String> options,
  ) {
    final selected = options[values[key]] ?? options.values.first;
    final isSaving = saving.contains(key);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: mutedInk.withValues(alpha: .10)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 5, 12, 5),
        title: Text(
          title,
          style: TextStyle(
            color: ink,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            description,
            style: TextStyle(color: mutedInk, fontSize: 11, height: 1.3),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSaving)
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: purple),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: brandMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  selected,
                  style: TextStyle(
                    color: purple,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            const SizedBox(width: 5),
            MtaaIcon(Icons.chevron_right_rounded, color: mutedInk, size: 20),
          ],
        ),
        onTap: loading || isSaving
            ? null
            : () async {
                final choice = await showModalBottomSheet<String>(
                  context: context,
                  backgroundColor: panel,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  builder: (sheetContext) => SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 38,
                              height: 4,
                              decoration: BoxDecoration(
                                color: mutedInk.withValues(alpha: .35),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            title,
                            style: TextStyle(
                              color: ink,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            description,
                            style: TextStyle(color: mutedInk, fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          ...options.entries.map(
                            (entry) => RadioListTile<String>(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              activeColor: purple,
                              value: entry.key,
                              groupValue: values[key]?.toString(),
                              title: Text(
                                entry.value,
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onChanged: (value) =>
                                  Navigator.pop(sheetContext, value),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
                if (choice != null && choice != values[key]) {
                  await _save(key, choice);
                }
              },
      ),
    );
  }

  Widget _toggle(String key, String title, String description) {
    final isSaving = saving.contains(key);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: mutedInk.withValues(alpha: .10)),
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 5, 12, 5),
        activeThumbColor: purple,
        value: values[key] == 1 || values[key] == true,
        onChanged: loading || isSaving ? null : (v) => _save(key, v ? 1 : 0),
        secondary: isSaving
            ? SizedBox(
                width: 17,
                height: 17,
                child: CircularProgressIndicator(strokeWidth: 2, color: purple),
              )
            : null,
        title: Text(
          title,
          style: TextStyle(
            color: ink,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          description,
          style: TextStyle(color: mutedInk, fontSize: 11, height: 1.3),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvas,
    appBar: AppBar(
      title: const Text('Privacy'),
      backgroundColor: canvas,
      foregroundColor: ink,
      elevation: 0,
    ),
    body: loading
        ? Center(child: CircularProgressIndicator(color: purple))
        : ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [purple, Color.lerp(purple, Colors.black, .20)!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const MtaaIcon(
                        Icons.shield_rounded,
                        color: Colors.white,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your privacy, your choice',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Choose what people can see and how they can reach you.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _section(
                'Personal information',
                'Choose who can see your activity and profile details.',
                Icons.visibility_outlined,
              ),
              _choice(
                'last_seen',
                'Last seen',
                'Who can see when you were last active.',
                {
                  'everyone': 'Everyone',
                  'contacts': 'My contacts',
                  'nobody': 'Nobody',
                },
              ),
              _choice(
                'online_status',
                'Online status',
                'Who can see when you are currently online.',
                {
                  'everyone': 'Everyone',
                  'same_as_last_seen': 'Same as last seen',
                },
              ),
              _choice(
                'profile_photo',
                'Profile photo',
                'Who can view your profile picture.',
                {
                  'everyone': 'Everyone',
                  'contacts': 'My contacts',
                  'nobody': 'Nobody',
                },
              ),
              _choice(
                'about_visibility',
                'About',
                'Who can read the About text on your profile.',
                {
                  'everyone': 'Everyone',
                  'contacts': 'My contacts',
                  'nobody': 'Nobody',
                },
              ),
              _section(
                'Status updates',
                'Set the default audience before you share a new update.',
                Icons.donut_large_rounded,
              ),
              _choice(
                'status_visibility',
                'Default status audience',
                'You can still change the audience for each status.',
                {'contacts': 'My contacts', 'public': 'Everyone on MTAA'},
              ),
              _section(
                'Connections and calls',
                'Control group invitations and calls from unfamiliar people.',
                Icons.call_outlined,
              ),
              _choice(
                'group_add',
                'Group invitations',
                'Who can add your account to a group.',
                {
                  'everyone': 'Everyone',
                  'contacts': 'My contacts',
                  'nobody': 'Nobody',
                },
              ),
              _toggle(
                'silence_unknown_callers',
                'Silence unknown callers',
                'Calls from people outside your contacts will not ring.',
              ),
              _section(
                'Messaging privacy',
                'Manage message indicators and disappearing messages.',
                Icons.mark_chat_read_outlined,
              ),
              _toggle(
                'read_receipts',
                'Read receipts',
                'Show or hide read indicators (blue ticks) on messages.',
              ),
              _choice(
                'default_disappearing',
                'Default message timer',
                'Set a timer for new individual chats.',
                {
                  'off': 'Off',
                  '24h': '24 hours',
                  '7d': '7 days',
                  '90d': '90 days',
                },
              ),
              _section(
                'Extra protection',
                'Additional safeguards for calls and your network privacy.',
                Icons.security_rounded,
              ),
              _toggle(
                'protect_ip_calls',
                'Protect IP address in calls',
                'Route calls through MTAA servers when supported to make your IP harder to discover.',
              ),
              const SizedBox(height: 4),
              Container(
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: mutedInk.withValues(alpha: .10)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: brandMint,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: MtaaIcon(Icons.block_rounded, color: purple),
                  ),
                  title: Text(
                    'Blocked accounts',
                    style: TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    'Review blocked people or unblock someone.',
                    style: TextStyle(color: mutedInk, fontSize: 11),
                  ),
                  trailing: MtaaIcon(
                    Icons.chevron_right_rounded,
                    color: mutedInk,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BlockedAccountsPage(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: mutedInk.withValues(alpha: .10)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MtaaIcon(
                      Icons.info_outline_rounded,
                      color: purple,
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Your privacy choices are saved to your MTAA account and apply across devices. Some protections require server-side enforcement and may depend on the other person's app version.",
                        style: TextStyle(
                          color: mutedInk,
                          fontSize: 11,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
  );
}

class ChatSettingsPage extends StatelessWidget {
  const ChatSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvas,
    appBar: AppBar(title: const Text('Chat history settings')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: mutedInk.withValues(alpha: .14)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MtaaIcon(Icons.history_rounded, color: purple, size: 30),
              const SizedBox(height: 12),
              Text(
                'Your conversations, under your control',
                style: TextStyle(
                  color: ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Chat appearance now follows your global MTAA theme. Manage the history of an individual conversation from inside that chat.',
                style: TextStyle(color: mutedInk, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: MtaaIcon(Icons.ios_share_rounded, color: purple),
                title: Text(
                  'Export a conversation',
                  style: TextStyle(color: ink, fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  'Open the conversation, tap the contact photo or name, then go to Chat settings > Chat history.',
                  style: TextStyle(color: mutedInk),
                ),
              ),
              Divider(color: mutedInk.withValues(alpha: .16)),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: MtaaIcon(Icons.delete_sweep_outlined, color: purple),
                title: Text(
                  'Clear your chat view',
                  style: TextStyle(color: ink, fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  "The clear-history action affects your view and does not delete the other person's copy.",
                  style: TextStyle(color: mutedInk),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "To manage a specific conversation, return to Chats and open that person's conversation first.",
          style: TextStyle(color: mutedInk, fontSize: 12, height: 1.45),
        ),
      ],
    ),
  );
}

class AccountSettingsPage extends StatefulWidget {
  final VoidCallback onDeleted;
  const AccountSettingsPage({super.key, required this.onDeleted});
  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  bool busy = false;
  String get email => (Api.me?['email'] ?? '').toString();
  String get phone => (Api.me?['phone'] ?? '').toString();

  Future<void> _change(String kind) async {
    final controller = TextEditingController();
    final isDelete = kind == 'delete';
    final label = kind == 'email' ? 'New email address' : 'New phone number';
    if (isDelete) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete your MTAA account?'),
          content: const Text(
            'This permanently deletes your account and associated MTAA data. A verification code will be sent to your current email. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep account'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    } else {
      final value = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            kind == 'email' ? 'Change email address' : 'Change phone number',
          ),
          content: TextField(
            controller: controller,
            keyboardType: kind == 'email'
                ? TextInputType.emailAddress
                : TextInputType.phone,
            decoration: InputDecoration(
              labelText: label,
              hintText: kind == 'phone' ? '+2547...' : 'name@example.com',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Send code'),
            ),
          ],
        ),
      );
      if (value == null || value.isEmpty) return;
      controller.text = value;
    }
    setState(() => busy = true);
    try {
      final requested = await Api.post('/api/account/change/request', {
        'kind': kind,
        'value': controller.text.trim(),
      });
      final challenge = requested['challengeId']?.toString() ?? '';
      if (!mounted || challenge.isEmpty) return;
      final codeController = TextEditingController();
      final verificationEmail = kind == 'email'
          ? controller.text.trim()
          : email;
      final code = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text("Verify it's you"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'We sent a 6-digit code to $verificationEmail. It expires shortly.',
              ),
              const SizedBox(height: 14),
              TextField(
                controller: codeController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'Verification code',
                  prefixIcon: Icon(Icons.verified_user_outlined),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, codeController.text.trim()),
              child: const Text('Verify'),
            ),
          ],
        ),
      );
      if (code == null || code.isEmpty || !mounted) return;
      final result = await Api.post('/api/account/change/verify', {
        'challengeId': challenge,
        'code': code,
      });
      if (result['deleted'] == true) {
        await Api.logout();
        if (!mounted) return;
        widget.onDeleted();
        Navigator.of(context).popUntil((route) => route.isFirst);
        return;
      }
      if (result['user'] is Map) {
        Api.me = Map<String, dynamic>.from(result['user'] as Map);
      }
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              kind == 'email'
                  ? 'Email address updated.'
                  : 'Phone number updated.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      controller.dispose();
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _detail(
    IconData icon,
    String title,
    String value,
    VoidCallback onTap,
  ) => ListTile(
    leading: CircleAvatar(
      backgroundColor: Theme.of(context).colorScheme.primary
          .withValues(alpha: .10),
      child: Icon(icon, color: Theme.of(context).colorScheme.primary),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(value.isEmpty ? 'Not available' : value),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: busy ? null : onTap,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Account')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Icon(Icons.shield_outlined, size: 30),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Account security',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Your changes are protected with a one-time email verification code.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'CONTACT DETAILS',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _detail(
                Icons.email_outlined,
                'Email address',
                email,
                () => _change('email'),
              ),
              const Divider(height: 1, indent: 58),
              _detail(
                Icons.phone_outlined,
                'Phone number',
                phone,
                () => _change('phone'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'ACCOUNT CONTROL',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0x1AFF0000),
              child: Icon(Icons.delete_forever_outlined, color: Colors.red),
            ),
            title: const Text(
              'Delete account',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Permanently remove your MTAA account after email verification.',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: busy ? null : () => _change('delete'),
          ),
        ),
        if (busy)
          const Padding(
            padding: EdgeInsets.all(18),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    ),
  );
}

class MtaaProfileQrPage extends StatelessWidget {
  const MtaaProfileQrPage({super.key});
  @override
  Widget build(BuildContext c) {
    final u = Api.me ?? {};
    final h = (u['username'] ?? '').toString();
    final data =
        'mtaa://profile/${h.isNotEmpty ? h : (u['id'] ?? '').toString()}';
    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        title: const Text('Your MTAA QR code'),
        backgroundColor: canvas,
        foregroundColor: ink,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: QrImageView(
                  data: data,
                  size: 240,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                (u['full_name'] ?? 'MTAA member').toString(),
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 19,
                ),
              ),
              Text(
                h.isEmpty ? 'MTAA profile' : '@$h',
                style: TextStyle(color: mutedInk),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: data));
                  ScaffoldMessenger.of(c).showSnackBar(
                    const SnackBar(content: Text('Profile QR link copied.')),
                  );
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copy profile link'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MtaaAccountsPage extends StatefulWidget {
  const MtaaAccountsPage({super.key});
  @override
  State<MtaaAccountsPage> createState() => _MtaaAccountsPageState();
}

class _MtaaAccountsPageState extends State<MtaaAccountsPage> {
  final email = TextEditingController(), code = TextEditingController();
  List<Map<String, dynamic>> accounts = [];
  bool loading = true, busy = false, verify = false;
  String challenge = '';
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final a =
          await native.invokeListMethod<dynamic>('listAdditionalAccounts') ??
          [];
      accounts = a.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  Future<void> add() async {
    setState(() => busy = true);
    try {
      if (!verify) {
        final a = await Api.post('/api/auth/login', {
          'email': email.text.trim(),
        });
        challenge = a['challengeId'].toString();
        setState(() => verify = true);
      } else {
        final a = await Api.post('/api/auth/login/verify', {
          'challengeId': challenge,
          'code': code.text.trim(),
        });
        final u = Map<String, dynamic>.from(a['user'] as Map);
        await native.invokeMethod('saveAdditionalAccount', {
          'id': u['id'].toString(),
          'token': a['token'],
          'user': jsonEncode(u),
        });
        setState(() => verify = false);
        email.clear();
        code.clear();
        await load();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account added successfully.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> switchAccount(Map<String, dynamic> a) async {
    setState(() => busy = true);
    try {
      final t = await native.invokeMethod<String>('getAdditionalAccountToken', {
        'id': a['id'],
      });
      if (t == null) throw Exception('Saved session missing.');
      Api.token = t;
      final me = await Api.get('/api/me');
      final u = Map<String, dynamic>.from(me['user'] as Map);
      await Api.saveSession({'token': t, 'user': u});
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Switched to ${u['full_name']}.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    backgroundColor: canvas,
    appBar: AppBar(
      title: const Text('Add / switch account'),
      backgroundColor: canvas,
      foregroundColor: ink,
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                'Saved accounts',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              if (accounts.isEmpty)
                Text(
                  'No additional accounts saved.',
                  style: TextStyle(color: mutedInk),
                ),
              for (final a in accounts)
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(
                    (jsonDecode(a['user'] as String) as Map)['full_name']
                            ?.toString() ??
                        'MTAA account',
                    style: TextStyle(color: ink),
                  ),
                  subtitle: Text(
                    'Tap to switch',
                    style: TextStyle(color: mutedInk),
                  ),
                  onTap: busy ? null : () => switchAccount(a),
                ),
              const Divider(),
              Text(
                verify ? 'Verify account' : 'Add another account',
                style: TextStyle(color: ink, fontWeight: FontWeight.w900),
              ),
              TextField(
                controller: email,
                enabled: !verify,
                decoration: const InputDecoration(labelText: 'Account email'),
              ),
              if (verify)
                TextField(
                  controller: code,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Email verification code',
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: busy ? null : add,
                child: Text(
                  busy
                      ? 'Please wait'
                      : verify
                      ? 'Verify and add'
                      : 'Send verification code',
                ),
              ),
            ],
          ),
  );
}

class MtaaCreatorStudioPage extends StatefulWidget {
  const MtaaCreatorStudioPage({super.key});
  @override
  State<MtaaCreatorStudioPage> createState() => _MtaaCreatorStudioPageState();
}

class _MtaaCreatorStudioPageState extends State<MtaaCreatorStudioPage> {
  bool loading = true;
  String? error;
  Map<String, dynamic> stats = {};
  List<dynamic> topReels = [];
  List<dynamic> followerTrend = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final result = await Api.get('/api/creator/studio');
      if (!mounted) return;
      setState(() {
        stats = Map<String, dynamic>.from(result['stats'] ?? {});
        topReels = List<dynamic>.from(result['topReels'] ?? []);
        followerTrend = List<dynamic>.from(result['followerTrend'] ?? []);
        error = null;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
        loading = false;
      });
    }
  }

  String compact(dynamic raw) {
    final n = (raw as num?)?.toDouble() ?? 0;
    if (n >= 1000000) return (n / 1000000).toStringAsFixed(1) + 'M';
    if (n >= 1000) return (n / 1000).toStringAsFixed(1) + 'K';
    return n.toInt().toString();
  }

  String duration(dynamic raw) {
    final ms = (raw as num?)?.toInt() ?? 0;
    final seconds = (ms / 1000).round();
    if (seconds >= 3600)
      return (seconds ~/ 3600).toString() +
          'h ' +
          ((seconds % 3600) ~/ 60).toString() +
          'm';
    if (seconds >= 60)
      return (seconds ~/ 60).toString() +
          'm ' +
          (seconds % 60).toString() +
          's';
    return seconds.toString() + 's';
  }

  Widget metricCard(String label, dynamic value, IconData icon, Color tint) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ink.withValues(alpha: .055)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: tint, size: 19),
          ),
          const SizedBox(height: 14),
          Text(
            compact(value),
            style: TextStyle(
              color: ink,
              fontSize: 25,
              fontWeight: FontWeight.w900,
              letterSpacing: -.7,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: mutedInk,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: ink,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        Text(subtitle, style: TextStyle(color: mutedInk, fontSize: 11)),
      ],
    ),
  );

  Widget growthCard() {
    final maxValue = followerTrend.fold<int>(1, (m, item) {
      final value = ((item as Map)['followers'] as num?)?.toInt() ?? 0;
      return value > m ? value : m;
    });
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'New followers',
                  style: TextStyle(color: ink, fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                'Last 7 days',
                style: TextStyle(
                  color: mutedInk,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (followerTrend.isEmpty)
            SizedBox(
              height: 70,
              child: Center(
                child: Text(
                  'Your follower activity will appear here.',
                  style: TextStyle(color: mutedInk, fontSize: 12),
                ),
              ),
            )
          else
            SizedBox(
              height: 92,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final raw in followerTrend)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              compact((raw as Map)['followers']),
                              style: TextStyle(
                                color: mutedInk,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height:
                                  58 *
                                  (((raw)['followers'] as num?)?.toDouble() ??
                                      0) /
                                  maxValue,
                              constraints: const BoxConstraints(minHeight: 4),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [purple, activeMtaaPalette.secondary],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              (raw)['day'].toString().substring(5),
                              style: TextStyle(color: mutedInk, fontSize: 8),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            compact(stats['newFollowers']) + ' new followers this week',
            style: TextStyle(
              color: purple,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget reelTile(Map<String, dynamic> reel) {
    final media = (reel['media_url'] ?? '').toString();
    final caption = (reel['caption'] ?? 'Untitled Reel').toString();
    final isVideo = reel['media_type']?.toString() == 'video';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 58,
              height: 72,
              child: media.isEmpty
                  ? ColoredBox(
                      color: panelSoft,
                      child: Icon(Icons.play_circle_outline, color: purple),
                    )
                  : isVideo
                  ? ReelVideoThumbnail(url: media)
                  : Image(
                      image: MtaaCachedImageProvider(Api.absolute(media)),
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caption.isEmpty ? 'Untitled Reel' : caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 5,
                  children: [
                    _miniMetric(
                      Icons.play_arrow_rounded,
                      compact(reel['views']),
                    ),
                    _miniMetric(
                      Icons.favorite_border_rounded,
                      compact(reel['likes']),
                    ),
                    _miniMetric(
                      Icons.chat_bubble_outline_rounded,
                      compact(reel['comments']),
                    ),
                    _miniMetric(Icons.share_outlined, compact(reel['shares'])),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _trustRow(IconData icon, String title, String detail) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: const Color(0xFF168B69).withValues(alpha: .10),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: const Color(0xFF168B69), size: 18),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: ink,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              detail,
              style: TextStyle(color: mutedInk, fontSize: 10, height: 1.35),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _miniMetric(IconData icon, String value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 12, color: mutedInk),
      const SizedBox(width: 3),
      Text(
        value,
        style: TextStyle(
          color: mutedInk,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final name = (Api.me?['full_name'] ?? 'Creator')
        .toString()
        .split(' ')
        .first;
    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        backgroundColor: canvas,
        foregroundColor: ink,
        title: const Text(
          'Creator Studio',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            onPressed: loading ? null : load,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh insights',
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_off_rounded, color: mutedInk, size: 38),
                    const SizedBox(height: 12),
                    Text(
                      error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: mutedInk),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: load,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0B3027),
                          Color(0xFF126B51),
                          Color(0xFF1C9A70),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF126B51).withValues(alpha: .20),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -18,
                          top: -28,
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            size: 118,
                            color: Colors.white.withValues(alpha: .07),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF7EF0B3),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                const Text(
                                  'MTAA CREATOR GROWTH ENGINE',
                                  style: TextStyle(
                                    color: Color(0xFFB8E8D2),
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Keep creating, $name.',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 25,
                                fontWeight: FontWeight.w900,
                                height: 1.08,
                                letterSpacing: -.6,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Turn your ideas into discovery, community and momentum.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: .82),
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: _heroStat(
                                    'QUALIFIED VIEWS',
                                    compact(stats['views']),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 34,
                                  color: Colors.white.withValues(alpha: .22),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 18),
                                    child: _heroStat(
                                      'FOLLOWERS',
                                      compact(stats['followers']),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  sectionTitle(
                    'Your performance',
                    'Verified totals from your published Reels',
                  ),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.45,
                    children: [
                      metricCard(
                        'Published Reels',
                        stats['reels'],
                        Icons.video_library_rounded,
                        const Color(0xFF398BE8),
                      ),
                      metricCard(
                        'Qualified views',
                        stats['views'],
                        Icons.visibility_rounded,
                        const Color(0xFF168B69),
                      ),
                      metricCard(
                        'Unique viewers',
                        stats['uniqueViewers'],
                        Icons.people_alt_rounded,
                        const Color(0xFF2B9AB7),
                      ),
                      metricCard(
                        'Likes',
                        stats['likes'],
                        Icons.favorite_rounded,
                        const Color(0xFFE65B91),
                      ),
                      metricCard(
                        'Comments',
                        stats['comments'],
                        Icons.forum_rounded,
                        const Color(0xFF9270E8),
                      ),
                      metricCard(
                        'Shares',
                        stats['shares'],
                        Icons.share_rounded,
                        const Color(0xFFD99A24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFF168B69)
                                .withValues(alpha: .10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.timelapse_rounded,
                            color: Color(0xFF168B69),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total watch time',
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Across your original Reels',
                                style: TextStyle(color: mutedInk, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          duration(stats['watchMs']),
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  sectionTitle(
                    'Audience growth',
                    'Understand how your community is growing',
                  ),
                  growthCard(),
                  const SizedBox(height: 22),
                  sectionTitle(
                    'Mtaa TrustScore',
                    'Early safeguards that keep discovery fair',
                  ),
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        _trustRow(
                          Icons.timer_outlined,
                          'Qualified views',
                          'A view qualifies after at least 3 seconds of watch time.',
                        ),
                        const Divider(height: 20),
                        _trustRow(
                          Icons.people_alt_outlined,
                          'Unique audience',
                          'One account counts once per Reel for unique reach.',
                        ),
                        const Divider(height: 20),
                        _trustRow(
                          Icons.balance_rounded,
                          'Fair discovery',
                          'Paid Boost distribution is separate from organic recommendations.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  sectionTitle(
                    'Creator rewards & levels',
                    'Progress should reward quality, consistency and trust',
                  ),
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: purple.withValues(alpha: .07),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: purple.withValues(alpha: .14)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.workspace_premium_rounded,
                              color: purple,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                'Your creator journey',
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: purple.withValues(alpha: .12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'IN DEVELOPMENT',
                                style: TextStyle(
                                  color: purple,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Rising Creator  →  Active Creator  →  Growing Creator  →  Influential Creator  →  Mtaa Star',
                          style: TextStyle(
                            color: ink,
                            fontSize: 11,
                            height: 1.55,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Points, levels and future cash rewards will be activated only after quality-scoring rules, integrity checks and funding are finalized. Mtaa will not pay for raw likes or follows.',
                          style: TextStyle(
                            color: mutedInk,
                            fontSize: 10,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: sectionTitle(
                          'Top-performing Reels',
                          'Ranked by genuine 3-second views',
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => MtaaBoostPage()),
                        ),
                        child: const Text('Promote'),
                      ),
                    ],
                  ),
                  if (topReels.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: panel,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.movie_creation_outlined,
                            color: purple,
                            size: 34,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Your creator story starts here',
                            style: TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Publish your first Reel to start seeing views, audience engagement and growth insights.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: mutedInk,
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final item in topReels)
                      reelTile(Map<String, dynamic>.from(item as Map)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: purple.withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lightbulb_outline_rounded, color: purple),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            (topReels.isNotEmpty &&
                                    (stats['views'] as num? ?? 0) > 0)
                                ? 'Your current engagement rate is ${stats['engagementRate'] ?? 0}%. Keep experimenting with strong hooks, clear storytelling and consistent publishing.'
                                : 'A strong first step is to publish original Reels consistently. Mtaa will build insights from genuine views, likes, comments and shares.',
                            style: TextStyle(
                              color: ink,
                              fontSize: 11,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _actionCard(
                          'Mtaa Plus',
                          'Unlock creator tools',
                          Icons.workspace_premium_rounded,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MtaaSubscriptionsPage(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _actionCard(
                          'Boost a Reel',
                          'Reach new audiences',
                          Icons.rocket_launch_rounded,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MtaaBoostPage(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _heroStat(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        style: const TextStyle(
          color: Color(0xFFB8E8D2),
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: .8,
        ),
      ),
    ],
  );

  Widget _actionCard(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ink.withValues(alpha: .06)),
      ),
      child: Row(
        children: [
          Icon(icon, color: purple, size: 24),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(subtitle, style: TextStyle(color: mutedInk, fontSize: 9)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _MtaaBoostTier {
  final String id, name, price, duration, reach, detail;
  final List<String> benefits;
  final bool featured;
  const _MtaaBoostTier(
    this.id,
    this.name,
    this.price,
    this.duration,
    this.reach,
    this.detail,
    this.benefits, {
    this.featured = false,
  });
}

const _mtaaBoostTiers = <_MtaaBoostTier>[
  _MtaaBoostTier(
    'starter',
    'Starter',
    'KSh 99',
    '1 day',
    'Extra discovery',
    'A small push to introduce your Reel to new viewers.',
    [
      'Entry into recommended Reel slots',
      'Basic reach and view report',
      'Organic audience targeting',
    ],
  ),
  _MtaaBoostTier(
    'growth',
    'Growth',
    'KSh 299',
    '3 days',
    'Wider discovery',
    'More time in discovery for creators ready to grow.',
    [
      'Higher promotion priority',
      'Expanded audience distribution',
      'Daily reach, views and engagement report',
    ],
    featured: true,
  ),
  _MtaaBoostTier(
    'spotlight',
    'Spotlight',
    'KSh 699',
    '7 days',
    'Maximum package priority',
    'The longest promotion window and highest package priority.',
    [
      'Highest promotion priority',
      'Wider discovery rotation',
      'Daily performance report',
      'Promotion status and results',
    ],
  ),
];

class MtaaSubscriptionsPage extends StatelessWidget {
  const MtaaSubscriptionsPage({super.key});

  Widget benefit(IconData icon, String title, String detail) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: purple.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: purple, size: 21),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                detail,
                style: TextStyle(color: mutedInk, fontSize: 11, height: 1.35),
              ),
            ],
          ),
        ),
        Icon(Icons.check_circle_rounded, color: purple, size: 18),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvas,
    appBar: AppBar(
      backgroundColor: canvas,
      foregroundColor: ink,
      title: const Text(
        'Mtaa Plus',
        style: TextStyle(fontWeight: FontWeight.w900),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF252052), Color(0xFF5A3DB6), Color(0xFF8C69E8)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5A3DB6).withValues(alpha: .22),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    color: Color(0xFFFFD98A),
                    size: 21,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'THE CREATOR MEMBERSHIP',
                    style: TextStyle(
                      color: Color(0xFFE3D9FF),
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                'More tools.\nMore room to grow.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                  height: 1.08,
                  letterSpacing: -.7,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'A recurring membership designed to help creators work smarter and build stronger communities.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .82),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .18),
                  ),
                ),
                child: const Text(
                  'Recurring subscription · Pricing to be announced',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Everything creators need to level up',
          style: TextStyle(
            color: ink,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'One membership. A connected set of creator tools.',
          style: TextStyle(color: mutedInk, fontSize: 11),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              benefit(
                Icons.query_stats_rounded,
                'Advanced analytics',
                'Deeper performance metrics for your Reels and audience.',
              ),
              Divider(height: 1, color: mutedInk.withValues(alpha: .12)),
              benefit(
                Icons.person_pin_circle_rounded,
                'Creator customization',
                'More ways to make your creator profile feel like your brand.',
              ),
              Divider(height: 1, color: mutedInk.withValues(alpha: .12)),
              benefit(
                Icons.calendar_month_rounded,
                'Scheduling tools',
                'Plan and organize upcoming content.',
              ),
              Divider(height: 1, color: mutedInk.withValues(alpha: .12)),
              benefit(
                Icons.movie_filter_rounded,
                'Enhanced editing',
                'More creative tools for polished original content.',
              ),
              Divider(height: 1, color: mutedInk.withValues(alpha: .12)),
              benefit(
                Icons.insights_rounded,
                'Audience insights',
                'Understand what your community responds to.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: purple.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: purple),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Mtaa Plus and Boost are different products. Plus is a recurring membership for creator tools; Boost is a separate one-time campaign that buys additional sponsored distribution.',
                  style: TextStyle(color: ink, fontSize: 11, height: 1.45),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 54,
          child: FilledButton.icon(
            onPressed: null,
            icon: const Icon(Icons.lock_outline_rounded),
            label: const Text('Subscriptions opening soon'),
            style: FilledButton.styleFrom(
              backgroundColor: purple.withValues(alpha: .40),
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Subscription checkout will be enabled after recurring billing and secure payment verification are connected. No subscription is being sold or activated yet.',
          textAlign: TextAlign.center,
          style: TextStyle(color: mutedInk, fontSize: 10, height: 1.4),
        ),
      ],
    ),
  );
}

class MtaaBoostPage extends StatefulWidget {
  const MtaaBoostPage({super.key});
  @override
  State<MtaaBoostPage> createState() => _MtaaBoostPageState();
}

class _MtaaBoostPageState extends State<MtaaBoostPage> {
  List<dynamic> reels = [];
  String? selected;
  String tier = 'growth';
  String objective = 'views';
  String audience = 'recommended';
  bool loading = true;
  final PageController plans = PageController(viewportFraction: .64);
  final PageController reelCards = PageController(viewportFraction: .30);
  _MtaaBoostTier get chosen => _mtaaBoostTiers.firstWhere((t) => t.id == tier);
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    plans.dispose();
    reelCards.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final a = await Api.get(
        '/api/users/${Api.me?['id'] ?? ''}/reels?limit=50',
      );
      reels = List<dynamic>.from(a['reels'] ?? []);
      if (reels.isNotEmpty) selected = reels.first['id'].toString();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    backgroundColor: canvas,
    body: SafeArea(
      child: Stack(
        children: [
          Positioned(
            left: -110,
            bottom: 80,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: purple.withValues(alpha: .14),
                  boxShadow: [
                    BoxShadow(
                      color: purple.withValues(alpha: .22),
                      blurRadius: 100,
                      spreadRadius: 35,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 18, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'MTAA BOOST',
                        style: TextStyle(
                          color: ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.maybePop(c),
                      icon: Icon(Icons.close_rounded, color: ink, size: 24),
                      style: IconButton.styleFrom(backgroundColor: panel),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 13),
              Text(
                'Boost your Reel',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ink,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 6, 26, 12),
                child: Text(
                  'Choose a public Reel, campaign goal and audience for additional sponsored distribution.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedInk, fontSize: 13, height: 1.35),
                ),
              ),
              if (loading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 8),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SELECT YOUR REEL',
                              style: TextStyle(
                                color: mutedInk,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .8,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (reels.isEmpty)
                              Text(
                                'Upload a public Reel first to promote it.',
                                style: TextStyle(color: ink, fontSize: 13),
                              )
                            else
                              SizedBox(
                                height: 132,
                                child: PageView.builder(
                                  controller: reelCards,
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  itemCount: reels.length,
                                  onPageChanged: (i) => setState(
                                    () => selected = reels[i]['id'].toString(),
                                  ),
                                  itemBuilder: (context, i) {
                                    final e = reels[i];
                                    final id = e['id'].toString();
                                    final active = id == selected;
                                    final thumb =
                                        (e['thumbnail_url'] ??
                                                e['thumbnail'] ??
                                                e['media_url'] ??
                                                e['url'] ??
                                                '')
                                            .toString();
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() => selected = id);
                                        reelCards.animateToPage(
                                          i,
                                          duration: const Duration(
                                            milliseconds: 260,
                                          ),
                                          curve: Curves.easeOutCubic,
                                        );
                                      },
                                      child: AnimatedScale(
                                        scale: active ? 1 : .88,
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 3,
                                          ),
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                            border: Border.all(
                                              color: active
                                                  ? purple
                                                  : mutedInk.withValues(
                                                      alpha: .22,
                                                    ),
                                              width: active ? 2.5 : 1,
                                            ),
                                            color: active
                                                ? purple.withValues(alpha: .10)
                                                : canvas,
                                            boxShadow: active
                                                ? [
                                                    BoxShadow(
                                                      color: purple.withValues(
                                                        alpha: .18,
                                                      ),
                                                      blurRadius: 14,
                                                      spreadRadius: 1,
                                                    ),
                                                  ]
                                                : [],
                                          ),
                                          child: Column(
                                            children: [
                                              Expanded(
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  child: Stack(
                                                    fit: StackFit.expand,
                                                    children: [
                                                      if (thumb.isNotEmpty)
                                                        Image(
                                                          image:
                                                              MtaaCachedImageProvider(
                                                                Api.absolute(
                                                                  thumb,
                                                                ),
                                                              ),
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (
                                                                _,
                                                                _,
                                                                _,
                                                              ) => Container(
                                                                color: panel,
                                                                child: Icon(
                                                                  Icons
                                                                      .play_circle_outline,
                                                                  color: purple,
                                                                ),
                                                              ),
                                                        )
                                                      else
                                                        Container(
                                                          color: panel,
                                                          child: Icon(
                                                            Icons
                                                                .play_circle_outline,
                                                            color: purple,
                                                          ),
                                                        ),
                                                      if (active)
                                                        Container(
                                                          color: purple
                                                              .withValues(
                                                                alpha: .16,
                                                              ),
                                                          child: const Icon(
                                                            Icons.check_circle,
                                                            color: Colors.white,
                                                            size: 22,
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Reel ${i + 1}',
                                                style: TextStyle(
                                                  color: active
                                                      ? purple
                                                      : mutedInk,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CAMPAIGN OBJECTIVE',
                              style: TextStyle(
                                color: mutedInk,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .8,
                              ),
                            ),
                            const SizedBox(height: 9),
                            Wrap(
                              spacing: 7,
                              runSpacing: 7,
                              children: [
                                for (final option in [
                                  ('views', 'More views'),
                                  ('followers', 'More followers'),
                                  ('profile_visits', 'Profile visits'),
                                  ('engagement', 'Engagement'),
                                ])
                                  ChoiceChip(
                                    label: Text(option.$2),
                                    selected: objective == option.$1,
                                    onSelected: (_) =>
                                        setState(() => objective = option.$1),
                                    selectedColor: purple.withValues(
                                      alpha: .13,
                                    ),
                                    backgroundColor: panel,
                                    side: BorderSide(
                                      color: objective == option.$1
                                          ? purple
                                          : mutedInk.withValues(alpha: .18),
                                    ),
                                    labelStyle: TextStyle(
                                      color: objective == option.$1
                                          ? purple
                                          : ink,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Text(
                              'AUDIENCE',
                              style: TextStyle(
                                color: mutedInk,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .8,
                              ),
                            ),
                            const SizedBox(height: 9),
                            Wrap(
                              spacing: 7,
                              children: [
                                ChoiceChip(
                                  label: const Text('Recommended'),
                                  selected: audience == 'recommended',
                                  onSelected: (_) =>
                                      setState(() => audience = 'recommended'),
                                  selectedColor: purple.withValues(alpha: .13),
                                  backgroundColor: panel,
                                  side: BorderSide(
                                    color: audience == 'recommended'
                                        ? purple
                                        : mutedInk.withValues(alpha: .18),
                                  ),
                                  labelStyle: TextStyle(
                                    color: audience == 'recommended'
                                        ? purple
                                        : ink,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                ChoiceChip(
                                  label: const Text('Kenya-wide'),
                                  selected: audience == 'kenya',
                                  onSelected: (_) =>
                                      setState(() => audience = 'kenya'),
                                  selectedColor: purple.withValues(alpha: .13),
                                  backgroundColor: panel,
                                  side: BorderSide(
                                    color: audience == 'kenya'
                                        ? purple
                                        : mutedInk.withValues(alpha: .18),
                                  ),
                                  labelStyle: TextStyle(
                                    color: audience == 'kenya' ? purple : ink,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            Text(
                              'Audience delivery options are a setup preview until campaign targeting is connected.',
                              style: TextStyle(
                                color: mutedInk,
                                fontSize: 9,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        '  CHOOSE BUDGET & DURATION',
                        style: TextStyle(
                          color: mutedInk,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .8,
                        ),
                      ),
                      const SizedBox(height: 7),
                      SizedBox(
                        height: 465,
                        child: PageView.builder(
                          controller: plans,
                          itemCount: _mtaaBoostTiers.length,
                          onPageChanged: (i) =>
                              setState(() => tier = _mtaaBoostTiers[i].id),
                          itemBuilder: (context, i) {
                            final t = _mtaaBoostTiers[i];
                            final active = t.id == tier;
                            return GestureDetector(
                              onTap: () {
                                setState(() => tier = t.id);
                                plans.animateToPage(
                                  i,
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOut,
                                );
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                margin: EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: active ? 0 : 12,
                                ),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: panel,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: active
                                        ? purple
                                        : ink.withValues(alpha: .12),
                                    width: active ? 2 : 1,
                                  ),
                                  boxShadow: active
                                      ? [
                                          BoxShadow(
                                            color: purple.withValues(
                                              alpha: .17,
                                            ),
                                            blurRadius: 23,
                                            spreadRadius: 1,
                                          ),
                                        ]
                                      : [],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (t.featured)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: purple,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: const Text(
                                          'MOST POPULAR',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      )
                                    else
                                      Text(
                                        t.id == 'starter'
                                            ? 'STARTER'
                                            : 'PREMIUM',
                                        style: TextStyle(
                                          color: mutedInk,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    const Spacer(),
                                    Text(
                                      t.id == 'starter'
                                          ? '1'
                                          : t.id == 'growth'
                                          ? '3'
                                          : '7',
                                      style: TextStyle(
                                        color: ink,
                                        fontSize: 48,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      t.duration.toUpperCase(),
                                      style: TextStyle(
                                        color: ink,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      t.reach,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: mutedInk,
                                        fontSize: 10,
                                      ),
                                    ),
                                    const SizedBox(height: 13),
                                    Text(
                                      'KSh ${t.price.replaceAll('KSh ', '').replaceAll('KES ', '')}',
                                      style: TextStyle(
                                        color: purple,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'one-time campaign',
                                      style: TextStyle(
                                        color: mutedInk,
                                        fontSize: 9,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (active)
                                      Icon(
                                        Icons.check_circle_rounded,
                                        color: purple,
                                        size: 21,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: _mtaaBoostTiers
                            .map(
                              (t) => AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                width: tier == t.id ? 18 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: tier == t.id
                                      ? purple
                                      : mutedInk.withValues(alpha: .35),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                        child: Text(
                          '${chosen.name} · ${chosen.detail}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: mutedInk,
                            fontSize: 11,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 7, 24, 6),
                child: SizedBox(
                  width: double.infinity,
                  height: 53,
                  child: FilledButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.lock_outline_rounded),
                    label: const Text('Payments coming soon'),
                    style: FilledButton.styleFrom(
                      backgroundColor: purple.withValues(alpha: .45),
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 2, 28, 12),
                child: Text(
                  'This buys additional sponsored distribution, not guaranteed views or followers. Organic recommendations remain independent. Checkout is disabled until secure payment verification is connected.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedInk, fontSize: 10, height: 1.3),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class SettingsPage extends StatelessWidget {
  final VoidCallback onLogout;
  final List<MtaaContact> contacts;
  final Future<void> Function() onRefreshContacts;
  const SettingsPage({
    super.key,
    required this.onLogout,
    required this.contacts,
    required this.onRefreshContacts,
  });

  @override
  Widget build(BuildContext context) {
    final user = Api.me ?? {};
    final name = (user['full_name'] ?? user['name'] ?? 'MTAA member')
        .toString();
    final handle = (user['username'] ?? user['email'] ?? '@mtaa-member')
        .toString();
    final rows = <(IconData, String, String, VoidCallback)>[
      (
        Icons.person_outline_rounded,
        'Profile',
        'Name, about, username, phone and links',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MtaaProfilePage()),
        ),
      ),
      (
        Icons.insights_rounded,
        'Creator Studio',
        'Analytics, audience and growth insights',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MtaaCreatorStudioPage()),
        ),
      ),
      (
        Icons.workspace_premium_outlined,
        'Subscriptions',
        'Explore premium benefits',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MtaaSubscriptionsPage()),
        ),
      ),
      (
        Icons.auto_awesome_rounded,
        'EchoSoul',
        'Train your AI communication twin and manage replies',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EchoSoulPage(contacts: contacts)),
        ),
      ),
      (
        Icons.key_outlined,
        'Account',
        'Security notifications, change number',
        () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AccountSettingsPage(onDeleted: onLogout),
          ),
        ),
      ),
      (
        Icons.lock_outline_rounded,
        'Privacy',
        'Blocked accounts, disappearing messages',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PrivacySettingsPage()),
        ),
      ),
      (
        Icons.campaign_outlined,
        'Boost status',
        'Promote your public updates',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MtaaBoostPage()),
        ),
      ),
      (
        Icons.palette_outlined,
        'Appearance',
        'Choose app themes and icons',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AppearancePage()),
        ),
      ),
      (
        Icons.notifications_none_rounded,
        'Notifications',
        'Message, group & call tones',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NotificationSettingsPage()),
        ),
      ),
      (
        Icons.perm_media_outlined,
        'Storage & media',
        'Media streams securely from Mtaa',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MtaaStorageMediaPage()),
        ),
      ),
      (
        Icons.link_rounded,
        'Server connection',
        'Connect to your MTAA server',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ApiSettingsPage()),
        ),
      ),
    ];
    return Scaffold(
      backgroundColor: canvas,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 29,
                  backgroundColor: brandMint,
                  backgroundImage:
                      (user['avatar_url'] != null &&
                          user['avatar_url'].toString().trim().isNotEmpty)
                      ? MtaaCachedImageProvider(
                          Api.absolute(user['avatar_url'].toString()),
                        )
                      : null,
                  child:
                      (user['avatar_url'] == null ||
                          user['avatar_url'].toString().trim().isEmpty)
                      ? Text(
                          name.isEmpty ? '?' : name[0].toUpperCase(),
                          style: TextStyle(
                            color: purple,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          MtaaIcon(
                            Icons.verified_rounded,
                            color: purple,
                            size: 17,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        handle.startsWith('@') ? handle : '@$handle',
                        style: TextStyle(color: mutedInk, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MtaaProfileQrPage(),
                    ),
                  ),
                  icon: MtaaIcon(Icons.qr_code_2_rounded, color: ink),
                ),
                IconButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MtaaAccountsPage()),
                  ),
                  icon: MtaaIcon(Icons.add_circle_outline_rounded, color: ink),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final row in rows)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 2,
              ),
              leading: MtaaIcon(
                row.$1,
                color: const Color(0xFFB6C4C9),
                size: 23,
              ),
              title: Text(
                row.$2,
                style: TextStyle(
                  color: ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                row.$3,
                style: TextStyle(color: mutedInk, fontSize: 11),
              ),
              trailing: MtaaIcon(
                Icons.chevron_right_rounded,
                color: mutedInk,
                size: 20,
              ),
              onTap: row.$4,
            ),
          const Divider(color: Color(0xFF26343B), height: 26),
          ListTile(
            leading: const MtaaIcon(
              Icons.logout_rounded,
              color: Color(0xFFE57373),
            ),
            title: const Text(
              'Log out',
              style: TextStyle(
                color: Color(0xFFE57373),
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () async {
              final yes = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Log out of MTAA?'),
                  content: const Text(
                    'You can sign in again whenever you return.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Log out'),
                    ),
                  ],
                ),
              );
              if (yes != true) return;
              await Api.logout();
              onLogout();
            },
          ),
          Center(
            child: Text(
              'MTAA | PRIVATE. SIMPLE. CONNECTED.',
              style: TextStyle(
                color: mutedInk,
                fontSize: 9,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EchoSoulPage extends StatefulWidget {
  final List<MtaaContact> contacts;
  const EchoSoulPage({super.key, required this.contacts});
  @override
  State<EchoSoulPage> createState() => _EchoSoulPageState();
}

class _EchoSoulPageState extends State<EchoSoulPage> {
  List<Map<String, dynamic>> entries = [];
  bool loading = true, configured = false;
  String model = 'gemini-3.8-flash';
  int? busyPeer;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final result = await Api.get('/api/echosoul/contacts');
      if (!mounted) return;
      setState(() {
        configured = result['configured'] == true;
        model = (result['model'] ?? model).toString();
        entries = (result['contacts'] as List? ?? [])
            .map((x) => Map<String, dynamic>.from(x as Map))
            .toList();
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

  Map<String, dynamic> entryFor(int id) {
    for (final item in entries) {
      if ((item['peer_id'] as num?)?.toInt() == id) return item;
    }
    return {};
  }

  Future<void> learn(MtaaContact contact) async {
    setState(() => busyPeer = contact.id);
    try {
      final result = await Api.post('/api/echosoul/learn/${contact.id}', {});
      if (!mounted) return;
      final index = entries.indexWhere(
        (e) => (e['peer_id'] as num?)?.toInt() == contact.id,
      );
      final updated = {
        ...entryFor(contact.id),
        'peer_id': contact.id,
        'full_name': contact.name,
        'profile_json': result['profile'],
        'sample_count': result['sampleCount'],
      };
      setState(() {
        if (index >= 0) {
          entries[index] = updated;
        } else {
          entries.add(updated);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'EchoSoul learned from ${result['sampleCount']} messages you sent to ${contact.name}.',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => busyPeer = null);
    }
  }

  Future<void> setAutoReply(MtaaContact contact, bool enabled) async {
    var acknowledged = false;
    if (enabled) {
      acknowledged =
          await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Enable EchoSoul replies?'),
              content: Text(
                'EchoSoul may reply automatically to ${contact.name}. Every AI-written message will be clearly labelled as generated by EchoSoul. Sensitive or high-stakes messages will be left for you.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('I understand'),
                ),
              ],
            ),
          ) ??
          false;
      if (!acknowledged) return;
    }
    setState(() => busyPeer = contact.id);
    try {
      final result = await Api.request(
        'PATCH',
        '/api/echosoul/contacts/${contact.id}',
        {'autoReplyEnabled': enabled, 'disclosureAcknowledged': acknowledged},
      );
      if (!mounted) return;
      final index = entries.indexWhere(
        (e) => (e['peer_id'] as num?)?.toInt() == contact.id,
      );
      if (index >= 0) {
        entries[index] = {
          ...entries[index],
          ...Map<String, dynamic>.from(result['settings'] as Map),
        };
      }
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => busyPeer = null);
    }
  }

  Future<void> eraseProfile(MtaaContact contact) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete learned style?'),
        content: Text(
          "This deletes EchoSoul's communication profile for ${contact.name} and turns off automatic replies.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    setState(() => busyPeer = contact.id);
    try {
      await Api.request('DELETE', '/api/echosoul/contacts/${contact.id}');
      if (!mounted) return;
      final index = entries.indexWhere(
        (e) => (e['peer_id'] as num?)?.toInt() == contact.id,
      );
      if (index >= 0) {
        setState(() {
          entries[index]['profile_json'] = null;
          entries[index]['sample_count'] = 0;
          entries[index]['auto_reply_enabled'] = 0;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => busyPeer = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        title: const Text('EchoSoul'),
        backgroundColor: canvas,
        foregroundColor: ink,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF20134B),
                        Color(0xFF49308A),
                        Color(0xFF176B68),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Your style, your control.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Learn your writing style and manage AI replies.',
                        style: TextStyle(color: Colors.white70, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: panel,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: configured
                          ? const Color(0xFF277D65)
                          : Colors.orange.withValues(alpha: .55),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        configured
                            ? Icons.check_circle_outline
                            : Icons.key_outlined,
                        color: configured
                            ? const Color(0xFF2D9A75)
                            : Colors.orange,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          configured
                              ? 'Gemini connected'
                              : 'Gemini not connected',
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Your contacts',
                  style: TextStyle(
                    color: ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose a contact, then tap Learn my style.',
                  style: TextStyle(color: mutedInk, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 12),
                if (widget.contacts.isEmpty)
                  Text(
                    'Save contacts in MTAA before training EchoSoul.',
                    style: TextStyle(color: mutedInk),
                  ),
                ...widget.contacts.map((contact) {
                  final data = entryFor(contact.id);
                  final profile = data['profile_json'] is Map
                      ? Map<String, dynamic>.from(data['profile_json'] as Map)
                      : <String, dynamic>{};
                  final trained = profile.isNotEmpty;
                  final auto =
                      data['auto_reply_enabled'] == true ||
                      data['auto_reply_enabled'] == 1;
                  final busy = busyPeer == contact.id;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: brandMint,
                              child: Text(
                                contact.name.isEmpty
                                    ? '?'
                                    : contact.name[0].toUpperCase(),
                                style: TextStyle(
                                  color: purple,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                contact.name,
                                style: TextStyle(
                                  color: ink,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (trained)
                              const Icon(
                                Icons.verified_rounded,
                                color: Color(0xFF2D9A75),
                                size: 19,
                              ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        if (trained) ...[
                          Text(
                            (profile['summary'] ??
                                    'Communication profile ready.')
                                .toString(),
                            style: TextStyle(
                              color: mutedInk,
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Language: ${profile['language'] ?? 'Learning'} · Tone: ${profile['tone'] ?? 'Learning'}',
                            style: TextStyle(
                              color: ink,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${data['sample_count'] ?? 0} messages learned',
                            style: TextStyle(color: mutedInk, fontSize: 11),
                          ),
                        ] else
                          Text(
                            'Not trained · 3 sent messages needed',
                            style: TextStyle(color: mutedInk, fontSize: 12),
                          ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: !configured || busy
                                ? null
                                : () => learn(contact),
                            icon: busy
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.psychology_alt_rounded),
                            label: Text(
                              trained
                                  ? 'Update learned style'
                                  : 'Learn my style',
                            ),
                          ),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: auto,
                          onChanged: !configured || !trained || busy
                              ? null
                              : (value) => setAutoReply(contact, value),
                          title: Text(
                            'Auto-reply',
                            style: TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            'AI replies are labelled.',
                            style: TextStyle(color: mutedInk, fontSize: 11),
                          ),
                          activeThumbColor: const Color(0xFF2D9A75),
                        ),
                        if (trained)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: busy
                                  ? null
                                  : () => eraseProfile(contact),
                              icon: const Icon(Icons.delete_outline, size: 17),
                              label: const Text('Delete profile'),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.redAccent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ],
            ),
    );
  }
}

class MtaaProfilePage extends StatefulWidget {
  const MtaaProfilePage({super.key});
  @override
  State<MtaaProfilePage> createState() => _MtaaProfilePageState();
}

class _MtaaProfilePageState extends State<MtaaProfilePage> {
  final Map<String, String> values = {
    'Name': 'MTAA member',
    'About': '',
    'Username': '',
    'Phone': '',
    'Links': '',
  };
  String? photoPath, avatarUrl;
  bool loading = true, saving = false;
  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final r = await Api.get('/api/profile');
      final u = Map<String, dynamic>.from(r['profile'] as Map);
      if (!mounted) return;
      setState(() {
        values.addAll({
          'Name': (u['full_name'] ?? 'MTAA member').toString(),
          'About': (u['about'] ?? '').toString(),
          'Username': (u['username'] ?? '').toString(),
          'Phone': (u['phone'] ?? '').toString(),
          'Links': (u['links'] ?? '').toString(),
        });
        avatarUrl = u['avatar_url']?.toString();
        Api.me = {...?Api.me, ...u};
        loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not load profile: ${e.toString().replaceFirst('Exception: ', '')}',
            ),
          ),
        );
      }
    }
  }

  Future<void> saveProfile({String? avatar}) async {
    if (mounted) setState(() => saving = true);
    try {
      final r = await Api.patch('/api/profile', {
        'fullName': values['Name'],
        'about': values['About'],
        'username': values['Username'],
        'links': values['Links'],
        'avatarUrl': ?avatar,
      });
      final u = Map<String, dynamic>.from(r['profile'] as Map);
      Api.me = {...?Api.me, ...u};
      if (mounted) {
        setState(() {
          avatarUrl = u['avatar_url']?.toString();
          saving = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => saving = false);
      rethrow;
    }
  }

  Future<void> edit(String label) async {
    final c = TextEditingController(text: values[label] ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: panel,
        title: Text('Edit $label', style: TextStyle(color: ink)),
        content: TextField(
          controller: c,
          autofocus: true,
          style: TextStyle(color: ink),
          decoration: InputDecoration(
            hintText: label == 'About'
                ? 'Write something about yourself'
                : label == 'Username'
                ? 'Choose a username'
                : 'Enter $label',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == null) return;
    final old = values[label];
    setState(() {
      values[label] = result;
      saving = true;
    });
    try {
      await Api.patch('/api/profile', {
        if (label == 'Name') 'fullName': result,
        if (label == 'About') 'about': result,
        if (label == 'Username') 'username': result,
        if (label == 'Links') 'links': result,
      });
      if (label == 'Name' && Api.me != null) Api.me!['full_name'] = result;
    } catch (e) {
      if (mounted) setState(() => values[label] = old ?? '');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> changePhoto() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: panel,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: MtaaIcon(Icons.camera_alt_outlined, color: ink),
              title: Text('Take photo', style: TextStyle(color: ink)),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: MtaaIcon(Icons.photo_library_outlined, color: ink),
              title: Text('Choose from gallery', style: TextStyle(color: ink)),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    if (choice == 'camera') {
      if (!(await Permission.camera.request()).isGranted) return;
    } else {
      final permission = await Permission.photos.request();
      if (!permission.isGranted && !permission.isLimited) return;
    }
    final file = await ImagePicker().pickImage(
      source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 900,
    );
    if (file == null || !mounted) return;
    final preview = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: panel,
        title: Text('Preview profile photo', style: TextStyle(color: ink)),
        content: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.file(File(file.path), height: 220, fit: BoxFit.cover),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Use photo'),
          ),
        ],
      ),
    );
    if (preview != true) return;
    setState(() {
      photoPath = file.path;
      saving = true;
    });
    try {
      final uploaded = await Api.uploadFile(file.path);
      await saveProfile(avatar: uploaded['url'].toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo saved to your account.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Photo upload failed: ${e.toString().replaceFirst('Exception: ', '')}',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          photoPath = null;
          saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String)>[
      (Icons.person_outline_rounded, 'Name', values['Name'] ?? ''),
      (
        Icons.info_outline_rounded,
        'About',
        (values['About'] ?? '').isEmpty ? 'Set About' : (values['About'] ?? ''),
      ),
      (
        Icons.alternate_email_rounded,
        'Username',
        (values['Username'] ?? '').isEmpty
            ? 'Create username'
            : '@${values['Username']}',
      ),
      (Icons.phone_outlined, 'Phone', values['Phone'] ?? ''),
      (
        Icons.link_rounded,
        'Links',
        (values['Links'] ?? '').isEmpty ? 'Add links' : (values['Links'] ?? ''),
      ),
    ];
    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
        children: [
          Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 67,
                  backgroundColor: panelSoft,
                  backgroundImage: photoPath != null
                      ? FileImage(File(photoPath!))
                      : (avatarUrl != null && avatarUrl!.isNotEmpty
                            ? MtaaCachedImageProvider(Api.absolute(avatarUrl!))
                                  as ImageProvider
                            : null),
                  child:
                      photoPath == null &&
                          (avatarUrl == null || avatarUrl!.isEmpty)
                      ? MtaaIcon(
                          Icons.person_rounded,
                          color: mutedInk,
                          size: 68,
                        )
                      : null,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: purple,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: changePhoto,
                      child: const Padding(
                        padding: EdgeInsets.all(11),
                        child: MtaaIcon(
                          Icons.camera_alt_rounded,
                          color: Color(0xFF062B1B),
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 34),
          for (final row in rows)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 9,
              ),
              leading: MtaaIcon(row.$1, color: ink, size: 24),
              title: Text(
                row.$2,
                style: TextStyle(color: mutedInk, fontSize: 12),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  row.$3,
                  style: TextStyle(
                    color:
                        (row.$2 == 'About' || row.$2 == 'Username') &&
                            (values[row.$2] ?? '').isEmpty
                        ? purple
                        : ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              trailing: MtaaIcon(
                Icons.edit_outlined,
                color: mutedInk,
                size: 18,
              ),
              onTap: row.$2 == 'Phone' ? null : () => edit(row.$2),
            ),
          if (loading || saving)
            Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator(color: purple)),
            ),
        ],
      ),
    );
  }
}

class _SharedInfoCard extends StatelessWidget {
  final String title, data;
  final IconData icon;
  const _SharedInfoCard({
    required this.title,
    required this.icon,
    required this.data,
  });
  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> value = {};
    try {
      value = Map<String, dynamic>.from(jsonDecode(data) as Map);
    } catch (_) {}
    final name = (value['name'] ?? '').toString(),
        phone = (value['phone'] ?? '').toString();
    final price = (value['price'] ?? '').toString(),
        description = (value['description'] ?? '').toString();
    final url = (value['mapsUrl'] ?? '').toString();
    return Container(
      width: 235,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF142D29),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MtaaIcon(icon, color: const Color(0xFF58D6AE)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            name.isNotEmpty
                ? name
                : (phone.isNotEmpty ? phone : 'Shared location'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (phone.isNotEmpty)
            Text(phone, style: const TextStyle(color: Colors.white70)),
          if (price.isNotEmpty)
            Text('KSh $price', style: const TextStyle(color: Colors.white70)),
          if (description.isNotEmpty)
            Text(description, style: const TextStyle(color: Colors.white70)),
          if (url.isNotEmpty)
            TextButton.icon(
              onPressed: () => native.invokeMethod('openUrl', {'url': url}),
              icon: const MtaaIcon(Icons.map_outlined),
              label: const Text('Open in Maps'),
            ),
        ],
      ),
    );
  }
}

class PollMessageCard extends StatefulWidget {
  final int messageId;
  final String raw;
  const PollMessageCard({
    super.key,
    required this.messageId,
    required this.raw,
  });
  @override
  State<PollMessageCard> createState() => _PollMessageCardState();
}

class _PollMessageCardState extends State<PollMessageCard> {
  Map<String, dynamic>? poll;
  bool loading = true, voting = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await Api.get('/api/polls/${widget.messageId}');
      if (mounted) {
        setState(() => poll = Map<String, dynamic>.from(r['poll'] as Map));
      }
    } catch (_) {
      try {
        final v = Map<String, dynamic>.from(jsonDecode(widget.raw) as Map);
        if (mounted) setState(() => poll = v);
      } catch (_) {}
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _vote(int index) async {
    if (voting) return;
    setState(() => voting = true);
    try {
      final r = await Api.post('/api/polls/${widget.messageId}/vote', {
        'optionIndex': index,
      });
      if (mounted) {
        setState(() => poll = Map<String, dynamic>.from(r['poll'] as Map));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => voting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(width: 220, child: LinearProgressIndicator());
    }
    final p = poll ?? {};
    final options = List<dynamic>.from(p['options'] ?? []),
        counts = List<dynamic>.from(p['counts'] ?? []);
    final total = counts.fold<int>(0, (a, b) => a + (b as num).toInt());
    final voted = p['myVote'] != null;
    return Container(
      width: 240,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF142D29),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              MtaaIcon(Icons.poll, color: Color(0xFFFFC247)),
              SizedBox(width: 7),
              Text(
                'POLL',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            (p['question'] ?? 'Poll').toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...options.asMap().entries.map((e) {
            final n = e.key < counts.length
                ? (counts[e.key] as num).toInt()
                : 0;
            final double pct = total == 0 ? 0.0 : n / total;
            return Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: InkWell(
                onTap: voted || voting ? null : () => _vote(e.key),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .07),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              e.value.toString(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          Text(
                            '$n',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                      if (voted || total > 0)
                        LinearProgressIndicator(
                          value: pct,
                          backgroundColor: Colors.white12,
                          minHeight: 4,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
          Text(
            voted
                ? 'You voted - $total votes'
                : '$total votes - Tap an option to vote',
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class BlockedAccountsPage extends StatefulWidget {
  const BlockedAccountsPage({super.key});

  @override
  State<BlockedAccountsPage> createState() => _BlockedAccountsPageState();
}

class _BlockedAccountsPageState extends State<BlockedAccountsPage> {
  List<Map<String, dynamic>> blocked = [];
  bool loading = true;
  final Set<int> updating = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final response = await Api.get('/api/blocks');
      final rows = (response['blocked'] as List? ?? [])
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
      if (!mounted) return;
      setState(() {
        blocked = rows;
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Future<void> _unblock(Map<String, dynamic> person) async {
    final id = int.tryParse(person['id'].toString());
    if (id == null || updating.contains(id)) return;
    final name = (person['full_name'] ?? 'this account').toString();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Unblock account?'),
        content: Text(
          '$name will be able to contact you again, subject to your privacy settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Unblock'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => updating.add(id));
    try {
      await Api.request('DELETE', '/api/chats/$id/block');
      if (!mounted) return;
      setState(() {
        blocked.removeWhere((item) => item['id'].toString() == id.toString());
        updating.remove(id);
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$name has been unblocked.')));
    } catch (error) {
      if (!mounted) return;
      setState(() => updating.remove(id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'M';
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvas,
    appBar: AppBar(
      title: const Text('Blocked accounts'),
      backgroundColor: canvas,
      foregroundColor: ink,
      elevation: 0,
    ),
    body: RefreshIndicator(
      color: purple,
      onRefresh: _load,
      child: loading
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height * .55,
                  child: Center(
                    child: CircularProgressIndicator(color: purple),
                  ),
                ),
              ],
            )
          : blocked.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(28, 70, 28, 24),
              children: [
                MtaaIcon(Icons.verified_user_outlined, size: 58, color: purple),
                const SizedBox(height: 18),
                Text(
                  'No blocked accounts',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'People you block will appear here. You can unblock them whenever you choose.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedInk, height: 1.45),
                ),
              ],
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: brandMint,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    children: [
                      MtaaIcon(Icons.shield_outlined, color: purple, size: 23),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          'Blocked people cannot message or call you on MTAA. You can remove a block at any time.',
                          style: TextStyle(
                            color: ink,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  '${blocked.length} ${blocked.length == 1 ? 'ACCOUNT' : 'ACCOUNTS'}',
                  style: TextStyle(
                    color: mutedInk,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .8,
                  ),
                ),
                const SizedBox(height: 9),
                ...blocked.map((person) {
                  final id = int.tryParse(person['id'].toString()) ?? -1;
                  final name = (person['full_name'] ?? 'MTAA user').toString();
                  final username = (person['username'] ?? '').toString();
                  return Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: mutedInk.withValues(alpha: .10),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 5,
                      ),
                      leading: CircleAvatar(
                        radius: 23,
                        backgroundColor: brandMint,
                        foregroundColor: purple,
                        child: Text(
                          _initials(name),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      title: Text(
                        name,
                        style: TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        username.isNotEmpty
                            ? '@$username'
                            : (person['phone'] ?? 'MTAA account').toString(),
                        style: TextStyle(color: mutedInk, fontSize: 12),
                      ),
                      trailing: updating.contains(id)
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: purple,
                              ),
                            )
                          : TextButton(
                              onPressed: () => _unblock(person),
                              child: const Text('Unblock'),
                            ),
                    ),
                  );
                }),
              ],
            ),
    ),
  );
}

class MtaaFullScreenImagePage extends StatelessWidget {
  final String url;
  const MtaaFullScreenImagePage({super.key, required this.url});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Center(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 5,
                  child: Image(
                    image: MtaaCachedImageProvider(url),
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white70,
                      size: 56,
                    ),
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
