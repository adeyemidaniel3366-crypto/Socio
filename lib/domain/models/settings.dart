/// App-wide appearance preference.
enum ThemePreference { system, light, dark }

extension ThemePreferenceX on ThemePreference {
  String get label {
    switch (this) {
      case ThemePreference.system:
        return 'System';
      case ThemePreference.light:
        return 'Light';
      case ThemePreference.dark:
        return 'Dark';
    }
  }
}

/// Who can find the user and invite them to sessions.
enum ProfileVisibility { everyone, followers, nobody }

extension ProfileVisibilityX on ProfileVisibility {
  String get label {
    switch (this) {
      case ProfileVisibility.everyone:
        return 'Everyone';
      case ProfileVisibility.followers:
        return 'People I follow';
      case ProfileVisibility.nobody:
        return 'Nobody';
    }
  }

  String get explanation {
    switch (this) {
      case ProfileVisibility.everyone:
        return 'Your display name and topics are visible in search.';
      case ProfileVisibility.followers:
        return 'Only people you follow can find your profile or invite you.';
      case ProfileVisibility.nobody:
        return 'You can still join public rooms, but your profile stays hidden.';
    }
  }
}

/// Privacy controls.
class PrivacySettings {
  const PrivacySettings({
    this.profileVisibility = ProfileVisibility.everyone,
    this.allowInvites = true,
    this.showActivityStatus = true,
    this.appearInDiscovery = true,
    this.allowSpeakingRequests = true,
  });

  final ProfileVisibility profileVisibility;
  final bool allowInvites;
  final bool showActivityStatus;

  /// Whether others can see the rooms the user attends.
  final bool appearInDiscovery;

  /// Whether people can ask the user to speak.
  final bool allowSpeakingRequests;

  PrivacySettings copyWith({
    ProfileVisibility? profileVisibility,
    bool? allowInvites,
    bool? showActivityStatus,
    bool? appearInDiscovery,
    bool? allowSpeakingRequests,
  }) {
    return PrivacySettings(
      profileVisibility: profileVisibility ?? this.profileVisibility,
      allowInvites: allowInvites ?? this.allowInvites,
      showActivityStatus: showActivityStatus ?? this.showActivityStatus,
      appearInDiscovery: appearInDiscovery ?? this.appearInDiscovery,
      allowSpeakingRequests:
          allowSpeakingRequests ?? this.allowSpeakingRequests,
    );
  }
}

/// Accessibility controls that change how Socio behaves.
class AccessibilitySettings {
  const AccessibilitySettings({
    this.captionsEnabled = true,
    this.reduceMotion = false,
    this.largerText = false,
    this.highContrast = false,
  });

  /// Preferred default for live captions.
  final bool captionsEnabled;

  /// Replaces springy transitions with short fades.
  final bool reduceMotion;

  /// Bumps the text scale one step above the system value.
  final bool largerText;

  /// Strengthens outlines and contrast on surfaces.
  final bool highContrast;

  AccessibilitySettings copyWith({
    bool? captionsEnabled,
    bool? reduceMotion,
    bool? largerText,
    bool? highContrast,
  }) {
    return AccessibilitySettings(
      captionsEnabled: captionsEnabled ?? this.captionsEnabled,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      largerText: largerText ?? this.largerText,
      highContrast: highContrast ?? this.highContrast,
    );
  }
}

/// Notification preferences. Every channel is opt-in except safety notices.
class NotificationSettings {
  const NotificationSettings({
    this.invites = true,
    this.sessionReminders = true,
    this.speakingApprovals = true,
  });

  final bool invites;
  final bool sessionReminders;
  final bool speakingApprovals;

  NotificationSettings copyWith({
    bool? invites,
    bool? sessionReminders,
    bool? speakingApprovals,
  }) {
    return NotificationSettings(
      invites: invites ?? this.invites,
      sessionReminders: sessionReminders ?? this.sessionReminders,
      speakingApprovals: speakingApprovals ?? this.speakingApprovals,
    );
  }
}

/// Everything the user can configure.
class AppSettings {
  const AppSettings({
    this.themePreference = ThemePreference.system,
    this.privacy = const PrivacySettings(),
    this.accessibility = const AccessibilitySettings(),
    this.notifications = const NotificationSettings(),
  });

  final ThemePreference themePreference;
  final PrivacySettings privacy;
  final AccessibilitySettings accessibility;
  final NotificationSettings notifications;

  AppSettings copyWith({
    ThemePreference? themePreference,
    PrivacySettings? privacy,
    AccessibilitySettings? accessibility,
    NotificationSettings? notifications,
  }) {
    return AppSettings(
      themePreference: themePreference ?? this.themePreference,
      privacy: privacy ?? this.privacy,
      accessibility: accessibility ?? this.accessibility,
      notifications: notifications ?? this.notifications,
    );
  }
}
