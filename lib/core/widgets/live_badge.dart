import 'package:material_ui/material_ui.dart';

import '../../app/theme/socio_motion.dart';
import '../../app/theme/socio_theme.dart';

/// A pulsing "LIVE" indicator.
///
/// The pulse stops when animations are disabled, so the badge remains readable
/// and does not distract people who asked for reduced motion.
class LiveBadge extends StatefulWidget {
  const LiveBadge({super.key, this.label = 'LIVE', this.onDark = true});

  final String label;

  /// Use light text, for placement over stage artwork.
  final bool onDark;

  @override
  State<LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SocioMotion.reduceMotion(context)) {
      _controller.stop();
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    final Color dot = widget.onDark ? Colors.white : colors.danger;
    final Color background = widget.onDark
        ? Colors.black.withValues(alpha: 0.38)
        : colors.danger.withValues(alpha: 0.12);
    final Color text = widget.onDark ? Colors.white : colors.danger;

    return Semantics(
      label: 'Live now',
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(SocioRadii.pill),
          border: Border.all(color: dot.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FadeTransition(
              opacity: Tween<double>(begin: 0.35, end: 1).animate(
                CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
              ),
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              widget.label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: text,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
