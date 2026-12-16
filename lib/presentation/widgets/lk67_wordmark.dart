import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// LK67 wordmark — tight all-caps logotype with an electric-blue sheen.
class Lk67Wordmark extends StatelessWidget {
  final double size;
  final bool withPlus;
  final Color? color;

  const Lk67Wordmark({
    super.key,
    this.size = 24,
    this.withPlus = true,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: color != null
          ? [color!, color!]
          : const [Colors.white, Color(0xFF7DB2FF)],
    );
    final paint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size * 3.9, size));

    return Semantics(
      label: 'LK67',
      header: true,
      child: Padding(
        padding: EdgeInsets.only(right: withPlus ? size * 0.3 : 0),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Text(
              'LK67',
              style: TextStyle(
                fontSize: size,
                fontWeight: FontWeight.w900,
                letterSpacing: size * 0.15,
                height: 1,
                foreground: paint,
              ),
            ),
            if (withPlus)
              Positioned(
                top: -size * 0.10,
                right: -size * 0.26,
                child: Text(
                  '+',
                  style: TextStyle(
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    color: AppColors.accentBright,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
