import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'DimensionaPro'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In es, this message translates to:
  /// **'Iniciar Sesión'**
  String get login;

  /// No description provided for @register.
  ///
  /// In es, this message translates to:
  /// **'Registrarse'**
  String get register;

  /// No description provided for @email.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get email;

  /// No description provided for @password.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get password;

  /// No description provided for @name.
  ///
  /// In es, this message translates to:
  /// **'Nombre completo'**
  String get name;

  /// No description provided for @forgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPassword;

  /// No description provided for @noAccount.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta?'**
  String get noAccount;

  /// No description provided for @hasAccount.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta?'**
  String get hasAccount;

  /// No description provided for @home.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get home;

  /// No description provided for @calculator.
  ///
  /// In es, this message translates to:
  /// **'Calculadora'**
  String get calculator;

  /// No description provided for @materials.
  ///
  /// In es, this message translates to:
  /// **'Materiales'**
  String get materials;

  /// No description provided for @history.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get history;

  /// No description provided for @profile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profile;

  /// No description provided for @catalog.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get catalog;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get settings;

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logout;

  /// No description provided for @calculate.
  ///
  /// In es, this message translates to:
  /// **'Calcular'**
  String get calculate;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @exportPdf.
  ///
  /// In es, this message translates to:
  /// **'Exportar PDF'**
  String get exportPdf;

  /// No description provided for @projectName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del proyecto'**
  String get projectName;

  /// No description provided for @totalCost.
  ///
  /// In es, this message translates to:
  /// **'Costo total'**
  String get totalCost;

  /// No description provided for @quantity.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get quantity;

  /// No description provided for @unitPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio unitario'**
  String get unitPrice;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @currency.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get currency;

  /// No description provided for @concrete.
  ///
  /// In es, this message translates to:
  /// **'Concreto'**
  String get concrete;

  /// No description provided for @masonry.
  ///
  /// In es, this message translates to:
  /// **'Mampostería'**
  String get masonry;

  /// No description provided for @paint.
  ///
  /// In es, this message translates to:
  /// **'Pintura'**
  String get paint;

  /// No description provided for @floor.
  ///
  /// In es, this message translates to:
  /// **'Piso / Azulejo'**
  String get floor;

  /// No description provided for @steel.
  ///
  /// In es, this message translates to:
  /// **'Acero / Varilla'**
  String get steel;

  /// No description provided for @area.
  ///
  /// In es, this message translates to:
  /// **'Área (m²)'**
  String get area;

  /// No description provided for @volume.
  ///
  /// In es, this message translates to:
  /// **'Volumen (m³)'**
  String get volume;

  /// No description provided for @length.
  ///
  /// In es, this message translates to:
  /// **'Longitud (m)'**
  String get length;

  /// No description provided for @width.
  ///
  /// In es, this message translates to:
  /// **'Ancho (m)'**
  String get width;

  /// No description provided for @height.
  ///
  /// In es, this message translates to:
  /// **'Altura (m)'**
  String get height;

  /// No description provided for @noCalculations.
  ///
  /// In es, this message translates to:
  /// **'Sin cálculos guardados'**
  String get noCalculations;

  /// No description provided for @recentCalculations.
  ///
  /// In es, this message translates to:
  /// **'Cálculos recientes'**
  String get recentCalculations;

  /// No description provided for @quickAccess.
  ///
  /// In es, this message translates to:
  /// **'Accesos rápidos'**
  String get quickAccess;

  /// No description provided for @hello.
  ///
  /// In es, this message translates to:
  /// **'¡Hola'**
  String get hello;

  /// No description provided for @whatToCalculate.
  ///
  /// In es, this message translates to:
  /// **'¿Qué vas a calcular hoy?'**
  String get whatToCalculate;

  /// No description provided for @budgets.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos'**
  String get budgets;

  /// No description provided for @totalEstimated.
  ///
  /// In es, this message translates to:
  /// **'Total estimado'**
  String get totalEstimated;

  /// No description provided for @role.
  ///
  /// In es, this message translates to:
  /// **'Perfil profesional'**
  String get role;

  /// No description provided for @contractor.
  ///
  /// In es, this message translates to:
  /// **'Contratista'**
  String get contractor;

  /// No description provided for @engineer.
  ///
  /// In es, this message translates to:
  /// **'Ingeniero'**
  String get engineer;

  /// No description provided for @architect.
  ///
  /// In es, this message translates to:
  /// **'Arquitecto'**
  String get architect;

  /// No description provided for @other.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get other;

  /// No description provided for @confirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmPassword;

  /// No description provided for @passwordsNoMatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden'**
  String get passwordsNoMatch;

  /// No description provided for @sendEmail.
  ///
  /// In es, this message translates to:
  /// **'Enviar correo'**
  String get sendEmail;

  /// No description provided for @emailSent.
  ///
  /// In es, this message translates to:
  /// **'¡Correo enviado!'**
  String get emailSent;

  /// No description provided for @recoverPassword.
  ///
  /// In es, this message translates to:
  /// **'Recuperar Contraseña'**
  String get recoverPassword;

  /// No description provided for @notes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get notes;

  /// No description provided for @result.
  ///
  /// In es, this message translates to:
  /// **'Resultado'**
  String get result;

  /// No description provided for @bags.
  ///
  /// In es, this message translates to:
  /// **'bolsas'**
  String get bags;

  /// No description provided for @m3.
  ///
  /// In es, this message translates to:
  /// **'m³'**
  String get m3;

  /// No description provided for @m2.
  ///
  /// In es, this message translates to:
  /// **'m²'**
  String get m2;

  /// No description provided for @kg.
  ///
  /// In es, this message translates to:
  /// **'kg'**
  String get kg;

  /// No description provided for @pieces.
  ///
  /// In es, this message translates to:
  /// **'piezas'**
  String get pieces;

  /// No description provided for @liters.
  ///
  /// In es, this message translates to:
  /// **'litros'**
  String get liters;

  /// No description provided for @addMaterial.
  ///
  /// In es, this message translates to:
  /// **'Agregar material'**
  String get addMaterial;

  /// No description provided for @materialName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del material'**
  String get materialName;

  /// No description provided for @unit.
  ///
  /// In es, this message translates to:
  /// **'Unidad'**
  String get unit;

  /// No description provided for @category.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get category;

  /// No description provided for @price.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get price;

  /// No description provided for @updateProfile.
  ///
  /// In es, this message translates to:
  /// **'Actualizar perfil'**
  String get updateProfile;

  /// No description provided for @createAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear Cuenta'**
  String get createAccount;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
