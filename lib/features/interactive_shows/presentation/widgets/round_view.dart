import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/socio_theme.dart';
import '../../../../core/format/socio_format.dart';
import '../../../../core/widgets/socio_button.dart';
import '../../../../core/widgets/socio_surfaces.dart';
import '../../../../domain/domain.dart';

/// Renders one round of an interactive show and the actions available for it.
class RoundView extends StatelessWidget {
  const RoundView({
    super.key,
    required this.round,
    required this.canModerate,
    required this.busy,
    required this.onVote,
    required this.onRespond,
    required this.onReveal,
  });

  final ShowRound round;
  final bool canModerate;
  final bool busy;
  final ValueChanged<String> onVote;
  final ValueChanged<String> onRespond;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool showResults = round.isRevealed || round.hasVoted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: SocioSpace.xs,
          runSpacing: SocioSpace.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SocioPill(
              label: round.kind.label,
              icon: Icons.auto_awesome_rounded,
              background: theme.colorScheme.primaryContainer,
              foreground: theme.colorScheme.onPrimaryContainer,
              dense: true,
            ),
            if (round.isTimed)
              _RoundTimer(
                key: ValueKey<String>('${round.id}-timer'),
                seconds: round.timeLimitSeconds ?? 0,
                isRunning: !round.isRevealed,
              ),
            if (round.totalVotes > 0)
              SocioPill(
                label: '${compactCount(round.totalVotes)} answered',
                icon: Icons.how_to_vote_outlined,
                dense: true,
              ),
          ],
        ),
        const SizedBox(height: SocioSpace.sm),
        Text(round.prompt, style: theme.textTheme.headlineSmall),
        if (round.helperText.isNotEmpty) ...<Widget>[
          const SizedBox(height: SocioSpace.xs),
          Text(
            round.helperText,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: SocioSpace.md),
        if (round.isSelectable)
          Column(
            children: <Widget>[
              for (final RoundOption option in round.options)
                Padding(
                  padding: const EdgeInsets.only(bottom: SocioSpace.xs),
                  child: _OptionTile(
                    option: option,
                    round: round,
                    showResults: showResults,
                    enabled: round.canVote && !busy,
                    onTap: () => onVote(option.id),
                  ),
                ),
            ],
          )
        else
          _ResponseList(round: round),
        if (round.kind == ShowRoundKind.question && !round.isRevealed)
          Padding(
            padding: const EdgeInsets.only(top: SocioSpace.xs),
            child: _ResponseComposer(
              key: ValueKey<String>('${round.id}-composer'),
              busy: busy,
              onSubmit: onRespond,
            ),
          ),
        if (canModerate) ...<Widget>[
          const SizedBox(height: SocioSpace.sm),
          Row(
            children: <Widget>[
              if (!round.isRevealed)
                Expanded(
                  child: SocioButton(
                    label: round.isSelectable ? 'Reveal results' : 'Close round',
                    icon: Icons.visibility_rounded,
                    tone: SocioButtonTone.tonal,
                    expand: true,
                    onPressed: busy ? null : onReveal,
                  ),
                )
              else
                Expanded(
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: SocioSpace.xs),
                      Expanded(
                        child: Text(
                          'Results are visible to the room.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.round,
    required this.showResults,
    required this.enabled,
    required this.onTap,
  });

  final RoundOption option;
  final ShowRound round;
  final bool showResults;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final SocioColors colors = SocioTheme.colorsOf(context);
    final bool isMine = round.myOptionId == option.id;
    final bool isQuiz = round.kind == ShowRoundKind.quiz ||
        round.kind == ShowRoundKind.rapidFire;
    final bool showCorrectness = round.isRevealed && isQuiz;

    Color borderColor = theme.colorScheme.outlineVariant.withValues(alpha: 0.6);
    Color? background;
    if (showCorrectness && option.isCorrect) {
      borderColor = colors.success;
      background = colors.success.withValues(alpha: 0.12);
    } else if (showCorrectness && isMine) {
      borderColor = theme.colorScheme.error;
      background = theme.colorScheme.errorContainer.withValues(alpha: 0.5);
    } else if (isMine) {
      borderColor = theme.colorScheme.primary;
      background = theme.colorScheme.primaryContainer.withValues(alpha: 0.45);
    }

    return Opacity(
      opacity: enabled || isMine || round.isRevealed ? 1 : 0.75,
      child: Material(
        color: background ?? theme.colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SocioRadii.control),
          side: BorderSide(color: borderColor, width: isMine ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(SocioSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      isMine
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: isMine
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                    ),
                    const SizedBox(width: SocioSpace.xs),
                    Expanded(
                      child: Text(
                        option.label,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (showCorrectness && option.isCorrect)
                      Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: colors.success,
                      ),
                    if (showResults)
                      Text(
                        '${(round.shareFor(option) * 100).round()}%',
                        style: theme.textTheme.labelLarge,
                      ),
                  ],
                ),
                if (showResults) ...<Widget>[
                  const SizedBox(height: SocioSpace.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(SocioRadii.pill),
                    child: LinearProgressIndicator(
                      value: round.shareFor(option),
                      minHeight: 6,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${option.votes} ${option.votes == 1 ? 'vote' : 'votes'}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResponseList extends StatelessWidget {
  const _ResponseList({required this.round});

  final ShowRound round;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (round.responses.isEmpty) {
      return Text(
        'No responses yet. Yours could be the first.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '${round.responses.length} '
          '${round.responses.length == 1 ? 'response' : 'responses'}',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: SocioSpace.xs),
        for (final String response in round.responses)
          Padding(
            padding: const EdgeInsets.only(bottom: SocioSpace.xs),
            child: SocioCard(
              color: theme.colorScheme.surfaceContainer,
              child: Text('“$response”', style: theme.textTheme.bodyMedium),
            ),
          ),
      ],
    );
  }
}

class _ResponseComposer extends StatefulWidget {
  const _ResponseComposer({
    super.key,
    required this.busy,
    required this.onSubmit,
  });

  final bool busy;
  final ValueChanged<String> onSubmit;

  @override
  State<_ResponseComposer> createState() => _ResponseComposerState();
}

class _ResponseComposerState extends State<_ResponseComposer> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String value = _controller.text.trim();
    if (value.isEmpty) {
      return;
    }
    widget.onSubmit(value);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: TextField(
            controller: _controller,
            maxLength: 180,
            textInputAction: TextInputAction.send,
            onSubmitted: (String value) => _submit(),
            decoration: InputDecoration(
              hintText: 'Add your response',
              counterText: '',
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerHighest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(SocioRadii.pill),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: SocioSpace.md,
                vertical: SocioSpace.sm,
              ),
            ),
          ),
        ),
        const SizedBox(width: SocioSpace.xs),
        IconButton.filled(
          tooltip: 'Send response',
          onPressed: widget.busy ? null : _submit,
          icon: const Icon(Icons.send_rounded),
        ),
      ],
    );
  }
}

class _RoundTimer extends StatefulWidget {
  const _RoundTimer({
    super.key,
    required this.seconds,
    required this.isRunning,
  });

  final int seconds;
  final bool isRunning;

  @override
  State<_RoundTimer> createState() => _RoundTimerState();
}

class _RoundTimerState extends State<_RoundTimer> {
  Timer? _timer;
  late int _remaining = widget.seconds;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(covariant _RoundTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seconds != widget.seconds ||
        oldWidget.isRunning != widget.isRunning) {
      _remaining = widget.seconds;
      _timer?.cancel();
      if (widget.isRunning) {
        _start();
      }
    }
  }

  void _start() {
    if (!widget.isRunning) {
      return;
    }
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _remaining = _remaining > 0 ? _remaining - 1 : 0;
      });
      if (_remaining == 0) {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool finished = _remaining == 0;
    return SocioPill(
      label: finished ? 'Time is up' : clockLabel(Duration(seconds: _remaining)),
      icon: Icons.timer_outlined,
      dense: true,
      background: finished
          ? theme.colorScheme.errorContainer
          : theme.colorScheme.secondaryContainer,
      foreground: finished
          ? theme.colorScheme.onErrorContainer
          : theme.colorScheme.onSecondaryContainer,
    );
  }
}
