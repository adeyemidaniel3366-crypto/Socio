import 'package:material_ui/material_ui.dart';

import '../../features/calls/presentation/call_page.dart';
import '../../features/discover/presentation/session_detail_page.dart';
import '../../features/interactive_shows/presentation/show_page.dart';
import '../../features/live_rooms/presentation/live_room_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/profile/presentation/settings_page.dart';
import '../../features/safety/presentation/blocked_accounts_page.dart';
import '../../features/safety/presentation/community_standards_page.dart';

/// Typed navigation helpers.
///
/// The prototype uses plain `Navigator` pushes with typed constructors rather
/// than string routes, so a screen can never be opened with the wrong argument
/// type. Deep links can be layered on top of this later.
abstract final class SocioRoutes {
  static Future<void> _push(BuildContext context, Widget page) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (BuildContext _) => page),
    );
  }

  static Future<void> openSessionDetail(
    BuildContext context,
    String sessionId,
  ) =>
      _push(context, SessionDetailPage(sessionId: sessionId));

  static Future<void> openLiveRoom(BuildContext context, String sessionId) =>
      _push(context, LiveRoomPage(sessionId: sessionId));

  static Future<void> openShow(BuildContext context, String sessionId) =>
      _push(context, ShowPage(sessionId: sessionId));

  static Future<void> openCall(BuildContext context, String sessionId) =>
      _push(context, CallPage(sessionId: sessionId));

  static Future<void> openProfile(BuildContext context) =>
      _push(context, const ProfilePage());

  static Future<void> openSettings(BuildContext context) =>
      _push(context, const SettingsPage());

  static Future<void> openBlockedAccounts(BuildContext context) =>
      _push(context, const BlockedAccountsPage());

  static Future<void> openCommunityStandards(BuildContext context) =>
      _push(context, const CommunityStandardsPage());
}
