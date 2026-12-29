import 'package:material_ui/material_ui.dart';

import '../../../app/app_controller.dart';
import '../../../app/socio_scope.dart';
import '../../../app/theme/socio_theme.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/socio_button.dart';
import '../../../core/widgets/socio_choice_row.dart';
import '../../../core/widgets/socio_surfaces.dart';
import '../../../domain/domain.dart';

/// Opens the report flow and confirms the outcome.
///
/// Reporting never blocks the reporter's session, and the confirmation tells
/// them what happens next instead of leaving them guessing.
Future<void> showReportSheet(
  BuildContext context, {
  required UserProfile reportedUser,
  String? sessionId,
}) async {
  final ReportReceipt? receipt = await showModalBottomSheet<ReportReceipt>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) => _ReportSheet(
      reportedUser: reportedUser,
      sessionId: sessionId,
    ),
  );
  if (receipt == null || !context.mounted) {
    return;
  }
  await showSocioMessage(
    context,
    title: 'Report sent',
    message: 'Thanks for telling us about ${receipt.reportedUserName}. '
        'Reference ${receipt.reference}. Our safety team reviews reports '
        'against the community standards and will follow up in your inbox.',
  );
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.reportedUser, this.sessionId});

  final UserProfile reportedUser;
  final String? sessionId;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final TextEditingController _details = TextEditingController();
  ReportCategory _category = ReportCategory.harassment;
  bool _includeContext = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AppController app = SocioScope.read(context);
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final ReportReceipt receipt = await app.submitReport(
        ReportDraft(
          reportedUser: widget.reportedUser,
          category: _category,
          sessionId: widget.sessionId,
          details: _details.text,
          includeContext: _includeContext,
        ),
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(receipt);
    } on AppFailure catch (failure) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _error = failure.message;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _error = 'We could not send that report. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SocioSpace.md,
        0,
        SocioSpace.md,
        MediaQuery.viewInsetsOf(context).bottom + SocioSpace.md,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Report ${widget.reportedUser.displayName}',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: SocioSpace.xxs),
            Text(
              'Reports go to Socio’s safety team. The person you are reporting '
              'is not told who reported them.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: SocioSpace.md),
            for (final ReportCategory category in ReportCategory.values)
              SocioChoiceRow(
                title: category.label,
                subtitle: category.guidance,
                selected: _category == category,
                onTap: () => setState(() {
                  _category = category;
                }),
              ),
            if (_category.isUrgent)
              Padding(
                padding: const EdgeInsets.only(top: SocioSpace.xs),
                child: SocioCard(
                  color: theme.colorScheme.errorContainer,
                  showBorder: false,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.priority_high_rounded,
                        size: 18,
                        color: theme.colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: SocioSpace.xs),
                      Expanded(
                        child: Text(
                          'If someone is in immediate danger, contact local '
                          'emergency services first. Socio reviews urgent '
                          'reports as a priority.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: SocioSpace.md),
            TextField(
              controller: _details,
              maxLines: 4,
              maxLength: 400,
              decoration: const InputDecoration(
                labelText: 'What happened? (optional)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            SwitchListTile.adaptive(
              value: _includeContext,
              onChanged: (bool value) => setState(() {
                _includeContext = value;
              }),
              contentPadding: EdgeInsets.zero,
              title: const Text('Attach room context'),
              subtitle: const Text(
                'Shares the last two minutes of this session with the safety '
                'team only.',
              ),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: SocioSpace.xs),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: SocioSpace.sm),
            SocioButton(
              label: _submitting ? 'Sending…' : 'Send report',
              icon: Icons.flag_rounded,
              size: SocioButtonSize.medium,
              expand: true,
              onPressed: _submitting ? null : _submit,
            ),
            const SizedBox(height: SocioSpace.xs),
            Center(
              child: TextButton(
                onPressed: _submitting
                    ? null
                    : () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
