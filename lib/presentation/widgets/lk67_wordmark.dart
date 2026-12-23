import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// LK67 wordmark set in Inter, the only typeface in the system.
class Lk67Wordmark extends StatelessWidget {
  final double size;
  final Color? color;

  const Lk67Wordmark({super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'LK67',
      header: true,
      child: Text(
        'LK67',
        style: GoogleFonts.inter(
          fontSize: size,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          height: 1,
          color: color ?? AppColors.ink,
        ),
      ),
    );
  }
}
