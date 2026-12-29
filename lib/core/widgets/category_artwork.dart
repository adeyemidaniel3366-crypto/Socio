import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';

/// Visual identity for each session category.
///
/// Socio has no photography yet; a distinct gradient plus a clear icon reads
/// faster than a placeholder image and stays usable at large text sizes.
class CategoryArtwork {
  const CategoryArtwork({required this.icon, required this.gradient});

  final IconData icon;
  final List<Color> gradient;

  static const Map<SessionCategory, CategoryArtwork> _styles =
      <SessionCategory, CategoryArtwork>{
    SessionCategory.music: CategoryArtwork(
      icon: Icons.graphic_eq_rounded,
      gradient: <Color>[Color(0xFF4A2BD9), Color(0xFFB14BE0)],
    ),
    SessionCategory.talk: CategoryArtwork(
      icon: Icons.forum_rounded,
      gradient: <Color>[Color(0xFF1F3FB4), Color(0xFF2FB6C9)],
    ),
    SessionCategory.games: CategoryArtwork(
      icon: Icons.extension_rounded,
      gradient: <Color>[Color(0xFF0F8A5F), Color(0xFFB7D934)],
    ),
    SessionCategory.wellbeing: CategoryArtwork(
      icon: Icons.spa_rounded,
      gradient: <Color>[Color(0xFF0E7A73), Color(0xFF7CD9B5)],
    ),
    SessionCategory.learning: CategoryArtwork(
      icon: Icons.school_rounded,
      gradient: <Color>[Color(0xFF2E4BC6), Color(0xFF7C8BFF)],
    ),
    SessionCategory.comedy: CategoryArtwork(
      icon: Icons.theater_comedy_rounded,
      gradient: <Color>[Color(0xFFC2410C), Color(0xFFF5B942)],
    ),
  };

  static CategoryArtwork of(SessionCategory category) =>
      _styles[category] ?? _styles[SessionCategory.talk]!;

  /// The gradient to draw for a session, honouring audio-only sessions.
  static LinearGradient gradientFor(SessionCategory category) =>
      LinearGradient(
        colors: of(category).gradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}
