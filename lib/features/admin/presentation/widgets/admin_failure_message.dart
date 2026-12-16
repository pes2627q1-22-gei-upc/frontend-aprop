import '../../../../l10n/app_localizations.dart';
import '../../models/admin_failure.dart';

String adminFailureMessage(AppLocalizations l10n, AdminFailure failure) =>
    switch (failure) {
      AdminFailure.invalidCredentials => l10n.authInvalidCredentials,
      AdminFailure.invalidEmail => l10n.authEmailInvalid,
      AdminFailure.passwordRequired => l10n.authLoginPasswordRequired,
      AdminFailure.network => l10n.authNetworkError,
      AdminFailure.tooManyRequests => l10n.authTooManyRequests,
      AdminFailure.popupBlocked => l10n.authPopupBlocked,
      AdminFailure.sessionExpired => l10n.adminSessionExpired,
      AdminFailure.forbidden => l10n.adminForbiddenBody,
      AdminFailure.unavailable => l10n.adminServiceUnavailable,
      AdminFailure.invalidResponse => l10n.adminInvalidResponse,
      AdminFailure.unexpected => l10n.authUnexpectedError,
    };
