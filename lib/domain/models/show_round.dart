/// Raised when an interaction is not allowed by the product rules.
///
/// The prototype keeps these rules in the domain layer so they can be unit
/// tested; a production build enforces the same rules server-side.
class SocioRuleViolation implements Exception {
  const SocioRuleViolation(this.message);

  final String message;

  @override
  String toString() => 'SocioRuleViolation: $message';
}

/// The interaction model for one round of an interactive show.
enum ShowRoundKind { poll, quiz, question, rapidFire }

extension ShowRoundKindX on ShowRoundKind {
  String get label {
    switch (this) {
      case ShowRoundKind.poll:
        return 'Poll';
      case ShowRoundKind.quiz:
        return 'Quiz';
      case ShowRoundKind.question:
        return 'Question';
      case ShowRoundKind.rapidFire:
        return 'Rapid fire';
    }
  }
}

/// A selectable answer, poll option or team.
class RoundOption {
  const RoundOption({
    required this.id,
    required this.label,
    this.votes = 0,
    this.isCorrect = false,
  });

  final String id;
  final String label;
  final int votes;

  /// Only meaningful for quiz and rapid-fire rounds.
  final bool isCorrect;

  RoundOption copyWith({int? votes, bool? isCorrect}) {
    return RoundOption(
      id: id,
      label: label,
      votes: votes ?? this.votes,
      isCorrect: isCorrect ?? this.isCorrect,
    );
  }
}

/// One round of an interactive show.
class ShowRound {
  const ShowRound({
    required this.id,
    required this.kind,
    required this.prompt,
    this.helperText = '',
    this.options = const <RoundOption>[],
    this.responses = const <String>[],
    this.timeLimitSeconds,
    this.isRevealed = false,
    this.myOptionId,
  });

  final String id;
  final ShowRoundKind kind;

  /// The question or discussion prompt shown to the room.
  final String prompt;

  /// Rules or timing explained before the round starts.
  final String helperText;
  final List<RoundOption> options;

  /// Free-text answers collected from the audience.
  final List<String> responses;

  /// Countdown length for timed rounds.
  final int? timeLimitSeconds;

  /// Hosts reveal results; until then vote totals stay hidden.
  final bool isRevealed;

  /// The option the current user picked, if any.
  final String? myOptionId;

  bool get hasVoted => myOptionId != null;
  bool get isSelectable => kind != ShowRoundKind.question;
  bool get isTimed => timeLimitSeconds != null;

  int get totalVotes =>
      options.fold(0, (int sum, RoundOption option) => sum + option.votes);

  /// Percent of votes for [option], or 0 when nobody has voted yet.
  double shareFor(RoundOption option) {
    final int total = totalVotes;
    if (total == 0) {
      return 0;
    }
    return option.votes / total;
  }

  bool get canVote => isSelectable && !hasVoted && !isRevealed;

  RoundOption? get myOption {
    final String? id = myOptionId;
    if (id == null) {
      return null;
    }
    for (final RoundOption option in options) {
      if (option.id == id) {
        return option;
      }
    }
    return null;
  }

  /// Whether the viewer answered a quiz round correctly.
  bool get answeredCorrectly {
    if (kind != ShowRoundKind.quiz && kind != ShowRoundKind.rapidFire) {
      return false;
    }
    final RoundOption? option = myOption;
    return option != null && option.isCorrect;
  }

  /// Records a vote or answer. Throws when the round is closed or already
  /// answered, which keeps double voting impossible even in the prototype.
  ShowRound vote(String optionId) {
    if (isRevealed) {
      throw const SocioRuleViolation('This round has already been closed.');
    }
    if (hasVoted) {
      throw const SocioRuleViolation('You have already answered this round.');
    }
    final int index =
        options.indexWhere((RoundOption option) => option.id == optionId);
    if (index < 0) {
      throw const SocioRuleViolation('That answer is not part of this round.');
    }
    final List<RoundOption> updated = List<RoundOption>.of(options);
    final RoundOption target = updated[index];
    updated[index] = target.copyWith(votes: target.votes + 1);
    return copyWith(options: updated, myOptionId: optionId);
  }

  /// Adds a free-text response to a discussion prompt.
  ShowRound addResponse(String response) {
    final String trimmed = response.trim();
    if (trimmed.isEmpty) {
      throw const SocioRuleViolation('Write something before sending.');
    }
    if (isRevealed) {
      throw const SocioRuleViolation('This round has already been closed.');
    }
    return copyWith(responses: <String>[...responses, trimmed]);
  }

  /// Hosts close a round and reveal the outcome.
  ShowRound reveal() {
    if (isRevealed) {
      throw const SocioRuleViolation('Results are already visible.');
    }
    return copyWith(isRevealed: true);
  }

  ShowRound copyWith({
    String? prompt,
    String? helperText,
    List<RoundOption>? options,
    List<String>? responses,
    int? timeLimitSeconds,
    bool? isRevealed,
    String? myOptionId,
  }) {
    return ShowRound(
      id: id,
      kind: kind,
      prompt: prompt ?? this.prompt,
      helperText: helperText ?? this.helperText,
      options: options ?? this.options,
      responses: responses ?? this.responses,
      timeLimitSeconds: timeLimitSeconds ?? this.timeLimitSeconds,
      isRevealed: isRevealed ?? this.isRevealed,
      myOptionId: myOptionId ?? this.myOptionId,
    );
  }
}
