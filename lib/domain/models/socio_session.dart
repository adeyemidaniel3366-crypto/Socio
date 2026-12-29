import 'user_profile.dart';

/// The three experiences Socio is built around.
enum SessionKind {
  /// Private one-to-one or small-group video call.
  privateCall,

  /// Public, host-led conversation with an audience and a stage.
  liveRoom,

  /// Host-led format with structured participation (polls, quizzes, prompts).
  interactiveShow,
}

/// Broad topic used for browsing and for choosing artwork.
enum SessionCategory { music, talk, games, wellbeing, learning, comedy }

/// Who is allowed to find and join a session.
enum SessionVisibility {
  /// Listed in Discover; anyone can listen.
  public,

  /// Reachable only through an invitation that names the person.
  inviteOnly,

  /// Not discoverable at all; access is checked against the participant list.
  private,
}

/// Lifecycle of a session.
enum SessionStatus { live, upcoming, ended }

extension SessionKindX on SessionKind {
  String get label {
    switch (this) {
      case SessionKind.privateCall:
        return 'Private call';
      case SessionKind.liveRoom:
        return 'Live room';
      case SessionKind.interactiveShow:
        return 'Interactive show';
    }
  }
}

extension SessionCategoryX on SessionCategory {
  String get label {
    switch (this) {
      case SessionCategory.music:
        return 'Music';
      case SessionCategory.talk:
        return 'Talk';
      case SessionCategory.games:
        return 'Games';
      case SessionCategory.wellbeing:
        return 'Wellbeing';
      case SessionCategory.learning:
        return 'Learning';
      case SessionCategory.comedy:
        return 'Comedy';
    }
  }
}

extension SessionVisibilityX on SessionVisibility {
  String get label {
    switch (this) {
      case SessionVisibility.public:
        return 'Public';
      case SessionVisibility.inviteOnly:
        return 'Invite only';
      case SessionVisibility.private:
        return 'Private';
    }
  }

  /// Explains in plain language who can see and join the session.
  String get explanation {
    switch (this) {
      case SessionVisibility.public:
        return 'Listed in Discover. Anyone can listen; the host approves speakers.';
      case SessionVisibility.inviteOnly:
        return 'Hidden from Discover. Everyone here accepted an invitation.';
      case SessionVisibility.private:
        return 'Private to the people in this call. It never appears in Discover.';
    }
  }
}

extension SessionStatusX on SessionStatus {
  String get label {
    switch (this) {
      case SessionStatus.live:
        return 'Live';
      case SessionStatus.upcoming:
        return 'Upcoming';
      case SessionStatus.ended:
        return 'Ended';
    }
  }
}

/// A live room, interactive show or private call.
class SocioSession {
  const SocioSession({
    required this.id,
    required this.title,
    required this.summary,
    required this.kind,
    required this.category,
    required this.visibility,
    required this.status,
    required this.host,
    this.coHosts = const <UserProfile>[],
    this.audienceCount = 0,
    this.startsAt,
    this.durationMinutes = 45,
    this.rules = const <String>[],
    this.showFormat,
    this.roundCount = 0,
    this.isJoined = false,
    this.audioOnly = false,
  });

  final String id;
  final String title;

  /// One or two sentences describing the topic.
  final String summary;
  final SessionKind kind;
  final SessionCategory category;
  final SessionVisibility visibility;
  final SessionStatus status;
  final UserProfile host;
  final List<UserProfile> coHosts;

  /// People currently watching or listening.
  final int audienceCount;

  /// When an upcoming session starts; null for live sessions.
  final DateTime? startsAt;
  final int durationMinutes;

  /// Host-authored participation rules, shown before joining.
  final List<String> rules;

  /// Only set for [SessionKind.interactiveShow].
  final ShowFormat? showFormat;

  /// Number of rounds a show runs for.
  final int roundCount;

  /// Whether the current user has already joined.
  final bool isJoined;

  /// Audio-only sessions never request the camera.
  final bool audioOnly;

  bool get isLive => status == SessionStatus.live;
  bool get isUpcoming => status == SessionStatus.upcoming;
  bool get isPrivateCall => kind == SessionKind.privateCall;

  /// Private calls are never listed publicly; this mirrors the server rule
  /// enforced by the data layer.
  bool get isDiscoverable => visibility == SessionVisibility.public;

  /// Language used on chips and detail rows.
  String get visibilityLabel => visibility.label;

  /// A human sentence such as `Starts in 20 min`.
  String startLabel(DateTime now) {
    if (status == SessionStatus.ended) {
      return 'Ended';
    }
    if (isLive) {
      return 'Live now';
    }
    final DateTime? start = startsAt;
    if (start == null) {
      return 'Starting soon';
    }
    final Duration until = start.difference(now);
    if (until.inMinutes <= 0) {
      return 'Starting now';
    }
    if (until.inMinutes < 60) {
      return 'Starts in ${until.inMinutes} min';
    }
    if (until.inHours < 24) {
      final int hours = until.inHours;
      final int minutes = until.inMinutes % 60;
      return minutes == 0
          ? 'Starts in ${hours}h'
          : 'Starts in ${hours}h ${minutes}m';
    }
    final int days = until.inDays;
    return days == 1 ? 'Starts tomorrow' : 'Starts in $days days';
  }

  SocioSession copyWith({
    String? title,
    String? summary,
    SessionKind? kind,
    SessionCategory? category,
    SessionVisibility? visibility,
    SessionStatus? status,
    UserProfile? host,
    List<UserProfile>? coHosts,
    int? audienceCount,
    DateTime? startsAt,
    int? durationMinutes,
    List<String>? rules,
    ShowFormat? showFormat,
    int? roundCount,
    bool? isJoined,
    bool? audioOnly,
  }) {
    return SocioSession(
      id: id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      kind: kind ?? this.kind,
      category: category ?? this.category,
      visibility: visibility ?? this.visibility,
      status: status ?? this.status,
      host: host ?? this.host,
      coHosts: coHosts ?? this.coHosts,
      audienceCount: audienceCount ?? this.audienceCount,
      startsAt: startsAt ?? this.startsAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      rules: rules ?? this.rules,
      showFormat: showFormat ?? this.showFormat,
      roundCount: roundCount ?? this.roundCount,
      isJoined: isJoined ?? this.isJoined,
      audioOnly: audioOnly ?? this.audioOnly,
    );
  }
}

/// The host-led formats Socio supports.
enum ShowFormat {
  bigQuestion,
  quickfireQuiz,
  openMicLounge,
  communityPoll,
  rapidFire,
  teamMode,
}

extension ShowFormatX on ShowFormat {
  String get label {
    switch (this) {
      case ShowFormat.bigQuestion:
        return 'The Big Question';
      case ShowFormat.quickfireQuiz:
        return 'Quickfire Quiz';
      case ShowFormat.openMicLounge:
        return 'Open Mic Lounge';
      case ShowFormat.communityPoll:
        return 'Community Poll';
      case ShowFormat.rapidFire:
        return 'Rapid-Fire Rounds';
      case ShowFormat.teamMode:
        return 'Team Mode';
    }
  }

  String get tagline {
    switch (this) {
      case ShowFormat.bigQuestion:
        return 'One prompt, many answers';
      case ShowFormat.quickfireQuiz:
        return 'Short rounds of knowledge questions';
      case ShowFormat.openMicLounge:
        return 'A moderated queue for sharing ideas';
      case ShowFormat.communityPoll:
        return 'Vote, then reveal the room together';
      case ShowFormat.rapidFire:
        return 'Timed prompts with clear turn-taking';
      case ShowFormat.teamMode:
        return 'Join a team and solve it together';
    }
  }

  String get description {
    switch (this) {
      case ShowFormat.bigQuestion:
        return 'The host shares a discussion prompt. Everyone can answer, and '
            'the host brings selected answers to the stage.';
      case ShowFormat.quickfireQuiz:
        return 'Several short question rounds. Answers lock as soon as you pick, '
            'and the host reveals the correct option after each round.';
      case ShowFormat.openMicLounge:
        return 'A supportive speaking queue. Raise your hand, and the host '
            'invites people up one at a time.';
      case ShowFormat.communityPoll:
        return 'The room votes on a question, then results are revealed with a '
            'short discussion afterwards.';
      case ShowFormat.rapidFire:
        return 'Fast prompts with a visible countdown so everyone knows how long '
            'they have to answer.';
      case ShowFormat.teamMode:
        return 'Participants are split into teams that collaborate on the same '
            'challenge before a shared reveal.';
    }
  }
}

/// Everything the current user has chosen when creating a session.
class SessionDraft {
  const SessionDraft({
    required this.title,
    required this.summary,
    required this.kind,
    required this.category,
    required this.visibility,
    this.showFormat,
    this.rules = const <String>[],
    this.audioOnly = false,
  });

  final String title;
  final String summary;
  final SessionKind kind;
  final SessionCategory category;
  final SessionVisibility visibility;
  final ShowFormat? showFormat;
  final List<String> rules;
  final bool audioOnly;

  /// Default participation rules offered to new hosts.
  static const List<String> defaultRules = <String>[
    'Be kind: disagree with ideas, never with people.',
    'Wait for the host to invite you to the stage.',
    'No recording without telling everyone in the room.',
    'Keep personal details private.',
  ];
}
