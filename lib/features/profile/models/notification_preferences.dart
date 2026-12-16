import 'profile_settings.dart';

/// Confirmed delivery preferences, independent of received notifications.
class NotificationPreferences {
  NotificationPreferences(
    Map<ProfilePreference, bool> values, {
    this.advanceDays,
  }) : values = Map.unmodifiable(values) {
    if (values.keys.any((preference) => !types.contains(preference))) {
      throw ArgumentError('Expected notification preferences');
    }
    // A value set elsewhere may be outside what this app offers; it is shown
    // as is, never rejected.
    if (advanceDays != null && advanceDays! < 0) {
      throw ArgumentError('Advance days cannot be negative');
    }
  }

  static const types = {
    ProfilePreference.reminders,
    ProfilePreference.ratingReminders,
    ProfilePreference.social,
    ProfilePreference.recommendations,
    ProfilePreference.cancellations,
  };

  /// How many days before an activity the reminders arrive. The backend does
  /// not bound it (`^[0-9]+ days$`); 0 would never remind, so the app offers
  /// 1..30 (DP-113).
  // TODO(DP-113): confirm the editable range with the team.
  static const minAdvanceDays = 1;
  static const maxAdvanceDays = 30;

  final Map<ProfilePreference, bool> values;

  /// Confirmed days of advance notice, or null when the server did not send a
  /// value this app understands (the control is then not offered).
  final int? advanceDays;

  bool supports(ProfilePreference preference) => values.containsKey(preference);

  bool valueOf(ProfilePreference preference) {
    final value = values[preference];
    if (value == null) throw UnsupportedError('Unavailable notification type');
    return value;
  }

  NotificationPreferences withPreference(
    ProfilePreference preference,
    bool enabled,
  ) {
    if (!supports(preference)) {
      throw UnsupportedError('Unavailable notification type');
    }
    return NotificationPreferences({
      ...values,
      preference: enabled,
    }, advanceDays: advanceDays);
  }

  NotificationPreferences withAdvanceDays(int days) {
    if (days < minAdvanceDays || days > maxAdvanceDays) {
      throw RangeError.range(days, minAdvanceDays, maxAdvanceDays);
    }
    return NotificationPreferences(values, advanceDays: days);
  }
}
