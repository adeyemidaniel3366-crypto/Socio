import 'package:flutter_test/flutter_test.dart';
import 'package:socio/domain/domain.dart';

import '../support/fixtures.dart';

void main() {
  group('poll rounds', () {
    test('voting records the choice and increments the count', () {
      final ShowRound round = buildPoll();

      final ShowRound voted = round.vote('a');

      expect(voted.myOptionId, 'a');
      expect(voted.hasVoted, isTrue);
      expect(voted.canVote, isFalse);
      expect(voted.options.first.votes, 4);
      expect(voted.totalVotes, 5);
    });

    test('a second vote in the same round is rejected', () {
      final ShowRound voted = buildPoll().vote('a');

      expect(() => voted.vote('b'), throwsA(isA<SocioRuleViolation>()));
    });

    test('an unknown option is rejected', () {
      expect(
        () => buildPoll().vote('missing'),
        throwsA(isA<SocioRuleViolation>()),
      );
    });

    test('results are hidden until the host reveals them', () {
      final ShowRound round = buildPoll();
      expect(round.isRevealed, isFalse);

      final ShowRound revealed = round.reveal();
      expect(revealed.isRevealed, isTrue);
      expect(revealed.canVote, isFalse);
      expect(() => revealed.vote('a'), throwsA(isA<SocioRuleViolation>()));
      expect(() => revealed.reveal(), throwsA(isA<SocioRuleViolation>()));
    });

    test('share is the fraction of total votes', () {
      final ShowRound round = buildPoll();

      expect(round.shareFor(round.options[0]), closeTo(0.75, 0.001));
      expect(round.shareFor(round.options[1]), closeTo(0.25, 0.001));
    });

    test('an empty round reports zero share instead of dividing by zero', () {
      const ShowRound empty = ShowRound(
        id: 'r',
        kind: ShowRoundKind.poll,
        prompt: 'Nothing yet?',
        options: <RoundOption>[
          RoundOption(id: 'a', label: 'A'),
        ],
      );

      expect(empty.totalVotes, 0);
      expect(empty.shareFor(empty.options.first), 0);
    });
  });

  group('question rounds', () {
    test('responses are trimmed and appended', () {
      const ShowRound round = ShowRound(
        id: 'q',
        kind: ShowRoundKind.question,
        prompt: 'What do you think?',
      );

      final ShowRound answered = round.addResponse('  A short answer.  ');

      expect(answered.responses, <String>['A short answer.']);
      expect(answered.isSelectable, isFalse);
    });

    test('empty responses are rejected', () {
      const ShowRound round = ShowRound(
        id: 'q',
        kind: ShowRoundKind.question,
        prompt: 'What do you think?',
      );

      expect(
        () => round.addResponse('   '),
        throwsA(isA<SocioRuleViolation>()),
      );
    });

    test('closed rounds no longer accept responses', () {
      const ShowRound closed = ShowRound(
        id: 'q',
        kind: ShowRoundKind.question,
        prompt: 'What do you think?',
        isRevealed: true,
      );

      expect(
        () => closed.addResponse('Too late'),
        throwsA(isA<SocioRuleViolation>()),
      );
    });
  });

  group('quiz rounds', () {
    test('a correct answer is recognised once results are revealed', () {
      const ShowRound round = ShowRound(
        id: 'quiz',
        kind: ShowRoundKind.quiz,
        prompt: 'Pick the right one',
        options: <RoundOption>[
          RoundOption(id: 'a', label: 'A', isCorrect: true),
          RoundOption(id: 'b', label: 'B'),
        ],
      );

      final ShowRound answered = round.vote('a');

      expect(answered.answeredCorrectly, isTrue);
      expect(answered.reveal().answeredCorrectly, isTrue);
    });

    test('a wrong answer is not counted as correct', () {
      const ShowRound round = ShowRound(
        id: 'quiz',
        kind: ShowRoundKind.quiz,
        prompt: 'Pick the right one',
        options: <RoundOption>[
          RoundOption(id: 'a', label: 'A', isCorrect: true),
          RoundOption(id: 'b', label: 'B'),
        ],
      );

      expect(round.vote('b').answeredCorrectly, isFalse);
    });
  });
}
