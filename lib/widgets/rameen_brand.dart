import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/rameen_theme.dart';

/// Rameen Wordmark with rounded modern ramen-inspired typography and steam dot accent
class RameenWordmark extends StatelessWidget {
  final double fontSize;
  final Color? color;
  final bool showBadgeIcon;

  const RameenWordmark({
    super.key,
    this.fontSize = 26,
    this.color,
    this.showBadgeIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? RameenColors.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showBadgeIcon) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(fontSize * 0.3),
            child: Image.asset(
              'assets/icon/rameen_icon.png',
              width: fontSize * 1.15,
              height: fontSize * 1.15,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: fontSize * 0.28),
        ],
        Text(
          'rameen',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.9,
            color: c,
            height: 1.0,
          ),
        ),
      ],
    );
  }
}

/// Cute Ramen Mascot Badge (replaces Udoon's green mountain mascot)
class RameenMascotBadge extends StatelessWidget {
  final double size;
  const RameenMascotBadge({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: RameenColors.primaryLight,
        border: Border.all(
          color: RameenColors.primary.withValues(alpha: 0.25),
          width: 2,
        ),
      ),
      padding: EdgeInsets.all(size * 0.08),
      child: ClipOval(
        child: Image.asset(
          'assets/icon/rameen_icon.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

/// Signature Curved Terracotta Header for Library, Playground, Talk, Mock Test
class RameenCurvedHeader extends StatelessWidget {
  final String title;
  final String? jpTag;
  final String? subtitle;
  final Widget? trailing;
  final Widget? leading;
  final Widget? bottom;

  const RameenCurvedHeader({
    super.key,
    required this.title,
    this.jpTag,
    this.subtitle,
    this.trailing,
    this.leading,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [RameenColors.primary, RameenColors.primaryDark],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (jpTag != null) ...[
                          const SizedBox(width: 10),
                          Text(
                            jpTag!,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 18,
                              fontFamily: 'KleeOne',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              if (bottom != null) ...[
                const SizedBox(height: 12),
                bottom!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Level Pill Widget used in AppBars and Curved Headers
class LevelPillButton extends StatelessWidget {
  final JlptLevel level;
  final VoidCallback onTap;
  final bool onColoredHeader;

  const LevelPillButton({
    super.key,
    required this.level,
    required this.onTap,
    this.onColoredHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onColoredHeader
          ? Colors.white.withValues(alpha: 0.22)
          : RameenColors.primary,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                level.code,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 3),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Crisp 12x12 / 12x16 Pixel-Art Climber Avatar (headshot or full body for the mountain path!)
class PixelAvatarWidget extends StatelessWidget {
  final AvatarConfig config;
  final double size;
  final bool fullBody;

  const PixelAvatarWidget({
    super.key,
    required this.config,
    this.size = 48,
    this.fullBody = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: fullBody ? size * 1.45 : size,
      child: CustomPaint(
        painter: _PixelAvatarPainter(config: config, fullBody: fullBody),
      ),
    );
  }
}

class _PixelAvatarPainter extends CustomPainter {
  final AvatarConfig config;
  final bool fullBody;
  _PixelAvatarPainter({required this.config, required this.fullBody});

  @override
  void paint(Canvas canvas, Size size) {
    final cols = 12;
    final rows = fullBody ? 18 : 12;
    final px = size.width / cols;
    final py = size.height / rows;

    void rect(int x, int y, int w, int h, Color c) {
      canvas.drawRect(
        Rect.fromLTWH(x * px, y * py, w * px + 0.4, h * py + 0.4),
        Paint()..color = c,
      );
    }

    final hair = Color(config.hairColorValue);
    final skin = Color(config.skinColorValue);
    final shirt = Color(config.shirtColorValue);
    final eye = const Color(0xFF1F1A17);
    final mouth = const Color(0xFFE07A85);
    final pants = const Color(0xFF2D4373);
    final shoe = const Color(0xFF3E3530);

    // Head base
    rect(3, 3, 6, 6, skin);

    // Hair styles (0..10)
    switch (config.hairStyle % 11) {
      case 0: // Classic short
        rect(3, 1, 6, 2, hair);
        rect(2, 2, 8, 2, hair);
        break;
      case 1: // Buzz flat
        rect(3, 2, 6, 2, hair);
        break;
      case 2: // Side swept
        rect(3, 1, 6, 2, hair);
        rect(2, 2, 5, 2, hair);
        rect(7, 2, 2, 1, hair);
        break;
      case 3: // Spiky
        rect(2, 1, 2, 2, hair);
        rect(5, 1, 2, 2, hair);
        rect(8, 1, 2, 2, hair);
        rect(2, 2, 8, 2, hair);
        break;
      case 4: // Bowl cut
        rect(2, 1, 8, 3, hair);
        rect(2, 4, 1, 2, hair);
        rect(9, 4, 1, 2, hair);
        break;
      case 5: // Long straight
        rect(2, 1, 8, 3, hair);
        rect(1, 3, 2, 7, hair);
        rect(9, 3, 2, 7, hair);
        break;
      case 6: // Bob (default cozy)
        rect(3, 1, 6, 2, hair);
        rect(2, 2, 8, 2, hair);
        rect(2, 4, 1, 4, hair);
        rect(9, 4, 1, 4, hair);
        break;
      case 7: // Fluffy wavy
        rect(2, 1, 8, 2, hair);
        rect(1, 2, 10, 3, hair);
        rect(1, 5, 2, 2, hair);
        rect(9, 5, 2, 2, hair);
        break;
      case 8: // Curly puff
        rect(2, 0, 8, 3, hair);
        rect(1, 2, 10, 3, hair);
        rect(2, 5, 1, 2, hair);
        rect(9, 5, 1, 2, hair);
        break;
      case 9: // Clean bald / minimal
        rect(3, 2, 6, 1, skin);
        break;
      case 10: // Hoodie / Ramen chef cap
        rect(2, 1, 8, 2, shirt);
        rect(1, 2, 2, 7, shirt);
        rect(9, 2, 2, 7, shirt);
        rect(3, 2, 6, 2, hair);
        break;
    }

    // Eyes (0..3)
    switch (config.eyeStyle % 4) {
      case 0:
        rect(4, 5, 1, 2, eye);
        rect(7, 5, 1, 2, eye);
        break;
      case 1: // Wide cute eyes with sparkle
        rect(4, 5, 1, 2, eye);
        rect(7, 5, 1, 2, eye);
        rect(4, 5, 1, 1, Colors.white.withValues(alpha: 0.55));
        rect(7, 5, 1, 1, Colors.white.withValues(alpha: 0.55));
        break;
      case 2: // Happy squint
        rect(4, 6, 2, 1, eye);
        rect(7, 6, 2, 1, eye);
        break;
      case 3: // Glasses
        rect(3, 5, 3, 2, const Color(0xFF2B2521));
        rect(6, 5, 3, 2, const Color(0xFF2B2521));
        rect(4, 5, 1, 1, Colors.white);
        rect(7, 5, 1, 1, Colors.white);
        break;
    }

    // Mouth
    rect(5, 8, 2, 1, mouth);

    // Shoulders / Shirt
    rect(2, 9, 8, 3, shirt);
    rect(1, 10, 1, 2, shirt);
    rect(10, 10, 1, 2, shirt);

    if (fullBody) {
      // Torso + Arms
      rect(3, 12, 6, 2, shirt);
      rect(1, 12, 2, 2, skin);
      rect(9, 12, 2, 2, skin);
      // Legs
      rect(3, 14, 2, 3, pants);
      rect(7, 14, 2, 3, pants);
      // Shoes
      rect(3, 17, 2, 1, shoe);
      rect(7, 17, 2, 1, shoe);
    }
  }

  @override
  bool shouldRepaint(covariant _PixelAvatarPainter old) =>
      old.config != config || old.fullBody != fullBody;
}
