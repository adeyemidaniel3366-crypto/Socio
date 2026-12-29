/// Shared error types for the Socio prototype.
///
/// The in-memory data layer raises [AppFailure] so the UI can show an
/// explicit error state (and a retry affordance) instead of guessing why
/// something failed. A production backend would map transport and
/// authorization failures onto the same type.
library;

/// A user-facing failure with a stable [code] for logging and tests.
class AppFailure implements Exception {
  const AppFailure(
    this.message, {
    this.code = 'unknown',
    this.isRetryable = true,
  });

  /// A short, non-technical message that is safe to show in the UI.
  final String message;

  /// Stable machine-readable identifier.
  final String code;

  /// Whether retrying the same operation could reasonably succeed.
  final bool isRetryable;

  /// A generic failure for unreachable data.
  const AppFailure.network({
    this.message = 'We could not reach Socio. Check your connection.',
  })  : code = 'network',
        isRetryable = true;

  @override
  String toString() => 'AppFailure($code): $message';
}
