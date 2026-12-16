import '../../../../core/l10n/date_labels.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../../activities/models/activity.dart';
import '../../../activities/presentation/formatters/activity_date_formatter.dart';
import '../../../profile/presentation/formatters/profile_level_formatter.dart';
import '../../models/app_notification.dart';

String notificationCategoryLabel(NotificationCategory? category) =>
    switch (category) {
      NotificationCategory.social => currentL10n.notifCategorySocial,
      NotificationCategory.reminders => currentL10n.notifCategoryReminder,
      NotificationCategory.recommendations =>
        currentL10n.notifCategoryRecommendation,
      null => currentL10n.notifCategoryNotice,
    };

String notificationFilterLabel(NotificationCategory? category) =>
    switch (category) {
      null => currentL10n.notifFilterAll,
      NotificationCategory.social => currentL10n.notifCategorySocial,
      NotificationCategory.reminders => currentL10n.notifFilterReminders,
      NotificationCategory.recommendations =>
        currentL10n.notifFilterRecommendations,
    };

String? _friendActorLabel(AppNotification notice) {
  final rawUsername = notice.friendUsername?.trim();
  if (rawUsername != null && rawUsername.isNotEmpty) {
    final handle = rawUsername.replaceFirst(RegExp(r'^@+'), '').trim();
    if (handle.isNotEmpty) return '@$handle';
  }
  return notice.friendName ?? notice.person?.name;
}

/// Renders the localized message from structured [AppNotification.action] or
/// known [NotificationType] + context (`ca`/`es`/`en`, #355). Falls back to
/// the backend's legacy `text` only when no structured action or context is
/// available.
String notificationMessage(AppNotification notice) {
  final l10n = currentL10n;
  final title = notice.eventTitle ?? notice.activity?.title;
  final actor = _friendActorLabel(notice);
  final text = notice.text;

  // TODO(DP-096): the backend uses Cancelacio for attendees and Administracio
  // for the creator; the latter is omitted from /notificationtypes and maps
  // to "other". Preserve its original reason without parsing free text or IDs.
  // The authoritative activity state supplies the withdrawal badge (#323).
  if (notice.activity?.isWithdrawn == true) {
    if (notice.type == NotificationType.other && text != null) return text;
    return l10n.notifMessageWithdrawnFor(title ?? notice.activity!.title);
  }

  if (notice.action case final action?) {
    return switch (action) {
      NotificationAction.reminder =>
        title != null
            ? l10n.notifMessageReminderFor(title)
            : l10n.notifMessageReminder,
      NotificationAction.ratingReminder =>
        title != null
            ? l10n.notifMessageRateReminder(title)
            : l10n.notifMessageRateReminderGeneric,
      NotificationAction.recommendation =>
        title != null
            ? l10n.notifMessageRecommendationFor(title)
            : l10n.notifMessageRecommendation,
      NotificationAction.eventCancelled =>
        title != null
            ? l10n.notifMessageCancelledFor(title)
            : l10n.notifMessageCancelled,
      NotificationAction.friendRequest =>
        actor != null
            ? l10n.notifMessageFriendRequest(actor)
            : l10n.notifMessageSocial,
      NotificationAction.friendAccepted =>
        actor != null
            ? l10n.notifMessageFriendAccepted(actor)
            : l10n.notifMessageSocial,
      NotificationAction.friendRejected =>
        actor != null
            ? l10n.notifMessageFriendRejected(actor)
            : l10n.notifMessageSocial,
      NotificationAction.friendRemoved =>
        actor != null
            ? l10n.notifMessageFriendRemoved(actor)
            : l10n.notifMessageSocial,
      NotificationAction.friendSignup =>
        actor != null && title != null
            ? l10n.notifMessageEnrolled(actor, title)
            : title != null
            ? l10n.notifMessageSocialAbout(title)
            : actor != null
            ? l10n.notifMessageSocialPerson(actor)
            : l10n.notifMessageSocial,
      NotificationAction.friendUnenroll =>
        actor != null && title != null
            ? l10n.notifMessageFriendUnenrolled(actor, title)
            : title != null
            ? l10n.notifMessageSocialAbout(title)
            : actor != null
            ? l10n.notifMessageSocialPerson(actor)
            : l10n.notifMessageSocial,
      NotificationAction.eventPublished =>
        actor != null && title != null
            ? l10n.notifMessagePublished(actor, title)
            : title != null
            ? l10n.notifMessageSocialAbout(title)
            : actor != null
            ? l10n.notifMessageSocialPerson(actor)
            : l10n.notifMessageSocial,
    };
  }

  return switch (notice.type) {
    NotificationType.reminder =>
      title != null
          ? l10n.notifMessageReminderFor(title)
          : text ?? l10n.notifMessageReminder,
    NotificationType.recommendation =>
      title != null
          ? l10n.notifMessageRecommendationFor(title)
          : text ?? l10n.notifMessageRecommendation,
    NotificationType.socialUpdate =>
      text ??
          (title != null
              ? l10n.notifMessageSocialAbout(title)
              : actor != null
              ? l10n.notifMessageSocialPerson(actor)
              : l10n.notifMessageSocial),
    NotificationType.activityCancelled =>
      title != null
          ? l10n.notifMessageCancelledFor(title)
          : text ?? l10n.notifMessageCancelled,
    NotificationType.ratingReminder =>
      title != null
          ? l10n.notifMessageRateReminder(title)
          : text ?? l10n.notifMessageRateReminderGeneric,
    NotificationType.levelUp =>
      notice.level == null
          ? text ?? l10n.notifMessageOther
          : l10n.notifMessageLevelUp(notice.level!.fullLabel),
    NotificationType.other => text ?? l10n.notifMessageOther,
    NotificationType.activityPublished => l10n.notifMessagePublished(
      actor!,
      title!,
    ),
    NotificationType.friendEnrolled => l10n.notifMessageEnrolled(
      actor!,
      title!,
    ),
    NotificationType.friendRequest => l10n.notifMessageFriendRequest(actor!),
    NotificationType.friendRequestAccepted => l10n.notifMessageFriendAccepted(
      actor!,
    ),
  };
}

String notificationTime(DateTime date) => timeOfDay(date.toLocal());

String notificationDayLabel(DateTime date, DateTime today) {
  final local = date.toLocal();
  final day = DateTime(local.year, local.month, local.day);
  final current = DateTime(today.year, today.month, today.day);
  if (day == current) return currentL10n.today;
  if (day == DateTime(current.year, current.month, current.day - 1)) {
    return currentL10n.yesterday;
  }
  return notificationDate(day);
}

String notificationDate(DateTime date) => dateWithYear(date.toLocal());

/// «26 de setembre de 2026 · 19.00 h». The hour follows the activity's
/// schedule, as in its card and detail; never «00.00 h» when it is unknown.
/// A long activity that has already started says until when it lasts
/// (#345), as in the cards.
String notificationActivitySchedule(Activity activity, {DateTime? now}) {
  final date = activity.startsAt;
  if (date.year == 1 && date.month == 1 && date.day == 1) {
    return currentL10n.dateUnknown;
  }
  final ongoing = ongoingActivityLabel(activity, now ?? DateTime.now());
  final day = ongoing ?? notificationDate(date);
  final time = activityTimeLabel(
    activity,
    short: true,
    scheduleOnly: ongoing != null,
  );
  return time == null ? day : currentL10n.scheduleJoin(day, time);
}
