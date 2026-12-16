// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'AProp!';

  @override
  String get profileTitleFallback => 'Perfil';

  @override
  String get profileFindPeople => 'Buscar personas';

  @override
  String get profilePeopleSearchSoon =>
      'Búsqueda de personas disponible próximamente';

  @override
  String get settingsTooltip => 'Configuración';

  @override
  String get profileLoading => 'Cargando el perfil';

  @override
  String get retry => 'Volver a intentarlo';

  @override
  String get profileTabCompletedPlans => 'Planes realizados';

  @override
  String get profileTabCreatedByMe => 'Creados por mí';

  @override
  String get profileCreatedLoading => 'Cargando las actividades creadas';

  @override
  String get profileCompletedLoading => 'Cargando los planes realizados';

  @override
  String get profileNoCompletedPlans => 'Aún no tienes planes realizados';

  @override
  String get profileCompletedHistorySoon =>
      'Historial de asistencia disponible próximamente';

  @override
  String get profileNoCreated => 'Aún no has creado ninguna actividad';

  @override
  String get profileCompletedHint =>
      'Aquí verás las actividades con asistencia confirmada.';

  @override
  String get profileSavedPlansHint =>
      'Puedes consultar los planes guardados en la Agenda.';

  @override
  String get profileCreateHint => 'Puedes crear una desde Inicio.';

  @override
  String get profileLoadError =>
      'No hemos podido cargar el perfil. Vuelve a intentarlo.';

  @override
  String get profileCreatedLoadError =>
      'No hemos podido cargar las actividades creadas.';

  @override
  String get profileCompletedLoadError =>
      'No hemos podido cargar los planes realizados.';

  @override
  String get publicProfileLoadError => 'No hemos podido cargar el perfil.';

  @override
  String get publicProfileNotFound =>
      'Este perfil no existe o ya no está disponible.';

  @override
  String get publicProfileTabCreated => 'Creados';

  @override
  String get friendAdd => 'Añadir como amigo';

  @override
  String get friendSending => 'Enviando…';

  @override
  String get friendRequestSent => 'Solicitud enviada';

  @override
  String get friendAlready => 'Amiga/Amigo';

  @override
  String get friendRejecting => 'Rechazando…';

  @override
  String get friendRejectError =>
      'No hemos podido rechazar la solicitud. Vuelve a intentarlo.';

  @override
  String get friendAccepting => 'Aceptando…';

  @override
  String get friendAcceptError =>
      'No hemos podido aceptar la solicitud. Vuelve a intentarlo.';

  @override
  String get friendStatusError =>
      'No hemos podido consultar las solicitudes. Vuelve a intentarlo.';

  @override
  String get friendRequestError =>
      'No hemos podido enviar la solicitud. Vuelve a intentarlo.';

  @override
  String get friendRequestBlocked =>
      'No puedes enviar una solicitud de amistad a esta persona.';

  @override
  String get friendsTitle => 'Amigos';

  @override
  String get friendsLoading => 'Cargando los amigos';

  @override
  String get friendsLoadError => 'No hemos podido cargar los amigos.';

  @override
  String get friendsEmptyOwn => 'Todavía no tienes amigos.';

  @override
  String friendsEmptyOther(String name) {
    return '$name todavía no tiene amigos.';
  }

  @override
  String get friendsOpenList => 'Ver los amigos';

  @override
  String get publicProfilePlansLoadError =>
      'No hemos podido cargar los planes.';

  @override
  String publicProfilePlansFriendsOnly(String name) {
    return 'Los planes de $name solo los pueden ver sus amigos.';
  }

  @override
  String publicProfilePlansHidden(String name) {
    return '$name no comparte sus planes.';
  }

  @override
  String publicProfileNoPlans(String name) {
    return '$name todavía no tiene planes hechos.';
  }

  @override
  String publicProfileNoCreated(String name) {
    return '$name todavía no ha creado ninguna actividad.';
  }

  @override
  String get profileBiographyTooLong =>
      'La biografía es demasiado larga. Prueba a acortarla.';

  @override
  String get profileMunicipalityTooLong => 'Escribe como máximo 80 caracteres.';

  @override
  String get profileNameRequired => 'Escribe tu nombre.';

  @override
  String get profileNameTooLong => 'El nombre es demasiado largo.';

  @override
  String get profileUsernameInvalid =>
      'Usa entre 3 y 30 caracteres (letras sin tildes, números, punto, guion o guion bajo), empezando y acabando con letra o número y sin puntos seguidos.';

  @override
  String get profileUsernameTaken =>
      'El nombre de usuario ya está en uso. Elige otro.';

  @override
  String get profileSaveError =>
      'No hemos podido guardar el perfil. Vuelve a intentarlo.';

  @override
  String get profileAvatarError =>
      'No hemos podido cambiar la foto. Vuelve a intentarlo.';

  @override
  String get profileAvatarInterrupted =>
      'Se ha interrumpido una selección de foto. Vuelve a elegirla.';

  @override
  String get avatarTooBig => 'Elige una foto de menos de 5 MB.';

  @override
  String get avatarNameUnreadable =>
      'No hemos podido leer el nombre de la foto.';

  @override
  String get avatarWrongFormat => 'Elige una foto JPG, PNG o WebP.';

  @override
  String get editProfileTitle => 'Editar perfil';

  @override
  String get close => 'Cerrar';

  @override
  String get fieldName => 'Nombre';

  @override
  String get fieldUsername => 'Nombre de usuario';

  @override
  String get fieldBiography => 'Biografía';

  @override
  String get fieldMunicipality => 'Municipio';

  @override
  String get municipalityEditSoon =>
      'La edición del municipio estará disponible próximamente.';

  @override
  String get saving => 'Guardando…';

  @override
  String get save => 'Guardar';

  @override
  String profileActivityViewLabel(String title) {
    return 'Ver actividad: $title';
  }

  @override
  String profileActivityRatingSuffix(int rating) {
    return 'Valoración: $rating de 5';
  }

  @override
  String get statPlans => 'Planes';

  @override
  String get statFriends => 'Amigos';

  @override
  String get statRating => 'Valoración';

  @override
  String get reliabilityNone => 'Fiabilidad como organizador: sin valoraciones';

  @override
  String reliabilityOutOfFive(String value) {
    return 'Fiabilidad como organizador: $value sobre 5';
  }

  @override
  String get changing => 'Cambiando…';

  @override
  String get changePhoto => 'Cambiar foto';

  @override
  String get shareProfile => 'Compartir perfil';

  @override
  String get shareNeedsUsername =>
      'Hace falta un nombre de usuario para compartir el perfil';

  @override
  String get shareUsername => 'Compartir el nombre de usuario';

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
  String get xpMaxLevel => 'Has alcanzado el nivel máximo';

  @override
  String get xpStart => 'Tu recorrido cultural empieza aquí';

  @override
  String xpRemainingForLevel(int remaining, String level) {
    return '$remaining XP para $level';
  }

  @override
  String xpProgressSemantics(int xp) {
    return 'Progreso de experiencia: $xp XP';
  }

  @override
  String xpProgressOfSemantics(int xp, int target) {
    return 'Progreso de experiencia: $xp de $target XP';
  }

  @override
  String get levelStateCurrent => 'nivel actual';

  @override
  String get levelStateReached => 'alcanzado';

  @override
  String get levelStatePending => 'pendiente';

  @override
  String get levelCurious => 'Curioso/a';

  @override
  String get levelExplorer => 'Explorador/a';

  @override
  String get levelAdventurer => 'Aventurero/a';

  @override
  String get levelDiscoverer => 'Descubridor/a';

  @override
  String get levelAmbassador => 'Embajador/a';

  @override
  String levelCultural(String label) {
    return '$label cultural';
  }

  @override
  String get comingSoon => 'Disponible próximamente';

  @override
  String comingSoonTitled(String title) {
    return '$title: disponible próximamente';
  }

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get goBack => 'Volver atrás';

  @override
  String get settingsLoading => 'Cargando la configuración';

  @override
  String get settingsSavingChange => 'Guardando el cambio…';

  @override
  String get settingsGroupPreferences => 'PREFERENCIAS';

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
      'El idioma se ha cambiado, pero no lo hemos podido guardar en tu cuenta. Vuelve a intentarlo.';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Automático';

  @override
  String get settingsGroupPrivacy => 'PRIVACIDAD';

  @override
  String get settingsShowMyPlans => 'Mostrar mis planes';

  @override
  String get settingsShowMyPlansHint => 'Tus amigos ven a qué te apuntas';

  @override
  String get settingsPlansShared => 'Compartir con amigos activado';

  @override
  String get settingsPlansPrivate => 'Compartir con amigos desactivado';

  @override
  String get settingsBlockedUsers => 'Usuarios bloqueados';

  @override
  String get settingsGroupNotifications => 'NOTIFICACIONES';

  @override
  String get settingsNotificationsHint =>
      'Elige qué avisos quieres recibir. Los avisos que ya has recibido se conservan.';

  @override
  String get settingsNotificationsLoading =>
      'Cargando las preferencias de avisos…';

  @override
  String get settingsNotificationsLoadError =>
      'No hemos podido cargar las preferencias de avisos. Vuelve a intentarlo.';

  @override
  String get settingsSocial => 'Avisos sociales';

  @override
  String get settingsSocialHint =>
      'Solicitudes de amistad y actividad de tus amigos';

  @override
  String get settingsCancellations => 'Cancelaciones';

  @override
  String get settingsCancellationsHint =>
      'Cuando se cancela un plan de tu agenda';

  @override
  String get settingsReminders => 'Recordatorios';

  @override
  String get settingsRemindersHint => 'Avisos de los planes de tu agenda';

  @override
  String get settingsAdvanceDays => 'Antelación de los recordatorios';

  @override
  String get settingsAdvanceDaysHint =>
      'Cuántos días antes de una actividad quieres recibir el recordatorio';

  @override
  String settingsAdvanceDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get settingsAdvanceDaysDecrease => 'Un día menos';

  @override
  String get settingsAdvanceDaysIncrease => 'Un día más';

  @override
  String get settingsFriendActivity => 'Actividad de los amigos';

  @override
  String get settingsFriendActivityHint =>
      'Cuando un amigo se apunta a un plan';

  @override
  String get settingsRecommendations => 'Recomendaciones';

  @override
  String get settingsFriendRequests => 'Solicitudes de amistad';

  @override
  String get settingsPersistsAccount =>
      'Los cambios disponibles se guardan en tu cuenta.';

  @override
  String get settingsPersistsSession =>
      'Las preferencias se conservan durante esta sesión de la app.';

  @override
  String get settingsGroupAccount => 'CUENTA';

  @override
  String get settingsGoogleCalendar => 'Google Calendar';

  @override
  String get settingsGoogleCalendarHint =>
      'Exportación disponible próximamente';

  @override
  String get settingsGoogleCalendarExportTitle =>
      '¿Quieres exportar a Google Calendar?';

  @override
  String get settingsGoogleCalendarExportBody =>
      'Se exportarán los planes pendientes de tu agenda a tu Google Calendar. Si aún no has dado permiso, Google te lo pedirá.';

  @override
  String get settingsGoogleCalendarExportConfirm => 'Exportar';

  @override
  String get settingsNotConnected => 'No conectado';

  @override
  String get settingsRetakeInterestTest =>
      'Volver a hacer el test de intereses';

  @override
  String get settingsSigningOut => 'Cerrando sesión…';

  @override
  String get settingsSignOut => 'Cerrar sesión';

  @override
  String get settingsDeleteAccount => 'Eliminar cuenta';

  @override
  String get settingsDeleteAccountHint => 'Escríbelo aquí';

  @override
  String get settingsDeletingAccount => 'Eliminando la cuenta…';

  @override
  String get settingsDeleteAccountTitle => '¿Quieres eliminar la cuenta?';

  @override
  String get settingsDeleteAccountBody =>
      'Se borrarán tu perfil, la foto, los planes, las actividades que has creado, las valoraciones, los amigos y los avisos, y también la cuenta para iniciar sesión. No se puede deshacer.';

  @override
  String settingsDeleteAccountTypeWord(String word) {
    return 'Para confirmarlo, escribe $word:';
  }

  @override
  String get settingsDeleteAccountWord => 'ELIMINAR';

  @override
  String get settingsDeleteAccountConfirm => 'Eliminar la cuenta';

  @override
  String get settingsDeleteAccountError =>
      'No hemos podido eliminar la cuenta. Vuelve a intentarlo.';

  @override
  String get settingsLoadError =>
      'No hemos podido cargar la configuración. Vuelve a intentarlo.';

  @override
  String get settingsSaveError =>
      'No hemos podido guardar el cambio. Vuelve a intentarlo.';

  @override
  String get settingsSignOutError =>
      'No hemos podido cerrar la sesión. Vuelve a intentarlo.';

  @override
  String authGreetingNamed(String name) {
    return '¡Hola, $name!';
  }

  @override
  String get authGreeting => '¡Hola!';

  @override
  String get authChooseUsernameTitle => 'Elige tu nombre de usuario';

  @override
  String authChooseUsernameBody(String greeting) {
    return '$greeting Elige el nombre con el que te encontrarán en la app.';
  }

  @override
  String authUsernameTaken(String username) {
    return 'El nombre «$username» ya es de otra persona. Elige otro.';
  }

  @override
  String get authUsernameLabel => 'Nombre de usuario';

  @override
  String get authUsernameHelper =>
      'Entre 3 y 30 caracteres: letras, números, punto, guion o guion bajo.';

  @override
  String get authContinue => 'Continuar';

  @override
  String get authNotYourAccount => '¿No es tu cuenta?';

  @override
  String get authSignOutLink => 'Cierra la sesión';

  @override
  String get authLoginTitle => 'Inicia sesión';

  @override
  String get authLoginSubtitle => 'Encuentra planes culturales cerca de ti.';

  @override
  String get authUsernameOrEmail => 'Nombre de usuario o correo';

  @override
  String get authPassword => 'Contraseña';

  @override
  String get authSignIn => 'Entrar';

  @override
  String get authNoAccount => '¿Aún no tienes cuenta?';

  @override
  String get authCreateAccountLink => 'Crea una cuenta';

  @override
  String get authRegisterIntro =>
      'Únete a AProp! para apuntarte a actividades y crear otras nuevas.';

  @override
  String get authFirstName => 'Nombre';

  @override
  String get authLastName => 'Apellidos';

  @override
  String get authEmail => 'Correo electrónico';

  @override
  String get authPasswordHelper =>
      'Mínimo 8 caracteres, con mayúscula, minúscula, número y carácter especial.';

  @override
  String get authRepeatPassword => 'Repite la contraseña';

  @override
  String get authCreateAccountButton => 'Crear la cuenta';

  @override
  String get authHaveAccount => '¿Ya tienes cuenta?';

  @override
  String get authVerifyTitle => 'Verifica tu correo';

  @override
  String get authVerifySentTo => 'Te hemos enviado un enlace a';

  @override
  String get authVerifyOpenIt =>
      '. Ábrelo para activar la cuenta y después vuelve aquí.';

  @override
  String get authAlreadyVerified => 'Ya lo he verificado';

  @override
  String authResendEmailIn(int seconds) {
    return 'Volver a enviar el correo ($seconds s)';
  }

  @override
  String get authResendEmail => 'Volver a enviar el correo';

  @override
  String get authWrongEmail => '¿Te has equivocado de correo?';

  @override
  String get authUnexpectedError =>
      'No hemos podido completar la operación. Vuelve a intentarlo.';

  @override
  String get authInvalidCredentials =>
      'El usuario o la contraseña no son correctos.';

  @override
  String get authEmailInUse => 'Ya existe una cuenta con este correo.';

  @override
  String get authUsernameInUse =>
      'Este nombre de usuario ya está cogido. Prueba con otro.';

  @override
  String get authNetworkError =>
      'No hay conexión. Comprueba la red y vuelve a intentarlo.';

  @override
  String get authTooManyRequests =>
      'Demasiados intentos seguidos. Espera un poco y vuelve a intentarlo.';

  @override
  String get authEmailRequired =>
      'De momento solo puedes entrar con el correo electrónico.';

  @override
  String get authPopupBlocked =>
      'El navegador ha bloqueado la ventana de Google. Permite las ventanas emergentes y vuelve a intentarlo.';

  @override
  String get authEmailRequiredField => 'Escribe el correo.';

  @override
  String get authEmailInvalid => 'El correo no es válido.';

  @override
  String get forgotTitle => 'Recupera la contraseña';

  @override
  String get forgotLink => '¿Has olvidado la contraseña?';

  @override
  String get forgotIntro =>
      'Escribe el correo de tu cuenta y te enviaremos un enlace para elegir una nueva.';

  @override
  String get forgotEmailLabel => 'Correo';

  @override
  String get forgotSend => 'Envía el enlace';

  @override
  String forgotResendIn(int seconds) {
    return 'Vuelve a enviar el enlace ($seconds s)';
  }

  @override
  String get forgotResend => 'Vuelve a enviar el enlace';

  @override
  String get forgotRemember => '¿Ya la recuerdas?';

  @override
  String get forgotBackToLogin => 'Vuelve al inicio de sesión';

  @override
  String get forgotSent =>
      'Si hay una cuenta con este correo, te hemos enviado un enlace para elegir una contraseña nueva. Si no lo encuentras, mira la carpeta de spam.';

  @override
  String get authUsernameRequired => 'Escribe un nombre de usuario.';

  @override
  String get authUsernameRules =>
      'Usa entre 3 y 30 caracteres (letras sin tildes, números, punto, guion o guion bajo), empezando y acabando con letra o número y sin puntos seguidos.';

  @override
  String get authPasswordRequired => 'Escribe una contraseña.';

  @override
  String authPasswordMissingLength(int min) {
    return 'al menos $min caracteres';
  }

  @override
  String get authPasswordMissingUpper => 'una mayúscula';

  @override
  String get authPasswordMissingLower => 'una minúscula';

  @override
  String get authPasswordMissingDigit => 'un número';

  @override
  String get authPasswordMissingSpecial => 'un carácter especial';

  @override
  String authPasswordMustHave(String requirements) {
    return 'Debe tener $requirements.';
  }

  @override
  String authListAnd(String list, String last) {
    return '$list y $last';
  }

  @override
  String get authRepeatPasswordRequired => 'Repite la contraseña.';

  @override
  String get authPasswordsDiffer => 'Las contraseñas no coinciden.';

  @override
  String get authUsernameOrEmailRequired =>
      'Escribe el nombre de usuario o el correo.';

  @override
  String get authFirstNameRequired => 'Escribe el nombre.';

  @override
  String get authLastNameRequired => 'Escribe los apellidos.';

  @override
  String get authEmailNotVerified =>
      'Todavía no consta que hayas verificado el correo. Abre el enlace que te hemos enviado y vuelve a intentarlo.';

  @override
  String get authVerificationSent => 'Te hemos vuelto a enviar el correo.';

  @override
  String get loading => 'Cargando';

  @override
  String get authOr => 'o';

  @override
  String get authContinueWithGoogle => 'Continuar con Google';

  @override
  String get authShowPassword => 'Mostrar la contraseña';

  @override
  String get authHidePassword => 'Ocultar la contraseña';

  @override
  String get authLoginPasswordRequired => 'Escribe la contraseña.';

  @override
  String get assistantTitle => 'Asistente';

  @override
  String assistantAnnouncement(String text) {
    return 'Asistente: $text';
  }

  @override
  String assistantSuggestedQuestion(String text) {
    return 'Pregunta sugerida: $text';
  }

  @override
  String get assistantSearching => 'Buscando recomendaciones';

  @override
  String get assistantGoToLast => 'Ir al último mensaje';

  @override
  String get assistantWelcome =>
      '¡Hola! Soy el asistente de AProp!. Dime qué tipo de actividad buscas, en qué municipio y para qué fechas, y te propondré planes culturales.';

  @override
  String get assistantRateError =>
      'No hemos podido guardar la valoración. Vuelve a intentarlo.';

  @override
  String get assistantTooManyMessages =>
      'Demasiados mensajes, espera un minuto';

  @override
  String get assistantReplyError =>
      'No hemos podido obtener las recomendaciones del asistente. Vuelve a intentarlo.';

  @override
  String assistantViewActivity(String title) {
    return 'Ver actividad: $title';
  }

  @override
  String get assistantVoiceStart => 'Dictar consulta';

  @override
  String get assistantVoiceStop => 'Detener dictado';

  @override
  String get assistantVoiceCancel => 'Cancelar dictado';

  @override
  String get assistantVoiceDenied => 'Permiso de micrófono denegado';

  @override
  String get assistantVoicePermissionDenied =>
      'Debes permitir el acceso al micrófono para dictar.';

  @override
  String get assistantVoicePermanentPermissionDenied =>
      'El permiso del micrófono está bloqueado. Actívalo en los ajustes de esta app.';

  @override
  String get assistantVoiceNoMatch =>
      'No te hemos entendido. Inténtalo de nuevo.';

  @override
  String get assistantVoiceUnavailable =>
      'No hemos podido iniciar el dictado. Inténtalo de nuevo.';

  @override
  String get assistantVoiceListening => 'Te estoy escuchando…';

  @override
  String get assistantVoiceRecognized =>
      'Revisa la transcripción antes de enviarla.';

  @override
  String get assistantInputHint => 'Escribe una consulta…';

  @override
  String get assistantSend => 'Enviar';

  @override
  String assistantChipType(String value) {
    return 'Tipo: $value';
  }

  @override
  String assistantChipMunicipality(String value) {
    return 'Municipio: $value';
  }

  @override
  String assistantChipDates(String value) {
    return 'Fechas: $value';
  }

  @override
  String get assistantOpenHome => 'Abrir Inicio';

  @override
  String get assistantOpenAgenda => 'Abrir Agenda';

  @override
  String get assistantOpenDiscover => 'Abrir Descubre';

  @override
  String get assistantOpenNotifications => 'Abrir Avisos';

  @override
  String get assistantOpenProfile => 'Abrir Perfil';

  @override
  String get assistantOpenSettings => 'Abrir Configuración';

  @override
  String get assistantOpenInterestTest => 'Abrir el test de intereses';

  @override
  String get assistantHelpful => 'Respuesta útil';

  @override
  String get assistantNotHelpful => 'Respuesta poco útil';

  @override
  String get selected => 'Seleccionado';

  @override
  String get assistantYou => 'Tú';

  @override
  String monthName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'enero',
      '2': 'febrero',
      '3': 'marzo',
      '4': 'abril',
      '5': 'mayo',
      '6': 'junio',
      '7': 'julio',
      '8': 'agosto',
      '9': 'septiembre',
      '10': 'octubre',
      '11': 'noviembre',
      '12': 'diciembre',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String monthOf(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'de enero',
      '2': 'de febrero',
      '3': 'de marzo',
      '4': 'de abril',
      '5': 'de mayo',
      '6': 'de junio',
      '7': 'de julio',
      '8': 'de agosto',
      '9': 'de septiembre',
      '10': 'de octubre',
      '11': 'de noviembre',
      '12': 'de diciembre',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Lunes',
      '2': 'Martes',
      '3': 'Miércoles',
      '4': 'Jueves',
      '5': 'Viernes',
      '6': 'Sábado',
      '7': 'Domingo',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String weekdayAbbr(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'L',
      '2': 'M',
      '3': 'X',
      '4': 'J',
      '5': 'V',
      '6': 'S',
      '7': 'D',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String timeOfDay(String hour, String minute) {
    return '$hour:$minute h';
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
  String get dateUnknown => 'Fecha no informada';

  @override
  String get rangeAll => 'Todas las fechas';

  @override
  String rangeFromTo(String start, String end) {
    return 'Del $start al $end';
  }

  @override
  String rangeFromDayTo(int startDay, String start, String end) {
    return 'Del $startDay al $end';
  }

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get notifCategorySocial => 'Social';

  @override
  String get notifCategoryReminder => 'Recordatorio';

  @override
  String get notifCategoryRecommendation => 'Recomendación';

  @override
  String get notifCategoryNotice => 'Aviso';

  @override
  String get notifFilterAll => 'Todos';

  @override
  String get notifFilterReminders => 'Recordatorios';

  @override
  String get notifFilterRecommendations => 'Recomendaciones';

  @override
  String get notifMessageReminder => 'Tienes un recordatorio cultural.';

  @override
  String notifMessageReminderFor(String title) {
    return '“$title” empieza pronto.';
  }

  @override
  String get notifMessageRecommendation => 'Tienes una recomendación cultural.';

  @override
  String notifMessageRecommendationFor(String title) {
    return '“$title” te puede interesar.';
  }

  @override
  String notifMessageSocialAbout(String title) {
    return 'Aviso social sobre “$title”.';
  }

  @override
  String notifMessageSocialPerson(String name) {
    return 'Tienes un aviso social relacionado con $name.';
  }

  @override
  String get notifMessageSocial => 'Tienes un nuevo aviso social.';

  @override
  String get notifMessageOther => 'Tienes un nuevo aviso.';

  @override
  String notifMessageCancelledFor(String title) {
    return 'Se ha cancelado «$title».';
  }

  @override
  String get notifMessageCancelled =>
      'Se ha cancelado una actividad a la que te habías apuntado.';

  @override
  String get pushView => 'Ver';

  @override
  String notifMessagePublished(String name, String title) {
    return '$name ha publicado “$title”.';
  }

  @override
  String get notifMessageRateReminderGeneric =>
      'Tienes una actividad por valorar.';

  @override
  String notifMessageRateReminder(String title) {
    return '¿Qué tal fue “$title”? Valórala.';
  }

  @override
  String get notifRateAction => 'Valorar';

  @override
  String notifMessageLevelUp(String level) {
    return '¡Has subido de nivel! Ahora eres $level.';
  }

  @override
  String notifMessageEnrolled(String name, String title) {
    return '$name se ha apuntado a “$title”.';
  }

  @override
  String notifMessageFriendRequest(String name) {
    return '$name te ha enviado una solicitud de amistad.';
  }

  @override
  String notifMessageFriendAccepted(String name) {
    return '$name ha aceptado tu solicitud de amistad.';
  }

  @override
  String notifMessageFriendRejected(String name) {
    return '$name ha rechazado tu solicitud de amistad.';
  }

  @override
  String notifMessageFriendRemoved(String name) {
    return '$name ha eliminado la amistad contigo.';
  }

  @override
  String notifMessageFriendUnenrolled(String name, String title) {
    return '$name se ha desapuntado de “$title”.';
  }

  @override
  String get notifLoading => 'Cargando los avisos';

  @override
  String get notifEmptyAll => 'Aún no tienes ningún aviso';

  @override
  String get notifEmptySocial => 'Aún no tienes avisos sociales';

  @override
  String get notifEmptyReminders => 'Aún no has recibido ningún recordatorio';

  @override
  String get notifEmptyRecommendations => 'Aún no has recibido recomendaciones';

  @override
  String get notifEmptyRemindersHint =>
      'Los recordatorios que configures en la agenda aparecerán aquí cuando llegue la hora del aviso.';

  @override
  String get notifEmptySocialHint =>
      'Aquí encontrarás las solicitudes de amistad y las novedades de tus amigos.';

  @override
  String get notifEmptyRecommendationsHint =>
      'Aquí encontrarás avisos de actividades que te pueden interesar.';

  @override
  String get notifEmptyAllHint =>
      'Aquí encontrarás los avisos sociales, los recordatorios y las recomendaciones que recibas.';

  @override
  String get notifSeeAll => 'Ver todos los avisos';

  @override
  String get notifLoadError =>
      'No hemos podido cargar los avisos. Vuelve a intentarlo.';

  @override
  String get notifMarkReadError =>
      'No hemos podido marcar el aviso como leído. Vuelve a intentarlo.';

  @override
  String get notifMarkAllRead => 'Marcar todo como leído';

  @override
  String get notifMarkAllReadError =>
      'No hemos podido marcar todos los avisos como leídos. Vuelve a intentarlo.';

  @override
  String get notifRespondError =>
      'No hemos podido responder a la solicitud. Vuelve a intentarlo.';

  @override
  String get notifRead => 'Leído';

  @override
  String get notifUnread => 'Sin leer';

  @override
  String get notifHintProfileUnavailable =>
      'Marca el aviso como leído. El perfil aún no está disponible.';

  @override
  String get notifHintOpenActivity => 'Abre la actividad';

  @override
  String get notifHintOpenProfile => 'Abre el perfil';

  @override
  String get notifHintMarkRead => 'Marca el aviso como leído';

  @override
  String notifReceivedAt(String time) {
    return 'Recibido a las $time';
  }

  @override
  String get notifProfileSoon => 'Perfil disponible próximamente';

  @override
  String get notifActivityGone => 'La actividad ya no está disponible.';

  @override
  String get notifActivityLoadError =>
      'No se ha podido cargar la información de la actividad. Puedes probar a abrirla.';

  @override
  String get notifSendingResponse => 'Enviando la respuesta';

  @override
  String notifAcceptRequestFrom(String name) {
    return 'Aceptar la solicitud de amistad de $name';
  }

  @override
  String notifDeclineRequestFrom(String name) {
    return 'Rechazar la solicitud de amistad de $name';
  }

  @override
  String notifViewFriendProfile(String name) {
    return 'Ver el perfil de $name';
  }

  @override
  String get notifAccept => 'Aceptar';

  @override
  String get notifDecline => 'Rechazar';

  @override
  String get notifRequestAccepted => 'Solicitud aceptada';

  @override
  String get notifRequestDeclined => 'Solicitud rechazada';

  @override
  String get interestTestTitle => 'Test de intereses';

  @override
  String get interestTestLoading => 'Cargando el test';

  @override
  String get interestTestEmpty =>
      'Ahora mismo no hay actividades para el test.';

  @override
  String get interestTestBack => 'Volver';

  @override
  String get interestTestDone =>
      'Hemos actualizado tus intereses. Las recomendaciones de «Para ti» los tendrán en cuenta.';

  @override
  String get interestTestBackToSettings => 'Volver a la configuración';

  @override
  String get interestTestSaving => 'Guardando las respuestas';

  @override
  String interestTestProgress(int current, int total) {
    return '$current de $total';
  }

  @override
  String get interestTestProgressSemantics => 'Progreso del test';

  @override
  String get interestTestSwipeHint =>
      'Desliza a la derecha si te interesa y a la izquierda si no.';

  @override
  String get interestTestLike => 'Me interesa';

  @override
  String get interestTestDislike => 'No me interesa';

  @override
  String get interestTestLoadError =>
      'No hemos podido cargar el test. Vuelve a intentarlo.';

  @override
  String get interestTestSaveError =>
      'No hemos podido guardar las respuestas. Vuelve a intentarlo.';

  @override
  String get interestTestSkip => 'Más tarde';

  @override
  String get interestTestContinue => 'Continuar';

  @override
  String get interestTestReadMore => 'Leer más';

  @override
  String get interestTestReadLess => 'Leer menos';

  @override
  String get interestTestLeaveWithoutSaving => 'Salir sin guardar';

  @override
  String get ratingDeleteTitle => '¿Eliminar la valoración?';

  @override
  String get ratingDeleteBody =>
      'Tu valoración se eliminará y podrás volver a valorar la actividad.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get ratingEdit => 'Modificar la valoración';

  @override
  String ratingOrganizerRated(String name) {
    return 'Ya has valorado a $name';
  }

  @override
  String ratingOrganizerAsk(String name) {
    return '¿Qué tal ha ido el organizador/a $name?';
  }

  @override
  String get ratingActivityRated => 'Ya has valorado esta actividad';

  @override
  String get ratingAsk => '¿Qué tal te ha ido?';

  @override
  String get ratingCancelEdit => 'Cancelar la modificación';

  @override
  String get ratingEditShort => 'Modificar';

  @override
  String get ratingDelete => 'Eliminar la valoración';

  @override
  String ratingScore(int score) {
    return 'Valoración: $score de 5';
  }

  @override
  String ratingStarLabel(int star) {
    String _temp0 = intl.Intl.pluralLogic(
      star,
      locale: localeName,
      other: 'Valora con $star estrellas',
      one: 'Valora con $star estrella',
    );
    return '$_temp0';
  }

  @override
  String ratingStarValue(int star) {
    return '$star de 5';
  }

  @override
  String get ratingSaving => 'Guardando la valoración';

  @override
  String get ratingSaveError =>
      'No hemos podido guardar la valoración. Vuelve a intentarlo.';

  @override
  String get ratingEditError =>
      'No hemos podido modificar la valoración. Vuelve a intentarlo.';

  @override
  String get ratingDeleteError =>
      'No hemos podido eliminar la valoración. Vuelve a intentarlo.';

  @override
  String get ratingGone => 'La valoración ya no existe.';

  @override
  String get agendaLoading => 'Cargando tu agenda';

  @override
  String get agendaEmptyDay => 'No tienes ningún plan para este día.';

  @override
  String get agendaEmptyAll => 'Todavía no te has apuntado a ningún plan.';

  @override
  String get agendaEmptyUpcoming => 'No tienes ningún plan próximo.';

  @override
  String get agendaEmptyHint =>
      'Apúntate a actividades desde Inicio y las verás aquí.';

  @override
  String agendaDayOfTotal(int day, int total) {
    return 'Día $day de $total';
  }

  @override
  String get actPastEvent => 'Esta actividad ya ha pasado';

  @override
  String get agendaUpcomingTitle => 'Próximos planes';

  @override
  String agendaPastSection(int count) {
    return 'Planes pasados ($count)';
  }

  @override
  String get agendaCloseDaySheet => 'Cerrar los planes del día';

  @override
  String get agendaLoadError =>
      'No hemos podido cargar tu agenda. Vuelve a intentarlo.';

  @override
  String get attendanceQuestion => '¿Qué tal fue?';

  @override
  String get attendanceHint =>
      'Dinos si fuiste. Solo quien fue puede valorar la actividad.';

  @override
  String get attendanceYes => 'Sí, fui';

  @override
  String get attendanceNo => 'No fui';

  @override
  String get attendanceLater => 'Más tarde';

  @override
  String get attendanceSaveError =>
      'No hemos podido guardar la respuesta. Vuelve a intentarlo.';

  @override
  String attendanceShowMore(int count) {
    return 'Ver $count más';
  }

  @override
  String attendancePending(int count) {
    return '$count pendientes';
  }

  @override
  String get attendanceShowLess => 'Ver menos';

  @override
  String get attendanceCollapse => 'Plegar «¿Qué tal fue?»';

  @override
  String get attendanceExpand => 'Desplegar «¿Qué tal fue?»';

  @override
  String attendanceThanksYes(String title) {
    return '¡Gracias! Ya puedes valorar «$title».';
  }

  @override
  String get attendanceThanksNo =>
      'De acuerdo, no te lo volveremos a preguntar.';

  @override
  String get attendanceNotStarted => 'Esta actividad todavía no ha empezado.';

  @override
  String get attendanceNotEnrolled => 'Ya no estás apuntado.';

  @override
  String agendaPublishedBy(String name) {
    return 'Publicado por $name';
  }

  @override
  String get agendaSourceOfficial => 'Fuente: Agenda Cultural · Generalitat';

  @override
  String get agendaPreviousMonth => 'Mes anterior';

  @override
  String get agendaNextMonth => 'Mes siguiente';

  @override
  String get agendaDayToday => 'hoy';

  @override
  String get agendaDayWithPlans => 'con planes';

  @override
  String get agendaDayWithoutPlans => 'sin planes';

  @override
  String get actCloseFilter => 'Cerrar el filtro';

  @override
  String get actUpdating => 'Actualizando las actividades';

  @override
  String get actNoneAvailable => 'No hay actividades disponibles.';

  @override
  String get actLoadingZone => 'Cargando las actividades de la zona';

  @override
  String get actFilterDates => 'Fechas';

  @override
  String get actFilterCategories => 'Categorías';

  @override
  String get actFilterMunicipalities => 'Municipios';

  @override
  String get actClearAllFilters => 'Limpiar todos los filtros';

  @override
  String get actCreate => 'Crear actividad';

  @override
  String get actDetailsTitle => 'Actividad';

  @override
  String get actEdit => 'Edita la actividad';

  @override
  String get activityCancel => 'Cancelar la actividad';

  @override
  String get activityCancelling => 'Cancelando…';

  @override
  String get activityCancelTitle => '¿Quieres cancelar la actividad?';

  @override
  String activityCancelBody(String title) {
    return 'Avisaremos a las personas apuntadas a «$title» y ya nadie podrá apuntarse. No se puede deshacer.';
  }

  @override
  String get activityCancelKeep => 'Volver';

  @override
  String get activityCancelConfirm => 'Cancelarla';

  @override
  String get activityCancelledBadge => 'Cancelada';

  @override
  String get activityCancelDone =>
      'Has cancelado la actividad. Hemos avisado a las personas apuntadas.';

  @override
  String get activityCancelFinished =>
      'La actividad ya ha empezado o ha terminado: no se puede cancelar.';

  @override
  String get activityCancelNotAllowed =>
      'Solo quien ha creado la actividad puede cancelarla.';

  @override
  String get activityCancelError =>
      'No hemos podido cancelar la actividad. Vuelve a intentarlo.';

  @override
  String get actNotFound => 'No hemos encontrado esta actividad.';

  @override
  String get actAbout => 'Sobre la actividad';

  @override
  String get actNoDescription => 'Aún no hay una descripción disponible.';

  @override
  String get actPracticalInfo => 'Información práctica';

  @override
  String get actOriginalLinkSoon => 'Enlace original disponible próximamente';

  @override
  String get actOriginalLink => 'Consultar información original';

  @override
  String get actChatNeedsEnrollment =>
      'Apúntate a la actividad para poder hablar en el chat.';

  @override
  String get actChat => 'Chat de la actividad';

  @override
  String get actChatHint =>
      'Habla con las personas que también se han apuntado.';

  @override
  String get chatEmpty =>
      'Todavía no hay mensajes. ¡Saluda a las personas que irán!';

  @override
  String get chatLoadError =>
      'No hemos podido cargar los mensajes. Vuelve a intentarlo.';

  @override
  String get chatNotEnrolled =>
      'Solo las personas apuntadas a la actividad pueden usar el chat.';

  @override
  String get chatOlder => 'Ver mensajes anteriores';

  @override
  String get chatInputHint => 'Escribe un mensaje';

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatSendError =>
      'No se ha podido enviar el mensaje. Vuelve a intentarlo.';

  @override
  String get chatMessageTooLong =>
      'El mensaje es demasiado largo. Hazlo más corto.';

  @override
  String get chatBackToActivity => 'Volver a la ficha';

  @override
  String get chatYou => 'Tú';

  @override
  String get actPublishedBy => 'Publicado por';

  @override
  String get actReliabilityNone =>
      'Fiabilidad del organizador: sin valoraciones';

  @override
  String actReliabilityOutOfFive(String value) {
    return 'Fiabilidad del organizador: $value sobre 5';
  }

  @override
  String actReliabilityChip(String value) {
    return 'Fiabilidad $value';
  }

  @override
  String get actViewProfile => 'Ver perfil';

  @override
  String get actSearchTitle => 'Búsqueda';

  @override
  String get actSearchHint => 'Busca actividades…';

  @override
  String get actSearchLabel => 'Busca actividades';

  @override
  String get actClearSearch => 'Borrar la búsqueda';

  @override
  String get actSegActivities => 'Actividades';

  @override
  String get actSegPeople => 'Personas';

  @override
  String get actSearchPromptTitle => '¿Qué actividad buscas?';

  @override
  String get actSearchPromptBody =>
      'Escribe el nombre de una actividad o un municipio.';

  @override
  String get actSearching => 'Buscando actividades';

  @override
  String actFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actividades encontradas',
      one: '1 actividad encontrada',
    );
    return '$_temp0';
  }

  @override
  String get actNoResultsTitle => 'No hemos encontrado actividades';

  @override
  String get actNoResultsBody => 'Prueba con otras palabras.';

  @override
  String get actMapLabel => 'Mapa de actividades';

  @override
  String get actLegend => 'Leyenda';

  @override
  String get actLegendOfficial => 'Actividad de la Agenda Cultural';

  @override
  String get actLegendCommunity => 'Publicada por un usuario';

  @override
  String get actLegendFriend => 'Publicada por una amistad';

  @override
  String get actLegendCluster => 'Varias actividades cerca: toca para verlas';

  @override
  String actWithoutLocation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actividades no tienen ubicación y no aparecen en el mapa.',
      one: '1 actividad no tiene ubicación y no aparece en el mapa.',
    );
    return '$_temp0';
  }

  @override
  String get mapMyLocation => 'Mi ubicación';

  @override
  String get mapYouAreHere => 'Dónde estás';

  @override
  String get mapLocateError =>
      'No hemos podido encontrar dónde estás. Vuelve a intentarlo.';

  @override
  String get mapLocateDenied =>
      'Para ver dónde estás, tienes que permitir que AProp! use tu ubicación.';

  @override
  String get mapLocateDeniedForever =>
      'Has denegado el acceso a la ubicación. Puedes activarlo en los ajustes.';

  @override
  String get mapLocateSettings => 'Ajustes';

  @override
  String get mapLocateBrowserDenied =>
      'El navegador no deja ver dónde estás. Puedes permitirlo desde el icono junto a la dirección.';

  @override
  String get mapLocationDisabled =>
      'La ubicación del dispositivo está desactivada.';

  @override
  String get mapLocationEnable => 'Activar';

  @override
  String actInThisPlace(int count) {
    return '$count actividades en este lugar';
  }

  @override
  String actPublishedByName(String name) {
    return 'Publicado por $name';
  }

  @override
  String get actViewActivity => 'Ver actividad';

  @override
  String get actFriendBadge => 'Amistad';

  @override
  String get actCategoriesTitle => 'Categorías';

  @override
  String get actCategoriesSubtitle => 'Puedes elegir más de una categoría';

  @override
  String get categoriesAll => 'Todas las categorías';

  @override
  String categoriesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías seleccionadas',
      one: '1 categoría seleccionada',
    );
    return '$_temp0';
  }

  @override
  String get actCategoriesLoading => 'Cargando categorías';

  @override
  String get actCategoriesEmpty =>
      'No hay categorías disponibles. Puedes consultar todas las actividades.';

  @override
  String get actCategoriesSearch => 'Busca una categoría';

  @override
  String get actCategoriesNoMatch =>
      'Ninguna categoría coincide con la búsqueda.';

  @override
  String get actMunicipalitiesTitle => 'Municipios';

  @override
  String get actMunicipalitiesSubtitle =>
      'Primero, los que tienen más actividades en la zona del mapa. Puedes elegir más de uno.';

  @override
  String get actMunicipalitiesSearch => 'Busca un municipio';

  @override
  String get actMunicipalitiesEmpty =>
      'No hay municipios en la zona del mapa. Muévelo o aléjalo para ver más.';

  @override
  String get actMunicipalitiesNoMatch =>
      'Ningún municipio coincide con la búsqueda.';

  @override
  String actMunicipalitiesShowMore(int count) {
    return 'Mostrar $count más';
  }

  @override
  String actMunicipalityActivityCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actividades',
      one: '1 actividad',
      zero: 'ninguna actividad',
    );
    return '$_temp0';
  }

  @override
  String get municipalitiesAll => 'Todos los municipios';

  @override
  String municipalitiesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count municipios seleccionados',
      one: '1 municipio seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get actDatesTitle => 'Fechas';

  @override
  String get actDatesSubtitle => 'Elige un día o un intervalo';

  @override
  String get actPresetToday => 'Hoy';

  @override
  String get actPresetTomorrow => 'Mañana';

  @override
  String get actPresetWeekend => 'Este fin de semana';

  @override
  String get actDayToday => 'hoy';

  @override
  String get actClearFilters => 'Limpiar filtros';

  @override
  String get actNoMatchLoaded =>
      'Ninguna coincidencia entre las actividades cargadas';

  @override
  String get actNoMatchFilters => 'No hay actividades con estos filtros';

  @override
  String get actTryOther => 'Prueba con otras fechas o categorías.';

  @override
  String get actNoMatchZone =>
      'No hay actividades con estos filtros en esta zona.';

  @override
  String actUncategorised(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count actividades sin categoría informada no se incluyen en este filtro.',
      one: '1 actividad sin categoría informada no se incluye en este filtro.',
    );
    return '$_temp0';
  }

  @override
  String get actClear => 'Limpiar';

  @override
  String get actApply => 'Aplicar';

  @override
  String actLoadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actividades cargadas',
      one: '1 actividad cargada',
    );
    return '$_temp0';
  }

  @override
  String get actLoadingMore => 'Cargando más actividades';

  @override
  String get actLoadMore => 'Cargar más actividades';

  @override
  String get enrollLeaving => 'Desapuntando…';

  @override
  String get enrollLeave => 'Desapúntame';

  @override
  String get enrollSigningUp => 'Apuntando…';

  @override
  String get enrollLoading => 'Cargando…';

  @override
  String get enrollSignUp => 'Me apunto';

  @override
  String get enrollLeavingSemantics => 'Desapuntándote de la actividad';

  @override
  String get enrollSigningUpSemantics => 'Apuntándote a la actividad';

  @override
  String get enrollCheckingSemantics => 'Consultando tus planes';

  @override
  String enrollLeaveTooltip(String title) {
    return 'Desapuntarme de $title';
  }

  @override
  String get enrollRecheckTooltip => 'Volver a consultar tus planes';

  @override
  String enrollSignUpTooltip(String title) {
    return 'Apuntarme a $title';
  }

  @override
  String get enrollHelperEnrolled => 'Este plan ya está en tu agenda.';

  @override
  String get enrollHelperNot => 'Añade este plan a tu agenda.';

  @override
  String enrollLeftSnack(String title) {
    return 'Te has desapuntado de «$title».';
  }

  @override
  String get enrollUndo => 'Deshacer';

  @override
  String get enrollBadge => 'Apuntado';

  @override
  String get enrollLoadError =>
      'No hemos podido consultar tus planes. Vuelve a intentarlo.';

  @override
  String get enrollSignUpError =>
      'No hemos podido apuntarte. Vuelve a intentarlo.';

  @override
  String get enrollLeaveError =>
      'No hemos podido desapuntarte. Vuelve a intentarlo.';

  @override
  String get pickerMapLabel => 'Mapa para marcar el lugar de la actividad';

  @override
  String get pickerTapToAdjust => 'Toca para ajustar el punto';

  @override
  String get startSheetTitle => 'Fecha y hora de inicio';

  @override
  String get startSheetError => 'El inicio debe ser posterior a ahora.';

  @override
  String get endSheetTitle => 'Fecha y hora de fin';

  @override
  String get endSheetError => 'El fin debe ser posterior al inicio.';

  @override
  String get wheelDay => 'Día';

  @override
  String get wheelMonth => 'Mes';

  @override
  String get wheelYear => 'Año';

  @override
  String get wheelTime => 'Hora';

  @override
  String get done => 'Hecho';

  @override
  String get priceFree => 'Gratis';

  @override
  String get actLoadCategoriesError => 'No hemos podido cargar las categorías.';

  @override
  String get actLoadError =>
      'No hemos podido cargar las actividades. Vuelve a intentarlo.';

  @override
  String get actLoadMoreError =>
      'No hemos podido cargar más actividades. Vuelve a intentarlo.';

  @override
  String get actLoadZoneError =>
      'No hemos podido cargar las actividades de esta zona. Vuelve a intentarlo.';

  @override
  String get actLoadDetailError =>
      'No hemos podido cargar la actividad. Vuelve a intentarlo.';

  @override
  String get actSearchError =>
      'No hemos podido buscar las actividades. Vuelve a intentarlo.';

  @override
  String get discoverSearchField => 'Busca actividades o personas';

  @override
  String get discoverLoading => 'Cargando propuestas';

  @override
  String get discoverEmptyTitle => 'Aún no hay propuestas';

  @override
  String get discoverEmptyBody =>
      'Puedes buscar actividades o volver a intentarlo más tarde.';

  @override
  String get discoverForYou => 'Para ti';

  @override
  String get discoverByInterests => 'Según tus intereses';

  @override
  String get discoverStarter => 'Una selección para empezar';

  @override
  String get discoverNoRecommendations => 'No hay recomendaciones disponibles.';

  @override
  String get discoverRecommendationsAfterTest =>
      'Las recomendaciones estarán disponibles cuando hayas completado el test de intereses.';

  @override
  String get discoverRecommendationsError =>
      'No hemos podido cargar las recomendaciones.';

  @override
  String get discoverFeatured => 'Destacadas';

  @override
  String get discoverNoFeatured => 'No hay actividades destacadas.';

  @override
  String get discoverFeaturedError =>
      'No hemos podido cargar las actividades destacadas.';

  @override
  String get discoverGetToKnowYou => 'Conozcamos tus gustos';

  @override
  String get discoverLoadError =>
      'No hemos podido cargar las propuestas. Vuelve a intentarlo.';

  @override
  String get createLocationEmpty =>
      'Escribe el municipio o toca el mapa para marcar el lugar.';

  @override
  String get createLocationApproximate =>
      'Marcador en el centro del municipio: toca el lugar exacto.';

  @override
  String get createLocationMarked =>
      'Lugar marcado. Puedes volver a tocar el mapa para cambiarlo.';

  @override
  String get createTitleEdit => 'Edita la actividad';

  @override
  String get createTitleNew => 'Crea una actividad';

  @override
  String get createFieldTitle => 'Título';

  @override
  String get createFieldDescription => 'Descripción';

  @override
  String get createFieldCategory => 'Categoría';

  @override
  String get createCategoriesLoading => 'Cargando las categorías';

  @override
  String get createFieldStart => 'Fecha y hora de inicio';

  @override
  String get createPickStart => 'Elige la fecha y la hora';

  @override
  String get createFieldEnd => 'Fecha y hora de fin (opcional)';

  @override
  String get createRemoveEnd => 'Quita la fecha de fin';

  @override
  String get createPickStartFirst => 'Elige primero el inicio';

  @override
  String get createNoEnd => 'Sin fecha de fin';

  @override
  String get createFieldMunicipality => 'Municipio (opcional)';

  @override
  String get createFieldDirections => 'Indicaciones (opcional)';

  @override
  String get createDirectionsHint =>
      'Por ejemplo: entrada por el patio, 2.º piso';

  @override
  String get createFieldPrice => 'Precio (opcional)';

  @override
  String get createPriceHelperUnknown =>
      'Si lo dejas vacío, no cambia. Escribe 0 si es gratuita.';

  @override
  String get createPriceHelper => 'Déjalo vacío si es gratuita.';

  @override
  String get createPublishing => 'Publicando';

  @override
  String get createSaveChanges => 'Guardar los cambios';

  @override
  String get createPublish => 'Publicar';

  @override
  String get createCoverSemantics => 'Imagen de portada. Cambia la imagen';

  @override
  String get createChangeImage => 'Cambia la imagen';

  @override
  String get createCoverTitle => 'Imagen de portada';

  @override
  String get createUploadSoonTooltip =>
      'Subir fotos estará disponible próximamente';

  @override
  String get createUploadSoon => 'Sube una foto (próximamente)';

  @override
  String get createOrPickOurs => 'O elige una de las nuestras';

  @override
  String get createUploadPhoto => 'Sube una foto';

  @override
  String get createCoverTooBig =>
      'La foto es demasiado grande: como máximo, 5 MB.';

  @override
  String get createCoverWrongFormat => 'Elige una foto JPG, PNG o WebP.';

  @override
  String get createCoverUploadError =>
      'Se ha guardado la actividad, pero no se ha podido subir la portada. Vuelve a intentarlo editándola.';

  @override
  String createImageOption(int number) {
    return 'Imagen $number';
  }

  @override
  String get createPublishError =>
      'No hemos podido publicar la actividad. Vuelve a intentarlo.';

  @override
  String get createUpdateError =>
      'No hemos podido guardar los cambios. Vuelve a intentarlo.';

  @override
  String get createCategoryRequired => 'Elige una categoría.';

  @override
  String get createPriceInvalid =>
      'Escribe un precio válido, por ejemplo 12,50.';

  @override
  String get createTitleRequired => 'Escribe el título.';

  @override
  String createMaxChars(int max) {
    return 'Máximo $max caracteres.';
  }

  @override
  String get createDescriptionRequired => 'Escribe una descripción.';

  @override
  String get createStartRequired => 'Elige la fecha y la hora de inicio.';

  @override
  String get navHome => 'Inicio';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navDiscover => 'Descubre';

  @override
  String get navMap => 'Mapa';

  @override
  String get navNotifications => 'Avisos';

  @override
  String get navProfile => 'Perfil';

  @override
  String get shareDialogBody => 'Comparte tu nombre de usuario de AProp!';

  @override
  String get shareCancel => 'Cancelar';

  @override
  String get shareCopied => 'Nombre de usuario copiado';

  @override
  String get shareCopyError => 'No hemos podido copiar el nombre de usuario.';

  @override
  String get shareCopying => 'Copiando…';

  @override
  String get shareCopy => 'Copiar nombre de usuario';

  @override
  String get assistantOpenTooltip => 'Abrir el asistente';

  @override
  String get apiTimeout =>
      'El servidor se está despertando o tarda demasiado en responder. Vuelve a intentarlo.';

  @override
  String get apiNetwork => 'No se ha podido conectar con el servidor.';

  @override
  String get createFieldCategories => 'Categorías';

  @override
  String createCategoriesHint(int max) {
    return 'Elige hasta $max. La primera es la que se ve en las tarjetas.';
  }

  @override
  String createCategoriesMax(int max) {
    return 'Puedes elegir hasta $max categorías.';
  }

  @override
  String get createScheduleNoteLabel => 'Más sobre el horario (opcional)';

  @override
  String get createScheduleNoteHint =>
      'Por ejemplo: duración aproximada de 1 hora';

  @override
  String get createScheduleNoteHelper =>
      'La hora de inicio y de fin ya se añade sola.';

  @override
  String get createModality => 'Modalidad';

  @override
  String get createModalityBoth => 'Las dos';

  @override
  String get createOnlineUrlLabel => 'Enlace para conectarse (opcional)';

  @override
  String get createOnlineUrlInvalid =>
      'Introduce un enlace que empiece por https://.';

  @override
  String get createPermanentHint => 'Por ejemplo, una exposición fija.';

  @override
  String get actPermanent => 'Actividad permanente';

  @override
  String get modalityInPerson => 'Presencial';

  @override
  String get modalityOnline => 'En línea';

  @override
  String get modalityMixed => 'Presencial y en línea';

  @override
  String actUntil(String date) {
    return 'Hasta el $date';
  }

  @override
  String get actLinks => 'Enlaces';

  @override
  String get actLinkJoin => 'Enlace para conectarse';

  @override
  String get actLinkWebsite => 'Web de la actividad';

  @override
  String get actLinkAccess => 'Información de acceso';

  @override
  String actLinkCopy(String name) {
    return 'Copiar el enlace: $name';
  }

  @override
  String get actLinkCopied => 'Enlace copiado.';

  @override
  String get actLinkOpenError => 'No se ha podido abrir el enlace.';

  @override
  String actMoreCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías más',
      one: '1 categoría más',
    );
    return '$_temp0';
  }

  @override
  String get userSearchHint => 'Nombre o nombre de usuario';

  @override
  String get userSearchLabel => 'Buscar personas';

  @override
  String get userSearchPromptTitle => '¿A quién quieres encontrar?';

  @override
  String get userSearchPromptBody =>
      'Escribe un nombre o un nombre de usuario.';

  @override
  String get userSearchSearching => 'Buscando personas';

  @override
  String get userSearchError =>
      'No hemos podido buscar personas. Vuelve a intentarlo.';

  @override
  String get userSearchNoResultsTitle => 'No hemos encontrado a nadie';

  @override
  String get userSearchNoResultsBody =>
      'Prueba otro nombre o nombre de usuario.';

  @override
  String userSearchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas encontradas',
      one: '1 persona encontrada',
    );
    return '$_temp0';
  }

  @override
  String userSearchLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas cargadas',
      one: '1 persona cargada',
    );
    return '$_temp0';
  }

  @override
  String get userSearchLoadMore => 'Cargar más personas';

  @override
  String get userSearchMoreError =>
      'No hemos podido cargar más personas. Vuelve a intentarlo.';

  @override
  String userSearchTooLong(int limit) {
    return 'La búsqueda puede tener como máximo $limit caracteres.';
  }

  @override
  String get friendRemove => 'Eliminar amistad';

  @override
  String get friendRemoveTitle => '¿Eliminar esta amistad?';

  @override
  String friendRemoveMessage(String name) {
    return '¿Quieres eliminar la amistad con $name?';
  }

  @override
  String friendRemoveSuccess(String name) {
    return 'Has eliminado la amistad con $name.';
  }

  @override
  String get friendRemoveError =>
      'No hemos podido eliminar la amistad. Vuelve a intentarlo.';

  @override
  String get friendRemoving => 'Eliminando la amistad';

  @override
  String friendRemoveFrom(String name) {
    return 'Eliminar la amistad con $name';
  }

  @override
  String get friendOptions => 'Opciones de amistad';

  @override
  String get languagePickerTitle => 'Elige tu idioma';

  @override
  String get languagePickerSubtitle =>
      'Puedes cambiarlo cuando quieras desde la configuración.';

  @override
  String get languagePickerContinue => 'Continuar';

  @override
  String get languagePickerSelectedSemantics => 'Idioma seleccionado';

  @override
  String get blockedLoading => 'Cargando usuarios bloqueados';

  @override
  String get blockedLoadError =>
      'No hemos podido cargar los usuarios bloqueados. Vuelve a intentarlo.';

  @override
  String get blockedEmptyTitle => 'No tienes usuarios bloqueados';

  @override
  String get blockedEmptyMessage =>
      'Los usuarios que bloquees aparecerán aquí.';

  @override
  String get userBlock => 'Bloquear';

  @override
  String get userUnblock => 'Desbloquear';

  @override
  String get userBlocking => 'Bloqueando al usuario';

  @override
  String get userUnblocking => 'Desbloqueando al usuario';

  @override
  String userBlockTitle(String name) {
    return '¿Bloquear a $name?';
  }

  @override
  String userUnblockTitle(String name) {
    return '¿Desbloquear a $name?';
  }

  @override
  String get userBlockMessage =>
      'No podréis enviaros solicitudes de amistad. Si ya sois amigos, se eliminará la amistad.';

  @override
  String get userUnblockMessage =>
      'Desbloquear no recupera la amistad anterior.';

  @override
  String get userBlockError =>
      'No hemos podido bloquear al usuario. Vuelve a intentarlo.';

  @override
  String get userUnblockError =>
      'No hemos podido desbloquear al usuario. Vuelve a intentarlo.';

  @override
  String userBlockSuccess(String name) {
    return 'Has bloqueado a $name.';
  }

  @override
  String userUnblockSuccess(String name) {
    return 'Has desbloqueado a $name.';
  }

  @override
  String userUnblockFrom(String name) {
    return 'Desbloquear a $name';
  }

  @override
  String get userBlockedState => 'Has bloqueado a este usuario.';

  @override
  String get agendaExportGoogleCalendar => 'Exportar a Google Calendar';

  @override
  String get agendaExportingGoogleCalendar => 'Exportando a Google Calendar…';

  @override
  String get googleCalendarExportEmpty =>
      'No tienes ningún plan pendiente de exportar a Google Calendar.';

  @override
  String googleCalendarExportAllSkipped(int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other:
          'Todos los planes ya se habían exportado a Google Calendar ($skipped omitidos).',
      one: 'El plan ya se había exportado a Google Calendar (1 omitido).',
    );
    return '$_temp0';
  }

  @override
  String googleCalendarExportSuccess(int exported) {
    String _temp0 = intl.Intl.pluralLogic(
      exported,
      locale: localeName,
      other: 'Se han exportado $exported planes a Google Calendar.',
      one: 'Se ha exportado 1 plan a Google Calendar.',
    );
    return '$_temp0';
  }

  @override
  String googleCalendarExportSkippedCount(int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: '$skipped omitidos',
      one: '1 omitido',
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
      other:
          'Se han exportado $exported planes a Google Calendar ($skippedText).',
      one: 'Se ha exportado 1 plan a Google Calendar ($skippedText).',
    );
    return '$_temp0';
  }

  @override
  String get googleCalendarExportCancelled =>
      'Se ha cancelado la exportación a Google Calendar.';

  @override
  String get googleCalendarExportInvalidRequest =>
      'El permiso de Google Calendar no es válido. Vuelve a intentarlo.';

  @override
  String get googleCalendarExportUnauthorized =>
      'Hay que volver a dar permiso a Google Calendar.';

  @override
  String get googleCalendarExportSessionExpired =>
      'La sesión ha caducado. Vuelve a iniciar sesión.';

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
          'No se han podido exportar $failed planes a Google Calendar. Exportados: $exported. Omitidos: $skipped.',
      one:
          'No se ha podido exportar 1 plan a Google Calendar. Exportados: $exported. Omitidos: $skipped.',
    );
    return '$_temp0';
  }

  @override
  String get googleCalendarExportGoogleUnavailable =>
      'Google Calendar no está disponible ahora mismo. Tu agenda de AProp! sigue funcionando con normalidad.';

  @override
  String get googleCalendarExportNetworkError =>
      'No se ha podido conectar para exportar a Google Calendar. Vuelve a intentarlo.';

  @override
  String get googleCalendarExportAuthError =>
      'No hemos podido obtener el permiso de Google Calendar. Vuelve a intentarlo.';

  @override
  String get googleCalendarExportUnavailable =>
      'La exportación a Google Calendar no está configurada en esta plataforma.';

  @override
  String get googleCalendarExportUnexpectedError =>
      'No hemos podido exportar los planes a Google Calendar. Vuelve a intentarlo.';

  @override
  String get settingsGoogleCalendarAutoSync => 'Sincronización automática';

  @override
  String get settingsGoogleCalendarAutoSyncHint =>
      'Añade y quita los planes en Google Calendar automáticamente al apuntarte o desapuntarte.';

  @override
  String get settingsGoogleCalendarAutoSyncActive => 'Activa';

  @override
  String get settingsGoogleCalendarAutoSyncInactive => 'Desactivada';

  @override
  String get googleCalendarAutoSyncActive =>
      'Sincronización automática con Google Calendar activa';

  @override
  String get googleCalendarAutoSyncDisabled =>
      'Se ha desactivado la sincronización automática con Google Calendar.';

  @override
  String get googleCalendarAutoSyncNeedsAuth =>
      'Vuelve a autorizar Google Calendar para seguir sincronizando automáticamente.';

  @override
  String get settingsGoogleCalendarReauthorize => 'Volver a autorizar';

  @override
  String get profileDecorate => 'Decorar';

  @override
  String get profileBadgeSheetTitle => 'Decora tu perfil';

  @override
  String get profileBadgeSheetHint =>
      'Elige el distintivo, el marco y el título que se ven en tu perfil. Cada nivel desbloquea uno nuevo.';

  @override
  String get profileBadgeAutomatic => 'El de mi nivel';

  @override
  String get profileBadgeAutomaticHint => 'Cambia solo cuando subes de nivel';

  @override
  String get frameGreen => 'Marco verde';

  @override
  String get frameRed => 'Marco rojo';

  @override
  String get frameBlue => 'Marco azul';

  @override
  String get framePurple => 'Marco lila';

  @override
  String get frameGold => 'Marco dorado';

  @override
  String badgeLockedAt(String level) {
    return 'Se consigue al ser $level';
  }

  @override
  String get profileCulturalPath => 'Tu camino cultural';

  @override
  String get profileYouAreHere => 'Estás aquí';

  @override
  String profileLevelNumbered(String number, String name) {
    return 'Nivel $number · $name';
  }

  @override
  String profileRewardShort(String frame) {
    return 'Recompensa: $frame';
  }

  @override
  String get profileBadgeSaveError =>
      'No se ha podido cambiar el distintivo. Vuelve a intentarlo.';

  @override
  String get profileBadgeLocked =>
      'Todavía no has desbloqueado este distintivo.';

  @override
  String get settingsRatingReminders => 'Recordatorios para valorar';

  @override
  String get settingsRatingRemindersHint =>
      'Después de ir a una actividad, te recordamos que la valores';

  @override
  String dateWeekdayNoYear(String weekday, int day, String monthOf) {
    return '$weekday $day $monthOf';
  }

  @override
  String get adminTitle => 'AProp! · Administración';

  @override
  String get adminLoginBody => 'Accede con tu cuenta de moderador.';

  @override
  String get adminRestrictedNote =>
      'Acceso restringido a moderadores autorizados. Iniciar sesión no concede permisos de administración.';

  @override
  String get adminCheckingTitle => 'Comprobando el acceso';

  @override
  String get adminCheckingBody =>
      'Estamos comprobando los permisos con el servidor.';

  @override
  String get adminForbiddenTitle => '403 · Acceso denegado';

  @override
  String get adminForbiddenBody =>
      'Esta cuenta no tiene acceso al panel de administración. Contacta con el equipo si necesitas permisos o accede con otra cuenta.';

  @override
  String get adminAccessErrorTitle => 'No hemos podido verificar el acceso';

  @override
  String get adminSessionExpired =>
      'La sesión no es válida o la cuenta no está registrada en el servidor. Cierra sesión y vuelve a entrar con una cuenta de moderador.';

  @override
  String get adminServiceUnavailable =>
      'El servicio de administración todavía no está disponible en este servidor. Vuelve a intentarlo más adelante.';

  @override
  String get adminInvalidResponse =>
      'El servidor no ha devuelto una autorización válida. No se ha abierto el panel.';

  @override
  String get adminSetupErrorTitle => 'No se ha podido iniciar el panel';

  @override
  String get adminSetupErrorBody =>
      'Comprueba la conexión y la configuración de Firebase y de la API. Este panel debe abrirse en un navegador.';

  @override
  String get adminAlerts => 'Alertas';

  @override
  String get adminBacklog => 'Backlog';

  @override
  String get adminUsers => 'Usuarios';

  @override
  String get adminReports => 'Denuncias';

  @override
  String get adminSectionPending => 'Funcionalidad pendiente';

  @override
  String get adminAlertsPending =>
      'Aquí se mostrarán las actividades con alertas de contenido que necesiten revisión. Las herramientas de moderación todavía no están disponibles.';

  @override
  String get adminBacklogPending =>
      'Aquí se podrán revisar las actividades no oficiales pendientes de aprobación. Las herramientas de revisión todavía no están disponibles.';

  @override
  String get adminUsersPending =>
      'Aquí se podrán buscar usuarios y consultar sus cuentas. Las herramientas de moderación de usuarios todavía no están disponibles.';

  @override
  String get adminReportsPending =>
      'Aquí se podrán consultar y resolver las denuncias. Las herramientas de gestión de denuncias todavía no están disponibles.';

  @override
  String get xpHistoryTitle => 'Historial de experiencia';

  @override
  String get xpHistoryLoading => 'Cargando el historial de experiencia';

  @override
  String get xpHistoryEmpty => 'Todavía no tienes historial de experiencia';

  @override
  String get xpHistoryEmptyDetail =>
      'Aquí verás los puntos que ganes con tus acciones en AProp!.';

  @override
  String get xpHistoryLoadError =>
      'No hemos podido cargar el historial de experiencia.';

  @override
  String get xpHistoryMoreError => 'No hemos podido cargar más registros.';

  @override
  String get xpHistoryLoadMore => 'Cargar más registros';

  @override
  String get xpHistoryInterestTest => 'Test de intereses completado';

  @override
  String get xpHistoryAttendance => 'Asistencia confirmada';

  @override
  String get xpHistoryRating => 'Actividad valorada';

  @override
  String get xpHistoryEventCreation => 'Actividad publicada';

  @override
  String get xpHistoryOther => 'Otras acciones';

  @override
  String xpHistoryPoints(int points) {
    return '+$points XP';
  }

  @override
  String get actExternalBadge => 'Externo';

  @override
  String get actSourceTalaia => 'Fuente: Talaia';

  @override
  String get actLegendExternal => 'Externo · Talaia';

  @override
  String get adminBacklogTitle => 'Revisión de actividades no oficiales';

  @override
  String get adminSearchHint =>
      'Título, nombre de usuario o correo del creador';

  @override
  String get adminSearch => 'Buscar';

  @override
  String get adminReviewFilter => 'Estado de revisión';

  @override
  String get adminPending => 'Pendientes';

  @override
  String get adminApproved => 'Revisadas';

  @override
  String get adminWithdrawn => 'Retiradas';

  @override
  String get adminAllStates => 'Todos los estados';

  @override
  String get adminAlertFilter => 'Alertas de contenido';

  @override
  String get adminAllAlerts => 'Con y sin alertas';

  @override
  String get adminWithAlerts => 'Con alertas';

  @override
  String get adminWithoutAlerts => 'Sin alertas';

  @override
  String get adminRefresh => 'Actualizar';

  @override
  String get adminBacklogEmpty => 'No hay actividades con estos filtros.';

  @override
  String get adminScanContinue =>
      'Todavía no se han encontrado coincidencias en las páginas consultadas. Puedes seguir cargando.';

  @override
  String get adminLoadMore => 'Cargar más actividades';

  @override
  String adminBacklogCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actividades pendientes de revisión en total',
      one: '1 actividad pendiente de revisión en total',
    );
    return '$_temp0';
  }

  @override
  String adminResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados con estos filtros',
      one: '1 resultado con estos filtros',
    );
    return '$_temp0';
  }

  @override
  String get adminViewEvent => 'Ver actividad';

  @override
  String get adminBackToBacklog => 'Volver al backlog';

  @override
  String get adminReviewPending => 'Pendiente de revisión';

  @override
  String get adminReviewApproved => 'Revisada';

  @override
  String get adminReviewWithdrawn => 'Retirada';

  @override
  String get adminStateActive => 'Activa';

  @override
  String get adminStateCancelled => 'Cancelada';

  @override
  String get adminStateWithdrawn => 'Retirada por moderación';

  @override
  String get adminTextAlert => 'Alerta de texto';

  @override
  String get adminImageAlert => 'Alerta de imagen';

  @override
  String get adminAlertsUnknown => 'Análisis de alertas no disponible';

  @override
  String get adminNoAlerts => 'Sin alertas registradas';

  @override
  String adminReportsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count denuncias pendientes',
      one: '1 denuncia pendiente',
    );
    return '$_temp0';
  }

  @override
  String get adminCreator => 'Creador/a';

  @override
  String get adminCreatedAt => 'Publicada';

  @override
  String get adminSchedule => 'Fechas de la actividad';

  @override
  String get adminDescription => 'Descripción';

  @override
  String get adminLocation => 'Ubicación';

  @override
  String get adminReportsTitle => 'Denuncias de la actividad';

  @override
  String get adminNoReports =>
      'No se han recibido denuncias de esta actividad.';

  @override
  String get adminReportsStale =>
      'Actualiza la ficha para consultar las denuncias después del cambio.';

  @override
  String get adminReportPending => 'Pendiente';

  @override
  String get adminReportAccepted => 'Aceptada';

  @override
  String get adminReportRejected => 'Rechazada';

  @override
  String get adminExOfficio => 'Denuncia de oficio';

  @override
  String get adminDeletedReporter => 'Cuenta eliminada';

  @override
  String get adminReviewedBy => 'Revisada por';

  @override
  String get adminOwnEvent =>
      'No puedes aprobar ni retirar una actividad creada por ti.';

  @override
  String get adminApprove => 'Aprobar';

  @override
  String get adminWithdraw => 'Retirar actividad';

  @override
  String get adminWithdrawalTitle => '¿Retirar esta actividad?';

  @override
  String get adminWithdrawalBody =>
      'La actividad dejará de estar disponible. El servidor registrará el motivo y avisará a las personas afectadas.';

  @override
  String get adminReason => 'Motivo de la retirada';

  @override
  String get adminReasonInvalid =>
      'Escribe un motivo de entre 1 y 1000 caracteres.';

  @override
  String get adminApproveDone => 'Actividad aprobada.';

  @override
  String get adminWithdrawDone => 'Actividad retirada.';

  @override
  String get adminModerationNotFound => 'La actividad ya no está disponible.';

  @override
  String get adminModerationConflict =>
      'La actividad ha cambiado o ya se ha retirado. Actualiza la ficha antes de continuar.';

  @override
  String get adminModerationInvalid =>
      'La petición no es válida para esta actividad. Actualiza la ficha y revisa los datos.';

  @override
  String get adminModerationNetwork =>
      'No hemos podido confirmar la respuesta del servidor. Actualiza antes de repetir una acción.';

  @override
  String get adminAlertsUnavailable =>
      'El servidor todavía no devuelve los datos de alertas necesarios para este filtro.';

  @override
  String get adminModerationError =>
      'No hemos podido completar la operación. Vuelve a intentarlo.';

  @override
  String get adminImageUnavailable => 'Imagen no disponible';

  @override
  String get adminNoDescription => 'Sin descripción';

  @override
  String get adminNoLocation => 'Sin ubicación indicada';

  @override
  String get adminResolution => 'Resolución';

  @override
  String get adminAccountState => 'Estado de la cuenta';

  @override
  String get adminAccountActive => 'Activo';

  @override
  String get adminAccountDeactivated => 'Desactivado';

  @override
  String get adminSelfModeration =>
      'No puedes desactivar ni reactivar tu propia cuenta.';

  @override
  String get adminProtectedModerator =>
      'No se puede desactivar a otro moderador. Primero hay que retirarle el rol.';

  @override
  String get adminModerator => 'Moderador/a';

  @override
  String get adminUserSearchHint => 'Busca por usuario, nombre o correo';

  @override
  String get adminUsersReported => 'Con denuncias pendientes';

  @override
  String get adminUsersEmpty => 'No hay usuarios con estos filtros.';

  @override
  String get adminViewUser => 'Ver usuario';

  @override
  String get adminBackToUsers => 'Volver a usuarios';

  @override
  String get adminRegisteredAt => 'Fecha de registro';

  @override
  String adminUserEventsCount(int count) {
    return 'Eventos no oficiales: $count';
  }

  @override
  String adminAcceptedReportsCount(int count) {
    return 'Denuncias de usuario aceptadas: $count';
  }

  @override
  String get adminDeactivation => 'Desactivación de la cuenta';

  @override
  String get adminDeactivate => 'Desactivar cuenta';

  @override
  String get adminReactivate => 'Reactivar cuenta';

  @override
  String get adminDeactivateBody =>
      'Se desactivará la cuenta y se retirarán sus eventos no oficiales. El servidor registrará el motivo y notificará a las personas afectadas.';

  @override
  String get adminReactivateBody =>
      'Se reactivará la cuenta y se restaurarán los eventos que el servidor haya retirado por esta desactivación. ¿Quieres continuar?';

  @override
  String adminDeactivateDone(int count) {
    return 'Cuenta desactivada. Eventos retirados: $count.';
  }

  @override
  String adminReactivateDone(int count) {
    return 'Cuenta reactivada. Eventos restaurados: $count.';
  }

  @override
  String get adminFirebaseSyncPending =>
      'El cambio se ha guardado, pero no se ha podido sincronizar el acceso con Firebase. El equipo debe revisar esta sincronización.';

  @override
  String get adminUserRelatedStale =>
      'El cambio se ha confirmado. Actualiza la ficha para volver a consultar los eventos y las denuncias.';

  @override
  String get adminUserEvents => 'Eventos no oficiales del usuario';

  @override
  String get adminUserNoEvents => 'Este usuario no tiene eventos no oficiales.';

  @override
  String get adminUserReports => 'Denuncias del usuario y de sus eventos';

  @override
  String get adminReportAgainstEvent => 'Denuncia de evento';

  @override
  String get adminReportAgainstUser => 'Denuncia de usuario';

  @override
  String get adminUserRelatedLimit =>
      'La ficha muestra como máximo 50 eventos y 50 denuncias. Puede haber más registros.';

  @override
  String get adminReporter => 'Denunciante';

  @override
  String get adminUserNotFound => 'Este usuario ya no está disponible.';

  @override
  String get adminUserConflict =>
      'El estado de la cuenta ha cambiado. Actualiza la ficha antes de continuar.';

  @override
  String get adminUserInvalid =>
      'La petición no es válida para esta cuenta. Actualiza la ficha y revisa los datos.';

  @override
  String get adminUserReason => 'Motivo de la desactivación';

  @override
  String get activityWithdrawnBadge => 'Retirado';

  @override
  String get activityWithdrawnInfo =>
      'Esta actividad ha sido retirada y ya no está disponible.';

  @override
  String get activityWithdrawnChat =>
      'El chat no está disponible porque la actividad ha sido retirada.';

  @override
  String notifMessageWithdrawnFor(String title) {
    return 'Se ha retirado «$title».';
  }

  @override
  String get authAccountDeactivatedTitle => 'Cuenta desactivada';

  @override
  String get authAccountDeactivatedBody =>
      'Tu cuenta está desactivada y no puedes acceder a AProp!. Si crees que es un error, contacta con el equipo de administración.';

  @override
  String get authClosingSession => 'Cerrando la sesión…';

  @override
  String get authDeactivatedSignOutFailed =>
      'No hemos podido cerrar la sesión. Inténtalo de nuevo. El acceso a la app sigue bloqueado.';

  @override
  String get authRetrySignOut => 'Volver a cerrar la sesión';

  @override
  String get authReturnToLogin => 'Volver a iniciar sesión';

  @override
  String get apiSessionChanged =>
      'La sesión ha cambiado. Vuelve a cargar los datos.';

  @override
  String get adminPriorityAlerts => 'Alertas prioritarias';

  @override
  String get adminPriorityHelp =>
      'Eventos pendientes con alerta automática, ordenados por el servidor. La alerta orienta la revisión; no retira ninguna actividad.';

  @override
  String get adminPendingImages => 'Imágenes pendientes';

  @override
  String get adminPendingImagesHelp =>
      'Analiza las imágenes pendientes para detectar nuevas alertas. El proceso se realiza en este navegador.';

  @override
  String get adminImageScan => 'Analizar imagen';

  @override
  String get adminImageRescan => 'Volver a analizar';

  @override
  String get adminImageAnalyzing => 'Analizando en el navegador…';

  @override
  String get adminImageSaving => 'Guardando resultado…';

  @override
  String get adminImageScanSaved => 'Resultado confirmado por el servidor.';

  @override
  String get adminImageNotScanned => 'Imagen sin analizar';

  @override
  String get adminImageNoWarning => 'Imagen analizada sin alerta';

  @override
  String get adminRevealImage => 'Mostrar imagen';

  @override
  String get adminHideImage => 'Ocultar imagen';

  @override
  String get adminImageHidden => 'Imagen oculta durante la revisión';

  @override
  String get adminImageScanUnavailable =>
      'No se ha podido leer la imagen. Comprueba que sea accesible e inténtalo de nuevo. No se ha guardado ningún resultado.';

  @override
  String get adminImageModelUnavailable =>
      'No se ha podido cargar o ejecutar el modelo local. Vuelve a intentarlo.';

  @override
  String get adminImageScanTimeout =>
      'El análisis ha tardado demasiado. No se ha guardado ningún resultado.';

  @override
  String get adminImageScanUnsupported =>
      'El análisis requiere el panel web con los recursos del clasificador instalados.';

  @override
  String get adminImageScanInvalid =>
      'El modelo no ha devuelto un resultado válido. No se ha guardado ningún resultado.';

  @override
  String get adminImageScanConflict =>
      'La imagen o el estado han cambiado. Actualiza la lista antes de volver a analizarla.';

  @override
  String get adminImageSaveError =>
      'No se ha podido confirmar el guardado. Actualiza para comprobar el resultado antes de repetir el análisis.';

  @override
  String get adminAlertsEmpty => 'No hay actividades en esta cola.';

  @override
  String get adminTextReviewTitle => 'Revisión automática del texto';

  @override
  String get adminTextReasonTitle => 'Motivo de la alerta';

  @override
  String get adminTextReasonMissing =>
      'El servidor no ha proporcionado el motivo de la alerta.';

  @override
  String get adminTextReviewHint =>
      'Es un aviso automático. Revisa el contexto antes de moderar la actividad.';

  @override
  String get adminTextCheckPending => 'Texto pendiente de análisis.';

  @override
  String get adminTextCheckUnknown =>
      'El estado del análisis del texto no está disponible.';

  @override
  String get adminTextWarningStale =>
      'Hay una alerta de texto, pero falta un análisis vigente. Actualiza la información antes de valorar su motivo.';

  @override
  String get adminTextNoAlert => 'Texto analizado sin alerta.';

  @override
  String adminTextRiskScore(String score) {
    return 'Puntuación de riesgo: $score / 1';
  }

  @override
  String adminTextCheckedAt(String date) {
    return 'Analizado: $date';
  }

  @override
  String get reportUser => 'Denunciar usuario';

  @override
  String get reportActivity => 'Denunciar actividad';

  @override
  String get reportOptions => 'Más opciones';

  @override
  String get reportReason => 'Motivo de la denuncia';

  @override
  String get reportReasonHint =>
      'Explica qué ha pasado y por qué quieres denunciarlo.';

  @override
  String get reportExplanation =>
      'Describe el motivo para que el equipo pueda revisar la denuncia. Enviarla no bloquea a la persona ni retira la actividad automáticamente.';

  @override
  String get reportSubmit => 'Enviar denuncia';

  @override
  String get reportSending => 'Enviando denuncia…';

  @override
  String get reportSubmitted => 'Denuncia enviada para su revisión.';

  @override
  String get reportReasonTooLong =>
      'El motivo no puede superar los 1000 caracteres.';

  @override
  String get reportReasonLimit => 'Motivo obligatorio · máximo 1000 caracteres';

  @override
  String get reportAlreadyPending =>
      'Ya tienes una denuncia pendiente de revisión sobre este contenido.';

  @override
  String get reportTargetMissing =>
      'Este perfil o actividad ya no está disponible.';

  @override
  String get reportNotAllowed => 'No puedes denunciar este perfil o actividad.';

  @override
  String get reportReasonInvalid =>
      'Escribe un motivo de entre 1 y 1000 caracteres.';

  @override
  String get reportSessionExpired =>
      'La sesión ha cambiado. Vuelve a iniciar sesión antes de enviar la denuncia.';

  @override
  String get reportUncertain =>
      'No hemos podido confirmar el envío. Conservamos el motivo; si vuelves a enviarlo, el servidor comprobará si ya hay una denuncia pendiente.';

  @override
  String get adminReportOwn =>
      'No puedes resolver denuncias contra ti o contra actividades creadas por ti.';

  @override
  String get adminReportMissing => 'Esta denuncia ya no está disponible.';

  @override
  String get adminReportConflict =>
      'La denuncia ya se ha resuelto o ha cambiado. Actualiza antes de continuar.';

  @override
  String get adminReportStatusFilter => 'Estado de la denuncia';

  @override
  String get adminReportTypeFilter => 'Tipo';

  @override
  String get adminReportAllTypes => 'Todos los tipos';

  @override
  String get adminReportEvents => 'Actividades';

  @override
  String get adminReportsEmpty => 'No hay denuncias con estos filtros.';

  @override
  String adminReportTotal(int count) {
    return 'Denuncias en total: $count';
  }

  @override
  String adminReportNumber(int id) {
    return 'Denuncia #$id';
  }

  @override
  String get adminReportTargetMissing =>
      'El contenido denunciado ya no está disponible o falta información para moderarlo.';

  @override
  String get adminReportsMore => 'Cargar más denuncias';

  @override
  String get adminBackToReports => 'Volver a denuncias';

  @override
  String get adminReportTarget => 'Contenido denunciado';

  @override
  String get adminReportOpenTarget => 'Ver ficha completa';

  @override
  String get adminReportResolved => 'Resolución confirmada por el servidor.';

  @override
  String get adminReportAccept => 'Aceptar denuncia';

  @override
  String get adminReportReject => 'Rechazar denuncia';

  @override
  String get adminReportRejectBody =>
      'La denuncia quedará rechazada. Esta decisión no retirará la actividad ni desactivará la cuenta.';

  @override
  String get adminReportAcceptUserBody =>
      'Aceptar la denuncia dejará esta cuenta desactivada y sus actividades no oficiales retiradas.';

  @override
  String get adminReportAcceptEventBody =>
      'Aceptar la denuncia dejará esta actividad retirada.';

  @override
  String get agendaChooseDay => 'Elegir día';

  @override
  String get agendaChangeDay => 'Cambiar día';

  @override
  String get agendaChooseDayHelp => 'Elige el día al que quieres ir';

  @override
  String agendaChooseDayTooltip(String title) {
    return 'Elegir el día previsto para $title';
  }
}
