import 'package:material_ui/material_ui.dart';

import '../../app/theme/socio_theme.dart';

/// Confirms a destructive or significant action.
///
/// Socio always asks before ending a session, leaving a call, blocking someone
/// or signing out, because those actions are hard to undo.
Future<bool> showSocioConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final ThemeData theme = Theme.of(context);
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actionsPadding: const EdgeInsets.fromLTRB(
          SocioSpace.md,
          0,
          SocioSpace.md,
          SocioSpace.md,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Shows a single-purpose message with one acknowledgement.
Future<void> showSocioMessage(
  BuildContext context, {
  required String title,
  required String message,
  String dismissLabel = 'Got it',
}) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dismissLabel),
          ),
        ],
      );
    },
  );
}

/// Shows a snack bar, replacing any message already on screen.
void showSocioSnack(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  final ThemeData theme = Theme.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? theme.colorScheme.error : theme.colorScheme.inverseSurface,
        showCloseIcon: true,
      ),
    );
}
