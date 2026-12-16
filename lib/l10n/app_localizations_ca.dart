// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get appTitle => 'AProp!';

  @override
  String get profileTitleFallback => 'Perfil';

  @override
  String get profileFindPeople => 'Cerca persones';

  @override
  String get profilePeopleSearchSoon =>
      'Cerca de persones disponible properament';

  @override
  String get settingsTooltip => 'Configuració';

  @override
  String get profileLoading => 'Carregant el perfil';

  @override
  String get retry => 'Tornar-ho a provar';

  @override
  String get profileTabCompletedPlans => 'Plans fets';

  @override
  String get profileTabCreatedByMe => 'Creats per mi';

  @override
  String get profileCreatedLoading => 'Carregant les activitats creades';

  @override
  String get profileCompletedLoading => 'Carregant els plans fets';

  @override
  String get profileNoCompletedPlans => 'Encara no tens plans fets';

  @override
  String get profileCompletedHistorySoon =>
      'Historial d’assistència disponible properament';

  @override
  String get profileNoCreated => 'Encara no has creat cap activitat';

  @override
  String get profileCompletedHint =>
      'Aquí veuràs les activitats amb assistència confirmada.';

  @override
  String get profileSavedPlansHint =>
      'Pots consultar els plans guardats a l’Agenda.';

  @override
  String get profileCreateHint => 'Pots crear-ne una des d’Inici.';

  @override
  String get profileLoadError =>
      'No hem pogut carregar el perfil. Torna-ho a provar.';

  @override
  String get profileCreatedLoadError =>
      'No hem pogut carregar les activitats creades.';

  @override
  String get profileCompletedLoadError =>
      'No hem pogut carregar els plans fets.';

  @override
  String get publicProfileLoadError => 'No hem pogut carregar el perfil.';

  @override
  String get publicProfileNotFound =>
      'Aquest perfil no existeix o ja no està disponible.';

  @override
  String get publicProfileTabCreated => 'Creats';

  @override
  String get friendAdd => 'Afegeix com a amic';

  @override
  String get friendSending => 'Enviant…';

  @override
  String get friendRequestSent => 'Sol·licitud enviada';

  @override
  String get friendAlready => 'Amiga/Amic';

  @override
  String get friendRejecting => 'Rebutjant…';

  @override
  String get friendRejectError =>
      'No hem pogut rebutjar la sol·licitud. Torna-ho a provar.';

  @override
  String get friendAccepting => 'Acceptant…';

  @override
  String get friendAcceptError =>
      'No hem pogut acceptar la sol·licitud. Torna-ho a provar.';

  @override
  String get friendStatusError =>
      'No hem pogut consultar les sol·licituds. Torna-ho a provar.';

  @override
  String get friendRequestError =>
      'No hem pogut enviar la sol·licitud. Torna-ho a provar.';

  @override
  String get friendRequestBlocked =>
      'No pots enviar una sol·licitud d’amistat a aquesta persona.';

  @override
  String get friendsTitle => 'Amics';

  @override
  String get friendsLoading => 'Carregant els amics';

  @override
  String get friendsLoadError => 'No hem pogut carregar els amics.';

  @override
  String get friendsEmptyOwn => 'Encara no tens amics.';

  @override
  String friendsEmptyOther(String name) {
    return '$name encara no té amics.';
  }

  @override
  String get friendsOpenList => 'Veure els amics';

  @override
  String get publicProfilePlansLoadError => 'No hem pogut carregar els plans.';

  @override
  String publicProfilePlansFriendsOnly(String name) {
    return 'Els plans de $name només els poden veure els seus amics.';
  }

  @override
  String publicProfilePlansHidden(String name) {
    return '$name no comparteix els seus plans.';
  }

  @override
  String publicProfileNoPlans(String name) {
    return '$name encara no té plans fets.';
  }

  @override
  String publicProfileNoCreated(String name) {
    return '$name encara no ha creat cap activitat.';
  }

  @override
  String get profileBiographyTooLong =>
      'La biografia és massa llarga. Prova de fer-la més curta.';

  @override
  String get profileMunicipalityTooLong => 'Escriu com a màxim 80 caràcters.';

  @override
  String get profileNameRequired => 'Escriu el teu nom.';

  @override
  String get profileNameTooLong => 'El nom és massa llarg.';

  @override
  String get profileUsernameInvalid =>
      'Fes servir entre 3 i 30 caràcters (lletres sense accents, números, punt, guionet o guió baix), començant i acabant amb lletra o número i sense punts seguits.';

  @override
  String get profileUsernameTaken =>
      'El nom d’usuari ja està ocupat. Tria’n un altre.';

  @override
  String get profileSaveError =>
      'No hem pogut desar el perfil. Torna-ho a provar.';

  @override
  String get profileAvatarError =>
      'No hem pogut canviar la foto. Torna-ho a provar.';

  @override
  String get profileAvatarInterrupted =>
      'S’ha interromput una selecció de foto. Torna-la a triar.';

  @override
  String get avatarTooBig => 'Tria una foto de menys de 5 MB.';

  @override
  String get avatarNameUnreadable => 'No hem pogut llegir el nom de la foto.';

  @override
  String get avatarWrongFormat => 'Tria una foto JPG, PNG o WebP.';

  @override
  String get editProfileTitle => 'Editar perfil';

  @override
  String get close => 'Tancar';

  @override
  String get fieldName => 'Nom';

  @override
  String get fieldUsername => 'Nom d’usuari';

  @override
  String get fieldBiography => 'Biografia';

  @override
  String get fieldMunicipality => 'Municipi';

  @override
  String get municipalityEditSoon =>
      'L’edició del municipi estarà disponible properament.';

  @override
  String get saving => 'Desant…';

  @override
  String get save => 'Desar';

  @override
  String profileActivityViewLabel(String title) {
    return 'Veure activitat: $title';
  }

  @override
  String profileActivityRatingSuffix(int rating) {
    return 'Valoració: $rating de 5';
  }

  @override
  String get statPlans => 'Plans';

  @override
  String get statFriends => 'Amics';

  @override
  String get statRating => 'Valoració';

  @override
  String get reliabilityNone =>
      'Fiabilitat com a organitzador: sense valoracions';

  @override
  String reliabilityOutOfFive(String value) {
    return 'Fiabilitat com a organitzador: $value sobre 5';
  }

  @override
  String get changing => 'Canviant…';

  @override
  String get changePhoto => 'Canviar foto';

  @override
  String get shareProfile => 'Compartir perfil';

  @override
  String get shareNeedsUsername =>
      'Cal un nom d’usuari per compartir el perfil';

  @override
  String get shareUsername => 'Compartir el nom d’usuari';

  @override
  String photoOf(String name) {
    return 'Foto de $name';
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
  String get xpMaxLevel => 'Has assolit el nivell màxim';

  @override
  String get xpStart => 'El teu recorregut cultural comença aquí';

  @override
  String xpRemainingForLevel(int remaining, String level) {
    return '$remaining XP per a $level';
  }

  @override
  String xpProgressSemantics(int xp) {
    return 'Progrés d’experiència: $xp XP';
  }

  @override
  String xpProgressOfSemantics(int xp, int target) {
    return 'Progrés d’experiència: $xp de $target XP';
  }

  @override
  String get levelStateCurrent => 'nivell actual';

  @override
  String get levelStateReached => 'assolit';

  @override
  String get levelStatePending => 'pendent';

  @override
  String get levelCurious => 'Curiós/a';

  @override
  String get levelExplorer => 'Explorador/a';

  @override
  String get levelAdventurer => 'Aventurer/a';

  @override
  String get levelDiscoverer => 'Descobridor/a';

  @override
  String get levelAmbassador => 'Ambaixador/a';

  @override
  String levelCultural(String label) {
    return '$label cultural';
  }

  @override
  String get comingSoon => 'Disponible properament';

  @override
  String comingSoonTitled(String title) {
    return '$title: disponible properament';
  }

  @override
  String get settingsTitle => 'Configuració';

  @override
  String get goBack => 'Tornar enrere';

  @override
  String get settingsLoading => 'Carregant la configuració';

  @override
  String get settingsSavingChange => 'Desant el canvi…';

  @override
  String get settingsGroupPreferences => 'PREFERÈNCIES';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageNameCa => 'Català';

  @override
  String get languageNameEs => 'Castellano';

  @override
  String get languageNameEn => 'English';

  @override
  String get settingsLanguageSyncError =>
      'L’idioma s’ha canviat, però no l’hem pogut desar al teu compte. Torna-ho a provar.';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeLight => 'Clar';

  @override
  String get themeDark => 'Fosc';

  @override
  String get themeSystem => 'Automàtic';

  @override
  String get settingsGroupPrivacy => 'PRIVACITAT';

  @override
  String get settingsShowMyPlans => 'Mostrar els meus plans';

  @override
  String get settingsShowMyPlansHint => 'Els amics veuen a què t’apuntes';

  @override
  String get settingsPlansShared => 'Compartició amb amics activada';

  @override
  String get settingsPlansPrivate => 'Compartició amb amics desactivada';

  @override
  String get settingsBlockedUsers => 'Usuaris bloquejats';

  @override
  String get settingsGroupNotifications => 'NOTIFICACIONS';

  @override
  String get settingsNotificationsHint =>
      'Tria quins avisos vols rebre. Els avisos que ja has rebut es conserven.';

  @override
  String get settingsNotificationsLoading =>
      'Carregant les preferències d’avisos…';

  @override
  String get settingsNotificationsLoadError =>
      'No hem pogut carregar les preferències d’avisos. Torna-ho a provar.';

  @override
  String get settingsSocial => 'Avisos socials';

  @override
  String get settingsSocialHint =>
      'Sol·licituds d’amistat i activitat dels amics';

  @override
  String get settingsCancellations => 'Cancel·lacions';

  @override
  String get settingsCancellationsHint =>
      'Quan es cancel·la un pla de la teva agenda';

  @override
  String get settingsReminders => 'Recordatoris';

  @override
  String get settingsRemindersHint => 'Avisos dels plans de la teva agenda';

  @override
  String get settingsAdvanceDays => 'Antelació dels recordatoris';

  @override
  String get settingsAdvanceDaysHint =>
      'Quants dies abans d’una activitat vols rebre el recordatori';

  @override
  String settingsAdvanceDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dies',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get settingsAdvanceDaysDecrease => 'Un dia menys';

  @override
  String get settingsAdvanceDaysIncrease => 'Un dia més';

  @override
  String get settingsFriendActivity => 'Activitat dels amics';

  @override
  String get settingsFriendActivityHint => 'Quan un amic s’apunta a un pla';

  @override
  String get settingsRecommendations => 'Recomanacions';

  @override
  String get settingsFriendRequests => 'Sol·licituds d’amistat';

  @override
  String get settingsPersistsAccount =>
      'Els canvis disponibles es desen al teu compte.';

  @override
  String get settingsPersistsSession =>
      'Les preferències es conserven durant aquesta sessió de l’app.';

  @override
  String get settingsGroupAccount => 'COMPTE';

  @override
  String get settingsGoogleCalendar => 'Google Calendar';

  @override
  String get settingsGoogleCalendarHint => 'Exportació disponible properament';

  @override
  String get settingsGoogleCalendarExportTitle =>
      'Vols exportar a Google Calendar?';

  @override
  String get settingsGoogleCalendarExportBody =>
      'S’exportaran els plans pendents de la teva agenda al teu Google Calendar. Si encara no has donat permís, Google te’l demanarà.';

  @override
  String get settingsGoogleCalendarExportConfirm => 'Exportar';

  @override
  String get settingsNotConnected => 'No connectat';

  @override
  String get settingsRetakeInterestTest => 'Tornar a fer el test d’interessos';

  @override
  String get settingsSigningOut => 'Tancant sessió…';

  @override
  String get settingsSignOut => 'Tancar sessió';

  @override
  String get settingsDeleteAccount => 'Eliminar compte';

  @override
  String get settingsDeleteAccountHint => 'Escriu-ho aquí';

  @override
  String get settingsDeletingAccount => 'Eliminant el compte…';

  @override
  String get settingsDeleteAccountTitle => 'Vols eliminar el compte?';

  @override
  String get settingsDeleteAccountBody =>
      'S’esborraran el teu perfil, la foto, els plans, les activitats que has creat, les valoracions, els amics i els avisos, i també el compte per iniciar sessió. No es pot desfer.';

  @override
  String settingsDeleteAccountTypeWord(String word) {
    return 'Per confirmar-ho, escriu $word:';
  }

  @override
  String get settingsDeleteAccountWord => 'ELIMINAR';

  @override
  String get settingsDeleteAccountConfirm => 'Eliminar el compte';

  @override
  String get settingsDeleteAccountError =>
      'No hem pogut eliminar el compte. Torna-ho a provar.';

  @override
  String get settingsLoadError =>
      'No hem pogut carregar la configuració. Torna-ho a provar.';

  @override
  String get settingsSaveError =>
      'No hem pogut desar el canvi. Torna-ho a provar.';

  @override
  String get settingsSignOutError =>
      'No hem pogut tancar la sessió. Torna-ho a provar.';

  @override
  String authGreetingNamed(String name) {
    return 'Hola, $name!';
  }

  @override
  String get authGreeting => 'Hola!';

  @override
  String get authChooseUsernameTitle => 'Tria el teu nom d\'usuari';

  @override
  String authChooseUsernameBody(String greeting) {
    return '$greeting Tria el nom amb què et trobaran a l\'app.';
  }

  @override
  String authUsernameTaken(String username) {
    return 'El nom «$username» ja és d\'una altra persona. Tria\'n un altre.';
  }

  @override
  String get authUsernameLabel => 'Nom d\'usuari';

  @override
  String get authUsernameHelper =>
      'Entre 3 i 30 caràcters: lletres, números, punt, guionet o guió baix.';

  @override
  String get authContinue => 'Continua';

  @override
  String get authNotYourAccount => 'No és el teu compte?';

  @override
  String get authSignOutLink => 'Tanca la sessió';

  @override
  String get authLoginTitle => 'Inicia sessió';

  @override
  String get authLoginSubtitle => 'Troba plans culturals a prop teu.';

  @override
  String get authUsernameOrEmail => 'Nom d\'usuari o correu';

  @override
  String get authPassword => 'Contrasenya';

  @override
  String get authSignIn => 'Entra';

  @override
  String get authNoAccount => 'Encara no tens compte?';

  @override
  String get authCreateAccountLink => 'Crea un compte';

  @override
  String get authRegisterIntro =>
      'Uneix-te a AProp! per apuntar-te a activitats i crear-ne de noves.';

  @override
  String get authFirstName => 'Nom';

  @override
  String get authLastName => 'Cognoms';

  @override
  String get authEmail => 'Correu electrònic';

  @override
  String get authPasswordHelper =>
      'Mínim 8 caràcters, amb majúscula, minúscula, número i caràcter especial.';

  @override
  String get authRepeatPassword => 'Repeteix la contrasenya';

  @override
  String get authCreateAccountButton => 'Crea el compte';

  @override
  String get authHaveAccount => 'Ja tens compte?';

  @override
  String get authVerifyTitle => 'Verifica el teu correu';

  @override
  String get authVerifySentTo => 'T\'hem enviat un enllaç a';

  @override
  String get authVerifyOpenIt =>
      '. Obre\'l per activar el compte i després torna aquí.';

  @override
  String get authAlreadyVerified => 'Ja l\'he verificat';

  @override
  String authResendEmailIn(int seconds) {
    return 'Torna a enviar el correu ($seconds s)';
  }

  @override
  String get authResendEmail => 'Torna a enviar el correu';

  @override
  String get authWrongEmail => 'T\'has equivocat de correu?';

  @override
  String get authUnexpectedError =>
      'No hem pogut completar l\'operació. Torna-ho a provar.';

  @override
  String get authInvalidCredentials =>
      'L\'usuari o la contrasenya no són correctes.';

  @override
  String get authEmailInUse => 'Ja hi ha un compte amb aquest correu.';

  @override
  String get authUsernameInUse =>
      'Aquest nom d\'usuari ja està agafat. Prova\'n un altre.';

  @override
  String get authNetworkError =>
      'No hi ha connexió. Comprova la xarxa i torna-ho a provar.';

  @override
  String get authTooManyRequests =>
      'Massa intents seguits. Espera una mica i torna-ho a provar.';

  @override
  String get authEmailRequired =>
      'De moment només pots entrar amb el correu electrònic.';

  @override
  String get authPopupBlocked =>
      'El navegador ha bloquejat la finestra de Google. Permet les finestres emergents i torna-ho a provar.';

  @override
  String get authEmailRequiredField => 'Introdueix el correu.';

  @override
  String get authEmailInvalid => 'El correu no és vàlid.';

  @override
  String get forgotTitle => 'Recupera la contrasenya';

  @override
  String get forgotLink => 'Has oblidat la contrasenya?';

  @override
  String get forgotIntro =>
      'Escriu el correu del teu compte i t’enviarem un enllaç per triar-ne una de nova.';

  @override
  String get forgotEmailLabel => 'Correu';

  @override
  String get forgotSend => 'Envia l’enllaç';

  @override
  String forgotResendIn(int seconds) {
    return 'Torna a enviar l’enllaç ($seconds s)';
  }

  @override
  String get forgotResend => 'Torna a enviar l’enllaç';

  @override
  String get forgotRemember => 'Ja la recordes?';

  @override
  String get forgotBackToLogin => 'Torna a l’inici de sessió';

  @override
  String get forgotSent =>
      'Si hi ha un compte amb aquest correu, t’hi hem enviat un enllaç per triar una contrasenya nova. Si no el trobes, mira el correu brossa.';

  @override
  String get authUsernameRequired => 'Introdueix un nom d\'usuari.';

  @override
  String get authUsernameRules =>
      'Fes servir entre 3 i 30 caràcters (lletres sense accents, números, punt, guionet o guió baix), començant i acabant amb lletra o número i sense punts seguits.';

  @override
  String get authPasswordRequired => 'Introdueix una contrasenya.';

  @override
  String authPasswordMissingLength(int min) {
    return 'almenys $min caràcters';
  }

  @override
  String get authPasswordMissingUpper => 'una majúscula';

  @override
  String get authPasswordMissingLower => 'una minúscula';

  @override
  String get authPasswordMissingDigit => 'un número';

  @override
  String get authPasswordMissingSpecial => 'un caràcter especial';

  @override
  String authPasswordMustHave(String requirements) {
    return 'Ha de tenir $requirements.';
  }

  @override
  String authListAnd(String list, String last) {
    return '$list i $last';
  }

  @override
  String get authRepeatPasswordRequired => 'Repeteix la contrasenya.';

  @override
  String get authPasswordsDiffer => 'Les contrasenyes no coincideixen.';

  @override
  String get authUsernameOrEmailRequired =>
      'Introdueix el nom d\'usuari o el correu.';

  @override
  String get authFirstNameRequired => 'Introdueix el nom.';

  @override
  String get authLastNameRequired => 'Introdueix els cognoms.';

  @override
  String get authEmailNotVerified =>
      'Encara no consta que hagis verificat el correu. Obre l\'enllaç que t\'hem enviat i torna-ho a provar.';

  @override
  String get authVerificationSent => 'T\'hem tornat a enviar el correu.';

  @override
  String get loading => 'Carregant';

  @override
  String get authOr => 'o';

  @override
  String get authContinueWithGoogle => 'Continua amb Google';

  @override
  String get authShowPassword => 'Mostra la contrasenya';

  @override
  String get authHidePassword => 'Amaga la contrasenya';

  @override
  String get authLoginPasswordRequired => 'Introdueix la contrasenya.';

  @override
  String get assistantTitle => 'Assistent';

  @override
  String assistantAnnouncement(String text) {
    return 'Assistent: $text';
  }

  @override
  String assistantSuggestedQuestion(String text) {
    return 'Pregunta suggerida: $text';
  }

  @override
  String get assistantSearching => 'Cercant recomanacions';

  @override
  String get assistantGoToLast => 'Anar a l’últim missatge';

  @override
  String get assistantWelcome =>
      'Hola! Sóc l’assistent d’AProp!. Digue’m quin tipus d’activitat busques, a quin municipi i per a quines dates, i et proposaré plans culturals.';

  @override
  String get assistantRateError =>
      'No hem pogut desar la valoració. Torna-ho a provar.';

  @override
  String get assistantTooManyMessages => 'Massa missatges, espera un minut';

  @override
  String get assistantReplyError =>
      'No hem pogut obtenir les recomanacions de l’assistent. Torna-ho a provar.';

  @override
  String assistantViewActivity(String title) {
    return 'Veure activitat: $title';
  }

  @override
  String get assistantVoiceStart => 'Dictar consulta';

  @override
  String get assistantVoiceStop => 'Aturar dictat';

  @override
  String get assistantVoiceCancel => 'Cancel·lar dictat';

  @override
  String get assistantVoiceDenied => 'Permís de micròfon denegat';

  @override
  String get assistantVoicePermissionDenied =>
      'Cal permetre l\'accés al micròfon per dictar.';

  @override
  String get assistantVoicePermanentPermissionDenied =>
      'El permís del micròfon està bloquejat. Activa\'l a la configuració de l\'app.';

  @override
  String get assistantVoiceNoMatch => 'No t\'hem entès. Torna-ho a provar.';

  @override
  String get assistantVoiceUnavailable =>
      'No hem pogut iniciar el dictat. Torna-ho a provar.';

  @override
  String get assistantVoiceListening => 'T\'estic escoltant…';

  @override
  String get assistantVoiceRecognized =>
      'Revisa la transcripció abans d\'enviar-la.';

  @override
  String get assistantInputHint => 'Escriu una consulta…';

  @override
  String get assistantSend => 'Enviar';

  @override
  String assistantChipType(String value) {
    return 'Tipus: $value';
  }

  @override
  String assistantChipMunicipality(String value) {
    return 'Municipi: $value';
  }

  @override
  String assistantChipDates(String value) {
    return 'Dates: $value';
  }

  @override
  String get assistantOpenHome => 'Obre Inici';

  @override
  String get assistantOpenAgenda => 'Obre Agenda';

  @override
  String get assistantOpenDiscover => 'Obre Descobreix';

  @override
  String get assistantOpenNotifications => 'Obre Avisos';

  @override
  String get assistantOpenProfile => 'Obre Perfil';

  @override
  String get assistantOpenSettings => 'Obre Configuració';

  @override
  String get assistantOpenInterestTest => 'Obre el test d’interessos';

  @override
  String get assistantHelpful => 'Resposta útil';

  @override
  String get assistantNotHelpful => 'Resposta poc útil';

  @override
  String get selected => 'Seleccionat';

  @override
  String get assistantYou => 'Tu';

  @override
  String monthName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'gener',
      '2': 'febrer',
      '3': 'març',
      '4': 'abril',
      '5': 'maig',
      '6': 'juny',
      '7': 'juliol',
      '8': 'agost',
      '9': 'setembre',
      '10': 'octubre',
      '11': 'novembre',
      '12': 'desembre',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String monthOf(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'de gener',
      '2': 'de febrer',
      '3': 'de març',
      '4': 'd’abril',
      '5': 'de maig',
      '6': 'de juny',
      '7': 'de juliol',
      '8': 'd’agost',
      '9': 'de setembre',
      '10': 'd’octubre',
      '11': 'de novembre',
      '12': 'de desembre',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Dilluns',
      '2': 'Dimarts',
      '3': 'Dimecres',
      '4': 'Dijous',
      '5': 'Divendres',
      '6': 'Dissabte',
      '7': 'Diumenge',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayAbbr(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Dl',
      '2': 'Dt',
      '3': 'Dc',
      '4': 'Dj',
      '5': 'Dv',
      '6': 'Ds',
      '7': 'Dg',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String timeOfDay(String hour, String minute) {
    return '$hour.$minute h';
  }

  @override
  String dateLong(String weekday, int day, String monthOf, int year) {
    return '$weekday $day $monthOf de $year';
  }

  @override
  String dateWithYear(int day, String monthOf, int year) {
    return '$day $monthOf de $year';
  }

  @override
  String dateNoYear(int day, String monthOf) {
    return '$day $monthOf';
  }

  @override
  String monthHeader(String month, int year) {
    return '$month de $year';
  }

  @override
  String monthYear(String month, int year) {
    return '$month $year';
  }

  @override
  String weekdayDay(String weekday, int day, String monthOf) {
    return '$weekday, $day $monthOf';
  }

  @override
  String scheduleJoin(String day, String time) {
    return '$day · $time';
  }

  @override
  String get dateUnknown => 'Data no informada';

  @override
  String get rangeAll => 'Totes les dates';

  @override
  String rangeFromTo(String start, String end) {
    return 'Del $start al $end';
  }

  @override
  String rangeFromDayTo(int startDay, String start, String end) {
    return 'Del $startDay al $end';
  }

  @override
  String get today => 'Avui';

  @override
  String get yesterday => 'Ahir';

  @override
  String get notifCategorySocial => 'Social';

  @override
  String get notifCategoryReminder => 'Recordatori';

  @override
  String get notifCategoryRecommendation => 'Recomanació';

  @override
  String get notifCategoryNotice => 'Avís';

  @override
  String get notifFilterAll => 'Tots';

  @override
  String get notifFilterReminders => 'Recordatoris';

  @override
  String get notifFilterRecommendations => 'Recomanacions';

  @override
  String get notifMessageReminder => 'Tens un recordatori cultural.';

  @override
  String notifMessageReminderFor(String title) {
    return '“$title” comença aviat.';
  }

  @override
  String get notifMessageRecommendation => 'Tens una recomanació cultural.';

  @override
  String notifMessageRecommendationFor(String title) {
    return '“$title” et pot interessar.';
  }

  @override
  String notifMessageSocialAbout(String title) {
    return 'Avís social sobre “$title”.';
  }

  @override
  String notifMessageSocialPerson(String name) {
    return 'Tens un avís social relacionat amb $name.';
  }

  @override
  String get notifMessageSocial => 'Tens un nou avís social.';

  @override
  String get notifMessageOther => 'Tens un nou avís.';

  @override
  String notifMessageCancelledFor(String title) {
    return 'S’ha cancel·lat «$title».';
  }

  @override
  String get notifMessageCancelled =>
      'S’ha cancel·lat una activitat on t’havies apuntat.';

  @override
  String get pushView => 'Veure';

  @override
  String notifMessagePublished(String name, String title) {
    return '$name ha publicat “$title”.';
  }

  @override
  String get notifMessageRateReminderGeneric =>
      'Tens una activitat per valorar.';

  @override
  String notifMessageRateReminder(String title) {
    return 'Com va anar “$title”? Valora-la.';
  }

  @override
  String get notifRateAction => 'Valorar';

  @override
  String notifMessageLevelUp(String level) {
    return 'Has pujat de nivell! Ara ets $level.';
  }

  @override
  String notifMessageEnrolled(String name, String title) {
    return '$name s’ha apuntat a “$title”.';
  }

  @override
  String notifMessageFriendRequest(String name) {
    return '$name t’ha enviat una sol·licitud d’amistat.';
  }

  @override
  String notifMessageFriendAccepted(String name) {
    return '$name ha acceptat la teva sol·licitud d’amistat.';
  }

  @override
  String notifMessageFriendRejected(String name) {
    return '$name ha rebutjat la teva sol·licitud d’amistat.';
  }

  @override
  String notifMessageFriendRemoved(String name) {
    return '$name ha eliminat l’amistat amb tu.';
  }

  @override
  String notifMessageFriendUnenrolled(String name, String title) {
    return '$name s’ha desapuntat de “$title”.';
  }

  @override
  String get notifLoading => 'Carregant els avisos';

  @override
  String get notifEmptyAll => 'Encara no tens cap avís';

  @override
  String get notifEmptySocial => 'Encara no tens avisos socials';

  @override
  String get notifEmptyReminders => 'Encara no has rebut cap recordatori';

  @override
  String get notifEmptyRecommendations => 'Encara no has rebut recomanacions';

  @override
  String get notifEmptyRemindersHint =>
      'Els recordatoris que configuris a l’agenda apareixeran aquí quan arribi l’hora de l’avís.';

  @override
  String get notifEmptySocialHint =>
      'Aquí trobaràs les sol·licituds d’amistat i les novetats dels teus amics.';

  @override
  String get notifEmptyRecommendationsHint =>
      'Aquí trobaràs avisos d’activitats que et poden interessar.';

  @override
  String get notifEmptyAllHint =>
      'Aquí trobaràs els avisos socials, els recordatoris i les recomanacions que rebis.';

  @override
  String get notifSeeAll => 'Veure tots els avisos';

  @override
  String get notifLoadError =>
      'No hem pogut carregar els avisos. Torna-ho a provar.';

  @override
  String get notifMarkReadError =>
      'No hem pogut marcar l’avís com a llegit. Torna-ho a provar.';

  @override
  String get notifMarkAllRead => 'Marca-ho tot com a llegit';

  @override
  String get notifMarkAllReadError =>
      'No hem pogut marcar tots els avisos com a llegits. Torna-ho a provar.';

  @override
  String get notifRespondError =>
      'No hem pogut respondre la sol·licitud. Torna-ho a provar.';

  @override
  String get notifRead => 'Llegit';

  @override
  String get notifUnread => 'Sense llegir';

  @override
  String get notifHintProfileUnavailable =>
      'Marca l’avís com a llegit. El perfil encara no està disponible.';

  @override
  String get notifHintOpenActivity => 'Obre l’activitat';

  @override
  String get notifHintOpenProfile => 'Obre el perfil';

  @override
  String get notifHintMarkRead => 'Marca l’avís com a llegit';

  @override
  String notifReceivedAt(String time) {
    return 'Rebut a les $time';
  }

  @override
  String get notifProfileSoon => 'Perfil disponible properament';

  @override
  String get notifActivityGone => 'L’activitat ja no està disponible.';

  @override
  String get notifActivityLoadError =>
      'No s’ha pogut carregar la informació de l’activitat. Pots provar d’obrir-la.';

  @override
  String get notifSendingResponse => 'Enviant la resposta';

  @override
  String notifAcceptRequestFrom(String name) {
    return 'Acceptar la sol·licitud d’amistat de $name';
  }

  @override
  String notifDeclineRequestFrom(String name) {
    return 'Rebutjar la sol·licitud d’amistat de $name';
  }

  @override
  String notifViewFriendProfile(String name) {
    return 'Veure el perfil de $name';
  }

  @override
  String get notifAccept => 'Acceptar';

  @override
  String get notifDecline => 'Rebutjar';

  @override
  String get notifRequestAccepted => 'Sol·licitud acceptada';

  @override
  String get notifRequestDeclined => 'Sol·licitud rebutjada';

  @override
  String get interestTestTitle => 'Test d’interessos';

  @override
  String get interestTestLoading => 'Carregant el test';

  @override
  String get interestTestEmpty => 'Ara mateix no hi ha activitats per al test.';

  @override
  String get interestTestBack => 'Tornar';

  @override
  String get interestTestDone =>
      'Hem actualitzat els teus interessos. Les recomanacions de «Per a tu» els tindran en compte.';

  @override
  String get interestTestBackToSettings => 'Tornar a la configuració';

  @override
  String get interestTestSaving => 'Desant les respostes';

  @override
  String interestTestProgress(int current, int total) {
    return '$current de $total';
  }

  @override
  String get interestTestProgressSemantics => 'Progrés del test';

  @override
  String get interestTestSwipeHint =>
      'Llisca cap a la dreta si t’interessa i cap a l’esquerra si no.';

  @override
  String get interestTestLike => 'M’interessa';

  @override
  String get interestTestDislike => 'No m’interessa';

  @override
  String get interestTestLoadError =>
      'No hem pogut carregar el test. Torna-ho a provar.';

  @override
  String get interestTestSaveError =>
      'No hem pogut desar les respostes. Torna-ho a provar.';

  @override
  String get interestTestSkip => 'Més tard';

  @override
  String get interestTestContinue => 'Continua';

  @override
  String get interestTestReadMore => 'Llegir més';

  @override
  String get interestTestReadLess => 'Llegir menys';

  @override
  String get interestTestLeaveWithoutSaving => 'Sortir sense desar';

  @override
  String get ratingDeleteTitle => 'Eliminar la valoració?';

  @override
  String get ratingDeleteBody =>
      'La teva valoració s’eliminarà i podràs tornar a valorar l’activitat.';

  @override
  String get cancel => 'Cancel·la';

  @override
  String get delete => 'Elimina';

  @override
  String get ratingEdit => 'Modifica la valoració';

  @override
  String ratingOrganizerRated(String name) {
    return 'Ja has valorat $name';
  }

  @override
  String ratingOrganizerAsk(String name) {
    return 'Com ha anat l’organitzador/a $name?';
  }

  @override
  String get ratingActivityRated => 'Ja has valorat aquesta activitat';

  @override
  String get ratingAsk => 'Com t’ha anat?';

  @override
  String get ratingCancelEdit => 'Cancel·la la modificació';

  @override
  String get ratingEditShort => 'Modifica';

  @override
  String get ratingDelete => 'Elimina la valoració';

  @override
  String ratingScore(int score) {
    return 'Valoració: $score de 5';
  }

  @override
  String ratingStarLabel(int star) {
    String _temp0 = intl.Intl.pluralLogic(
      star,
      locale: localeName,
      other: 'Valora amb $star estrelles',
      one: 'Valora amb $star estrella',
    );
    return '$_temp0';
  }

  @override
  String ratingStarValue(int star) {
    return '$star de 5';
  }

  @override
  String get ratingSaving => 'Desant la valoració';

  @override
  String get ratingSaveError =>
      'No hem pogut desar la valoració. Torna-ho a provar.';

  @override
  String get ratingEditError =>
      'No hem pogut modificar la valoració. Torna-ho a provar.';

  @override
  String get ratingDeleteError =>
      'No hem pogut eliminar la valoració. Torna-ho a provar.';

  @override
  String get ratingGone => 'La valoració ja no existeix.';

  @override
  String get agendaLoading => 'Carregant la teva agenda';

  @override
  String get agendaEmptyDay => 'No tens cap pla per a aquest dia.';

  @override
  String get agendaEmptyAll => 'Encara no t’has apuntat a cap pla.';

  @override
  String get agendaEmptyUpcoming => 'No tens cap pla proper.';

  @override
  String get agendaEmptyHint =>
      'Apunta’t a activitats des d’Inici i les veuràs aquí.';

  @override
  String agendaDayOfTotal(int day, int total) {
    return 'Dia $day de $total';
  }

  @override
  String get actPastEvent => 'Aquesta activitat ja ha passat';

  @override
  String get agendaUpcomingTitle => 'Propers plans';

  @override
  String agendaPastSection(int count) {
    return 'Plans passats ($count)';
  }

  @override
  String get agendaCloseDaySheet => 'Tancar els plans del dia';

  @override
  String get agendaLoadError =>
      'No hem pogut carregar la teva agenda. Torna-ho a provar.';

  @override
  String get attendanceQuestion => 'Com va anar?';

  @override
  String get attendanceHint =>
      'Digues-nos si hi vas anar. Només qui hi va anar pot valorar l’activitat.';

  @override
  String get attendanceYes => 'Sí, hi vaig anar';

  @override
  String get attendanceNo => 'No hi vaig anar';

  @override
  String get attendanceLater => 'Més tard';

  @override
  String get attendanceSaveError =>
      'No hem pogut desar la resposta. Torna-ho a provar.';

  @override
  String attendanceShowMore(int count) {
    return 'Veure’n $count més';
  }

  @override
  String attendancePending(int count) {
    return '$count pendents';
  }

  @override
  String get attendanceShowLess => 'Veure’n menys';

  @override
  String get attendanceCollapse => 'Plegar «Com va anar?»';

  @override
  String get attendanceExpand => 'Desplegar «Com va anar?»';

  @override
  String attendanceThanksYes(String title) {
    return 'Gràcies! Ja pots valorar «$title».';
  }

  @override
  String get attendanceThanksNo => 'D’acord, no t’ho tornarem a preguntar.';

  @override
  String get attendanceNotStarted => 'Aquesta activitat encara no ha començat.';

  @override
  String get attendanceNotEnrolled => 'Ja no hi estàs apuntat.';

  @override
  String agendaPublishedBy(String name) {
    return 'Publicat per $name';
  }

  @override
  String get agendaSourceOfficial => 'Font: Agenda Cultural · Generalitat';

  @override
  String get agendaPreviousMonth => 'Mes anterior';

  @override
  String get agendaNextMonth => 'Mes següent';

  @override
  String get agendaDayToday => 'avui';

  @override
  String get agendaDayWithPlans => 'amb plans';

  @override
  String get agendaDayWithoutPlans => 'sense plans';

  @override
  String get actCloseFilter => 'Tancar el filtre';

  @override
  String get actUpdating => 'Actualitzant les activitats';

  @override
  String get actNoneAvailable => 'No hi ha activitats disponibles.';

  @override
  String get actLoadingZone => 'Carregant les activitats de la zona';

  @override
  String get actFilterDates => 'Dates';

  @override
  String get actFilterCategories => 'Categories';

  @override
  String get actFilterMunicipalities => 'Municipis';

  @override
  String get actClearAllFilters => 'Netejar tots els filtres';

  @override
  String get actCreate => 'Crear activitat';

  @override
  String get actDetailsTitle => 'Activitat';

  @override
  String get actEdit => 'Edita l’activitat';

  @override
  String get activityCancel => 'Cancel·lar l’activitat';

  @override
  String get activityCancelling => 'Cancel·lant…';

  @override
  String get activityCancelTitle => 'Vols cancel·lar l’activitat?';

  @override
  String activityCancelBody(String title) {
    return 'Avisarem les persones apuntades a «$title» i ja no s’hi podrà apuntar ningú. No es pot desfer.';
  }

  @override
  String get activityCancelKeep => 'Tornar';

  @override
  String get activityCancelConfirm => 'Cancel·la-la';

  @override
  String get activityCancelledBadge => 'Cancel·lada';

  @override
  String get activityCancelDone =>
      'Has cancel·lat l’activitat. Hem avisat les persones apuntades.';

  @override
  String get activityCancelFinished =>
      'L’activitat ja ha començat o ha acabat: no es pot cancel·lar.';

  @override
  String get activityCancelNotAllowed =>
      'Només qui ha creat l’activitat la pot cancel·lar.';

  @override
  String get activityCancelError =>
      'No hem pogut cancel·lar l’activitat. Torna-ho a provar.';

  @override
  String get actNotFound => 'No hem trobat aquesta activitat.';

  @override
  String get actAbout => 'Sobre l’activitat';

  @override
  String get actNoDescription => 'Encara no hi ha una descripció disponible.';

  @override
  String get actPracticalInfo => 'Informació pràctica';

  @override
  String get actOriginalLinkSoon => 'Enllaç original disponible properament';

  @override
  String get actOriginalLink => 'Consultar informació original';

  @override
  String get actChatNeedsEnrollment =>
      'Apunta’t a l’activitat per poder parlar al xat.';

  @override
  String get actChat => 'Xat de l’activitat';

  @override
  String get actChatHint =>
      'Parla amb les persones que també s’hi han apuntat.';

  @override
  String get chatEmpty =>
      'Encara no hi ha missatges. Saluda les persones que hi aniran!';

  @override
  String get chatLoadError =>
      'No hem pogut carregar els missatges. Torna-ho a provar.';

  @override
  String get chatNotEnrolled =>
      'Només les persones apuntades a l’activitat poden fer servir el xat.';

  @override
  String get chatOlder => 'Veure missatges anteriors';

  @override
  String get chatInputHint => 'Escriu un missatge';

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatSendError =>
      'No s’ha pogut enviar el missatge. Torna-ho a provar.';

  @override
  String get chatMessageTooLong =>
      'El missatge és massa llarg. Fes-lo més curt.';

  @override
  String get chatBackToActivity => 'Tornar a la fitxa';

  @override
  String get chatYou => 'Tu';

  @override
  String get actPublishedBy => 'Publicat per';

  @override
  String get actReliabilityNone =>
      'Fiabilitat de l’organitzador: sense valoracions';

  @override
  String actReliabilityOutOfFive(String value) {
    return 'Fiabilitat de l’organitzador: $value sobre 5';
  }

  @override
  String actReliabilityChip(String value) {
    return 'Fiabilitat $value';
  }

  @override
  String get actViewProfile => 'Veure perfil';

  @override
  String get actSearchTitle => 'Cerca';

  @override
  String get actSearchHint => 'Cerca activitats…';

  @override
  String get actSearchLabel => 'Cerca activitats';

  @override
  String get actClearSearch => 'Esborrar la cerca';

  @override
  String get actSegActivities => 'Activitats';

  @override
  String get actSegPeople => 'Persones';

  @override
  String get actSearchPromptTitle => 'Quina activitat busques?';

  @override
  String get actSearchPromptBody =>
      'Escriu el nom d’una activitat o un municipi.';

  @override
  String get actSearching => 'Cercant activitats';

  @override
  String actFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activitats trobades',
      one: '1 activitat trobada',
    );
    return '$_temp0';
  }

  @override
  String get actNoResultsTitle => 'No hem trobat activitats';

  @override
  String get actNoResultsBody => 'Prova amb altres paraules.';

  @override
  String get actMapLabel => 'Mapa d’activitats';

  @override
  String get actLegend => 'Llegenda';

  @override
  String get actLegendOfficial => 'Activitat de l’Agenda Cultural';

  @override
  String get actLegendCommunity => 'Publicada per un usuari';

  @override
  String get actLegendFriend => 'Publicada per una amistat';

  @override
  String get actLegendCluster =>
      'Diverses activitats a prop: toca per veure-les';

  @override
  String actWithoutLocation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activitats no tenen ubicació i no surten al mapa.',
      one: '1 activitat no té ubicació i no surt al mapa.',
    );
    return '$_temp0';
  }

  @override
  String get mapMyLocation => 'La meva ubicació';

  @override
  String get mapYouAreHere => 'On ets tu';

  @override
  String get mapLocateError => 'No hem pogut trobar on ets. Torna-ho a provar.';

  @override
  String get mapLocateDenied =>
      'Per veure on ets, cal que permetis que AProp! faci servir la teva ubicació.';

  @override
  String get mapLocateDeniedForever =>
      'Has denegat l’accés a la ubicació. Pots activar-lo a la configuració.';

  @override
  String get mapLocateSettings => 'Configuració';

  @override
  String get mapLocateBrowserDenied =>
      'El navegador no deixa veure on ets. Pots permetre-ho des de la icona del costat de l’adreça.';

  @override
  String get mapLocationDisabled =>
      'La ubicació del dispositiu està desactivada.';

  @override
  String get mapLocationEnable => 'Activar';

  @override
  String actInThisPlace(int count) {
    return '$count activitats en aquest lloc';
  }

  @override
  String actPublishedByName(String name) {
    return 'Publicat per $name';
  }

  @override
  String get actViewActivity => 'Veure activitat';

  @override
  String get actFriendBadge => 'Amistat';

  @override
  String get actCategoriesTitle => 'Categories';

  @override
  String get actCategoriesSubtitle => 'Pots triar més d’una categoria';

  @override
  String get categoriesAll => 'Totes les categories';

  @override
  String categoriesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories seleccionades',
      one: '1 categoria seleccionada',
    );
    return '$_temp0';
  }

  @override
  String get actCategoriesLoading => 'Carregant categories';

  @override
  String get actCategoriesEmpty =>
      'No hi ha categories disponibles. Pots consultar totes les activitats.';

  @override
  String get actCategoriesSearch => 'Cerca una categoria';

  @override
  String get actCategoriesNoMatch => 'Cap categoria coincideix amb la cerca.';

  @override
  String get actMunicipalitiesTitle => 'Municipis';

  @override
  String get actMunicipalitiesSubtitle =>
      'Primer, els que tenen més activitats a la zona del mapa. Pots triar-ne més d’un.';

  @override
  String get actMunicipalitiesSearch => 'Cerca un municipi';

  @override
  String get actMunicipalitiesEmpty =>
      'No hi ha municipis a la zona del mapa. Mou-lo o allunya’l per veure’n més.';

  @override
  String get actMunicipalitiesNoMatch =>
      'Cap municipi coincideix amb la cerca.';

  @override
  String actMunicipalitiesShowMore(int count) {
    return 'Mostra\'n $count més';
  }

  @override
  String actMunicipalityActivityCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activitats',
      one: '1 activitat',
      zero: 'cap activitat',
    );
    return '$_temp0';
  }

  @override
  String get municipalitiesAll => 'Tots els municipis';

  @override
  String municipalitiesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count municipis seleccionats',
      one: '1 municipi seleccionat',
    );
    return '$_temp0';
  }

  @override
  String get actDatesTitle => 'Dates';

  @override
  String get actDatesSubtitle => 'Tria un dia o un interval';

  @override
  String get actPresetToday => 'Avui';

  @override
  String get actPresetTomorrow => 'Demà';

  @override
  String get actPresetWeekend => 'Aquest cap de setmana';

  @override
  String get actDayToday => 'avui';

  @override
  String get actClearFilters => 'Netejar filtres';

  @override
  String get actNoMatchLoaded =>
      'Cap coincidència entre les activitats carregades';

  @override
  String get actNoMatchFilters => 'No hi ha activitats amb aquests filtres';

  @override
  String get actTryOther => 'Prova unes altres dates o categories.';

  @override
  String get actNoMatchZone =>
      'No hi ha activitats amb aquests filtres en aquesta zona.';

  @override
  String actUncategorised(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count activitats sense categoria informada no s’inclouen en aquest filtre.',
      one:
          '1 activitat sense categoria informada no s’inclou en aquest filtre.',
    );
    return '$_temp0';
  }

  @override
  String get actClear => 'Netejar';

  @override
  String get actApply => 'Aplicar';

  @override
  String actLoadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activitats carregades',
      one: '1 activitat carregada',
    );
    return '$_temp0';
  }

  @override
  String get actLoadingMore => 'Carregant més activitats';

  @override
  String get actLoadMore => 'Carregar més activitats';

  @override
  String get enrollLeaving => 'Desapuntant…';

  @override
  String get enrollLeave => 'Desapunta’m';

  @override
  String get enrollSigningUp => 'Apuntant…';

  @override
  String get enrollLoading => 'Carregant…';

  @override
  String get enrollSignUp => 'M’hi apunto';

  @override
  String get enrollLeavingSemantics => 'Desapuntant-te de l’activitat';

  @override
  String get enrollSigningUpSemantics => 'Apuntant-te a l’activitat';

  @override
  String get enrollCheckingSemantics => 'Consultant els teus plans';

  @override
  String enrollLeaveTooltip(String title) {
    return 'Desapuntar-me de $title';
  }

  @override
  String get enrollRecheckTooltip => 'Tornar a consultar els teus plans';

  @override
  String enrollSignUpTooltip(String title) {
    return 'Apuntar-me a $title';
  }

  @override
  String get enrollHelperEnrolled => 'Aquest pla ja és a la teva agenda.';

  @override
  String get enrollHelperNot => 'Afegeix aquest pla a la teva agenda.';

  @override
  String enrollLeftSnack(String title) {
    return 'T’has desapuntat de «$title».';
  }

  @override
  String get enrollUndo => 'Desfer';

  @override
  String get enrollBadge => 'Apuntat';

  @override
  String get enrollLoadError =>
      'No hem pogut consultar els teus plans. Torna-ho a provar.';

  @override
  String get enrollSignUpError =>
      'No t’hi hem pogut apuntar. Torna-ho a provar.';

  @override
  String get enrollLeaveError =>
      'No t’hem pogut desapuntar. Torna-ho a provar.';

  @override
  String get pickerMapLabel => 'Mapa per marcar el lloc de l’activitat';

  @override
  String get pickerTapToAdjust => 'Toca per ajustar el punt';

  @override
  String get startSheetTitle => 'Data i hora d’inici';

  @override
  String get startSheetError => 'L’inici ha de ser posterior a ara.';

  @override
  String get endSheetTitle => 'Data i hora de fi';

  @override
  String get endSheetError => 'La fi ha de ser posterior a l’inici.';

  @override
  String get wheelDay => 'Dia';

  @override
  String get wheelMonth => 'Mes';

  @override
  String get wheelYear => 'Any';

  @override
  String get wheelTime => 'Hora';

  @override
  String get done => 'Fet';

  @override
  String get priceFree => 'Gratuït';

  @override
  String get actLoadCategoriesError => 'No hem pogut carregar les categories.';

  @override
  String get actLoadError =>
      'No hem pogut carregar les activitats. Torna-ho a provar.';

  @override
  String get actLoadMoreError =>
      'No hem pogut carregar més activitats. Torna-ho a provar.';

  @override
  String get actLoadZoneError =>
      'No hem pogut carregar les activitats d’aquesta zona. Torna-ho a provar.';

  @override
  String get actLoadDetailError =>
      'No hem pogut carregar l’activitat. Torna-ho a provar.';

  @override
  String get actSearchError =>
      'No hem pogut cercar les activitats. Torna-ho a provar.';

  @override
  String get discoverSearchField => 'Cerca activitats o persones';

  @override
  String get discoverLoading => 'Carregant propostes';

  @override
  String get discoverEmptyTitle => 'Encara no hi ha propostes';

  @override
  String get discoverEmptyBody =>
      'Pots cercar activitats o tornar-ho a provar més tard.';

  @override
  String get discoverForYou => 'Per a tu';

  @override
  String get discoverByInterests => 'Segons els teus interessos';

  @override
  String get discoverStarter => 'Una selecció per començar';

  @override
  String get discoverNoRecommendations => 'No hi ha recomanacions disponibles.';

  @override
  String get discoverRecommendationsAfterTest =>
      'Les recomanacions estaran disponibles quan hagis completat el test d’interessos.';

  @override
  String get discoverRecommendationsError =>
      'No hem pogut carregar les recomanacions.';

  @override
  String get discoverFeatured => 'Destacats';

  @override
  String get discoverNoFeatured => 'No hi ha activitats destacades.';

  @override
  String get discoverFeaturedError =>
      'No hem pogut carregar les activitats destacades.';

  @override
  String get discoverGetToKnowYou => 'Coneguem els teus gustos';

  @override
  String get discoverLoadError =>
      'No hem pogut carregar les propostes. Torna-ho a provar.';

  @override
  String get createLocationEmpty =>
      'Escriu el municipi o toca el mapa per marcar el lloc.';

  @override
  String get createLocationApproximate =>
      'Marcador al centre del municipi: toca el lloc exacte.';

  @override
  String get createLocationMarked =>
      'Lloc marcat. Pots tornar a tocar el mapa per canviar-lo.';

  @override
  String get createTitleEdit => 'Edita l’activitat';

  @override
  String get createTitleNew => 'Crea una activitat';

  @override
  String get createFieldTitle => 'Títol';

  @override
  String get createFieldDescription => 'Descripció';

  @override
  String get createFieldCategory => 'Categoria';

  @override
  String get createCategoriesLoading => 'Carregant les categories';

  @override
  String get createFieldStart => 'Data i hora d’inici';

  @override
  String get createPickStart => 'Tria la data i l’hora';

  @override
  String get createFieldEnd => 'Data i hora de fi (opcional)';

  @override
  String get createRemoveEnd => 'Treu la data de fi';

  @override
  String get createPickStartFirst => 'Tria primer l’inici';

  @override
  String get createNoEnd => 'Sense data de fi';

  @override
  String get createFieldMunicipality => 'Municipi (opcional)';

  @override
  String get createFieldDirections => 'Indicacions (opcional)';

  @override
  String get createDirectionsHint => 'Per exemple: entrada pel pati, 2n pis';

  @override
  String get createFieldPrice => 'Preu (opcional)';

  @override
  String get createPriceHelperUnknown =>
      'Si el deixes buit, no es canvia. Escriu 0 si és gratuïta.';

  @override
  String get createPriceHelper => 'Deixa-ho buit si és gratuïta.';

  @override
  String get createPublishing => 'Publicant';

  @override
  String get createSaveChanges => 'Desa els canvis';

  @override
  String get createPublish => 'Publica';

  @override
  String get createCoverSemantics => 'Imatge de portada. Canvia la imatge';

  @override
  String get createChangeImage => 'Canvia la imatge';

  @override
  String get createCoverTitle => 'Imatge de portada';

  @override
  String get createUploadSoonTooltip =>
      'Pujar fotos estarà disponible properament';

  @override
  String get createUploadSoon => 'Puja una foto (properament)';

  @override
  String get createOrPickOurs => 'O tria una de les nostres';

  @override
  String get createUploadPhoto => 'Puja una foto';

  @override
  String get createCoverTooBig => 'La foto és massa gran: com a màxim, 5 MB.';

  @override
  String get createCoverWrongFormat => 'Tria una foto JPG, PNG o WebP.';

  @override
  String get createCoverUploadError =>
      'S’ha desat l’activitat, però no s’ha pogut pujar la portada. Torna-ho a provar editant-la.';

  @override
  String createImageOption(int number) {
    return 'Imatge $number';
  }

  @override
  String get createPublishError =>
      'No hem pogut publicar l’activitat. Torna-ho a provar.';

  @override
  String get createUpdateError =>
      'No hem pogut desar els canvis. Torna-ho a provar.';

  @override
  String get createCategoryRequired => 'Tria una categoria.';

  @override
  String get createPriceInvalid =>
      'Introdueix un preu vàlid, per exemple 12,50.';

  @override
  String get createTitleRequired => 'Introdueix el títol.';

  @override
  String createMaxChars(int max) {
    return 'Màxim $max caràcters.';
  }

  @override
  String get createDescriptionRequired => 'Introdueix una descripció.';

  @override
  String get createStartRequired => 'Tria la data i l’hora d’inici.';

  @override
  String get navHome => 'Inici';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navDiscover => 'Descobreix';

  @override
  String get navMap => 'Mapa';

  @override
  String get navNotifications => 'Avisos';

  @override
  String get navProfile => 'Perfil';

  @override
  String get shareDialogBody => 'Comparteix el teu nom d’usuari d’AProp!';

  @override
  String get shareCancel => 'Cancel·lar';

  @override
  String get shareCopied => 'Nom d’usuari copiat';

  @override
  String get shareCopyError => 'No hem pogut copiar el nom d’usuari.';

  @override
  String get shareCopying => 'Copiant…';

  @override
  String get shareCopy => 'Copiar nom d’usuari';

  @override
  String get assistantOpenTooltip => 'Obrir l’assistent';

  @override
  String get apiTimeout =>
      'El servidor està despertant o triga massa a respondre. Torna-ho a provar.';

  @override
  String get apiNetwork => 'No s’ha pogut connectar amb el servidor.';

  @override
  String get createFieldCategories => 'Categories';

  @override
  String createCategoriesHint(int max) {
    return 'Tria’n fins a $max. La primera és la que es veu a les targetes.';
  }

  @override
  String createCategoriesMax(int max) {
    return 'Pots triar fins a $max categories.';
  }

  @override
  String get createScheduleNoteLabel => 'Més sobre l’horari (opcional)';

  @override
  String get createScheduleNoteHint =>
      'Per exemple: durada aproximada d’1 hora';

  @override
  String get createScheduleNoteHelper =>
      'L’hora d’inici i de fi ja s’hi afegeix sola.';

  @override
  String get createModality => 'Modalitat';

  @override
  String get createModalityBoth => 'Les dues';

  @override
  String get createOnlineUrlLabel => 'Enllaç per connectar-s’hi (opcional)';

  @override
  String get createOnlineUrlInvalid =>
      'Introdueix un enllaç que comenci per https://.';

  @override
  String get createPermanentHint => 'Per exemple, una exposició fixa.';

  @override
  String get actPermanent => 'Activitat permanent';

  @override
  String get modalityInPerson => 'Presencial';

  @override
  String get modalityOnline => 'En línia';

  @override
  String get modalityMixed => 'Presencial i en línia';

  @override
  String actUntil(String date) {
    return 'Fins al $date';
  }

  @override
  String get actLinks => 'Enllaços';

  @override
  String get actLinkJoin => 'Enllaç per connectar-s’hi';

  @override
  String get actLinkWebsite => 'Web de l’activitat';

  @override
  String get actLinkAccess => 'Informació d’accés';

  @override
  String actLinkCopy(String name) {
    return 'Copia l’enllaç: $name';
  }

  @override
  String get actLinkCopied => 'Enllaç copiat.';

  @override
  String get actLinkOpenError => 'No s’ha pogut obrir l’enllaç.';

  @override
  String actMoreCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories més',
      one: '1 categoria més',
    );
    return '$_temp0';
  }

  @override
  String get userSearchHint => 'Nom o nom d’usuari';

  @override
  String get userSearchLabel => 'Cerca persones';

  @override
  String get userSearchPromptTitle => 'A qui vols trobar?';

  @override
  String get userSearchPromptBody => 'Escriu un nom o un nom d’usuari.';

  @override
  String get userSearchSearching => 'Cercant persones';

  @override
  String get userSearchError =>
      'No hem pogut cercar persones. Torna-ho a provar.';

  @override
  String get userSearchNoResultsTitle => 'No hem trobat cap persona';

  @override
  String get userSearchNoResultsBody => 'Prova un altre nom o nom d’usuari.';

  @override
  String userSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persones trobades',
      one: '1 persona trobada',
    );
    return '$_temp0';
  }

  @override
  String userSearchLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persones carregades',
      one: '1 persona carregada',
    );
    return '$_temp0';
  }

  @override
  String get userSearchLoadMore => 'Carregar més persones';

  @override
  String get userSearchMoreError =>
      'No hem pogut carregar més persones. Torna-ho a provar.';

  @override
  String userSearchTooLong(int limit) {
    return 'La cerca pot tenir com a màxim $limit caràcters.';
  }

  @override
  String get friendRemove => 'Eliminar amistat';

  @override
  String get friendRemoveTitle => 'Eliminar aquesta amistat?';

  @override
  String friendRemoveMessage(String name) {
    return 'Vols eliminar l’amistat amb $name?';
  }

  @override
  String friendRemoveSuccess(String name) {
    return 'Has eliminat l’amistat amb $name.';
  }

  @override
  String get friendRemoveError =>
      'No hem pogut eliminar l’amistat. Torna-ho a provar.';

  @override
  String get friendRemoving => 'Eliminant l’amistat';

  @override
  String friendRemoveFrom(String name) {
    return 'Eliminar l’amistat amb $name';
  }

  @override
  String get friendOptions => 'Opcions d’amistat';

  @override
  String get languagePickerTitle => 'Tria el teu idioma';

  @override
  String get languagePickerSubtitle =>
      'Pots canviar-lo quan vulguis des de la configuració.';

  @override
  String get languagePickerContinue => 'Continua';

  @override
  String get languagePickerSelectedSemantics => 'Idioma seleccionat';

  @override
  String get blockedLoading => 'Carregant usuaris bloquejats';

  @override
  String get blockedLoadError =>
      'No hem pogut carregar els usuaris bloquejats. Torna-ho a provar.';

  @override
  String get blockedEmptyTitle => 'No tens usuaris bloquejats';

  @override
  String get blockedEmptyMessage =>
      'Els usuaris que bloquegis apareixeran aquí.';

  @override
  String get userBlock => 'Bloquejar';

  @override
  String get userUnblock => 'Desbloquejar';

  @override
  String get userBlocking => 'Bloquejant l’usuari';

  @override
  String get userUnblocking => 'Desbloquejant l’usuari';

  @override
  String userBlockTitle(String name) {
    return 'Bloquejar $name?';
  }

  @override
  String userUnblockTitle(String name) {
    return 'Desbloquejar $name?';
  }

  @override
  String get userBlockMessage =>
      'No us podreu enviar sol·licituds d’amistat. Si ja sou amics, l’amistat s’eliminarà.';

  @override
  String get userUnblockMessage =>
      'Desbloquejar no recupera l’amistat anterior.';

  @override
  String get userBlockError =>
      'No hem pogut bloquejar l’usuari. Torna-ho a provar.';

  @override
  String get userUnblockError =>
      'No hem pogut desbloquejar l’usuari. Torna-ho a provar.';

  @override
  String userBlockSuccess(String name) {
    return 'Has bloquejat $name.';
  }

  @override
  String userUnblockSuccess(String name) {
    return 'Has desbloquejat $name.';
  }

  @override
  String userUnblockFrom(String name) {
    return 'Desbloquejar $name';
  }

  @override
  String get userBlockedState => 'Has bloquejat aquest usuari.';

  @override
  String get agendaExportGoogleCalendar => 'Exportar a Google Calendar';

  @override
  String get agendaExportingGoogleCalendar => 'Exportant a Google Calendar…';

  @override
  String get googleCalendarExportEmpty =>
      'No tens cap pla pendent d’exportar a Google Calendar.';

  @override
  String googleCalendarExportAllSkipped(int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other:
          'Tots els plans ja s’havien exportat a Google Calendar ($skipped omesos).',
      one: 'El pla ja s’havia exportat a Google Calendar (1 omès).',
    );
    return '$_temp0';
  }

  @override
  String googleCalendarExportSuccess(int exported) {
    String _temp0 = intl.Intl.pluralLogic(
      exported,
      locale: localeName,
      other: 'S’han exportat $exported plans a Google Calendar.',
      one: 'S’ha exportat 1 pla a Google Calendar.',
    );
    return '$_temp0';
  }

  @override
  String googleCalendarExportSkippedCount(int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped omesos',
      one: '1 omès',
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
      other: 'S’han exportat $exported plans a Google Calendar ($skippedText).',
      one: 'S’ha exportat 1 pla a Google Calendar ($skippedText).',
    );
    return '$_temp0';
  }

  @override
  String get googleCalendarExportCancelled =>
      'S’ha cancel·lat l’exportació a Google Calendar.';

  @override
  String get googleCalendarExportInvalidRequest =>
      'El permís de Google Calendar no és vàlid. Torna-ho a provar.';

  @override
  String get googleCalendarExportUnauthorized =>
      'Cal tornar a donar permís a Google Calendar.';

  @override
  String get googleCalendarExportSessionExpired =>
      'La sessió ha caducat. Torna a iniciar sessió.';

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
          'No s’han pogut exportar $failed plans a Google Calendar. Exportats: $exported. Omesos: $skipped.',
      one:
          'No s’ha pogut exportar 1 pla a Google Calendar. Exportats: $exported. Omesos: $skipped.',
    );
    return '$_temp0';
  }

  @override
  String get googleCalendarExportGoogleUnavailable =>
      'Google Calendar no està disponible ara mateix. La teva agenda d’AProp! continua funcionant amb normalitat.';

  @override
  String get googleCalendarExportNetworkError =>
      'No s’ha pogut connectar per exportar a Google Calendar. Torna-ho a provar.';

  @override
  String get googleCalendarExportAuthError =>
      'No hem pogut obtenir el permís de Google Calendar. Torna-ho a provar.';

  @override
  String get googleCalendarExportUnavailable =>
      'L’exportació a Google Calendar no està configurada en aquesta plataforma.';

  @override
  String get googleCalendarExportUnexpectedError =>
      'No hem pogut exportar els plans a Google Calendar. Torna-ho a provar.';

  @override
  String get settingsGoogleCalendarAutoSync => 'Sincronització automàtica';

  @override
  String get settingsGoogleCalendarAutoSyncHint =>
      'Afegeix i treu els plans a Google Calendar automàticament en apuntar-t’hi o desapuntar-te’n.';

  @override
  String get settingsGoogleCalendarAutoSyncActive => 'Activa';

  @override
  String get settingsGoogleCalendarAutoSyncInactive => 'Desactivada';

  @override
  String get googleCalendarAutoSyncActive =>
      'Sincronització automàtica amb Google Calendar activa';

  @override
  String get googleCalendarAutoSyncDisabled =>
      'S’ha desactivat la sincronització automàtica amb Google Calendar.';

  @override
  String get googleCalendarAutoSyncNeedsAuth =>
      'Torna a autoritzar Google Calendar per continuar sincronitzant automàticament.';

  @override
  String get settingsGoogleCalendarReauthorize => 'Tornar a autoritzar';

  @override
  String get profileDecorate => 'Decora';

  @override
  String get profileBadgeSheetTitle => 'Decora el teu perfil';

  @override
  String get profileBadgeSheetHint =>
      'Tria el distintiu, el marc i el títol que es veuen al teu perfil. Cada nivell en desbloqueja un de nou.';

  @override
  String get profileBadgeAutomatic => 'El del meu nivell';

  @override
  String get profileBadgeAutomaticHint => 'Canvia sol quan puges de nivell';

  @override
  String get frameGreen => 'Marc verd';

  @override
  String get frameRed => 'Marc vermell';

  @override
  String get frameBlue => 'Marc blau';

  @override
  String get framePurple => 'Marc lila';

  @override
  String get frameGold => 'Marc daurat';

  @override
  String badgeLockedAt(String level) {
    return 'S\'aconsegueix en ser $level';
  }

  @override
  String get profileCulturalPath => 'El teu camí cultural';

  @override
  String get profileYouAreHere => 'Ets aquí';

  @override
  String profileLevelNumbered(String number, String name) {
    return 'Nivell $number · $name';
  }

  @override
  String profileRewardShort(String frame) {
    return 'Recompensa: $frame';
  }

  @override
  String get profileBadgeSaveError =>
      'No s\'ha pogut canviar el distintiu. Torna-ho a provar.';

  @override
  String get profileBadgeLocked =>
      'Encara no has desbloquejat aquest distintiu.';

  @override
  String get settingsRatingReminders => 'Recordatoris per valorar';

  @override
  String get settingsRatingRemindersHint =>
      'Després d\'anar a una activitat, et recordem que la valoris';

  @override
  String dateWeekdayNoYear(String weekday, int day, String monthOf) {
    return '$weekday $day $monthOf';
  }

  @override
  String get adminTitle => 'AProp! · Administració';

  @override
  String get adminLoginBody => 'Entra amb el teu compte de moderador.';

  @override
  String get adminRestrictedNote =>
      'Accés restringit a moderadors autoritzats. Iniciar sessió no concedeix permisos d’administració.';

  @override
  String get adminCheckingTitle => 'Comprovant l’accés';

  @override
  String get adminCheckingBody =>
      'Estem comprovant els permisos amb el servidor.';

  @override
  String get adminForbiddenTitle => '403 · Accés denegat';

  @override
  String get adminForbiddenBody =>
      'Aquest compte no té accés al panell d’administració. Contacta amb l’equip si necessites permisos o entra amb un altre compte.';

  @override
  String get adminAccessErrorTitle => 'No hem pogut verificar l’accés';

  @override
  String get adminSessionExpired =>
      'La sessió no és vàlida o el compte no està registrat al servidor. Tanca la sessió i torna a entrar amb un compte de moderador.';

  @override
  String get adminServiceUnavailable =>
      'El servei d’administració encara no està disponible en aquest servidor. Torna-ho a provar més endavant.';

  @override
  String get adminInvalidResponse =>
      'El servidor no ha retornat una autorització vàlida. No s’ha obert el panell.';

  @override
  String get adminSetupErrorTitle => 'No s’ha pogut iniciar el panell';

  @override
  String get adminSetupErrorBody =>
      'Comprova la connexió i la configuració de Firebase i de l’API. Aquest panell s’ha d’obrir en un navegador.';

  @override
  String get adminAlerts => 'Alertes';

  @override
  String get adminBacklog => 'Backlog';

  @override
  String get adminUsers => 'Usuaris';

  @override
  String get adminReports => 'Denúncies';

  @override
  String get adminSectionPending => 'Funcionalitat pendent';

  @override
  String get adminAlertsPending =>
      'Aquí es mostraran les activitats amb alertes de contingut que necessitin revisió. Les eines de moderació encara no estan disponibles.';

  @override
  String get adminBacklogPending =>
      'Aquí es podran revisar les activitats no oficials pendents d’aprovació. Les eines de revisió encara no estan disponibles.';

  @override
  String get adminUsersPending =>
      'Aquí es podran cercar usuaris i consultar-ne el compte. Les eines de moderació d’usuaris encara no estan disponibles.';

  @override
  String get adminReportsPending =>
      'Aquí es podran consultar i resoldre les denúncies. Les eines de gestió de denúncies encara no estan disponibles.';

  @override
  String get xpHistoryTitle => 'Historial d’experiència';

  @override
  String get xpHistoryLoading => 'Carregant l’historial d’experiència';

  @override
  String get xpHistoryEmpty => 'Encara no tens historial d’experiència';

  @override
  String get xpHistoryEmptyDetail =>
      'Aquí veuràs els punts que guanyis amb les teves accions a AProp!.';

  @override
  String get xpHistoryLoadError =>
      'No hem pogut carregar l’historial d’experiència.';

  @override
  String get xpHistoryMoreError => 'No hem pogut carregar més registres.';

  @override
  String get xpHistoryLoadMore => 'Carregar més registres';

  @override
  String get xpHistoryInterestTest => 'Test d’interessos completat';

  @override
  String get xpHistoryAttendance => 'Assistència confirmada';

  @override
  String get xpHistoryRating => 'Activitat valorada';

  @override
  String get xpHistoryEventCreation => 'Activitat publicada';

  @override
  String get xpHistoryOther => 'Altres accions';

  @override
  String xpHistoryPoints(int points) {
    return '+$points XP';
  }

  @override
  String get actExternalBadge => 'Extern';

  @override
  String get actSourceTalaia => 'Font: Talaia';

  @override
  String get actLegendExternal => 'Extern · Talaia';

  @override
  String get adminBacklogTitle => 'Revisió d’activitats no oficials';

  @override
  String get adminSearchHint => 'Títol, nom d’usuari o correu del creador';

  @override
  String get adminSearch => 'Cercar';

  @override
  String get adminReviewFilter => 'Estat de revisió';

  @override
  String get adminPending => 'Pendents';

  @override
  String get adminApproved => 'Revisades';

  @override
  String get adminWithdrawn => 'Retirades';

  @override
  String get adminAllStates => 'Tots els estats';

  @override
  String get adminAlertFilter => 'Alertes de contingut';

  @override
  String get adminAllAlerts => 'Amb i sense alertes';

  @override
  String get adminWithAlerts => 'Amb alertes';

  @override
  String get adminWithoutAlerts => 'Sense alertes';

  @override
  String get adminRefresh => 'Actualitzar';

  @override
  String get adminBacklogEmpty => 'No hi ha activitats amb aquests filtres.';

  @override
  String get adminScanContinue =>
      'Encara no s’han trobat coincidències a les pàgines consultades. Pots continuar carregant.';

  @override
  String get adminLoadMore => 'Carregar més activitats';

  @override
  String adminBacklogCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activitats pendents de revisió en total',
      one: '1 activitat pendent de revisió en total',
    );
    return '$_temp0';
  }

  @override
  String adminResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultats amb aquests filtres',
      one: '1 resultat amb aquests filtres',
    );
    return '$_temp0';
  }

  @override
  String get adminViewEvent => 'Veure activitat';

  @override
  String get adminBackToBacklog => 'Tornar al backlog';

  @override
  String get adminReviewPending => 'Pendent de revisió';

  @override
  String get adminReviewApproved => 'Revisada';

  @override
  String get adminReviewWithdrawn => 'Retirada';

  @override
  String get adminStateActive => 'Activa';

  @override
  String get adminStateCancelled => 'Cancel·lada';

  @override
  String get adminStateWithdrawn => 'Retirada per moderació';

  @override
  String get adminTextAlert => 'Alerta de text';

  @override
  String get adminImageAlert => 'Alerta d’imatge';

  @override
  String get adminAlertsUnknown => 'Anàlisi d’alertes no disponible';

  @override
  String get adminNoAlerts => 'Sense alertes registrades';

  @override
  String adminReportsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count denúncies pendents',
      one: '1 denúncia pendent',
    );
    return '$_temp0';
  }

  @override
  String get adminCreator => 'Creador/a';

  @override
  String get adminCreatedAt => 'Publicada';

  @override
  String get adminSchedule => 'Dates de l’activitat';

  @override
  String get adminDescription => 'Descripció';

  @override
  String get adminLocation => 'Ubicació';

  @override
  String get adminReportsTitle => 'Denúncies de l’activitat';

  @override
  String get adminNoReports => 'No s’han rebut denúncies d’aquesta activitat.';

  @override
  String get adminReportsStale =>
      'Actualitza la fitxa per consultar les denúncies després del canvi.';

  @override
  String get adminReportPending => 'Pendent';

  @override
  String get adminReportAccepted => 'Acceptada';

  @override
  String get adminReportRejected => 'Rebutjada';

  @override
  String get adminExOfficio => 'Denúncia d’ofici';

  @override
  String get adminDeletedReporter => 'Compte eliminat';

  @override
  String get adminReviewedBy => 'Revisada per';

  @override
  String get adminOwnEvent =>
      'No pots aprovar ni retirar una activitat creada per tu.';

  @override
  String get adminApprove => 'Aprovar';

  @override
  String get adminWithdraw => 'Retirar activitat';

  @override
  String get adminWithdrawalTitle => 'Retirar aquesta activitat?';

  @override
  String get adminWithdrawalBody =>
      'L’activitat deixarà d’estar disponible. El servidor registrarà el motiu i avisarà les persones afectades.';

  @override
  String get adminReason => 'Motiu de la retirada';

  @override
  String get adminReasonInvalid =>
      'Escriu un motiu d’entre 1 i 1000 caràcters.';

  @override
  String get adminApproveDone => 'Activitat aprovada.';

  @override
  String get adminWithdrawDone => 'Activitat retirada.';

  @override
  String get adminModerationNotFound => 'L’activitat ja no està disponible.';

  @override
  String get adminModerationConflict =>
      'L’activitat ha canviat o ja s’ha retirat. Actualitza la fitxa abans de continuar.';

  @override
  String get adminModerationInvalid =>
      'La petició no és vàlida per a aquesta activitat. Actualitza la fitxa i revisa les dades.';

  @override
  String get adminModerationNetwork =>
      'No hem pogut confirmar la resposta del servidor. Actualitza abans de repetir una acció.';

  @override
  String get adminAlertsUnavailable =>
      'El servidor encara no retorna les dades d’alertes necessàries per a aquest filtre.';

  @override
  String get adminModerationError =>
      'No hem pogut completar l’operació. Torna-ho a provar.';

  @override
  String get adminImageUnavailable => 'Imatge no disponible';

  @override
  String get adminNoDescription => 'Sense descripció';

  @override
  String get adminNoLocation => 'Sense ubicació indicada';

  @override
  String get adminResolution => 'Resolució';

  @override
  String get adminAccountState => 'Estat del compte';

  @override
  String get adminAccountActive => 'Actiu';

  @override
  String get adminAccountDeactivated => 'Desactivat';

  @override
  String get adminSelfModeration =>
      'No pots desactivar ni reactivar el teu propi compte.';

  @override
  String get adminProtectedModerator =>
      'No es pot desactivar un altre moderador. Primer cal retirar-li el rol.';

  @override
  String get adminModerator => 'Moderador/a';

  @override
  String get adminUserSearchHint => 'Cerca per usuari, nom o correu';

  @override
  String get adminUsersReported => 'Amb denúncies pendents';

  @override
  String get adminUsersEmpty => 'No hi ha usuaris amb aquests filtres.';

  @override
  String get adminViewUser => 'Veure usuari';

  @override
  String get adminBackToUsers => 'Tornar a usuaris';

  @override
  String get adminRegisteredAt => 'Data de registre';

  @override
  String adminUserEventsCount(int count) {
    return 'Esdeveniments no oficials: $count';
  }

  @override
  String adminAcceptedReportsCount(int count) {
    return 'Denúncies d’usuari acceptades: $count';
  }

  @override
  String get adminDeactivation => 'Desactivació del compte';

  @override
  String get adminDeactivate => 'Desactivar compte';

  @override
  String get adminReactivate => 'Reactivar compte';

  @override
  String get adminDeactivateBody =>
      'Es desactivarà el compte i es retiraran els seus esdeveniments no oficials. El servidor registrarà el motiu i notificarà les persones afectades.';

  @override
  String get adminReactivateBody =>
      'Es reactivarà el compte i es restauraran els esdeveniments que el servidor hagi retirat per aquesta desactivació. Vols continuar?';

  @override
  String adminDeactivateDone(int count) {
    return 'Compte desactivat. Esdeveniments retirats: $count.';
  }

  @override
  String adminReactivateDone(int count) {
    return 'Compte reactivat. Esdeveniments restaurats: $count.';
  }

  @override
  String get adminFirebaseSyncPending =>
      'El canvi s’ha desat, però no s’ha pogut sincronitzar l’accés amb Firebase. Cal que l’equip revisi aquesta sincronització.';

  @override
  String get adminUserRelatedStale =>
      'El canvi s’ha confirmat. Actualitza la fitxa per tornar a consultar els esdeveniments i les denúncies.';

  @override
  String get adminUserEvents => 'Esdeveniments no oficials de l’usuari';

  @override
  String get adminUserNoEvents =>
      'Aquest usuari no té esdeveniments no oficials.';

  @override
  String get adminUserReports =>
      'Denúncies de l’usuari i dels seus esdeveniments';

  @override
  String get adminReportAgainstEvent => 'Denúncia d’esdeveniment';

  @override
  String get adminReportAgainstUser => 'Denúncia d’usuari';

  @override
  String get adminUserRelatedLimit =>
      'La fitxa mostra com a màxim 50 esdeveniments i 50 denúncies. Pot haver-hi més registres.';

  @override
  String get adminReporter => 'Denunciant';

  @override
  String get adminUserNotFound => 'Aquest usuari ja no està disponible.';

  @override
  String get adminUserConflict =>
      'L’estat del compte ha canviat. Actualitza la fitxa abans de continuar.';

  @override
  String get adminUserInvalid =>
      'La petició no és vàlida per a aquest compte. Actualitza la fitxa i revisa les dades.';

  @override
  String get adminUserReason => 'Motiu de la desactivació';

  @override
  String get activityWithdrawnBadge => 'Retirat';

  @override
  String get activityWithdrawnInfo =>
      'Aquesta activitat ha estat retirada i ja no està disponible.';

  @override
  String get activityWithdrawnChat =>
      'El xat no està disponible perquè l’activitat ha estat retirada.';

  @override
  String notifMessageWithdrawnFor(String title) {
    return 'S’ha retirat «$title».';
  }

  @override
  String get authAccountDeactivatedTitle => 'Compte desactivat';

  @override
  String get authAccountDeactivatedBody =>
      'El teu compte està desactivat i no pots accedir a AProp!. Si creus que és un error, contacta amb l’equip d’administració.';

  @override
  String get authClosingSession => 'Tancant la sessió…';

  @override
  String get authDeactivatedSignOutFailed =>
      'No hem pogut tancar la sessió. Torna-ho a provar. L’accés a l’app continua bloquejat.';

  @override
  String get authRetrySignOut => 'Tornar a tancar la sessió';

  @override
  String get authReturnToLogin => 'Tornar a iniciar sessió';

  @override
  String get apiSessionChanged =>
      'La sessió ha canviat. Torna a carregar les dades.';

  @override
  String get adminPriorityAlerts => 'Alertes prioritàries';

  @override
  String get adminPriorityHelp =>
      'Esdeveniments pendents amb alerta automàtica, ordenats pel servidor. L’alerta orienta la revisió; no retira cap activitat.';

  @override
  String get adminPendingImages => 'Imatges pendents';

  @override
  String get adminPendingImagesHelp =>
      'Analitza les imatges pendents per detectar noves alertes. El procés es fa en aquest navegador.';

  @override
  String get adminImageScan => 'Analitzar imatge';

  @override
  String get adminImageRescan => 'Tornar a analitzar';

  @override
  String get adminImageAnalyzing => 'Analitzant al navegador…';

  @override
  String get adminImageSaving => 'Desant resultat…';

  @override
  String get adminImageScanSaved => 'Resultat confirmat pel servidor.';

  @override
  String get adminImageNotScanned => 'Imatge sense analitzar';

  @override
  String get adminImageNoWarning => 'Imatge analitzada sense alerta';

  @override
  String get adminRevealImage => 'Mostrar imatge';

  @override
  String get adminHideImage => 'Ocultar imatge';

  @override
  String get adminImageHidden => 'Imatge oculta durant la revisió';

  @override
  String get adminImageScanUnavailable =>
      'No s’ha pogut llegir la imatge. Comprova que sigui accessible i torna-ho a provar. No s’ha desat cap resultat.';

  @override
  String get adminImageModelUnavailable =>
      'No s’ha pogut carregar o executar el model local. Torna-ho a provar.';

  @override
  String get adminImageScanTimeout =>
      'L’anàlisi ha trigat massa. No s’ha desat cap resultat.';

  @override
  String get adminImageScanUnsupported =>
      'L’anàlisi requereix el panell web amb els recursos del classificador instal·lats.';

  @override
  String get adminImageScanInvalid =>
      'El model no ha retornat un resultat vàlid. No s’ha desat cap resultat.';

  @override
  String get adminImageScanConflict =>
      'La imatge o l’estat han canviat. Actualitza la llista abans de tornar-la a analitzar.';

  @override
  String get adminImageSaveError =>
      'No s’ha pogut confirmar el desament. Actualitza per comprovar el resultat abans de repetir l’anàlisi.';

  @override
  String get adminAlertsEmpty => 'No hi ha activitats en aquesta cua.';

  @override
  String get adminTextReviewTitle => 'Revisió automàtica del text';

  @override
  String get adminTextReasonTitle => 'Motiu de l’alerta';

  @override
  String get adminTextReasonMissing =>
      'El servidor no ha proporcionat el motiu de l’alerta.';

  @override
  String get adminTextReviewHint =>
      'És un avís automàtic. Revisa el context abans de moderar l’activitat.';

  @override
  String get adminTextCheckPending => 'Text pendent d’anàlisi.';

  @override
  String get adminTextCheckUnknown =>
      'L’estat d’anàlisi del text no està disponible.';

  @override
  String get adminTextWarningStale =>
      'Hi ha una alerta de text, però falta una anàlisi vigent. Actualitza la informació abans de valorar-ne el motiu.';

  @override
  String get adminTextNoAlert => 'Text analitzat sense alerta.';

  @override
  String adminTextRiskScore(String score) {
    return 'Puntuació de risc: $score / 1';
  }

  @override
  String adminTextCheckedAt(String date) {
    return 'Analitzat: $date';
  }

  @override
  String get reportUser => 'Denunciar usuari';

  @override
  String get reportActivity => 'Denunciar activitat';

  @override
  String get reportOptions => 'Més opcions';

  @override
  String get reportReason => 'Motiu de la denúncia';

  @override
  String get reportReasonHint =>
      'Explica què ha passat i per què ho vols denunciar.';

  @override
  String get reportExplanation =>
      'Descriu el motiu perquè l’equip pugui revisar la denúncia. Enviar-la no bloqueja la persona ni retira l’activitat automàticament.';

  @override
  String get reportSubmit => 'Enviar denúncia';

  @override
  String get reportSending => 'Enviant denúncia…';

  @override
  String get reportSubmitted => 'Denúncia enviada per revisar.';

  @override
  String get reportReasonTooLong =>
      'El motiu no pot superar els 1000 caràcters.';

  @override
  String get reportReasonLimit => 'Motiu obligatori · màxim 1000 caràcters';

  @override
  String get reportAlreadyPending =>
      'Ja tens una denúncia pendent de revisió sobre aquest contingut.';

  @override
  String get reportTargetMissing =>
      'Aquest perfil o activitat ja no està disponible.';

  @override
  String get reportNotAllowed => 'No pots denunciar aquest perfil o activitat.';

  @override
  String get reportReasonInvalid =>
      'Escriu un motiu d’entre 1 i 1000 caràcters.';

  @override
  String get reportSessionExpired =>
      'La sessió ha canviat. Torna a iniciar sessió abans d’enviar la denúncia.';

  @override
  String get reportUncertain =>
      'No hem pogut confirmar l’enviament. Conservem el motiu; si tornes a enviar-lo, el servidor comprovarà si ja hi ha una denúncia pendent.';

  @override
  String get adminReportOwn =>
      'No pots resoldre denúncies contra tu o contra activitats creades per tu.';

  @override
  String get adminReportMissing => 'Aquesta denúncia ja no està disponible.';

  @override
  String get adminReportConflict =>
      'La denúncia ja s’ha resolt o ha canviat. Actualitza abans de continuar.';

  @override
  String get adminReportStatusFilter => 'Estat de la denúncia';

  @override
  String get adminReportTypeFilter => 'Tipus';

  @override
  String get adminReportAllTypes => 'Tots els tipus';

  @override
  String get adminReportEvents => 'Activitats';

  @override
  String get adminReportsEmpty => 'No hi ha denúncies amb aquests filtres.';

  @override
  String adminReportTotal(int count) {
    return 'Denúncies en total: $count';
  }

  @override
  String adminReportNumber(int id) {
    return 'Denúncia #$id';
  }

  @override
  String get adminReportTargetMissing =>
      'El contingut denunciat ja no està disponible o falta informació per moderar-lo.';

  @override
  String get adminReportsMore => 'Carregar més denúncies';

  @override
  String get adminBackToReports => 'Tornar a denúncies';

  @override
  String get adminReportTarget => 'Contingut denunciat';

  @override
  String get adminReportOpenTarget => 'Veure fitxa completa';

  @override
  String get adminReportResolved => 'Resolució confirmada pel servidor.';

  @override
  String get adminReportAccept => 'Acceptar denúncia';

  @override
  String get adminReportReject => 'Rebutjar denúncia';

  @override
  String get adminReportRejectBody =>
      'La denúncia quedarà rebutjada. Aquesta decisió no retirarà l’activitat ni desactivarà el compte.';

  @override
  String get adminReportAcceptUserBody =>
      'Acceptar la denúncia deixarà aquest compte desactivat i les seves activitats no oficials retirades.';

  @override
  String get adminReportAcceptEventBody =>
      'Acceptar la denúncia deixarà aquesta activitat retirada.';

  @override
  String get agendaChooseDay => 'Triar dia';

  @override
  String get agendaChangeDay => 'Canviar dia';

  @override
  String get agendaChooseDayHelp => 'Tria quin dia hi vols anar';

  @override
  String agendaChooseDayTooltip(String title) {
    return 'Triar el dia previst per a $title';
  }
}
