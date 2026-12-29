import 'user_profile.dart';

/// A person the viewer can call privately, with a hint about the last call.
class CallContact {
  const CallContact({
    required this.user,
    this.lastInteraction = '',
    this.isFavourite = false,
    this.canCallBack = true,
  });

  final UserProfile user;

  /// For example `Yesterday · 12 min` or `Missed call`.
  final String lastInteraction;
  final bool isFavourite;

  /// False when the contact has blocked calls or is otherwise unreachable.
  final bool canCallBack;

  CallContact copyWith({bool? isFavourite}) {
    return CallContact(
      user: user,
      lastInteraction: lastInteraction,
      isFavourite: isFavourite ?? this.isFavourite,
      canCallBack: canCallBack,
    );
  }
}
