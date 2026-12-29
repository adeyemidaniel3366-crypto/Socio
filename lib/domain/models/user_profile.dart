/// A person using Socio, as seen by the current viewer.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.handle,
    this.bio = '',
    this.topics = const <String>[],
    this.isHost = false,
    this.isVerified = false,
    this.followerCount = 0,
    this.hostedSessions = 0,
    this.isFollowing = false,
  });

  final String id;
  final String displayName;

  /// Handle without the leading `@`.
  final String handle;
  final String bio;
  final List<String> topics;

  /// Whether this person hosts sessions regularly.
  final bool isHost;

  /// Whether the account has completed Socio's host verification.
  final bool isVerified;
  final int followerCount;
  final int hostedSessions;
  final bool isFollowing;

  /// The first word of [displayName], used for greetings.
  String get firstName {
    final List<String> parts =
        displayName.trim().split(' ').where((String part) => part.isNotEmpty).toList();
    return parts.isEmpty ? displayName : parts.first;
  }

  /// Up to two uppercase initials, used by the avatar fallback.
  String get initials {
    final List<String> parts =
        displayName.trim().split(' ').where((String part) => part.isNotEmpty).toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return _firstLetter(parts.first);
    }
    return '${_firstLetter(parts.first)}${_firstLetter(parts[1])}';
  }

  UserProfile copyWith({
    String? displayName,
    String? handle,
    String? bio,
    List<String>? topics,
    bool? isHost,
    bool? isVerified,
    int? followerCount,
    int? hostedSessions,
    bool? isFollowing,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      handle: handle ?? this.handle,
      bio: bio ?? this.bio,
      topics: topics ?? this.topics,
      isHost: isHost ?? this.isHost,
      isVerified: isVerified ?? this.isVerified,
      followerCount: followerCount ?? this.followerCount,
      hostedSessions: hostedSessions ?? this.hostedSessions,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}

String _firstLetter(String value) {
  if (value.isEmpty) {
    return '?';
  }
  return value.substring(0, 1).toUpperCase();
}
