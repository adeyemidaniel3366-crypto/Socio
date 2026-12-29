import '../../domain/domain.dart';

/// Synthetic content for the prototype.
///
/// Everything here is made up: names, handles, rooms, polls and messages. No
/// real personal data is used, which keeps the fake data layer safe to run in
/// tests and demos.
class SocioSeed {
  const SocioSeed._();

  static const UserProfile currentUser = UserProfile(
    id: 'u-me',
    displayName: 'Daniel Adeyemi',
    handle: 'daniel',
    bio: 'Curious about music, slow design, and how communities hold space '
        'for each other. Hosting Open Studio Hours on Thursdays.',
    topics: <String>['Music', 'Design', 'Community'],
    isHost: true,
    followerCount: 486,
    hostedSessions: 12,
  );

  static const UserProfile amara = UserProfile(
    id: 'u-amara',
    displayName: 'Amara Okonkwo',
    handle: 'amaralistens',
    bio: 'Vinyl, late-night radio, and the stories between tracks.',
    topics: <String>['Music', 'Storytelling'],
    isHost: true,
    isVerified: true,
    followerCount: 12400,
    hostedSessions: 186,
  );

  static const UserProfile tunde = UserProfile(
    id: 'u-tunde',
    displayName: 'Tunde Bello',
    handle: 'tundebello',
    bio: 'Rest as a design constraint. Calm rooms, small groups.',
    topics: <String>['Wellbeing', 'Design'],
    isHost: true,
    followerCount: 3200,
    hostedSessions: 54,
  );

  static const UserProfile zainab = UserProfile(
    id: 'u-zainab',
    displayName: 'Zainab Yusuf',
    handle: 'zainabspeaks',
    bio: 'Host of The Big Question. I collect good questions.',
    topics: <String>['Talk', 'Community'],
    isHost: true,
    isVerified: true,
    followerCount: 8800,
    hostedSessions: 92,
  );

  static const UserProfile chidi = UserProfile(
    id: 'u-chidi',
    displayName: 'Chidi Nwosu',
    handle: 'chidiq',
    bio: 'Quizmaster. Lagos trivia, mostly harmless.',
    topics: <String>['Games', 'Learning'],
    isHost: true,
    followerCount: 5100,
    hostedSessions: 121,
  );

  static const UserProfile ifeoma = UserProfile(
    id: 'u-ifeoma',
    displayName: 'Ifeoma Eze',
    handle: 'ifeomabuilds',
    bio: 'Product person. I run community polls and actually read them.',
    topics: <String>['Learning', 'Community'],
    isHost: true,
    followerCount: 2600,
    hostedSessions: 38,
  );

  static const UserProfile sade = UserProfile(
    id: 'u-sade',
    displayName: 'Sade Adeyemi',
    handle: 'sadeopenmic',
    bio: 'Open Mic Lounge. First-timers get the good chair.',
    topics: <String>['Comedy', 'Storytelling'],
    isHost: true,
    followerCount: 4100,
    hostedSessions: 77,
  );

  static const UserProfile kojo = UserProfile(
    id: 'u-kojo',
    displayName: 'Kojo Mensah',
    handle: 'kojostudies',
    bio: 'Quiet co-working host. Camera optional, focus required.',
    topics: <String>['Learning', 'Wellbeing'],
    isHost: true,
    followerCount: 1500,
    hostedSessions: 64,
  );

  static const UserProfile femi = UserProfile(
    id: 'u-femi',
    displayName: 'Femi Ajayi',
    handle: 'femionstage',
    bio: 'Sunday Stand-up Swap: bring a bit, leave with a better one.',
    topics: <String>['Comedy'],
    isHost: true,
    followerCount: 920,
    hostedSessions: 21,
  );

  static const UserProfile tola = UserProfile(
    id: 'u-tola',
    displayName: 'Tola Adebayo',
    handle: 'tolaade',
    bio: 'Records sleeve notes as voice memos.',
    topics: <String>['Music'],
    followerCount: 340,
  );

  static const UserProfile dayo = UserProfile(
    id: 'u-dayo',
    displayName: 'Dayo Ogunleye',
    handle: 'dayocodes',
    bio: 'Building small tools for community organisers.',
    topics: <String>['Learning', 'Community'],
    followerCount: 210,
  );

  static const UserProfile nneka = UserProfile(
    id: 'u-nneka',
    displayName: 'Nneka Obi',
    handle: 'nnekab',
    bio: 'Here for the questions, not the answers.',
    topics: <String>['Talk'],
    followerCount: 88,
  );

  static const UserProfile bashir = UserProfile(
    id: 'u-bashir',
    displayName: 'Bashir Lawal',
    handle: 'bashirl',
    bio: 'Quietly learning to speak up in rooms like this.',
    topics: <String>['Wellbeing'],
    followerCount: 45,
  );

  static const UserProfile grace = UserProfile(
    id: 'u-grace',
    displayName: 'Grace Umeh',
    handle: 'graceumeh',
    bio: 'Producer. Ask me about the run sheet.',
    topics: <String>['Music', 'Community'],
    followerCount: 640,
  );

  /// Everyone the prototype can put in a room.
  static const List<UserProfile> people = <UserProfile>[
    amara,
    tunde,
    zainab,
    chidi,
    ifeoma,
    sade,
    kojo,
    femi,
    tola,
    dayo,
    nneka,
    bashir,
    grace,
  ];

  static const List<String> _standardRules = <String>[
    'Be kind: disagree with ideas, never with people.',
    'Wait for the host to invite you to the stage.',
    'No recording without telling everyone in the room.',
    'Keep personal details private.',
  ];

  /// Rooms, shows and calls available when the app starts.
  static List<SocioSession> sessions(DateTime now) {
    return <SocioSession>[
      SocioSession(
        id: 's-vinyl',
        title: 'Late Night Vinyl Stories',
        summary: 'Amara plays one side of a record and we talk about the '
            'memories it drags up. Bring a story, not a request.',
        kind: SessionKind.liveRoom,
        category: SessionCategory.music,
        visibility: SessionVisibility.public,
        status: SessionStatus.live,
        host: amara,
        coHosts: const <UserProfile>[tola],
        audienceCount: 128,
        durationMinutes: 90,
        rules: _standardRules,
      ),
      SocioSession(
        id: 's-rest',
        title: 'Designing for Rest',
        summary: 'A slow conversation about products that let people stop. '
            'Tunde opens with three examples, then the room takes over.',
        kind: SessionKind.liveRoom,
        category: SessionCategory.wellbeing,
        visibility: SessionVisibility.public,
        status: SessionStatus.live,
        host: tunde,
        audienceCount: 46,
        durationMinutes: 60,
        rules: _standardRules,
      ),
      SocioSession(
        id: 's-studio',
        title: 'Open Studio Hours',
        summary: 'Your weekly room. Bring a work-in-progress; we listen, ask '
            'two questions, and move on. No feedback unless it is requested.',
        kind: SessionKind.liveRoom,
        category: SessionCategory.talk,
        visibility: SessionVisibility.public,
        status: SessionStatus.live,
        host: currentUser,
        coHosts: const <UserProfile>[grace],
        audienceCount: 18,
        durationMinutes: 45,
        rules: _standardRules,
      ),
      SocioSession(
        id: 's-quiz',
        title: 'Quickfire Quiz: Lagos After Dark',
        summary: 'Three short rounds of street-food, sound-system and skyline '
            'trivia. Answers lock as soon as you pick.',
        kind: SessionKind.interactiveShow,
        category: SessionCategory.games,
        visibility: SessionVisibility.public,
        status: SessionStatus.live,
        host: chidi,
        audienceCount: 212,
        durationMinutes: 30,
        showFormat: ShowFormat.quickfireQuiz,
        roundCount: 3,
        rules: _standardRules,
      ),
      SocioSession(
        id: 's-poll',
        title: 'Community Poll: What should we build next?',
        summary: 'Ifeoma puts three options on the table, the room votes, and '
            'then we talk through what the result actually means.',
        kind: SessionKind.interactiveShow,
        category: SessionCategory.learning,
        visibility: SessionVisibility.public,
        status: SessionStatus.live,
        host: ifeoma,
        audienceCount: 74,
        durationMinutes: 25,
        showFormat: ShowFormat.communityPoll,
        roundCount: 2,
        rules: _standardRules,
      ),
      SocioSession(
        id: 's-bigquestion',
        title: 'The Big Question: Can friendship be designed?',
        summary: 'Zainab brings one prompt and no answers. Write your response, '
            'then listen to how other people answered the same question.',
        kind: SessionKind.interactiveShow,
        category: SessionCategory.talk,
        visibility: SessionVisibility.public,
        status: SessionStatus.upcoming,
        host: zainab,
        audienceCount: 0,
        startsAt: now.add(const Duration(minutes: 25)),
        durationMinutes: 40,
        showFormat: ShowFormat.bigQuestion,
        roundCount: 3,
        rules: _standardRules,
      ),
      SocioSession(
        id: 's-openmic',
        title: 'Open Mic Lounge — First Timers Welcome',
        summary: 'A moderated queue for whatever you are working on: a poem, a '
            'joke, a half-finished song. The host brings people up one at a time.',
        kind: SessionKind.interactiveShow,
        category: SessionCategory.comedy,
        visibility: SessionVisibility.public,
        status: SessionStatus.upcoming,
        host: sade,
        audienceCount: 0,
        startsAt: now.add(const Duration(hours: 2)),
        durationMinutes: 75,
        showFormat: ShowFormat.openMicLounge,
        roundCount: 2,
        rules: _standardRules,
      ),
      SocioSession(
        id: 's-study',
        title: 'Study Room: Quiet Co-Working',
        summary: 'Audio only. We state one intention each, work in silence for '
            'forty minutes, then say how it went.',
        kind: SessionKind.liveRoom,
        category: SessionCategory.learning,
        visibility: SessionVisibility.public,
        status: SessionStatus.live,
        host: kojo,
        audienceCount: 64,
        durationMinutes: 50,
        audioOnly: true,
        rules: _standardRules,
      ),
      SocioSession(
        id: 's-invite',
        title: 'Grace’s Listening Party',
        summary: 'Invite only: six people, one unreleased track, honest notes.',
        kind: SessionKind.liveRoom,
        category: SessionCategory.music,
        visibility: SessionVisibility.inviteOnly,
        status: SessionStatus.upcoming,
        host: grace,
        audienceCount: 0,
        startsAt: now.add(const Duration(hours: 20)),
        durationMinutes: 45,
        rules: _standardRules,
      ),
      SocioSession(
        id: 's-standup',
        title: 'Sunday Stand-up Swap',
        summary: 'Bring one joke you are stuck on. We swap, rewrite, and read '
            'them back before the room.',
        kind: SessionKind.interactiveShow,
        category: SessionCategory.comedy,
        visibility: SessionVisibility.public,
        status: SessionStatus.upcoming,
        host: femi,
        audienceCount: 0,
        startsAt: now.add(const Duration(days: 1, hours: 3)),
        durationMinutes: 60,
        showFormat: ShowFormat.rapidFire,
        roundCount: 4,
        rules: _standardRules,
      ),
    ];
  }

  /// Inbox entries that exercise each kind of activity.
  static List<InboxItem> inbox(DateTime now) {
    return <InboxItem>[
      InboxItem(
        id: 'i-invite-vinyl',
        kind: InboxItemKind.invitation,
        title: 'Amara invited you to speak',
        body: 'Late Night Vinyl Stories is live and Amara saved you a seat on '
            'stage for the second side.',
        createdAt: now.subtract(const Duration(minutes: 6)),
        sessionId: 's-vinyl',
        actorName: 'Amara Okonkwo',
        isActionable: true,
      ),
      InboxItem(
        id: 'i-approval-quiz',
        kind: InboxItemKind.speakingApproval,
        title: 'Your request to speak was approved',
        body: 'Chidi approved your request in Quickfire Quiz. Microphone opens '
            'when the round ends.',
        createdAt: now.subtract(const Duration(minutes: 18)),
        sessionId: 's-quiz',
        actorName: 'Chidi Nwosu',
      ),
      InboxItem(
        id: 'i-reminder-bigquestion',
        kind: InboxItemKind.reminder,
        title: 'The Big Question starts in 25 minutes',
        body: 'Zainab is hosting “Can friendship be designed?”. Responses open '
            'at the start of the round.',
        createdAt: now.subtract(const Duration(hours: 1)),
        sessionId: 's-bigquestion',
        actorName: 'Zainab Yusuf',
      ),
      InboxItem(
        id: 'i-host-rest',
        kind: InboxItemKind.hostUpdate,
        title: 'Tunde updated the room rules',
        body: 'Designing for Rest now asks people to keep microphones off unless '
            'they are invited to speak.',
        createdAt: now.subtract(const Duration(hours: 5)),
        sessionId: 's-rest',
        actorName: 'Tunde Bello',
        isRead: true,
      ),
      InboxItem(
        id: 'i-safety-report',
        kind: InboxItemKind.safety,
        title: 'We reviewed your report',
        body: 'Thanks for flagging that message. We removed it and sent the '
            'account a reminder about our community standards.',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        isRead: true,
      ),
    ];
  }

  /// People the viewer can call privately.
  static List<CallContact> contacts() {
    return <CallContact>[
      CallContact(
        user: amara,
        lastInteraction: 'Yesterday · 12 min',
        isFavourite: true,
      ),
      CallContact(
        user: zainab,
        lastInteraction: 'Tuesday · 4 min',
        isFavourite: true,
      ),
      CallContact(
        user: grace,
        lastInteraction: 'Missed call · Monday',
      ),
      CallContact(
        user: tunde,
        lastInteraction: 'Sunday · 28 min',
      ),
      CallContact(
        user: kojo,
        lastInteraction: 'Last week · 6 min',
      ),
    ];
  }

  /// An empty inbox-free room shell for a freshly created session.
  static SessionRoomState freshRoom({
    required SocioSession session,
    required UserProfile me,
    required DateTime now,
  }) {
    final Participant host = Participant(
      user: session.host,
      role: ParticipantRole.host,
      isOnStage: true,
      isCameraOn: !session.audioOnly,
    );
    return SessionRoomState(
      session: session,
      myUserId: me.id,
      participants: <Participant>[host],
      rounds: session.showFormat == null
          ? const <ShowRound>[]
          : roundsFor(session.showFormat!),
      myRole: session.host.id == me.id
          ? ParticipantRole.host
          : ParticipantRole.listener,
      isMicMuted: session.host.id != me.id,
      isCameraOn: session.host.id == me.id && !session.audioOnly,
      messages: <ChatMessage>[
        ChatMessage(
          id: 'sys-welcome',
          text: session.host.id == me.id
              ? 'Your session is live. Share the invite link when you are ready.'
              : 'You joined ${session.title}.',
          sentAt: now,
          isSystem: true,
        ),
      ],
      callStartedAt: session.isPrivateCall ? now : null,
    );
  }

  /// Seed state for a session that already exists when the app starts.
  static SessionRoomState roomFor({
    required SocioSession session,
    required UserProfile me,
    required DateTime now,
  }) {
    final SessionRoomState fresh = freshRoom(session: session, me: me, now: now);
    if (session.isPrivateCall || session.status == SessionStatus.upcoming) {
      return fresh;
    }

    final List<UserProfile> candidates = people
        .where((UserProfile person) =>
            person.id != session.host.id && person.id != me.id)
        .toList();

    final List<Participant> speakers = <Participant>[
      for (final UserProfile person in candidates.take(2))
        Participant(
          user: person,
          role: ParticipantRole.speaker,
          isOnStage: true,
          isSpeaking: person.id == 'u-tola',
          isCameraOn: false,
        ),
    ];

    final List<Participant> listeners = <Participant>[
      for (final UserProfile person in candidates.skip(2).take(5))
        Participant(user: person, role: ParticipantRole.listener, isMuted: true),
    ];

    final List<Participant> participants = <Participant>[
      ...fresh.participants,
      ...speakers,
      ...listeners,
    ];

    final bool iAmHost = session.host.id == me.id;
    if (!iAmHost) {
      participants.add(
        Participant(
          user: me,
          role: ParticipantRole.listener,
          isMuted: true,
          isCameraOn: false,
        ),
      );
    }

    final List<SpeakingRequest> requests = <SpeakingRequest>[];
    if (listeners.length >= 2) {
      requests.add(
        SpeakingRequest(
          id: '${session.id}-req-1',
          user: listeners[0].user,
          requestedAt: now.subtract(const Duration(minutes: 3)),
          note: 'I grew up with this record and would love to say why.',
        ),
      );
      requests.add(
        SpeakingRequest(
          id: '${session.id}-req-2',
          user: listeners[1].user,
          requestedAt: now.subtract(const Duration(minutes: 1)),
          note: 'One short question about the second track.',
        ),
      );
    }

    return fresh.copyWith(
      participants: participants,
      speakingRequests: requests,
      messages: <ChatMessage>[
        ...fresh.messages,
        ChatMessage(
          id: '${session.id}-msg-1',
          text: session.host.id == me.id
              ? 'Welcome in. We will start with ${listeners.isEmpty ? 'the room' : listeners.first.user.firstName} in a moment.'
              : 'Welcome in. The host will bring people up one at a time, so '
                  'raise your hand if you would like a turn.',
          sentAt: now.subtract(const Duration(minutes: 4)),
          authorName: session.host.displayName,
          isSystem: true,
        ),
        ChatMessage(
          id: '${session.id}-msg-2',
          text: speakers.isEmpty
              ? 'Happy to be here.'
              : 'This is exactly the kind of room I needed tonight.',
          sentAt: now.subtract(const Duration(minutes: 2)),
          authorName: listeners.isEmpty
              ? candidates.first.displayName
              : listeners.first.user.displayName,
        ),
      ],
    );
  }

  /// Round content for each show format.
  static List<ShowRound> roundsFor(ShowFormat format) {
    switch (format) {
      case ShowFormat.bigQuestion:
        return <ShowRound>[
          ShowRound(
            id: 'rq-1',
            kind: ShowRoundKind.question,
            prompt: 'Can friendship be designed?',
            helperText: 'One sentence is enough. The host reads a few out loud.',
            responses: const <String>[
              'Designed, no. Practised, yes — like a muscle.',
              'If it is designed, someone has to maintain the design.',
            ],
          ),
          ShowRound(
            id: 'rq-2',
            kind: ShowRoundKind.poll,
            prompt: 'What keeps a friendship alive the longest?',
            helperText: 'Pick the one you have actually experienced.',
            options: const <RoundOption>[
              RoundOption(id: 'rq-2-a', label: 'Showing up unasked', votes: 34),
              RoundOption(id: 'rq-2-b', label: 'Shared rituals', votes: 41),
              RoundOption(id: 'rq-2-c', label: 'Honest disagreement', votes: 18),
            ],
          ),
          ShowRound(
            id: 'rq-3',
            kind: ShowRoundKind.question,
            prompt: 'Who should we thank for a friendship that held?',
            helperText: 'Shout-outs only. No @ handles, please.',
          ),
        ];
      case ShowFormat.quickfireQuiz:
        return <ShowRound>[
          ShowRound(
            id: 'qz-1',
            kind: ShowRoundKind.quiz,
            prompt: 'Which Lagos market is famous for its fabric halls?',
            helperText: 'Round 1 of 3 · answers lock on pick',
            timeLimitSeconds: 30,
            options: const <RoundOption>[
              RoundOption(id: 'qz-1-a', label: 'Balogun Market', votes: 18, isCorrect: true),
              RoundOption(id: 'qz-1-b', label: 'Lekki Market', votes: 7),
              RoundOption(id: 'qz-1-c', label: 'Oshodi Market', votes: 12),
              RoundOption(id: 'qz-1-d', label: 'Mushin Market', votes: 3),
            ],
          ),
          ShowRound(
            id: 'qz-2',
            kind: ShowRoundKind.quiz,
            prompt: '“Suya” is traditionally served with which side?',
            helperText: 'Round 2 of 3',
            timeLimitSeconds: 30,
            options: const <RoundOption>[
              RoundOption(id: 'qz-2-a', label: 'Fried plantain', votes: 6),
              RoundOption(id: 'qz-2-b', label: 'Sliced onion and tomato', votes: 21, isCorrect: true),
              RoundOption(id: 'qz-2-c', label: 'Jollof rice', votes: 4),
              RoundOption(id: 'qz-2-d', label: 'Puff-puff', votes: 9),
            ],
          ),
          ShowRound(
            id: 'qz-3',
            kind: ShowRoundKind.quiz,
            prompt: 'Which island holds the National Theatre?',
            helperText: 'Round 3 of 3',
            timeLimitSeconds: 30,
            options: const <RoundOption>[
              RoundOption(id: 'qz-3-a', label: 'Lagos Island', votes: 11),
              RoundOption(id: 'qz-3-b', label: 'Igbosere', votes: 2),
              RoundOption(id: 'qz-3-c', label: 'Lagos mainland (Iganmu)', votes: 16, isCorrect: true),
              RoundOption(id: 'qz-3-d', label: 'Victoria Island', votes: 5),
            ],
          ),
        ];
      case ShowFormat.communityPoll:
        return <ShowRound>[
          ShowRound(
            id: 'pl-1',
            kind: ShowRoundKind.poll,
            prompt: 'What should we build next?',
            helperText: 'Vote once. Results reveal when the host closes the round.',
            options: const <RoundOption>[
              RoundOption(id: 'pl-1-a', label: 'A quieter discovery feed', votes: 44),
              RoundOption(id: 'pl-1-b', label: 'Better captions in live rooms', votes: 61),
              RoundOption(id: 'pl-1-c', label: 'Shared community calendars', votes: 27),
            ],
          ),
          ShowRound(
            id: 'pl-2',
            kind: ShowRoundKind.question,
            prompt: 'What is missing from that list?',
            helperText: 'Short answers, please. We will read a few out loud.',
          ),
        ];
      case ShowFormat.openMicLounge:
        return <ShowRound>[
          ShowRound(
            id: 'om-1',
            kind: ShowRoundKind.question,
            prompt: 'What are you bringing to the mic tonight?',
            helperText: 'Introduce your piece in one line. The host takes it '
                'from there.',
            responses: const <String>[
              'A poem about my grandmother’s radio.',
              'Four minutes of stand-up that is still missing an ending.',
            ],
          ),
          ShowRound(
            id: 'om-2',
            kind: ShowRoundKind.poll,
            prompt: 'How should we order tonight’s set?',
            helperText: 'First-timers first is the room’s standing choice.',
            options: const <RoundOption>[
              RoundOption(id: 'om-2-a', label: 'First-timers first', votes: 19),
              RoundOption(id: 'om-2-b', label: 'Shuffle the queue', votes: 8),
            ],
          ),
        ];
      case ShowFormat.rapidFire:
        return <ShowRound>[
          ShowRound(
            id: 'rf-1',
            kind: ShowRoundKind.rapidFire,
            prompt: 'Finish the joke: “The generator came back on, and…”',
            helperText: '45 seconds. Keep it clean, keep it short.',
            timeLimitSeconds: 45,
            responses: const <String>[
              '…the whole street applauded like it was a headline act.',
            ],
          ),
          ShowRound(
            id: 'rf-2',
            kind: ShowRoundKind.rapidFire,
            prompt: 'Which rewrite landed best?',
            helperText: 'Vote for a rewrite, then the room explains why.',
            options: const <RoundOption>[
              RoundOption(id: 'rf-2-a', label: 'Rewrite A · the quiet version', votes: 12),
              RoundOption(id: 'rf-2-b', label: 'Rewrite B · the loud version', votes: 15),
            ],
          ),
          ShowRound(
            id: 'rf-3',
            kind: ShowRoundKind.quiz,
            prompt: 'How long is a typical stand-up open-mic slot?',
            helperText: 'Rapid round.',
            timeLimitSeconds: 20,
            options: const <RoundOption>[
              RoundOption(id: 'rf-3-a', label: '2 minutes', votes: 4),
              RoundOption(id: 'rf-3-b', label: '5 minutes', votes: 17, isCorrect: true),
              RoundOption(id: 'rf-3-c', label: '10 minutes', votes: 6),
            ],
          ),
          ShowRound(
            id: 'rf-4',
            kind: ShowRoundKind.question,
            prompt: 'What did tonight teach you about your own material?',
            helperText: 'One sentence for the room.',
          ),
        ];
      case ShowFormat.teamMode:
        return <ShowRound>[
          ShowRound(
            id: 'tm-1',
            kind: ShowRoundKind.poll,
            prompt: 'Pick a team for the challenge.',
            helperText: 'Teams are balanced after the first vote.',
            options: const <RoundOption>[
              RoundOption(id: 'tm-1-a', label: 'Team Lanterns', votes: 14),
              RoundOption(id: 'tm-1-b', label: 'Team Harmattan', votes: 15),
            ],
          ),
          ShowRound(
            id: 'tm-2',
            kind: ShowRoundKind.quiz,
            prompt: 'Which collaboration tool did most teams pick?',
            helperText: 'Team answer is locked by your team captain.',
            timeLimitSeconds: 60,
            options: const <RoundOption>[
              RoundOption(id: 'tm-2-a', label: 'A shared doc', votes: 9, isCorrect: true),
              RoundOption(id: 'tm-2-b', label: 'A group chat', votes: 7),
              RoundOption(id: 'tm-2-c', label: 'A whiteboard', votes: 4),
            ],
          ),
        ];
    }
  }
}
