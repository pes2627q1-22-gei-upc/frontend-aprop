// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AProp!';

  @override
  String get profileTitleFallback => 'Profile';

  @override
  String get profileFindPeople => 'Find people';

  @override
  String get profilePeopleSearchSoon => 'People search coming soon';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get profileLoading => 'Loading profile';

  @override
  String get retry => 'Try again';

  @override
  String get profileTabCompletedPlans => 'Plans done';

  @override
  String get profileTabCreatedByMe => 'Created by me';

  @override
  String get profileCreatedLoading => 'Loading created activities';

  @override
  String get profileCompletedLoading => 'Loading plans done';

  @override
  String get profileNoCompletedPlans => 'You have no plans done yet';

  @override
  String get profileCompletedHistorySoon => 'Attendance history coming soon';

  @override
  String get profileNoCreated => 'You haven’t created any activity yet';

  @override
  String get profileCompletedHint =>
      'Here you’ll see the activities with confirmed attendance.';

  @override
  String get profileSavedPlansHint =>
      'You can check your saved plans in the Agenda.';

  @override
  String get profileCreateHint => 'You can create one from Home.';

  @override
  String get profileLoadError =>
      'We couldn’t load your profile. Please try again.';

  @override
  String get profileCreatedLoadError =>
      'We couldn’t load the activities you created.';

  @override
  String get profileCompletedLoadError => 'We couldn’t load the plans done.';

  @override
  String get publicProfileLoadError => 'We couldn’t load the profile.';

  @override
  String get publicProfileNotFound =>
      'This profile doesn’t exist or is no longer available.';

  @override
  String get publicProfileTabCreated => 'Created';

  @override
  String get friendAdd => 'Add friend';

  @override
  String get friendSending => 'Sending…';

  @override
  String get friendRequestSent => 'Request sent';

  @override
  String get friendAlready => 'Friend';

  @override
  String get friendRejecting => 'Declining…';

  @override
  String get friendRejectError => 'We couldn’t decline the request. Try again.';

  @override
  String get friendAccepting => 'Accepting…';

  @override
  String get friendAcceptError => 'We couldn’t accept the request. Try again.';

  @override
  String get friendStatusError =>
      'We couldn’t load friend requests. Try again.';

  @override
  String get friendRequestError =>
      'We couldn’t send the request. Please try again.';

  @override
  String get friendRequestBlocked =>
      'You can’t send a friend request to this person.';

  @override
  String get friendsTitle => 'Friends';

  @override
  String get friendsLoading => 'Loading friends';

  @override
  String get friendsLoadError => 'We couldn’t load the friends.';

  @override
  String get friendsEmptyOwn => 'You don’t have any friends yet.';

  @override
  String friendsEmptyOther(String name) {
    return '$name doesn’t have any friends yet.';
  }

  @override
  String get friendsOpenList => 'See friends';

  @override
  String get publicProfilePlansLoadError => 'We couldn’t load the plans.';

  @override
  String publicProfilePlansFriendsOnly(String name) {
    return 'Only $name’s friends can see their plans.';
  }

  @override
  String publicProfilePlansHidden(String name) {
    return '$name doesn’t share their plans.';
  }

  @override
  String publicProfileNoPlans(String name) {
    return '$name has no past plans yet.';
  }

  @override
  String publicProfileNoCreated(String name) {
    return '$name hasn’t created any activity yet.';
  }

  @override
  String get profileBiographyTooLong =>
      'Your bio is too long. Try making it shorter.';

  @override
  String get profileMunicipalityTooLong => 'Write 80 characters at most.';

  @override
  String get profileNameRequired => 'Write your name.';

  @override
  String get profileNameTooLong => 'The name is too long.';

  @override
  String get profileUsernameInvalid =>
      'Use 3 to 30 characters (unaccented letters, numbers, dots, hyphens or underscores), starting and ending with a letter or number, with no consecutive dots.';

  @override
  String get profileUsernameTaken =>
      'That username is already taken. Pick another one.';

  @override
  String get profileSaveError =>
      'We couldn’t save your profile. Please try again.';

  @override
  String get profileAvatarError =>
      'We couldn’t change your photo. Please try again.';

  @override
  String get profileAvatarInterrupted =>
      'A photo selection was interrupted. Please pick it again.';

  @override
  String get avatarTooBig => 'Pick a photo smaller than 5 MB.';

  @override
  String get avatarNameUnreadable => 'We couldn’t read the photo’s file name.';

  @override
  String get avatarWrongFormat => 'Pick a JPG, PNG or WebP photo.';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get close => 'Close';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldUsername => 'Username';

  @override
  String get fieldBiography => 'Bio';

  @override
  String get fieldMunicipality => 'Municipality';

  @override
  String get municipalityEditSoon =>
      'Editing your municipality will be available soon.';

  @override
  String get saving => 'Saving…';

  @override
  String get save => 'Save';

  @override
  String profileActivityViewLabel(String title) {
    return 'View activity: $title';
  }

  @override
  String profileActivityRatingSuffix(int rating) {
    return 'Rating: $rating out of 5';
  }

  @override
  String get statPlans => 'Plans';

  @override
  String get statFriends => 'Friends';

  @override
  String get statRating => 'Rating';

  @override
  String get reliabilityNone => 'Reliability as an organiser: no ratings yet';

  @override
  String reliabilityOutOfFive(String value) {
    return 'Reliability as an organiser: $value out of 5';
  }

  @override
  String get changing => 'Changing…';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get shareProfile => 'Share profile';

  @override
  String get shareNeedsUsername => 'You need a username to share your profile';

  @override
  String get shareUsername => 'Share your username';

  @override
  String photoOf(String name) {
    return 'Photo of $name';
  }

  @override
  String xpValue(int xp) {
    return '$xp XP';
  }

  @override
  String xpOfTarget(int xp, int target) {
    return '$xp / $target XP';
  }

  @override
  String get xpMaxLevel => 'You’ve reached the top level';

  @override
  String get xpStart => 'Your cultural journey starts here';

  @override
  String xpRemainingForLevel(int remaining, String level) {
    return '$remaining XP to $level';
  }

  @override
  String xpProgressSemantics(int xp) {
    return 'Experience progress: $xp XP';
  }

  @override
  String xpProgressOfSemantics(int xp, int target) {
    return 'Experience progress: $xp of $target XP';
  }

  @override
  String get levelStateCurrent => 'current level';

  @override
  String get levelStateReached => 'reached';

  @override
  String get levelStatePending => 'pending';

  @override
  String get levelCurious => 'Curious';

  @override
  String get levelExplorer => 'Explorer';

  @override
  String get levelAdventurer => 'Adventurer';

  @override
  String get levelDiscoverer => 'Discoverer';

  @override
  String get levelAmbassador => 'Ambassador';

  @override
  String levelCultural(String label) {
    return 'Cultural $label';
  }

  @override
  String get comingSoon => 'Coming soon';

  @override
  String comingSoonTitled(String title) {
    return '$title: coming soon';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get goBack => 'Go back';

  @override
  String get settingsLoading => 'Loading settings';

  @override
  String get settingsSavingChange => 'Saving the change…';

  @override
  String get settingsGroupPreferences => 'PREFERENCES';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageNameCa => 'Català';

  @override
  String get languageNameEs => 'Castellano';

  @override
  String get languageNameEn => 'English';

  @override
  String get settingsLanguageSyncError =>
      'The language was changed, but we couldn’t save it to your account. Please try again.';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get settingsGroupPrivacy => 'PRIVACY';

  @override
  String get settingsShowMyPlans => 'Show my plans';

  @override
  String get settingsShowMyPlansHint => 'Friends can see what you sign up for';

  @override
  String get settingsPlansShared => 'Sharing with friends is on';

  @override
  String get settingsPlansPrivate => 'Sharing with friends is off';

  @override
  String get settingsBlockedUsers => 'Blocked users';

  @override
  String get settingsGroupNotifications => 'NOTIFICATIONS';

  @override
  String get settingsNotificationsHint =>
      'Choose which alerts to receive. Alerts already received stay in your inbox.';

  @override
  String get settingsNotificationsLoading => 'Loading alert preferences…';

  @override
  String get settingsNotificationsLoadError =>
      'We couldn’t load your alert preferences. Try again.';

  @override
  String get settingsSocial => 'Social alerts';

  @override
  String get settingsSocialHint => 'Friend requests and your friends’ activity';

  @override
  String get settingsCancellations => 'Cancellations';

  @override
  String get settingsCancellationsHint =>
      'When a plan in your agenda is cancelled';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsRemindersHint => 'Alerts for the plans in your agenda';

  @override
  String get settingsAdvanceDays => 'Reminder lead time';

  @override
  String get settingsAdvanceDaysHint =>
      'How many days before an activity you want to get the reminder';

  @override
  String settingsAdvanceDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get settingsAdvanceDaysDecrease => 'One day less';

  @override
  String get settingsAdvanceDaysIncrease => 'One day more';

  @override
  String get settingsFriendActivity => 'Friends’ activity';

  @override
  String get settingsFriendActivityHint => 'When a friend signs up for a plan';

  @override
  String get settingsRecommendations => 'Recommendations';

  @override
  String get settingsFriendRequests => 'Friend requests';

  @override
  String get settingsPersistsAccount =>
      'Available changes are saved to your account.';

  @override
  String get settingsPersistsSession =>
      'Preferences are kept during this app session.';

  @override
  String get settingsGroupAccount => 'ACCOUNT';

  @override
  String get settingsGoogleCalendar => 'Google Calendar';

  @override
  String get settingsGoogleCalendarHint => 'Export coming soon';

  @override
  String get settingsGoogleCalendarExportTitle => 'Export to Google Calendar?';

  @override
  String get settingsGoogleCalendarExportBody =>
      'Your pending agenda plans will be exported to your Google Calendar. If you haven’t granted permission yet, Google will ask for it.';

  @override
  String get settingsGoogleCalendarExportConfirm => 'Export';

  @override
  String get settingsNotConnected => 'Not connected';

  @override
  String get settingsRetakeInterestTest => 'Retake the interests test';

  @override
  String get settingsSigningOut => 'Signing out…';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountHint => 'Type it here';

  @override
  String get settingsDeletingAccount => 'Deleting the account…';

  @override
  String get settingsDeleteAccountTitle => 'Delete your account?';

  @override
  String get settingsDeleteAccountBody =>
      'Your profile, photo, plans, the activities you created, ratings, friends and notices will be erased, and so will your sign-in account. This can’t be undone.';

  @override
  String settingsDeleteAccountTypeWord(String word) {
    return 'To confirm, type $word:';
  }

  @override
  String get settingsDeleteAccountWord => 'DELETE';

  @override
  String get settingsDeleteAccountConfirm => 'Delete the account';

  @override
  String get settingsDeleteAccountError =>
      'We couldn’t delete the account. Please try again.';

  @override
  String get settingsLoadError =>
      'We couldn’t load your settings. Please try again.';

  @override
  String get settingsSaveError =>
      'We couldn’t save the change. Please try again.';

  @override
  String get settingsSignOutError =>
      'We couldn’t sign you out. Please try again.';

  @override
  String authGreetingNamed(String name) {
    return 'Hi, $name!';
  }

  @override
  String get authGreeting => 'Hi!';

  @override
  String get authChooseUsernameTitle => 'Choose your username';

  @override
  String authChooseUsernameBody(String greeting) {
    return '$greeting Pick the name people will find you by in the app.';
  }

  @override
  String authUsernameTaken(String username) {
    return 'The name “$username” already belongs to someone else. Pick another one.';
  }

  @override
  String get authUsernameLabel => 'Username';

  @override
  String get authUsernameHelper =>
      '3 to 30 characters: letters, numbers, dots, hyphens or underscores.';

  @override
  String get authContinue => 'Continue';

  @override
  String get authNotYourAccount => 'Not your account?';

  @override
  String get authSignOutLink => 'Sign out';

  @override
  String get authLoginTitle => 'Sign in';

  @override
  String get authLoginSubtitle => 'Find cultural plans near you.';

  @override
  String get authUsernameOrEmail => 'Username or email';

  @override
  String get authPassword => 'Password';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authNoAccount => 'Don\'t have an account yet?';

  @override
  String get authCreateAccountLink => 'Create an account';

  @override
  String get authRegisterIntro =>
      'Join AProp! to sign up for activities and create new ones.';

  @override
  String get authFirstName => 'First name';

  @override
  String get authLastName => 'Last name';

  @override
  String get authEmail => 'Email';

  @override
  String get authPasswordHelper =>
      'At least 8 characters, with an uppercase letter, a lowercase letter, a number and a special character.';

  @override
  String get authRepeatPassword => 'Repeat the password';

  @override
  String get authCreateAccountButton => 'Create account';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authVerifyTitle => 'Verify your email';

  @override
  String get authVerifySentTo => 'We sent a link to';

  @override
  String get authVerifyOpenIt =>
      '. Open it to activate your account, then come back here.';

  @override
  String get authAlreadyVerified => 'I\'ve verified it';

  @override
  String authResendEmailIn(int seconds) {
    return 'Resend the email ($seconds s)';
  }

  @override
  String get authResendEmail => 'Resend the email';

  @override
  String get authWrongEmail => 'Wrong email address?';

  @override
  String get authUnexpectedError =>
      'We couldn\'t complete the operation. Please try again.';

  @override
  String get authInvalidCredentials => 'The username or password is incorrect.';

  @override
  String get authEmailInUse => 'An account with this email already exists.';

  @override
  String get authUsernameInUse =>
      'This username is already taken. Try another one.';

  @override
  String get authNetworkError =>
      'No connection. Check your network and try again.';

  @override
  String get authTooManyRequests =>
      'Too many attempts in a row. Wait a moment and try again.';

  @override
  String get authEmailRequired =>
      'For now you can only sign in with your email.';

  @override
  String get authPopupBlocked =>
      'The browser blocked the Google window. Allow pop-ups and try again.';

  @override
  String get authEmailRequiredField => 'Enter your email.';

  @override
  String get authEmailInvalid => 'The email isn\'t valid.';

  @override
  String get forgotTitle => 'Reset your password';

  @override
  String get forgotLink => 'Forgot your password?';

  @override
  String get forgotIntro =>
      'Enter your account email and we’ll send you a link to choose a new one.';

  @override
  String get forgotEmailLabel => 'Email';

  @override
  String get forgotSend => 'Send the link';

  @override
  String forgotResendIn(int seconds) {
    return 'Send the link again ($seconds s)';
  }

  @override
  String get forgotResend => 'Send the link again';

  @override
  String get forgotRemember => 'Remember it?';

  @override
  String get forgotBackToLogin => 'Back to sign in';

  @override
  String get forgotSent =>
      'If there is an account with this email, we’ve sent it a link to choose a new password. If you can’t find it, check your spam folder.';

  @override
  String get authUsernameRequired => 'Enter a username.';

  @override
  String get authUsernameRules =>
      'Use 3 to 30 characters (unaccented letters, numbers, dots, hyphens or underscores), starting and ending with a letter or number, with no consecutive dots.';

  @override
  String get authPasswordRequired => 'Enter a password.';

  @override
  String authPasswordMissingLength(int min) {
    return 'at least $min characters';
  }

  @override
  String get authPasswordMissingUpper => 'an uppercase letter';

  @override
  String get authPasswordMissingLower => 'a lowercase letter';

  @override
  String get authPasswordMissingDigit => 'a number';

  @override
  String get authPasswordMissingSpecial => 'a special character';

  @override
  String authPasswordMustHave(String requirements) {
    return 'It must have $requirements.';
  }

  @override
  String authListAnd(String list, String last) {
    return '$list and $last';
  }

  @override
  String get authRepeatPasswordRequired => 'Repeat the password.';

  @override
  String get authPasswordsDiffer => 'The passwords don\'t match.';

  @override
  String get authUsernameOrEmailRequired => 'Enter your username or email.';

  @override
  String get authFirstNameRequired => 'Enter your first name.';

  @override
  String get authLastNameRequired => 'Enter your last name.';

  @override
  String get authEmailNotVerified =>
      'We can\'t see that you\'ve verified your email yet. Open the link we sent you and try again.';

  @override
  String get authVerificationSent => 'We\'ve sent the email again.';

  @override
  String get loading => 'Loading';

  @override
  String get authOr => 'or';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authLoginPasswordRequired => 'Enter your password.';

  @override
  String get assistantTitle => 'Assistant';

  @override
  String assistantAnnouncement(String text) {
    return 'Assistant: $text';
  }

  @override
  String assistantSuggestedQuestion(String text) {
    return 'Suggested question: $text';
  }

  @override
  String get assistantSearching => 'Looking for recommendations';

  @override
  String get assistantGoToLast => 'Go to the latest message';

  @override
  String get assistantWelcome =>
      'Hi! I’m the AProp! assistant. Tell me what kind of activity you’re after, in which town and for which dates, and I’ll suggest cultural plans.';

  @override
  String get assistantRateError =>
      'We couldn’t save your rating. Please try again.';

  @override
  String get assistantTooManyMessages => 'Too many messages, wait a minute';

  @override
  String get assistantReplyError =>
      'We couldn’t get the assistant’s recommendations. Please try again.';

  @override
  String assistantViewActivity(String title) {
    return 'View activity: $title';
  }

  @override
  String get assistantVoiceStart => 'Dictate a query';

  @override
  String get assistantVoiceStop => 'Stop dictation';

  @override
  String get assistantVoiceCancel => 'Cancel dictation';

  @override
  String get assistantVoiceDenied => 'Microphone permission denied';

  @override
  String get assistantVoicePermissionDenied =>
      'Allow microphone access to dictate.';

  @override
  String get assistantVoicePermanentPermissionDenied =>
      'Microphone access is blocked. Enable it in this app\'s system settings.';

  @override
  String get assistantVoiceNoMatch => 'We didn\'t catch that. Try again.';

  @override
  String get assistantVoiceUnavailable =>
      'We couldn\'t start dictation. Try again.';

  @override
  String get assistantVoiceListening => 'Listening…';

  @override
  String get assistantVoiceRecognized =>
      'Review the transcript before sending.';

  @override
  String get assistantInputHint => 'Type a query…';

  @override
  String get assistantSend => 'Send';

  @override
  String assistantChipType(String value) {
    return 'Type: $value';
  }

  @override
  String assistantChipMunicipality(String value) {
    return 'Town: $value';
  }

  @override
  String assistantChipDates(String value) {
    return 'Dates: $value';
  }

  @override
  String get assistantOpenHome => 'Open Home';

  @override
  String get assistantOpenAgenda => 'Open Agenda';

  @override
  String get assistantOpenDiscover => 'Open Discover';

  @override
  String get assistantOpenNotifications => 'Open Alerts';

  @override
  String get assistantOpenProfile => 'Open Profile';

  @override
  String get assistantOpenSettings => 'Open Settings';

  @override
  String get assistantOpenInterestTest => 'Open the interests test';

  @override
  String get assistantHelpful => 'Helpful answer';

  @override
  String get assistantNotHelpful => 'Unhelpful answer';

  @override
  String get selected => 'Selected';

  @override
  String get assistantYou => 'You';

  @override
  String monthName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String monthOf(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Monday',
      '2': 'Tuesday',
      '3': 'Wednesday',
      '4': 'Thursday',
      '5': 'Friday',
      '6': 'Saturday',
      '7': 'Sunday',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayAbbr(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'M',
      '2': 'T',
      '3': 'W',
      '4': 'T',
      '5': 'F',
      '6': 'S',
      '7': 'S',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String timeOfDay(String hour, String minute) {
    return '$hour:$minute';
  }

  @override
  String dateLong(String weekday, int day, String monthOf, int year) {
    return '$weekday, $monthOf $day, $year';
  }

  @override
  String dateWithYear(int day, String monthOf, int year) {
    return '$monthOf $day, $year';
  }

  @override
  String dateNoYear(int day, String monthOf) {
    return '$monthOf $day';
  }

  @override
  String monthHeader(String month, int year) {
    return '$month $year';
  }

  @override
  String monthYear(String month, int year) {
    return '$month $year';
  }

  @override
  String weekdayDay(String weekday, int day, String monthOf) {
    return '$weekday, $monthOf $day';
  }

  @override
  String scheduleJoin(String day, String time) {
    return '$day · $time';
  }

  @override
  String get dateUnknown => 'Date not available';

  @override
  String get rangeAll => 'All dates';

  @override
  String rangeFromTo(String start, String end) {
    return '$start – $end';
  }

  @override
  String rangeFromDayTo(int startDay, String start, String end) {
    return '$start – $end';
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get notifCategorySocial => 'Social';

  @override
  String get notifCategoryReminder => 'Reminder';

  @override
  String get notifCategoryRecommendation => 'Recommendation';

  @override
  String get notifCategoryNotice => 'Alert';

  @override
  String get notifFilterAll => 'All';

  @override
  String get notifFilterReminders => 'Reminders';

  @override
  String get notifFilterRecommendations => 'Recommendations';

  @override
  String get notifMessageReminder => 'You have a cultural reminder.';

  @override
  String notifMessageReminderFor(String title) {
    return '“$title” starts soon.';
  }

  @override
  String get notifMessageRecommendation =>
      'You have a cultural recommendation.';

  @override
  String notifMessageRecommendationFor(String title) {
    return '“$title” might interest you.';
  }

  @override
  String notifMessageSocialAbout(String title) {
    return 'Social alert about “$title”.';
  }

  @override
  String notifMessageSocialPerson(String name) {
    return 'You have a social alert related to $name.';
  }

  @override
  String get notifMessageSocial => 'You have a new social alert.';

  @override
  String get notifMessageOther => 'You have a new alert.';

  @override
  String notifMessageCancelledFor(String title) {
    return '«$title» has been cancelled.';
  }

  @override
  String get notifMessageCancelled =>
      'An activity you signed up for has been cancelled.';

  @override
  String get pushView => 'View';

  @override
  String notifMessagePublished(String name, String title) {
    return '$name published “$title”.';
  }

  @override
  String get notifMessageRateReminderGeneric => 'You have an activity to rate.';

  @override
  String notifMessageRateReminder(String title) {
    return 'How was “$title”? Rate it.';
  }

  @override
  String get notifRateAction => 'Rate';

  @override
  String notifMessageLevelUp(String level) {
    return 'You levelled up! You are now $level.';
  }

  @override
  String notifMessageEnrolled(String name, String title) {
    return '$name signed up for “$title”.';
  }

  @override
  String notifMessageFriendRequest(String name) {
    return '$name sent you a friend request.';
  }

  @override
  String notifMessageFriendAccepted(String name) {
    return '$name accepted your friend request.';
  }

  @override
  String notifMessageFriendRejected(String name) {
    return '$name declined your friend request.';
  }

  @override
  String notifMessageFriendRemoved(String name) {
    return '$name removed you from their friends.';
  }

  @override
  String notifMessageFriendUnenrolled(String name, String title) {
    return '$name left “$title”.';
  }

  @override
  String get notifLoading => 'Loading alerts';

  @override
  String get notifEmptyAll => 'You have no alerts yet';

  @override
  String get notifEmptySocial => 'You have no social alerts yet';

  @override
  String get notifEmptyReminders => 'You haven’t received any reminders yet';

  @override
  String get notifEmptyRecommendations =>
      'You haven’t received any recommendations yet';

  @override
  String get notifEmptyRemindersHint =>
      'Reminders you set in your agenda will show up here when it’s time.';

  @override
  String get notifEmptySocialHint =>
      'Here you’ll find friend requests and news from your friends.';

  @override
  String get notifEmptyRecommendationsHint =>
      'Here you’ll find alerts about activities you might like.';

  @override
  String get notifEmptyAllHint =>
      'Here you’ll find the social alerts, reminders and recommendations you receive.';

  @override
  String get notifSeeAll => 'See all alerts';

  @override
  String get notifLoadError =>
      'We couldn’t load your alerts. Please try again.';

  @override
  String get notifMarkReadError =>
      'We couldn’t mark the alert as read. Please try again.';

  @override
  String get notifMarkAllRead => 'Mark all as read';

  @override
  String get notifMarkAllReadError =>
      'We couldn’t mark all alerts as read. Please try again.';

  @override
  String get notifRespondError =>
      'We couldn’t answer the request. Please try again.';

  @override
  String get notifRead => 'Read';

  @override
  String get notifUnread => 'Unread';

  @override
  String get notifHintProfileUnavailable =>
      'Marks the alert as read. The profile isn’t available yet.';

  @override
  String get notifHintOpenActivity => 'Opens the activity';

  @override
  String get notifHintOpenProfile => 'Opens the profile';

  @override
  String get notifHintMarkRead => 'Marks the alert as read';

  @override
  String notifReceivedAt(String time) {
    return 'Received at $time';
  }

  @override
  String get notifProfileSoon => 'Profile coming soon';

  @override
  String get notifActivityGone => 'The activity is no longer available.';

  @override
  String get notifActivityLoadError =>
      'We couldn’t load the activity’s details. You can try opening it.';

  @override
  String get notifSendingResponse => 'Sending your answer';

  @override
  String notifAcceptRequestFrom(String name) {
    return 'Accept the friend request from $name';
  }

  @override
  String notifDeclineRequestFrom(String name) {
    return 'Decline the friend request from $name';
  }

  @override
  String notifViewFriendProfile(String name) {
    return 'View the profile of $name';
  }

  @override
  String get notifAccept => 'Accept';

  @override
  String get notifDecline => 'Decline';

  @override
  String get notifRequestAccepted => 'Request accepted';

  @override
  String get notifRequestDeclined => 'Request declined';

  @override
  String get interestTestTitle => 'Interests test';

  @override
  String get interestTestLoading => 'Loading the test';

  @override
  String get interestTestEmpty =>
      'There are no activities for the test right now.';

  @override
  String get interestTestBack => 'Back';

  @override
  String get interestTestDone =>
      'We’ve updated your interests. The “For you” recommendations will take them into account.';

  @override
  String get interestTestBackToSettings => 'Back to settings';

  @override
  String get interestTestSaving => 'Saving your answers';

  @override
  String interestTestProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String get interestTestProgressSemantics => 'Test progress';

  @override
  String get interestTestSwipeHint =>
      'Swipe right if you’re interested and left if you’re not.';

  @override
  String get interestTestLike => 'I’m interested';

  @override
  String get interestTestDislike => 'Not interested';

  @override
  String get interestTestLoadError =>
      'We couldn’t load the test. Please try again.';

  @override
  String get interestTestSaveError =>
      'We couldn’t save your answers. Please try again.';

  @override
  String get interestTestSkip => 'Later';

  @override
  String get interestTestContinue => 'Continue';

  @override
  String get interestTestReadMore => 'Read more';

  @override
  String get interestTestReadLess => 'Read less';

  @override
  String get interestTestLeaveWithoutSaving => 'Leave without saving';

  @override
  String get ratingDeleteTitle => 'Delete your rating?';

  @override
  String get ratingDeleteBody =>
      'Your rating will be deleted and you’ll be able to rate the activity again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get ratingEdit => 'Edit your rating';

  @override
  String ratingOrganizerRated(String name) {
    return 'You’ve already rated $name';
  }

  @override
  String ratingOrganizerAsk(String name) {
    return 'How was the organiser $name?';
  }

  @override
  String get ratingActivityRated => 'You’ve already rated this activity';

  @override
  String get ratingAsk => 'How did it go?';

  @override
  String get ratingCancelEdit => 'Cancel the edit';

  @override
  String get ratingEditShort => 'Edit';

  @override
  String get ratingDelete => 'Delete your rating';

  @override
  String ratingScore(int score) {
    return 'Rating: $score out of 5';
  }

  @override
  String ratingStarLabel(int star) {
    String _temp0 = intl.Intl.pluralLogic(
      star,
      locale: localeName,
      other: 'Rate with $star stars',
      one: 'Rate with $star star',
    );
    return '$_temp0';
  }

  @override
  String ratingStarValue(int star) {
    return '$star out of 5';
  }

  @override
  String get ratingSaving => 'Saving your rating';

  @override
  String get ratingSaveError =>
      'We couldn’t save your rating. Please try again.';

  @override
  String get ratingEditError =>
      'We couldn’t edit your rating. Please try again.';

  @override
  String get ratingDeleteError =>
      'We couldn’t delete your rating. Please try again.';

  @override
  String get ratingGone => 'This rating no longer exists.';

  @override
  String get agendaLoading => 'Loading your agenda';

  @override
  String get agendaEmptyDay => 'You have no plans for this day.';

  @override
  String get agendaEmptyAll => 'You haven’t signed up for any plans yet.';

  @override
  String get agendaEmptyUpcoming => 'You have no upcoming plans.';

  @override
  String get agendaEmptyHint =>
      'Sign up for activities from Home and you’ll see them here.';

  @override
  String agendaDayOfTotal(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String get actPastEvent => 'This activity has already taken place';

  @override
  String get agendaUpcomingTitle => 'Upcoming plans';

  @override
  String agendaPastSection(int count) {
    return 'Past plans ($count)';
  }

  @override
  String get agendaCloseDaySheet => 'Close day plans';

  @override
  String get agendaLoadError =>
      'We couldn’t load your agenda. Please try again.';

  @override
  String get attendanceQuestion => 'How did it go?';

  @override
  String get attendanceHint =>
      'Tell us whether you went. Only people who went can rate the activity.';

  @override
  String get attendanceYes => 'Yes, I went';

  @override
  String get attendanceNo => 'I didn’t go';

  @override
  String get attendanceLater => 'Later';

  @override
  String get attendanceSaveError =>
      'We couldn’t save your answer. Please try again.';

  @override
  String attendanceShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String attendancePending(int count) {
    return '$count pending';
  }

  @override
  String get attendanceShowLess => 'Show less';

  @override
  String get attendanceCollapse => 'Collapse “How did it go?”';

  @override
  String get attendanceExpand => 'Expand “How did it go?”';

  @override
  String attendanceThanksYes(String title) {
    return 'Thanks! You can now rate «$title».';
  }

  @override
  String get attendanceThanksNo => 'OK, we won’t ask you again.';

  @override
  String get attendanceNotStarted => 'This activity hasn’t started yet.';

  @override
  String get attendanceNotEnrolled => 'You are no longer signed up.';

  @override
  String agendaPublishedBy(String name) {
    return 'Published by $name';
  }

  @override
  String get agendaSourceOfficial => 'Source: Agenda Cultural · Generalitat';

  @override
  String get agendaPreviousMonth => 'Previous month';

  @override
  String get agendaNextMonth => 'Next month';

  @override
  String get agendaDayToday => 'today';

  @override
  String get agendaDayWithPlans => 'with plans';

  @override
  String get agendaDayWithoutPlans => 'no plans';

  @override
  String get actCloseFilter => 'Close the filter';

  @override
  String get actUpdating => 'Updating activities';

  @override
  String get actNoneAvailable => 'No activities available.';

  @override
  String get actLoadingZone => 'Loading activities in this area';

  @override
  String get actFilterDates => 'Dates';

  @override
  String get actFilterCategories => 'Categories';

  @override
  String get actFilterMunicipalities => 'Towns';

  @override
  String get actClearAllFilters => 'Clear all filters';

  @override
  String get actCreate => 'Create activity';

  @override
  String get actDetailsTitle => 'Activity';

  @override
  String get actEdit => 'Edit activity';

  @override
  String get activityCancel => 'Cancel the activity';

  @override
  String get activityCancelling => 'Cancelling…';

  @override
  String get activityCancelTitle => 'Cancel the activity?';

  @override
  String activityCancelBody(String title) {
    return 'We will tell the people signed up for «$title», and nobody else will be able to sign up. This can’t be undone.';
  }

  @override
  String get activityCancelKeep => 'Go back';

  @override
  String get activityCancelConfirm => 'Cancel it';

  @override
  String get activityCancelledBadge => 'Cancelled';

  @override
  String get activityCancelDone =>
      'You cancelled the activity. We told the people signed up.';

  @override
  String get activityCancelFinished =>
      'The activity has already started or finished: it can’t be cancelled.';

  @override
  String get activityCancelNotAllowed =>
      'Only the person who created the activity can cancel it.';

  @override
  String get activityCancelError =>
      'We couldn’t cancel the activity. Please try again.';

  @override
  String get actNotFound => 'We couldn’t find this activity.';

  @override
  String get actAbout => 'About the activity';

  @override
  String get actNoDescription => 'There’s no description available yet.';

  @override
  String get actPracticalInfo => 'Practical information';

  @override
  String get actOriginalLinkSoon => 'Original link coming soon';

  @override
  String get actOriginalLink => 'View original information';

  @override
  String get actChatNeedsEnrollment =>
      'Sign up for the activity to use its chat.';

  @override
  String get actChat => 'Activity chat';

  @override
  String get actChatHint => 'Talk to the people who have also signed up.';

  @override
  String get chatEmpty =>
      'No messages yet. Say hello to the people who are going!';

  @override
  String get chatLoadError => 'We couldn’t load the messages. Try again.';

  @override
  String get chatNotEnrolled =>
      'Only people signed up for the activity can use the chat.';

  @override
  String get chatOlder => 'See earlier messages';

  @override
  String get chatInputHint => 'Write a message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatSendError => 'The message couldn’t be sent. Try again.';

  @override
  String get chatMessageTooLong => 'The message is too long. Make it shorter.';

  @override
  String get chatBackToActivity => 'Back to the activity';

  @override
  String get chatYou => 'You';

  @override
  String get actPublishedBy => 'Published by';

  @override
  String get actReliabilityNone => 'Organiser reliability: no ratings yet';

  @override
  String actReliabilityOutOfFive(String value) {
    return 'Organiser reliability: $value out of 5';
  }

  @override
  String actReliabilityChip(String value) {
    return 'Reliability $value';
  }

  @override
  String get actViewProfile => 'View profile';

  @override
  String get actSearchTitle => 'Search';

  @override
  String get actSearchHint => 'Search activities…';

  @override
  String get actSearchLabel => 'Search activities';

  @override
  String get actClearSearch => 'Clear search';

  @override
  String get actSegActivities => 'Activities';

  @override
  String get actSegPeople => 'People';

  @override
  String get actSearchPromptTitle => 'Which activity are you looking for?';

  @override
  String get actSearchPromptBody => 'Type the name of an activity or a town.';

  @override
  String get actSearching => 'Searching activities';

  @override
  String actFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities found',
      one: '1 activity found',
    );
    return '$_temp0';
  }

  @override
  String get actNoResultsTitle => 'We found no activities';

  @override
  String get actNoResultsBody => 'Try different words.';

  @override
  String get actMapLabel => 'Activities map';

  @override
  String get actLegend => 'Legend';

  @override
  String get actLegendOfficial => 'Activity from the Cultural Agenda';

  @override
  String get actLegendCommunity => 'Published by a user';

  @override
  String get actLegendFriend => 'Published by a friend';

  @override
  String get actLegendCluster => 'Several activities nearby: tap to see them';

  @override
  String actWithoutLocation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities have no location and are not shown on the map.',
      one: '1 activity has no location and is not shown on the map.',
    );
    return '$_temp0';
  }

  @override
  String get mapMyLocation => 'My location';

  @override
  String get mapYouAreHere => 'You are here';

  @override
  String get mapLocateError =>
      'We couldn’t find where you are. Please try again.';

  @override
  String get mapLocateDenied =>
      'To see where you are, allow AProp! to use your location.';

  @override
  String get mapLocateDeniedForever =>
      'You denied access to your location. You can turn it on in settings.';

  @override
  String get mapLocateSettings => 'Settings';

  @override
  String get mapLocateBrowserDenied =>
      'The browser doesn’t allow showing where you are. You can allow it from the icon next to the address.';

  @override
  String get mapLocationDisabled => 'Device location is turned off.';

  @override
  String get mapLocationEnable => 'Turn on';

  @override
  String actInThisPlace(int count) {
    return '$count activities in this place';
  }

  @override
  String actPublishedByName(String name) {
    return 'Published by $name';
  }

  @override
  String get actViewActivity => 'View activity';

  @override
  String get actFriendBadge => 'Friend';

  @override
  String get actCategoriesTitle => 'Categories';

  @override
  String get actCategoriesSubtitle => 'You can choose more than one category';

  @override
  String get categoriesAll => 'All categories';

  @override
  String categoriesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories selected',
      one: '1 category selected',
    );
    return '$_temp0';
  }

  @override
  String get actCategoriesLoading => 'Loading categories';

  @override
  String get actCategoriesEmpty =>
      'No categories available. You can browse all activities.';

  @override
  String get actCategoriesSearch => 'Search for a category';

  @override
  String get actCategoriesNoMatch => 'No category matches your search.';

  @override
  String get actMunicipalitiesTitle => 'Towns';

  @override
  String get actMunicipalitiesSubtitle =>
      'Those with the most activities in the map area come first. You can choose more than one.';

  @override
  String get actMunicipalitiesSearch => 'Search for a town';

  @override
  String get actMunicipalitiesEmpty =>
      'There are no towns in the map area. Move or zoom out the map to see more.';

  @override
  String get actMunicipalitiesNoMatch => 'No town matches your search.';

  @override
  String actMunicipalitiesShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String actMunicipalityActivityCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities',
      one: '1 activity',
      zero: 'no activities',
    );
    return '$_temp0';
  }

  @override
  String get municipalitiesAll => 'All towns';

  @override
  String municipalitiesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count towns selected',
      one: '1 town selected',
    );
    return '$_temp0';
  }

  @override
  String get actDatesTitle => 'Dates';

  @override
  String get actDatesSubtitle => 'Pick a day or a range';

  @override
  String get actPresetToday => 'Today';

  @override
  String get actPresetTomorrow => 'Tomorrow';

  @override
  String get actPresetWeekend => 'This weekend';

  @override
  String get actDayToday => 'today';

  @override
  String get actClearFilters => 'Clear filters';

  @override
  String get actNoMatchLoaded => 'No matches among the loaded activities';

  @override
  String get actNoMatchFilters => 'No activities match these filters';

  @override
  String get actTryOther => 'Try other dates or categories.';

  @override
  String get actNoMatchZone =>
      'No activities match these filters in this area.';

  @override
  String actUncategorised(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count activities with no category are not included in this filter.',
      one: '1 activity with no category is not included in this filter.',
    );
    return '$_temp0';
  }

  @override
  String get actClear => 'Clear';

  @override
  String get actApply => 'Apply';

  @override
  String actLoadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities loaded',
      one: '1 activity loaded',
    );
    return '$_temp0';
  }

  @override
  String get actLoadingMore => 'Loading more activities';

  @override
  String get actLoadMore => 'Load more activities';

  @override
  String get enrollLeaving => 'Leaving…';

  @override
  String get enrollLeave => 'Leave';

  @override
  String get enrollSigningUp => 'Signing up…';

  @override
  String get enrollLoading => 'Loading…';

  @override
  String get enrollSignUp => 'I’m in';

  @override
  String get enrollLeavingSemantics => 'Leaving the activity';

  @override
  String get enrollSigningUpSemantics => 'Signing you up for the activity';

  @override
  String get enrollCheckingSemantics => 'Checking your plans';

  @override
  String enrollLeaveTooltip(String title) {
    return 'Leave $title';
  }

  @override
  String get enrollRecheckTooltip => 'Check your plans again';

  @override
  String enrollSignUpTooltip(String title) {
    return 'Sign up for $title';
  }

  @override
  String get enrollHelperEnrolled => 'This plan is already in your agenda.';

  @override
  String get enrollHelperNot => 'Add this plan to your agenda.';

  @override
  String enrollLeftSnack(String title) {
    return 'You left “$title”.';
  }

  @override
  String get enrollUndo => 'Undo';

  @override
  String get enrollBadge => 'Signed up';

  @override
  String get enrollLoadError =>
      'We couldn’t check your plans. Please try again.';

  @override
  String get enrollSignUpError => 'We couldn’t sign you up. Please try again.';

  @override
  String get enrollLeaveError => 'We couldn’t remove you. Please try again.';

  @override
  String get pickerMapLabel => 'Map to mark the activity’s location';

  @override
  String get pickerTapToAdjust => 'Tap to adjust the point';

  @override
  String get startSheetTitle => 'Start date and time';

  @override
  String get startSheetError => 'The start must be later than now.';

  @override
  String get endSheetTitle => 'End date and time';

  @override
  String get endSheetError => 'The end must be later than the start.';

  @override
  String get wheelDay => 'Day';

  @override
  String get wheelMonth => 'Month';

  @override
  String get wheelYear => 'Year';

  @override
  String get wheelTime => 'Time';

  @override
  String get done => 'Done';

  @override
  String get priceFree => 'Free';

  @override
  String get actLoadCategoriesError => 'We couldn’t load the categories.';

  @override
  String get actLoadError =>
      'We couldn’t load the activities. Please try again.';

  @override
  String get actLoadMoreError =>
      'We couldn’t load more activities. Please try again.';

  @override
  String get actLoadZoneError =>
      'We couldn’t load the activities in this area. Please try again.';

  @override
  String get actLoadDetailError =>
      'We couldn’t load the activity. Please try again.';

  @override
  String get actSearchError =>
      'We couldn’t search the activities. Please try again.';

  @override
  String get discoverSearchField => 'Search activities or people';

  @override
  String get discoverLoading => 'Loading suggestions';

  @override
  String get discoverEmptyTitle => 'No suggestions yet';

  @override
  String get discoverEmptyBody =>
      'You can search for activities or try again later.';

  @override
  String get discoverForYou => 'For you';

  @override
  String get discoverByInterests => 'Based on your interests';

  @override
  String get discoverStarter => 'A selection to get you started';

  @override
  String get discoverNoRecommendations => 'No recommendations available.';

  @override
  String get discoverRecommendationsAfterTest =>
      'Recommendations will be available once you’ve completed the interests test.';

  @override
  String get discoverRecommendationsError =>
      'We couldn’t load the recommendations.';

  @override
  String get discoverFeatured => 'Featured';

  @override
  String get discoverNoFeatured => 'No featured activities.';

  @override
  String get discoverFeaturedError =>
      'We couldn’t load the featured activities.';

  @override
  String get discoverGetToKnowYou => 'Let’s get to know your tastes';

  @override
  String get discoverLoadError =>
      'We couldn’t load the suggestions. Please try again.';

  @override
  String get createLocationEmpty =>
      'Type the town or tap the map to mark the place.';

  @override
  String get createLocationApproximate =>
      'Marker at the centre of the town: tap the exact spot.';

  @override
  String get createLocationMarked =>
      'Place marked. You can tap the map again to change it.';

  @override
  String get createTitleEdit => 'Edit activity';

  @override
  String get createTitleNew => 'Create an activity';

  @override
  String get createFieldTitle => 'Title';

  @override
  String get createFieldDescription => 'Description';

  @override
  String get createFieldCategory => 'Category';

  @override
  String get createCategoriesLoading => 'Loading categories';

  @override
  String get createFieldStart => 'Start date and time';

  @override
  String get createPickStart => 'Pick the date and time';

  @override
  String get createFieldEnd => 'End date and time (optional)';

  @override
  String get createRemoveEnd => 'Remove the end date';

  @override
  String get createPickStartFirst => 'Pick the start first';

  @override
  String get createNoEnd => 'No end date';

  @override
  String get createFieldMunicipality => 'Town (optional)';

  @override
  String get createFieldDirections => 'Directions (optional)';

  @override
  String get createDirectionsHint =>
      'For example: entrance through the courtyard, 2nd floor';

  @override
  String get createFieldPrice => 'Price (optional)';

  @override
  String get createPriceHelperUnknown =>
      'If you leave it empty, it won’t change. Enter 0 if it’s free.';

  @override
  String get createPriceHelper => 'Leave it empty if it’s free.';

  @override
  String get createPublishing => 'Publishing';

  @override
  String get createSaveChanges => 'Save changes';

  @override
  String get createPublish => 'Publish';

  @override
  String get createCoverSemantics => 'Cover image. Change the image';

  @override
  String get createChangeImage => 'Change the image';

  @override
  String get createCoverTitle => 'Cover image';

  @override
  String get createUploadSoonTooltip =>
      'Uploading photos will be available soon';

  @override
  String get createUploadSoon => 'Upload a photo (coming soon)';

  @override
  String get createOrPickOurs => 'Or pick one of ours';

  @override
  String get createUploadPhoto => 'Upload a photo';

  @override
  String get createCoverTooBig => 'The photo is too large: 5 MB at most.';

  @override
  String get createCoverWrongFormat => 'Choose a JPG, PNG or WebP photo.';

  @override
  String get createCoverUploadError =>
      'The activity was saved, but the cover couldn’t be uploaded. Try again by editing it.';

  @override
  String createImageOption(int number) {
    return 'Image $number';
  }

  @override
  String get createPublishError =>
      'We couldn’t publish the activity. Please try again.';

  @override
  String get createUpdateError =>
      'We couldn’t save the changes. Please try again.';

  @override
  String get createCategoryRequired => 'Pick a category.';

  @override
  String get createPriceInvalid => 'Enter a valid price, for example 12.50.';

  @override
  String get createTitleRequired => 'Enter a title.';

  @override
  String createMaxChars(int max) {
    return '$max characters at most.';
  }

  @override
  String get createDescriptionRequired => 'Enter a description.';

  @override
  String get createStartRequired => 'Pick the start date and time.';

  @override
  String get navHome => 'Home';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navDiscover => 'Discover';

  @override
  String get navMap => 'Map';

  @override
  String get navNotifications => 'Alerts';

  @override
  String get navProfile => 'Profile';

  @override
  String get shareDialogBody => 'Share your AProp! username';

  @override
  String get shareCancel => 'Cancel';

  @override
  String get shareCopied => 'Username copied';

  @override
  String get shareCopyError => 'We couldn’t copy the username.';

  @override
  String get shareCopying => 'Copying…';

  @override
  String get shareCopy => 'Copy username';

  @override
  String get assistantOpenTooltip => 'Open the assistant';

  @override
  String get apiTimeout =>
      'The server is waking up or taking too long to respond. Please try again.';

  @override
  String get apiNetwork => 'We couldn’t connect to the server.';

  @override
  String get createFieldCategories => 'Categories';

  @override
  String createCategoriesHint(int max) {
    return 'Choose up to $max. The first one is shown on the cards.';
  }

  @override
  String createCategoriesMax(int max) {
    return 'You can choose up to $max categories.';
  }

  @override
  String get createScheduleNoteLabel => 'More about the schedule (optional)';

  @override
  String get createScheduleNoteHint => 'For example: about 1 hour long';

  @override
  String get createScheduleNoteHelper =>
      'The start and end times are added automatically.';

  @override
  String get createModality => 'Format';

  @override
  String get createModalityBoth => 'Both';

  @override
  String get createOnlineUrlLabel => 'Link to join (optional)';

  @override
  String get createOnlineUrlInvalid =>
      'Enter a link that starts with https://.';

  @override
  String get createPermanentHint => 'For example, a permanent exhibition.';

  @override
  String get actPermanent => 'Permanent activity';

  @override
  String get modalityInPerson => 'In person';

  @override
  String get modalityOnline => 'Online';

  @override
  String get modalityMixed => 'In person and online';

  @override
  String actUntil(String date) {
    return 'Until $date';
  }

  @override
  String get actLinks => 'Links';

  @override
  String get actLinkJoin => 'Link to join';

  @override
  String get actLinkWebsite => 'Activity website';

  @override
  String get actLinkAccess => 'Access information';

  @override
  String actLinkCopy(String name) {
    return 'Copy link: $name';
  }

  @override
  String get actLinkCopied => 'Link copied.';

  @override
  String get actLinkOpenError => 'The link could not be opened.';

  @override
  String actMoreCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more categories',
      one: '1 more category',
    );
    return '$_temp0';
  }

  @override
  String get userSearchHint => 'Name or username';

  @override
  String get userSearchLabel => 'Search people';

  @override
  String get userSearchPromptTitle => 'Who are you looking for?';

  @override
  String get userSearchPromptBody => 'Enter a name or username.';

  @override
  String get userSearchSearching => 'Searching people';

  @override
  String get userSearchError => 'We couldn’t search for people. Try again.';

  @override
  String get userSearchNoResultsTitle => 'No people found';

  @override
  String get userSearchNoResultsBody => 'Try another name or username.';

  @override
  String userSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people found',
      one: '1 person found',
    );
    return '$_temp0';
  }

  @override
  String userSearchLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people loaded',
      one: '1 person loaded',
    );
    return '$_temp0';
  }

  @override
  String get userSearchLoadMore => 'Load more people';

  @override
  String get userSearchMoreError => 'We couldn’t load more people. Try again.';

  @override
  String userSearchTooLong(int limit) {
    return 'Search can contain up to $limit characters.';
  }

  @override
  String get friendRemove => 'Remove friend';

  @override
  String get friendRemoveTitle => 'Remove this friend?';

  @override
  String friendRemoveMessage(String name) {
    return 'Do you want to remove $name from your friends?';
  }

  @override
  String friendRemoveSuccess(String name) {
    return 'You removed $name from your friends.';
  }

  @override
  String get friendRemoveError => 'We couldn’t remove this friend. Try again.';

  @override
  String get friendRemoving => 'Removing friend';

  @override
  String friendRemoveFrom(String name) {
    return 'Remove $name from your friends';
  }

  @override
  String get friendOptions => 'Friendship options';

  @override
  String get languagePickerTitle => 'Choose your language';

  @override
  String get languagePickerSubtitle =>
      'You can change it anytime from settings.';

  @override
  String get languagePickerContinue => 'Continue';

  @override
  String get languagePickerSelectedSemantics => 'Selected language';

  @override
  String get blockedLoading => 'Loading blocked users';

  @override
  String get blockedLoadError => 'We couldn’t load blocked users. Try again.';

  @override
  String get blockedEmptyTitle => 'You have no blocked users';

  @override
  String get blockedEmptyMessage => 'People you block will appear here.';

  @override
  String get userBlock => 'Block';

  @override
  String get userUnblock => 'Unblock';

  @override
  String get userBlocking => 'Blocking user';

  @override
  String get userUnblocking => 'Unblocking user';

  @override
  String userBlockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String userUnblockTitle(String name) {
    return 'Unblock $name?';
  }

  @override
  String get userBlockMessage =>
      'You won’t be able to send each other friend requests. If you are friends, the friendship will be removed.';

  @override
  String get userUnblockMessage =>
      'Unblocking does not restore the previous friendship.';

  @override
  String get userBlockError => 'We couldn’t block this user. Try again.';

  @override
  String get userUnblockError => 'We couldn’t unblock this user. Try again.';

  @override
  String userBlockSuccess(String name) {
    return 'You blocked $name.';
  }

  @override
  String userUnblockSuccess(String name) {
    return 'You unblocked $name.';
  }

  @override
  String userUnblockFrom(String name) {
    return 'Unblock $name';
  }

  @override
  String get userBlockedState => 'You have blocked this user.';

  @override
  String get agendaExportGoogleCalendar => 'Export to Google Calendar';

  @override
  String get agendaExportingGoogleCalendar => 'Exporting to Google Calendar…';

  @override
  String get googleCalendarExportEmpty =>
      'You have no plans left to export to Google Calendar.';

  @override
  String googleCalendarExportAllSkipped(int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other:
          'All plans were already exported to Google Calendar ($skipped skipped).',
      one: 'This plan was already exported to Google Calendar (1 skipped).',
    );
    return '$_temp0';
  }

  @override
  String googleCalendarExportSuccess(int exported) {
    String _temp0 = intl.Intl.pluralLogic(
      exported,
      locale: localeName,
      other: '$exported plans exported to Google Calendar.',
      one: '1 plan exported to Google Calendar.',
    );
    return '$_temp0';
  }

  @override
  String googleCalendarExportSkippedCount(int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped skipped',
      one: '1 skipped',
    );
    return '$_temp0';
  }

  @override
  String googleCalendarExportSuccessWithSkipped(
    int exported,
    String skippedText,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      exported,
      locale: localeName,
      other: '$exported plans exported to Google Calendar ($skippedText).',
      one: '1 plan exported to Google Calendar ($skippedText).',
    );
    return '$_temp0';
  }

  @override
  String get googleCalendarExportCancelled =>
      'Google Calendar export was cancelled.';

  @override
  String get googleCalendarExportInvalidRequest =>
      'The Google Calendar permission is not valid. Please try again.';

  @override
  String get googleCalendarExportUnauthorized =>
      'Google Calendar permission needs to be granted again.';

  @override
  String get googleCalendarExportSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String googleCalendarExportPartialFailure(
    int failed,
    int exported,
    int skipped,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other:
          '$failed plans could not be exported to Google Calendar. Exported: $exported. Skipped: $skipped.',
      one:
          '1 plan could not be exported to Google Calendar. Exported: $exported. Skipped: $skipped.',
    );
    return '$_temp0';
  }

  @override
  String get googleCalendarExportGoogleUnavailable =>
      'Google Calendar is unavailable right now. Your AProp! agenda continues to work normally.';

  @override
  String get googleCalendarExportNetworkError =>
      'Could not connect to export to Google Calendar. Please try again.';

  @override
  String get googleCalendarExportAuthError =>
      'Could not get permission for Google Calendar. Please try again.';

  @override
  String get googleCalendarExportUnavailable =>
      'Google Calendar export is not configured on this platform.';

  @override
  String get googleCalendarExportUnexpectedError =>
      'Could not export your plans to Google Calendar. Please try again.';

  @override
  String get settingsGoogleCalendarAutoSync => 'Automatic sync';

  @override
  String get settingsGoogleCalendarAutoSyncHint =>
      'Automatically add and remove plans in Google Calendar when you join or leave.';

  @override
  String get settingsGoogleCalendarAutoSyncActive => 'On';

  @override
  String get settingsGoogleCalendarAutoSyncInactive => 'Off';

  @override
  String get googleCalendarAutoSyncActive =>
      'Automatic Google Calendar sync active';

  @override
  String get googleCalendarAutoSyncDisabled =>
      'Automatic Google Calendar sync turned off.';

  @override
  String get googleCalendarAutoSyncNeedsAuth =>
      'Re-authorize Google Calendar to keep syncing automatically.';

  @override
  String get settingsGoogleCalendarReauthorize => 'Re-authorize';

  @override
  String get profileDecorate => 'Decorate';

  @override
  String get profileBadgeSheetTitle => 'Decorate your profile';

  @override
  String get profileBadgeSheetHint =>
      'Choose the badge, frame and title shown on your profile. Each level unlocks a new one.';

  @override
  String get profileBadgeAutomatic => 'My current level';

  @override
  String get profileBadgeAutomaticHint => 'Changes when you level up';

  @override
  String get frameGreen => 'Green frame';

  @override
  String get frameRed => 'Red frame';

  @override
  String get frameBlue => 'Blue frame';

  @override
  String get framePurple => 'Purple frame';

  @override
  String get frameGold => 'Gold frame';

  @override
  String badgeLockedAt(String level) {
    return 'Unlocked as $level';
  }

  @override
  String get profileCulturalPath => 'Your cultural path';

  @override
  String get profileYouAreHere => 'You are here';

  @override
  String profileLevelNumbered(String number, String name) {
    return 'Level $number · $name';
  }

  @override
  String profileRewardShort(String frame) {
    return 'Reward: $frame';
  }

  @override
  String get profileBadgeSaveError =>
      'The badge couldn\'t be changed. Try again.';

  @override
  String get profileBadgeLocked => 'You haven\'t unlocked this badge yet.';

  @override
  String get settingsRatingReminders => 'Rating reminders';

  @override
  String get settingsRatingRemindersHint =>
      'After going to an activity, we remind you to rate it';

  @override
  String dateWeekdayNoYear(String weekday, int day, String monthOf) {
    return '$weekday, $monthOf $day';
  }

  @override
  String get adminTitle => 'AProp! · Administration';

  @override
  String get adminLoginBody => 'Sign in with your moderator account.';

  @override
  String get adminRestrictedNote =>
      'Access is restricted to authorized moderators. Signing in does not grant administrator permissions.';

  @override
  String get adminCheckingTitle => 'Checking access';

  @override
  String get adminCheckingBody =>
      'We are checking your permissions with the server.';

  @override
  String get adminForbiddenTitle => '403 · Access denied';

  @override
  String get adminForbiddenBody =>
      'This account cannot access the administration panel. Contact the team if you need permission, or sign in with another account.';

  @override
  String get adminAccessErrorTitle => 'Unable to verify access';

  @override
  String get adminSessionExpired =>
      'The session is invalid or the account is not registered on the server. Sign out and sign in again with a moderator account.';

  @override
  String get adminServiceUnavailable =>
      'The administration service is not available on this server yet. Try again later.';

  @override
  String get adminInvalidResponse =>
      'The server did not return valid authorization. The panel has not been opened.';

  @override
  String get adminSetupErrorTitle => 'Unable to start the panel';

  @override
  String get adminSetupErrorBody =>
      'Check your connection and the Firebase and API configuration. Open this panel in a web browser.';

  @override
  String get adminAlerts => 'Alerts';

  @override
  String get adminBacklog => 'Backlog';

  @override
  String get adminUsers => 'Users';

  @override
  String get adminReports => 'Reports';

  @override
  String get adminSectionPending => 'Feature pending';

  @override
  String get adminAlertsPending =>
      'Activities with content alerts that need review will appear here. Moderation tools are not available yet.';

  @override
  String get adminBacklogPending =>
      'Unofficial activities awaiting approval will be reviewed here. Review tools are not available yet.';

  @override
  String get adminUsersPending =>
      'Users and their accounts will be searchable here. User moderation tools are not available yet.';

  @override
  String get adminReportsPending =>
      'Reports will be listed and resolved here. Report management tools are not available yet.';

  @override
  String get xpHistoryTitle => 'Experience history';

  @override
  String get xpHistoryLoading => 'Loading experience history';

  @override
  String get xpHistoryEmpty => 'No experience history yet';

  @override
  String get xpHistoryEmptyDetail =>
      'The points you earn through your actions on AProp! will appear here.';

  @override
  String get xpHistoryLoadError => 'We couldn’t load your experience history.';

  @override
  String get xpHistoryMoreError => 'We couldn’t load more records.';

  @override
  String get xpHistoryLoadMore => 'Load more records';

  @override
  String get xpHistoryInterestTest => 'Interest test completed';

  @override
  String get xpHistoryAttendance => 'Attendance confirmed';

  @override
  String get xpHistoryRating => 'Activity rated';

  @override
  String get xpHistoryEventCreation => 'Activity published';

  @override
  String get xpHistoryOther => 'Other actions';

  @override
  String xpHistoryPoints(int points) {
    return '+$points XP';
  }

  @override
  String get actExternalBadge => 'External';

  @override
  String get actSourceTalaia => 'Source: Talaia';

  @override
  String get actLegendExternal => 'External · Talaia';

  @override
  String get adminBacklogTitle => 'Unofficial activity review';

  @override
  String get adminSearchHint => 'Title, creator username or email';

  @override
  String get adminSearch => 'Search';

  @override
  String get adminReviewFilter => 'Review status';

  @override
  String get adminPending => 'Pending';

  @override
  String get adminApproved => 'Reviewed';

  @override
  String get adminWithdrawn => 'Withdrawn';

  @override
  String get adminAllStates => 'All statuses';

  @override
  String get adminAlertFilter => 'Content alerts';

  @override
  String get adminAllAlerts => 'With and without alerts';

  @override
  String get adminWithAlerts => 'With alerts';

  @override
  String get adminWithoutAlerts => 'Without alerts';

  @override
  String get adminRefresh => 'Refresh';

  @override
  String get adminBacklogEmpty => 'No activities match these filters.';

  @override
  String get adminScanContinue =>
      'No matches found in the pages checked so far. You can keep loading.';

  @override
  String get adminLoadMore => 'Load more activities';

  @override
  String adminBacklogCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activities awaiting review in total',
      one: '1 activity awaiting review in total',
    );
    return '$_temp0';
  }

  @override
  String adminResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results matching these filters',
      one: '1 result matching these filters',
    );
    return '$_temp0';
  }

  @override
  String get adminViewEvent => 'View activity';

  @override
  String get adminBackToBacklog => 'Back to backlog';

  @override
  String get adminReviewPending => 'Awaiting review';

  @override
  String get adminReviewApproved => 'Reviewed';

  @override
  String get adminReviewWithdrawn => 'Withdrawn';

  @override
  String get adminStateActive => 'Active';

  @override
  String get adminStateCancelled => 'Cancelled';

  @override
  String get adminStateWithdrawn => 'Withdrawn by moderation';

  @override
  String get adminTextAlert => 'Text alert';

  @override
  String get adminImageAlert => 'Image alert';

  @override
  String get adminAlertsUnknown => 'Alert analysis unavailable';

  @override
  String get adminNoAlerts => 'No recorded alerts';

  @override
  String adminReportsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending reports',
      one: '1 pending report',
    );
    return '$_temp0';
  }

  @override
  String get adminCreator => 'Creator';

  @override
  String get adminCreatedAt => 'Published';

  @override
  String get adminSchedule => 'Activity dates';

  @override
  String get adminDescription => 'Description';

  @override
  String get adminLocation => 'Location';

  @override
  String get adminReportsTitle => 'Activity reports';

  @override
  String get adminNoReports =>
      'No reports have been received for this activity.';

  @override
  String get adminReportsStale =>
      'Refresh the details to see reports after this change.';

  @override
  String get adminReportPending => 'Pending';

  @override
  String get adminReportAccepted => 'Accepted';

  @override
  String get adminReportRejected => 'Rejected';

  @override
  String get adminExOfficio => 'Ex officio report';

  @override
  String get adminDeletedReporter => 'Deleted account';

  @override
  String get adminReviewedBy => 'Reviewed by';

  @override
  String get adminOwnEvent =>
      'You cannot approve or withdraw an activity you created.';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminWithdraw => 'Withdraw activity';

  @override
  String get adminWithdrawalTitle => 'Withdraw this activity?';

  @override
  String get adminWithdrawalBody =>
      'The activity will become unavailable. The server will record the reason and notify affected people.';

  @override
  String get adminReason => 'Withdrawal reason';

  @override
  String get adminReasonInvalid =>
      'Enter a reason between 1 and 1000 characters.';

  @override
  String get adminApproveDone => 'Activity approved.';

  @override
  String get adminWithdrawDone => 'Activity withdrawn.';

  @override
  String get adminModerationNotFound => 'The activity is no longer available.';

  @override
  String get adminModerationConflict =>
      'The activity changed or was already withdrawn. Refresh its details before continuing.';

  @override
  String get adminModerationInvalid =>
      'The request is not valid for this activity. Refresh its details and check the data.';

  @override
  String get adminModerationNetwork =>
      'We could not confirm the server response. Refresh before repeating an action.';

  @override
  String get adminAlertsUnavailable =>
      'The server does not yet return the alert data needed for this filter.';

  @override
  String get adminModerationError =>
      'We could not complete the operation. Please try again.';

  @override
  String get adminImageUnavailable => 'Image unavailable';

  @override
  String get adminNoDescription => 'No description';

  @override
  String get adminNoLocation => 'No location provided';

  @override
  String get adminResolution => 'Resolution';

  @override
  String get adminAccountState => 'Account status';

  @override
  String get adminAccountActive => 'Active';

  @override
  String get adminAccountDeactivated => 'Deactivated';

  @override
  String get adminSelfModeration =>
      'You cannot deactivate or reactivate your own account.';

  @override
  String get adminProtectedModerator =>
      'Another moderator cannot be deactivated. Their role must be removed first.';

  @override
  String get adminModerator => 'Moderator';

  @override
  String get adminUserSearchHint => 'Search by username, name or email';

  @override
  String get adminUsersReported => 'With pending reports';

  @override
  String get adminUsersEmpty => 'No users match these filters.';

  @override
  String get adminViewUser => 'View user';

  @override
  String get adminBackToUsers => 'Back to users';

  @override
  String get adminRegisteredAt => 'Registration date';

  @override
  String adminUserEventsCount(int count) {
    return 'Unofficial events: $count';
  }

  @override
  String adminAcceptedReportsCount(int count) {
    return 'Accepted user reports: $count';
  }

  @override
  String get adminDeactivation => 'Account deactivation';

  @override
  String get adminDeactivate => 'Deactivate account';

  @override
  String get adminReactivate => 'Reactivate account';

  @override
  String get adminDeactivateBody =>
      'The account will be deactivated and its unofficial events withdrawn. The server will record the reason and notify affected people.';

  @override
  String get adminReactivateBody =>
      'The account will be reactivated and the server will restore events withdrawn by this deactivation. Continue?';

  @override
  String adminDeactivateDone(int count) {
    return 'Account deactivated. Events withdrawn: $count.';
  }

  @override
  String adminReactivateDone(int count) {
    return 'Account reactivated. Events restored: $count.';
  }

  @override
  String get adminFirebaseSyncPending =>
      'The change was saved, but access could not be synchronized with Firebase. The team needs to check this synchronization.';

  @override
  String get adminUserRelatedStale =>
      'The change is confirmed. Refresh the details to view the updated events and reports.';

  @override
  String get adminUserEvents => 'User’s unofficial events';

  @override
  String get adminUserNoEvents => 'This user has no unofficial events.';

  @override
  String get adminUserReports => 'Reports against the user and their events';

  @override
  String get adminReportAgainstEvent => 'Event report';

  @override
  String get adminReportAgainstUser => 'User report';

  @override
  String get adminUserRelatedLimit =>
      'The details show up to 50 events and 50 reports. More records may exist.';

  @override
  String get adminReporter => 'Reporter';

  @override
  String get adminUserNotFound => 'This user is no longer available.';

  @override
  String get adminUserConflict =>
      'The account state has changed. Refresh the details before continuing.';

  @override
  String get adminUserInvalid =>
      'The request is not valid for this account. Refresh the details and check the information.';

  @override
  String get adminUserReason => 'Reason for deactivation';

  @override
  String get activityWithdrawnBadge => 'Withdrawn';

  @override
  String get activityWithdrawnInfo =>
      'This activity has been withdrawn and is no longer available.';

  @override
  String get activityWithdrawnChat =>
      'Chat is unavailable because the activity has been withdrawn.';

  @override
  String notifMessageWithdrawnFor(String title) {
    return '“$title” has been withdrawn.';
  }

  @override
  String get authAccountDeactivatedTitle => 'Account deactivated';

  @override
  String get authAccountDeactivatedBody =>
      'Your account is deactivated and you cannot access AProp!. If you think this is a mistake, contact the administration team.';

  @override
  String get authClosingSession => 'Signing out…';

  @override
  String get authDeactivatedSignOutFailed =>
      'We could not sign you out. Try again. Access to the app remains blocked.';

  @override
  String get authRetrySignOut => 'Try signing out again';

  @override
  String get authReturnToLogin => 'Back to sign in';

  @override
  String get apiSessionChanged =>
      'The session has changed. Reload the information.';

  @override
  String get adminPriorityAlerts => 'Priority alerts';

  @override
  String get adminPriorityHelp =>
      'Pending events with automated alerts, ordered by the server. Alerts assist review; they never withdraw an activity.';

  @override
  String get adminPendingImages => 'Unscanned images';

  @override
  String get adminPendingImagesHelp =>
      'Scan pending images to detect new alerts. Analysis runs in this browser.';

  @override
  String get adminImageScan => 'Scan image';

  @override
  String get adminImageRescan => 'Rescan image';

  @override
  String get adminImageAnalyzing => 'Analyzing in the browser…';

  @override
  String get adminImageSaving => 'Saving result…';

  @override
  String get adminImageScanSaved => 'Result confirmed by the server.';

  @override
  String get adminImageNotScanned => 'Image not analyzed';

  @override
  String get adminImageNoWarning => 'Image analyzed without an alert';

  @override
  String get adminRevealImage => 'Show image';

  @override
  String get adminHideImage => 'Hide image';

  @override
  String get adminImageHidden => 'Image concealed during review';

  @override
  String get adminImageScanUnavailable =>
      'The image could not be read. Check that it is accessible and try again. No result was saved.';

  @override
  String get adminImageModelUnavailable =>
      'The local model could not load or run. Try again.';

  @override
  String get adminImageScanTimeout =>
      'Analysis timed out. No result was saved.';

  @override
  String get adminImageScanUnsupported =>
      'Analysis requires the web admin with the classifier assets installed.';

  @override
  String get adminImageScanInvalid =>
      'The model returned an invalid result. No result was saved.';

  @override
  String get adminImageScanConflict =>
      'The image or event state changed. Refresh the list before analyzing it again.';

  @override
  String get adminImageSaveError =>
      'Saving could not be confirmed. Refresh to check the result before repeating the analysis.';

  @override
  String get adminAlertsEmpty => 'There are no activities in this queue.';

  @override
  String get adminTextReviewTitle => 'Automated text review';

  @override
  String get adminTextReasonTitle => 'Alert reason';

  @override
  String get adminTextReasonMissing =>
      'The server has not provided the alert reason.';

  @override
  String get adminTextReviewHint =>
      'This is an automated alert. Review the context before moderating the activity.';

  @override
  String get adminTextCheckPending => 'Text analysis pending.';

  @override
  String get adminTextCheckUnknown =>
      'The text analysis status is unavailable.';

  @override
  String get adminTextWarningStale =>
      'There is a text alert, but a current analysis is missing. Refresh the information before assessing its reason.';

  @override
  String get adminTextNoAlert => 'Text analyzed without an alert.';

  @override
  String adminTextRiskScore(String score) {
    return 'Risk score: $score / 1';
  }

  @override
  String adminTextCheckedAt(String date) {
    return 'Analyzed: $date';
  }

  @override
  String get reportUser => 'Report user';

  @override
  String get reportActivity => 'Report activity';

  @override
  String get reportOptions => 'More options';

  @override
  String get reportReason => 'Reason for reporting';

  @override
  String get reportReasonHint =>
      'Explain what happened and why you want to report it.';

  @override
  String get reportExplanation =>
      'Describe the reason so the team can review the report. Sending it does not automatically block the person or remove the activity.';

  @override
  String get reportSubmit => 'Send report';

  @override
  String get reportSending => 'Sending report…';

  @override
  String get reportSubmitted => 'Report submitted for review.';

  @override
  String get reportReasonTooLong =>
      'The reason must not exceed 1000 characters.';

  @override
  String get reportReasonLimit => 'Reason required · maximum 1000 characters';

  @override
  String get reportAlreadyPending =>
      'You already have a report pending review for this content.';

  @override
  String get reportTargetMissing =>
      'This profile or activity is no longer available.';

  @override
  String get reportNotAllowed => 'You cannot report this profile or activity.';

  @override
  String get reportReasonInvalid =>
      'Enter a reason between 1 and 1000 characters.';

  @override
  String get reportSessionExpired =>
      'Your session has changed. Sign in again before sending the report.';

  @override
  String get reportUncertain =>
      'We could not confirm submission. Your reason is preserved; if you send it again, the server will check for an existing pending report.';

  @override
  String get adminReportOwn =>
      'You cannot resolve reports against yourself or events you created.';

  @override
  String get adminReportMissing => 'This report is no longer available.';

  @override
  String get adminReportConflict =>
      'The report has already been resolved or has changed. Refresh before continuing.';

  @override
  String get adminReportStatusFilter => 'Report status';

  @override
  String get adminReportTypeFilter => 'Type';

  @override
  String get adminReportAllTypes => 'All types';

  @override
  String get adminReportEvents => 'Events';

  @override
  String get adminReportsEmpty => 'No reports match these filters.';

  @override
  String adminReportTotal(int count) {
    return 'Total reports: $count';
  }

  @override
  String adminReportNumber(int id) {
    return 'Report #$id';
  }

  @override
  String get adminReportTargetMissing =>
      'The reported content is unavailable or information needed to moderate it is missing.';

  @override
  String get adminReportsMore => 'Load more reports';

  @override
  String get adminBackToReports => 'Back to reports';

  @override
  String get adminReportTarget => 'Reported content';

  @override
  String get adminReportOpenTarget => 'View full details';

  @override
  String get adminReportResolved => 'Resolution confirmed by the server.';

  @override
  String get adminReportAccept => 'Accept report';

  @override
  String get adminReportReject => 'Reject report';

  @override
  String get adminReportRejectBody =>
      'The report will be rejected. This decision will not withdraw the event or deactivate the account.';

  @override
  String get adminReportAcceptUserBody =>
      'Accepting this report will leave this account deactivated and its unofficial events withdrawn.';

  @override
  String get adminReportAcceptEventBody =>
      'Accepting this report will leave this event withdrawn.';

  @override
  String get agendaChooseDay => 'Choose day';

  @override
  String get agendaChangeDay => 'Change day';

  @override
  String get agendaChooseDayHelp => 'Choose the day you plan to go';

  @override
  String agendaChooseDayTooltip(String title) {
    return 'Choose the planned day for $title';
  }
}
