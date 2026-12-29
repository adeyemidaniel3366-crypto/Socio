import 'package:material_ui/material_ui.dart';

import '../../app/theme/socio_theme.dart';
import '../../domain/domain.dart';

/// A circular avatar that derives a stable gradient from a name.
///
/// Socio has no photo uploads yet, so initials are the honest default. The same
/// person always gets the same colours, which makes rooms easier to read.
class AvatarBubble extends StatelessWidget {
  const AvatarBubble({
    super.key,
    required this.name,
    this.size = 44,
    this.isSpeaking = false,
    this.isMuted = false,
    this.semanticLabel,
  });

  final String name;
  final double size;

  /// Draws a focus ring when this person is speaking.
  final bool isSpeaking;

  /// Draws a muted microphone badge.
  final bool isMuted;
  final String? semanticLabel;

  static const List<List<Color>> _palettes = <List<Color>>[
    <Color>[Color(0xFF6C5CE7), Color(0xFF9B8CFF)],
    <Color>[Color(0xFFFF6B4A), Color(0xFFFFA36B)],
    <Color>[Color(0xFF00A88F), Color(0xFF5BD9BE)],
    <Color>[Color(0xFF2D6BFF), Color(0xFF6FA8FF)],
    <Color>[Color(0xFFB5179E), Color(0xFFF065C8)],
    <Color>[Color(0xFF8A5A00), Color(0xFFE0A93B)],
    <Color>[Color(0xFF3D5A80), Color(0xFF7FA6C9)],
  ];

  @override
  Widget build(BuildContext context) {
    final SocioColors colors = SocioTheme.colorsOf(context);
    final int index = name.isEmpty ? 0 : name.codeUnits.fold<int>(0, (int a, int b) => a + b) % _palettes.length;
    final List<Color> gradient = _palettes[index];

    return Semantics(
      label: semanticLabel ?? name,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: isSpeaking
                    ? Border.all(color: colors.speakingRing, width: 3)
                    : null,
              ),
              child: Text(
                _initials(name),
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: size * 0.34,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            if (isMuted)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: colors.danger,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.surface,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.mic_off_rounded,
                    size: size * 0.2,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _initials(String name) {
    final List<String> parts = name
        .trim()
        .split(' ')
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}'
        .toUpperCase();
  }
}

/// Convenience avatar for a [UserProfile].
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.user,
    this.size = 44,
    this.isSpeaking = false,
    this.showMuted = false,
  });

  final UserProfile user;
  final double size;
  final bool isSpeaking;
  final bool showMuted;

  @override
  Widget build(BuildContext context) {
    return AvatarBubble(
      name: user.displayName,
      size: size,
      isSpeaking: isSpeaking,
      isMuted: showMuted,
      semanticLabel: '${user.displayName}, @${user.handle}',
    );
  }
}
