import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
    Locale('om'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'FarmWise'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Every crop gets an answer.'**
  String get appTagline;

  /// No description provided for @a00Checking.
  ///
  /// In en, this message translates to:
  /// **'Opening FarmWise…'**
  String get a00Checking;

  /// No description provided for @a00CheckingLabel.
  ///
  /// In en, this message translates to:
  /// **'Checking session'**
  String get a00CheckingLabel;

  /// No description provided for @a00RetryMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check your session. Check your connection and try again.'**
  String get a00RetryMessage;

  /// No description provided for @a00TryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get a00TryAgain;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @a01Title.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get a01Title;

  /// No description provided for @a01Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your assigned phone number and password.'**
  String get a01Subtitle;

  /// No description provided for @a01PhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get a01PhoneLabel;

  /// No description provided for @a01PhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get a01PhoneHint;

  /// No description provided for @a01PasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get a01PasswordLabel;

  /// No description provided for @a01PasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get a01PasswordHint;

  /// No description provided for @a01ShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get a01ShowPassword;

  /// No description provided for @a01HidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get a01HidePassword;

  /// No description provided for @a01Submit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get a01Submit;

  /// No description provided for @a01PhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number.'**
  String get a01PhoneRequired;

  /// No description provided for @a01PasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get a01PasswordRequired;

  /// No description provided for @a01ErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Phone number or password is incorrect.'**
  String get a01ErrorInvalid;

  /// No description provided for @a01ErrorExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again to continue.'**
  String get a01ErrorExpired;

  /// No description provided for @a01ErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute and try again.'**
  String get a01ErrorRateLimited;

  /// No description provided for @a01ErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach FarmWise. Check your connection and try again.'**
  String get a01ErrorUnavailable;

  /// No description provided for @a01ErrorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This account can\'t use the app. Contact your coordinator.'**
  String get a01ErrorUnsupported;

  /// No description provided for @a01ErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get a01ErrorUnknown;

  /// No description provided for @mockModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Mock data'**
  String get mockModeLabel;

  /// No description provided for @signOutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutDialogTitle;

  /// No description provided for @signOutDialogBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need your phone number and password to sign in again.'**
  String get signOutDialogBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @homePlaceholderFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer home (F01) is built by the crop reporting owner.'**
  String get homePlaceholderFarmer;

  /// No description provided for @homePlaceholderExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert home (E01) is built by the expert review owner.'**
  String get homePlaceholderExpert;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {role}'**
  String signedInAs(String role);

  /// No description provided for @roleFarmer.
  ///
  /// In en, this message translates to:
  /// **'farmer'**
  String get roleFarmer;

  /// No description provided for @roleExpert.
  ///
  /// In en, this message translates to:
  /// **'extension worker'**
  String get roleExpert;

  /// No description provided for @a01NewHere.
  ///
  /// In en, this message translates to:
  /// **'New to FarmWise?'**
  String get a01NewHere;

  /// No description provided for @a01CreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get a01CreateAccount;

  /// No description provided for @a01ErrorPending.
  ///
  /// In en, this message translates to:
  /// **'Your account is waiting for approval. You can sign in once your office approves it.'**
  String get a01ErrorPending;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @a02Title.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get a02Title;

  /// No description provided for @a02Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us how you will use FarmWise.'**
  String get a02Subtitle;

  /// No description provided for @a02Step.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 3: account type'**
  String get a02Step;

  /// No description provided for @a02FarmerTitle.
  ///
  /// In en, this message translates to:
  /// **'I am a farmer'**
  String get a02FarmerTitle;

  /// No description provided for @a02FarmerBody.
  ///
  /// In en, this message translates to:
  /// **'Report crop problems with a photo and get early answers and expert replies.'**
  String get a02FarmerBody;

  /// No description provided for @a02WorkerTitle.
  ///
  /// In en, this message translates to:
  /// **'I am an extension worker'**
  String get a02WorkerTitle;

  /// No description provided for @a02WorkerBody.
  ///
  /// In en, this message translates to:
  /// **'Review cases from your woreda and reply to farmers.'**
  String get a02WorkerBody;

  /// No description provided for @a02WorkerNote.
  ///
  /// In en, this message translates to:
  /// **'Needs approval before you can sign in'**
  String get a02WorkerNote;

  /// No description provided for @a02Continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get a02Continue;

  /// No description provided for @a02HaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get a02HaveAccount;

  /// No description provided for @a02SignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get a02SignIn;

  /// No description provided for @a03FarmerTitle.
  ///
  /// In en, this message translates to:
  /// **'Farmer account'**
  String get a03FarmerTitle;

  /// No description provided for @a03WorkerTitle.
  ///
  /// In en, this message translates to:
  /// **'Extension worker account'**
  String get a03WorkerTitle;

  /// No description provided for @a03Step.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 3'**
  String get a03Step;

  /// No description provided for @a03NameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get a03NameLabel;

  /// No description provided for @a03NameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get a03NameHint;

  /// No description provided for @a03NameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get a03NameRequired;

  /// No description provided for @a03WoredaLabel.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get a03WoredaLabel;

  /// No description provided for @a03WorkerWoredaLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned woreda'**
  String get a03WorkerWoredaLabel;

  /// No description provided for @a03WoredaHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your woreda'**
  String get a03WoredaHint;

  /// No description provided for @a03WoredaRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose your woreda.'**
  String get a03WoredaRequired;

  /// No description provided for @a03WoredaRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get a03WoredaRetry;

  /// No description provided for @a03PasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get a03PasswordHint;

  /// No description provided for @a03PasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get a03PasswordHelper;

  /// No description provided for @a03PasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get a03PasswordTooShort;

  /// No description provided for @a03PhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 9 digits after +251, starting with 9 or 7.'**
  String get a03PhoneInvalid;

  /// No description provided for @a03PhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this phone number already exists. Sign in instead.'**
  String get a03PhoneTaken;

  /// No description provided for @a03CreateFarmer.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get a03CreateFarmer;

  /// No description provided for @a03SubmitWorker.
  ///
  /// In en, this message translates to:
  /// **'Submit for approval'**
  String get a03SubmitWorker;

  /// No description provided for @a03Terms.
  ///
  /// In en, this message translates to:
  /// **'By creating an account you agree to the FarmWise terms.'**
  String get a03Terms;

  /// No description provided for @a04Title.
  ///
  /// In en, this message translates to:
  /// **'You are all set'**
  String get a04Title;

  /// No description provided for @a04Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Your farmer account is ready.'**
  String get a04Subtitle;

  /// No description provided for @a04Next.
  ///
  /// In en, this message translates to:
  /// **'What you can do now'**
  String get a04Next;

  /// No description provided for @a04Item1Title.
  ///
  /// In en, this message translates to:
  /// **'Report a crop problem'**
  String get a04Item1Title;

  /// No description provided for @a04Item1Body.
  ///
  /// In en, this message translates to:
  /// **'Take a photo and describe what you see.'**
  String get a04Item1Body;

  /// No description provided for @a04Item2Title.
  ///
  /// In en, this message translates to:
  /// **'Get an early answer'**
  String get a04Item2Title;

  /// No description provided for @a04Item2Body.
  ///
  /// In en, this message translates to:
  /// **'Preliminary feedback from AI, not a diagnosis.'**
  String get a04Item2Body;

  /// No description provided for @a04Item3Title.
  ///
  /// In en, this message translates to:
  /// **'Hear from an expert'**
  String get a04Item3Title;

  /// No description provided for @a04Item3Body.
  ///
  /// In en, this message translates to:
  /// **'An extension worker in your woreda can reply.'**
  String get a04Item3Body;

  /// No description provided for @a04GoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get a04GoHome;

  /// No description provided for @a05Title.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get a05Title;

  /// No description provided for @a05Subtitle.
  ///
  /// In en, this message translates to:
  /// **'We are checking your details.'**
  String get a05Subtitle;

  /// No description provided for @a05Next.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get a05Next;

  /// No description provided for @a05Step1.
  ///
  /// In en, this message translates to:
  /// **'Details sent'**
  String get a05Step1;

  /// No description provided for @a05Step2.
  ///
  /// In en, this message translates to:
  /// **'Your office confirms your staff ID and woreda'**
  String get a05Step2;

  /// No description provided for @a05Step3.
  ///
  /// In en, this message translates to:
  /// **'You can sign in and review cases'**
  String get a05Step3;

  /// No description provided for @a05Note.
  ///
  /// In en, this message translates to:
  /// **'You can only see cases from the woreda you are approved for.'**
  String get a05Note;

  /// No description provided for @a05BackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get a05BackToSignIn;

  /// No description provided for @a03RegionLabel.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get a03RegionLabel;

  /// No description provided for @a03RegionHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your region'**
  String get a03RegionHint;

  /// No description provided for @a03RegionRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose your region.'**
  String get a03RegionRequired;

  /// No description provided for @a03ZoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get a03ZoneLabel;

  /// No description provided for @a03ZoneHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your zone'**
  String get a03ZoneHint;

  /// No description provided for @a03ZoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose your zone.'**
  String get a03ZoneRequired;

  /// No description provided for @a03AreasLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the list. Check your connection.'**
  String get a03AreasLoadFailed;

  /// No description provided for @a03Search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get a03Search;

  /// No description provided for @a03NoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches. Check the spelling.'**
  String get a03NoMatches;

  /// No description provided for @a03InviteRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your invite code.'**
  String get a03InviteRequired;

  /// No description provided for @a03InviteInvalid.
  ///
  /// In en, this message translates to:
  /// **'This invite code is not valid. Check it, or ask your office for a new one.'**
  String get a03InviteInvalid;

  /// No description provided for @oSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get oSkip;

  /// No description provided for @oNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get oNext;

  /// No description provided for @oProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String oProgress(int current, int total);

  /// No description provided for @o1Title.
  ///
  /// In en, this message translates to:
  /// **'Show us what is wrong with your crop'**
  String get o1Title;

  /// No description provided for @o1Body.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of the affected leaf or stem and add a few words about what you see.'**
  String get o1Body;

  /// No description provided for @o1PhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Farmer taking a photo of a maize leaf'**
  String get o1PhotoLabel;

  /// No description provided for @o1CardTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo added'**
  String get o1CardTitle;

  /// No description provided for @o1CardBody.
  ///
  /// In en, this message translates to:
  /// **'Maize, example report'**
  String get o1CardBody;

  /// No description provided for @o2Title.
  ///
  /// In en, this message translates to:
  /// **'Get an early answer'**
  String get o2Title;

  /// No description provided for @o2Body.
  ///
  /// In en, this message translates to:
  /// **'Our AI gives a first assessment of the photo. It is a starting point, not a diagnosis.'**
  String get o2Body;

  /// No description provided for @o2PhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Tomato leaf with brown spots'**
  String get o2PhotoLabel;

  /// No description provided for @o2CardLabel.
  ///
  /// In en, this message translates to:
  /// **'Possible issue'**
  String get o2CardLabel;

  /// No description provided for @o2CardResult.
  ///
  /// In en, this message translates to:
  /// **'Example result'**
  String get o2CardResult;

  /// No description provided for @o2CardConfidence.
  ///
  /// In en, this message translates to:
  /// **'Fairly sure'**
  String get o2CardConfidence;

  /// No description provided for @o3Title.
  ///
  /// In en, this message translates to:
  /// **'Hear from an expert near you'**
  String get o3Title;

  /// No description provided for @o3Body.
  ///
  /// In en, this message translates to:
  /// **'An extension worker in your woreda can review your case and reply in the app.'**
  String get o3Body;

  /// No description provided for @o3PhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Extension worker checking a maize leaf with a farmer'**
  String get o3PhotoLabel;

  /// No description provided for @o3CardTitle.
  ///
  /// In en, this message translates to:
  /// **'Extension worker'**
  String get o3CardTitle;

  /// No description provided for @o3CardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your woreda'**
  String get o3CardSubtitle;

  /// No description provided for @o3CardBody.
  ///
  /// In en, this message translates to:
  /// **'Please arrange a field inspection with your local extension worker.'**
  String get o3CardBody;

  /// No description provided for @o3CreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get o3CreateAccount;

  /// No description provided for @o3HaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get o3HaveAccount;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'9XX XXX XXX'**
  String get phoneHint;

  /// No description provided for @phoneHelper.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian mobile number, starting with 9 or 7.'**
  String get phoneHelper;

  /// No description provided for @phoneIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Enter all 9 digits after +251.'**
  String get phoneIncomplete;

  /// No description provided for @a01CardTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get a01CardTitle;

  /// No description provided for @a03DetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get a03DetailsTitle;

  /// No description provided for @a03DetailsBody.
  ///
  /// In en, this message translates to:
  /// **'We use these to set up your account and connect you to your woreda.'**
  String get a03DetailsBody;

  /// No description provided for @a03Continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get a03Continue;

  /// No description provided for @a03InviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your invite code'**
  String get a03InviteTitle;

  /// No description provided for @a03InviteBody.
  ///
  /// In en, this message translates to:
  /// **'Your office gives each staff member their own code. It works once.'**
  String get a03InviteBody;

  /// No description provided for @a03InviteStep.
  ///
  /// In en, this message translates to:
  /// **'Step 3 of 3'**
  String get a03InviteStep;

  /// No description provided for @a03InviteIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Enter all 8 characters of your invite code.'**
  String get a03InviteIncomplete;

  /// No description provided for @a03InviteSemantic.
  ///
  /// In en, this message translates to:
  /// **'Invite code, 8 characters'**
  String get a03InviteSemantic;

  /// No description provided for @a04CardTitle.
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get a04CardTitle;

  /// No description provided for @a05CardTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get a05CardTitle;

  /// No description provided for @a05CardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your office will check it'**
  String get a05CardSubtitle;

  /// No description provided for @authFarmerPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Farmer standing in a bean field, holding fresh green beans'**
  String get authFarmerPhotoLabel;

  /// No description provided for @authWorkerPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Extension worker checking crops in a field with a clipboard'**
  String get authWorkerPhotoLabel;

  /// No description provided for @f01Greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get f01Greeting;

  /// No description provided for @f01Prompt.
  ///
  /// In en, this message translates to:
  /// **'What is happening with your crop?'**
  String get f01Prompt;

  /// No description provided for @f01HeroTitle.
  ///
  /// In en, this message translates to:
  /// **'From photo to expert in one tap'**
  String get f01HeroTitle;

  /// No description provided for @f01HeroBody.
  ///
  /// In en, this message translates to:
  /// **'Send a photo of the problem. Get an early answer and a reply from your woreda.'**
  String get f01HeroBody;

  /// No description provided for @f01NewCropReport.
  ///
  /// In en, this message translates to:
  /// **'New crop report'**
  String get f01NewCropReport;

  /// No description provided for @f01ExpertReplied.
  ///
  /// In en, this message translates to:
  /// **'Expert replied'**
  String get f01ExpertReplied;

  /// No description provided for @f01CaseHasAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your {cropName} case {reference} has an answer.'**
  String f01CaseHasAnswer(String cropName, String reference);

  /// No description provided for @f01RecentCases.
  ///
  /// In en, this message translates to:
  /// **'Recent cases'**
  String get f01RecentCases;

  /// No description provided for @f01ViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get f01ViewAll;

  /// No description provided for @f01EmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No crop reports yet'**
  String get f01EmptyTitle;

  /// No description provided for @f01EmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When something looks wrong with a crop, send a photo from the card above.'**
  String get f01EmptyBody;

  /// No description provided for @f01LoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your cases. Check your connection.'**
  String get f01LoadError;

  /// No description provided for @f01Retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get f01Retry;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCases.
  ///
  /// In en, this message translates to:
  /// **'Cases'**
  String get navCases;

  /// No description provided for @navAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @navNewReport.
  ///
  /// In en, this message translates to:
  /// **'New report'**
  String get navNewReport;

  /// No description provided for @f03Title.
  ///
  /// In en, this message translates to:
  /// **'My cases'**
  String get f03Title;

  /// No description provided for @f03FilterAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String f03FilterAll(int count);

  /// No description provided for @f03FilterWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get f03FilterWaiting;

  /// No description provided for @f03FilterAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get f03FilterAnswered;

  /// No description provided for @f03EmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No cases in this filter yet.'**
  String get f03EmptyFiltered;

  /// No description provided for @f03SubmittedLabel.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get f03SubmittedLabel;

  /// No description provided for @f03StatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get f03StatusLabel;

  /// No description provided for @listSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by crop name'**
  String get listSearchHint;

  /// No description provided for @listSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get listSearchClear;

  /// No description provided for @listSearchNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches for your search.'**
  String get listSearchNoMatches;

  /// No description provided for @listSearchNoMatchesBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different crop name. Search only looks at cases already loaded.'**
  String get listSearchNoMatchesBody;

  /// No description provided for @f02Title.
  ///
  /// In en, this message translates to:
  /// **'New crop report'**
  String get f02Title;

  /// No description provided for @f02Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Photo of the affected part'**
  String get f02Subtitle;

  /// No description provided for @f02StepArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get f02StepArea;

  /// No description provided for @f02StepCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get f02StepCrop;

  /// No description provided for @f02StepPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get f02StepPhoto;

  /// No description provided for @f02StepSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get f02StepSymptoms;

  /// No description provided for @f02WoredaLabel.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get f02WoredaLabel;

  /// No description provided for @f02WoredaHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a woreda'**
  String get f02WoredaHint;

  /// No description provided for @f02CropLabel.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get f02CropLabel;

  /// No description provided for @f02CropHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a crop'**
  String get f02CropHint;

  /// No description provided for @f02PhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get f02PhotoLabel;

  /// No description provided for @f02AddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add crop photo'**
  String get f02AddPhoto;

  /// No description provided for @f02AddPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Take a photo or choose from gallery'**
  String get f02AddPhotoHint;

  /// No description provided for @f02PhotoGuidance.
  ///
  /// In en, this message translates to:
  /// **'Make sure the affected area is visible.'**
  String get f02PhotoGuidance;

  /// No description provided for @f02PhotoPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Photos stay private to your case.'**
  String get f02PhotoPrivacy;

  /// No description provided for @f02TakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get f02TakePhoto;

  /// No description provided for @f02ChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get f02ChooseGallery;

  /// No description provided for @f02ReplacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get f02ReplacePhoto;

  /// No description provided for @f02RemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get f02RemovePhoto;

  /// No description provided for @f02SymptomsLabel.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get f02SymptomsLabel;

  /// No description provided for @f02SymptomsHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what you see'**
  String get f02SymptomsHint;

  /// No description provided for @f02SubmitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get f02SubmitReport;

  /// No description provided for @f02SavingReport.
  ///
  /// In en, this message translates to:
  /// **'Saving your report…'**
  String get f02SavingReport;

  /// No description provided for @f02UploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo…'**
  String get f02UploadingPhoto;

  /// No description provided for @f02CheckingSaved.
  ///
  /// In en, this message translates to:
  /// **'Checking whether your report was saved…'**
  String get f02CheckingSaved;

  /// No description provided for @f02PhotoPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Your report is saved. The photo still needs to upload.'**
  String get f02PhotoPendingBody;

  /// No description provided for @f02RetryUpload.
  ///
  /// In en, this message translates to:
  /// **'Retry photo upload'**
  String get f02RetryUpload;

  /// No description provided for @f02ChooseWoredaError.
  ///
  /// In en, this message translates to:
  /// **'Choose a woreda'**
  String get f02ChooseWoredaError;

  /// No description provided for @f02ChooseCropError.
  ///
  /// In en, this message translates to:
  /// **'Choose a crop'**
  String get f02ChooseCropError;

  /// No description provided for @f02AddPhotoError.
  ///
  /// In en, this message translates to:
  /// **'Add a crop photo'**
  String get f02AddPhotoError;

  /// No description provided for @f02DescribeSymptomsError.
  ///
  /// In en, this message translates to:
  /// **'Describe the symptoms'**
  String get f02DescribeSymptomsError;

  /// No description provided for @f02InvalidImageType.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPEG or PNG photo.'**
  String get f02InvalidImageType;

  /// No description provided for @f02ImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This photo is too large. Try a smaller image.'**
  String get f02ImageTooLarge;

  /// No description provided for @f02DiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this report?'**
  String get f02DiscardTitle;

  /// No description provided for @f02DiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get f02DiscardBody;

  /// No description provided for @f02DiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get f02DiscardConfirm;

  /// No description provided for @f02KeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get f02KeepEditing;

  /// No description provided for @f04TabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get f04TabOverview;

  /// No description provided for @f04TabAiFeedback.
  ///
  /// In en, this message translates to:
  /// **'AI feedback'**
  String get f04TabAiFeedback;

  /// No description provided for @f04TabExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get f04TabExpert;

  /// No description provided for @f04StatusCheckingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Checking your photo'**
  String get f04StatusCheckingPhoto;

  /// No description provided for @f04StatusPhotoNeeded.
  ///
  /// In en, this message translates to:
  /// **'Photo still needed'**
  String get f04StatusPhotoNeeded;

  /// No description provided for @f04StatusEarlyAnswer.
  ///
  /// In en, this message translates to:
  /// **'Early answer ready'**
  String get f04StatusEarlyAnswer;

  /// No description provided for @f04StatusSentToExpert.
  ///
  /// In en, this message translates to:
  /// **'Sent to an expert'**
  String get f04StatusSentToExpert;

  /// No description provided for @f04StatusArrangingReview.
  ///
  /// In en, this message translates to:
  /// **'Arranging review'**
  String get f04StatusArrangingReview;

  /// No description provided for @f04StatusExpertReplied.
  ///
  /// In en, this message translates to:
  /// **'Expert replied'**
  String get f04StatusExpertReplied;

  /// No description provided for @f04StatusPhotoRequested.
  ///
  /// In en, this message translates to:
  /// **'Clearer photo needed'**
  String get f04StatusPhotoRequested;

  /// No description provided for @f04SendClearerPhoto.
  ///
  /// In en, this message translates to:
  /// **'Send a clearer photo'**
  String get f04SendClearerPhoto;

  /// No description provided for @f04ClearerPhotoBody.
  ///
  /// In en, this message translates to:
  /// **'The expert could not see the problem clearly. Send a closer, sharper photo and it will go back to the expert.'**
  String get f04ClearerPhotoBody;

  /// No description provided for @f04SendingClearerPhoto.
  ///
  /// In en, this message translates to:
  /// **'Sending photo…'**
  String get f04SendingClearerPhoto;

  /// No description provided for @f04ClearerPhotoError.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be sent. Try again.'**
  String get f04ClearerPhotoError;

  /// No description provided for @f04CheckingPhotoBody.
  ///
  /// In en, this message translates to:
  /// **'Your report has been saved. Check back for an update.'**
  String get f04CheckingPhotoBody;

  /// No description provided for @f04Refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get f04Refresh;

  /// No description provided for @f04PreliminaryHeading.
  ///
  /// In en, this message translates to:
  /// **'Preliminary AI feedback'**
  String get f04PreliminaryHeading;

  /// No description provided for @f04EarlierAiHeading.
  ///
  /// In en, this message translates to:
  /// **'Earlier AI feedback'**
  String get f04EarlierAiHeading;

  /// No description provided for @f04EarlyAssessmentNote.
  ///
  /// In en, this message translates to:
  /// **'This is an early assessment, not a confirmed diagnosis.'**
  String get f04EarlyAssessmentNote;

  /// No description provided for @f04ConfidenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {percent}%'**
  String f04ConfidenceLabel(int percent);

  /// No description provided for @f04AiUncertain.
  ///
  /// In en, this message translates to:
  /// **'We\'re not sure about this photo.'**
  String get f04AiUncertain;

  /// No description provided for @f04AiUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This crop or image is not supported yet.'**
  String get f04AiUnsupported;

  /// No description provided for @f04AiFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check this photo.'**
  String get f04AiFailedTitle;

  /// No description provided for @f04AiFailedSaved.
  ///
  /// In en, this message translates to:
  /// **'Your report is saved.'**
  String get f04AiFailedSaved;

  /// No description provided for @f04ArrangingReview.
  ///
  /// In en, this message translates to:
  /// **'We\'re arranging an expert review.'**
  String get f04ArrangingReview;

  /// No description provided for @f04SentToExpertBody.
  ///
  /// In en, this message translates to:
  /// **'An extension worker in your woreda can review your report. Check back for a reply.'**
  String get f04SentToExpertBody;

  /// No description provided for @f04YourDescription.
  ///
  /// In en, this message translates to:
  /// **'Your description'**
  String get f04YourDescription;

  /// No description provided for @f04RequestExpertReview.
  ///
  /// In en, this message translates to:
  /// **'Request expert review'**
  String get f04RequestExpertReview;

  /// No description provided for @f04RequestingReview.
  ///
  /// In en, this message translates to:
  /// **'Requesting review…'**
  String get f04RequestingReview;

  /// No description provided for @f04ExtensionWorker.
  ///
  /// In en, this message translates to:
  /// **'Extension worker'**
  String get f04ExtensionWorker;

  /// No description provided for @f04ActionAdvice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get f04ActionAdvice;

  /// No description provided for @f04ActionClearerPhoto.
  ///
  /// In en, this message translates to:
  /// **'Request a clearer photo'**
  String get f04ActionClearerPhoto;

  /// No description provided for @f04NoExpertReplyYet.
  ///
  /// In en, this message translates to:
  /// **'No expert reply yet.'**
  String get f04NoExpertReplyYet;

  /// No description provided for @f04NoAiFeedbackYet.
  ///
  /// In en, this message translates to:
  /// **'No preliminary AI feedback yet.'**
  String get f04NoAiFeedbackYet;

  /// No description provided for @f04UnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'This case is unavailable'**
  String get f04UnavailableTitle;

  /// No description provided for @f04UnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed or belongs to another account.'**
  String get f04UnavailableBody;

  /// No description provided for @f04BackToCases.
  ///
  /// In en, this message translates to:
  /// **'Back to cases'**
  String get f04BackToCases;

  /// No description provided for @f02PickerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera or gallery picker is not available on this device.'**
  String get f02PickerUnavailable;

  /// No description provided for @f04PossibleIssue.
  ///
  /// In en, this message translates to:
  /// **'Possible issue'**
  String get f04PossibleIssue;

  /// No description provided for @f04HowSure.
  ///
  /// In en, this message translates to:
  /// **'How sure'**
  String get f04HowSure;

  /// No description provided for @f04ConfidenceLow.
  ///
  /// In en, this message translates to:
  /// **'Low confidence'**
  String get f04ConfidenceLow;

  /// No description provided for @f04ConfidenceFair.
  ///
  /// In en, this message translates to:
  /// **'Fairly sure'**
  String get f04ConfidenceFair;

  /// No description provided for @f04ConfidenceHigh.
  ///
  /// In en, this message translates to:
  /// **'Very sure'**
  String get f04ConfidenceHigh;

  /// No description provided for @f04ConfidenceHint.
  ///
  /// In en, this message translates to:
  /// **'Shown only when the AI service returns it.'**
  String get f04ConfidenceHint;

  /// No description provided for @f04NextStepsHeading.
  ///
  /// In en, this message translates to:
  /// **'What you can do now'**
  String get f04NextStepsHeading;

  /// No description provided for @f04NextStepNearby.
  ///
  /// In en, this message translates to:
  /// **'Check nearby plants for the same signs.'**
  String get f04NextStepNearby;

  /// No description provided for @f04NextStepExpert.
  ///
  /// In en, this message translates to:
  /// **'Ask an expert in your woreda to confirm.'**
  String get f04NextStepExpert;

  /// No description provided for @f04EditDescription.
  ///
  /// In en, this message translates to:
  /// **'Edit description'**
  String get f04EditDescription;

  /// No description provided for @f04DeleteReport.
  ///
  /// In en, this message translates to:
  /// **'Delete report'**
  String get f04DeleteReport;

  /// No description provided for @f04DeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this report?'**
  String get f04DeleteTitle;

  /// No description provided for @f04DeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The report and its photo will be removed. This cannot be undone.'**
  String get f04DeleteBody;

  /// No description provided for @f04DeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get f04DeleteConfirm;

  /// No description provided for @f04SaveDescription.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get f04SaveDescription;

  /// No description provided for @f04EditDeleteLocked.
  ///
  /// In en, this message translates to:
  /// **'An extension worker has already opened this report, so it can no longer be changed or deleted.'**
  String get f04EditDeleteLocked;

  /// No description provided for @f04EditDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Check your connection and try again.'**
  String get f04EditDeleteFailed;

  /// No description provided for @f04EditDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'You can edit or delete this report until an extension worker opens it.'**
  String get f04EditDeleteHint;

  /// No description provided for @f04PhotosHeading.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get f04PhotosHeading;

  /// No description provided for @f04AddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get f04AddPhoto;

  /// No description provided for @f04PhotoCount.
  ///
  /// In en, this message translates to:
  /// **'You can add up to 5 photos. The first photo is checked by the AI; extra photos help the extension worker.'**
  String get f04PhotoCount;

  /// No description provided for @f04AddPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'That photo could not be added. Check your connection and try again.'**
  String get f04AddPhotoFailed;

  /// No description provided for @f04PhotoLimitReached.
  ///
  /// In en, this message translates to:
  /// **'This report already has 5 photos.'**
  String get f04PhotoLimitReached;

  /// No description provided for @signOutStaySignedIn.
  ///
  /// In en, this message translates to:
  /// **'Stay signed in'**
  String get signOutStaySignedIn;

  /// No description provided for @e01Title.
  ///
  /// In en, this message translates to:
  /// **'Expert dashboard'**
  String get e01Title;

  /// No description provided for @e01Pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get e01Pending;

  /// No description provided for @e01Answered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get e01Answered;

  /// No description provided for @e01OpenQueue.
  ///
  /// In en, this message translates to:
  /// **'Open queue'**
  String get e01OpenQueue;

  /// No description provided for @e01LoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your referrals.'**
  String get e01LoadError;

  /// No description provided for @e02Title.
  ///
  /// In en, this message translates to:
  /// **'Referrals'**
  String get e02Title;

  /// No description provided for @e02EmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No referrals yet'**
  String get e02EmptyTitle;

  /// No description provided for @e02EmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Cases from your woreda will show up here.'**
  String get e02EmptyBody;

  /// No description provided for @e03Preliminary.
  ///
  /// In en, this message translates to:
  /// **'Preliminary AI feedback'**
  String get e03Preliminary;

  /// No description provided for @e03NoAssessment.
  ///
  /// In en, this message translates to:
  /// **'No preliminary assessment is available.'**
  String get e03NoAssessment;

  /// No description provided for @e03ReferralReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for referral'**
  String get e03ReferralReason;

  /// No description provided for @e03FarmerRequested.
  ///
  /// In en, this message translates to:
  /// **'The farmer requested expert review.'**
  String get e03FarmerRequested;

  /// No description provided for @e03ReasonUnknown.
  ///
  /// In en, this message translates to:
  /// **'Referred for expert review.'**
  String get e03ReasonUnknown;

  /// No description provided for @e03SendError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your reply. Please try again.'**
  String get e03SendError;

  /// No description provided for @e03SendConflict.
  ///
  /// In en, this message translates to:
  /// **'This referral already has a reply.'**
  String get e03SendConflict;

  /// No description provided for @e03Title.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get e03Title;

  /// No description provided for @e03Symptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get e03Symptoms;

  /// No description provided for @e03Advice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get e03Advice;

  /// No description provided for @e03ClearerPhoto.
  ///
  /// In en, this message translates to:
  /// **'Request a clearer photo'**
  String get e03ClearerPhoto;

  /// No description provided for @e03MessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get e03MessageLabel;

  /// No description provided for @e03MessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a message before you send.'**
  String get e03MessageRequired;

  /// No description provided for @e03Send.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get e03Send;

  /// No description provided for @e03Sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get e03Sending;

  /// No description provided for @e03Sent.
  ///
  /// In en, this message translates to:
  /// **'Reply sent'**
  String get e03Sent;

  /// No description provided for @e03UnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'This referral is unavailable'**
  String get e03UnavailableTitle;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @e01OpenReports.
  ///
  /// In en, this message translates to:
  /// **'View reports'**
  String get e01OpenReports;

  /// No description provided for @e01SummaryHeading.
  ///
  /// In en, this message translates to:
  /// **'Case summary (last 30 days)'**
  String get e01SummaryHeading;

  /// No description provided for @e04Title.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get e04Title;

  /// No description provided for @e04FilterButton.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get e04FilterButton;

  /// No description provided for @e04AssignedWoreda.
  ///
  /// In en, this message translates to:
  /// **'Assigned woreda cases'**
  String get e04AssignedWoreda;

  /// No description provided for @e04KpiPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get e04KpiPending;

  /// No description provided for @e04KpiAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get e04KpiAnswered;

  /// No description provided for @e04KpiAvgReply.
  ///
  /// In en, this message translates to:
  /// **'Avg. reply'**
  String get e04KpiAvgReply;

  /// No description provided for @e04CropsHeading.
  ///
  /// In en, this message translates to:
  /// **'Cases by crop'**
  String get e04CropsHeading;

  /// No description provided for @e04MatchingCases.
  ///
  /// In en, this message translates to:
  /// **'Matching cases ({count})'**
  String e04MatchingCases(int count);

  /// No description provided for @e04OneCase.
  ///
  /// In en, this message translates to:
  /// **'1 case'**
  String get e04OneCase;

  /// No description provided for @e04ManyCases.
  ///
  /// In en, this message translates to:
  /// **'{count} cases'**
  String e04ManyCases(int count);

  /// No description provided for @e04LoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get e04LoadMore;

  /// No description provided for @e04ExportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get e04ExportExcel;

  /// No description provided for @e04Exporting.
  ///
  /// In en, this message translates to:
  /// **'Preparing spreadsheet…'**
  String get e04Exporting;

  /// No description provided for @e04StatusAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get e04StatusAll;

  /// No description provided for @e04StatusReferred.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get e04StatusReferred;

  /// No description provided for @e04StatusAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get e04StatusAnswered;

  /// No description provided for @e04StatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get e04StatusSubmitted;

  /// No description provided for @e04StatusAssessed.
  ///
  /// In en, this message translates to:
  /// **'Assessed'**
  String get e04StatusAssessed;

  /// No description provided for @e04ReplyDuration.
  ///
  /// In en, this message translates to:
  /// **'Reply: {duration}'**
  String e04ReplyDuration(String duration);

  /// No description provided for @e04FilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter reports'**
  String get e04FilterTitle;

  /// No description provided for @e04FromDateLabel.
  ///
  /// In en, this message translates to:
  /// **'From date'**
  String get e04FromDateLabel;

  /// No description provided for @e04ToDateLabel.
  ///
  /// In en, this message translates to:
  /// **'To date'**
  String get e04ToDateLabel;

  /// No description provided for @e04StatusFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Case status'**
  String get e04StatusFilterLabel;

  /// No description provided for @e04InvalidDateRange.
  ///
  /// In en, this message translates to:
  /// **'End date cannot be earlier than start date.'**
  String get e04InvalidDateRange;

  /// No description provided for @e04ApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get e04ApplyFilters;

  /// No description provided for @e04ResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get e04ResetFilters;

  /// No description provided for @e04EmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching cases'**
  String get e04EmptyTitle;

  /// No description provided for @e04EmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No cases in your woreda match the selected dates and status.'**
  String get e04EmptyBody;

  /// No description provided for @e04LoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load reports'**
  String get e04LoadErrorTitle;

  /// No description provided for @e04LoadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get e04LoadErrorBody;

  /// No description provided for @e04AccessDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Only assigned extension workers can view woreda reports.'**
  String get e04AccessDeniedBody;

  /// No description provided for @e04ExportReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet ready'**
  String get e04ExportReadyTitle;

  /// No description provided for @e04ExportReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Your filtered case report ({count} cases) has been saved to app cache.'**
  String e04ExportReadyBody(int count);

  /// No description provided for @e04ShareFile.
  ///
  /// In en, this message translates to:
  /// **'Share file'**
  String get e04ShareFile;

  /// No description provided for @e04Done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get e04Done;

  /// No description provided for @e04ExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export spreadsheet. Check your connection and try again.'**
  String get e04ExportFailed;

  /// No description provided for @e04ShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the share sheet on this device.'**
  String get e04ShareFailed;

  /// No description provided for @e04FileSavedBanner.
  ///
  /// In en, this message translates to:
  /// **'Saved to {path}'**
  String e04FileSavedBanner(String path);

  /// No description provided for @f05Title.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get f05Title;

  /// No description provided for @f05UnreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String f05UnreadCount(int count);

  /// No description provided for @f05FilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get f05FilterAll;

  /// No description provided for @f05FilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread ({count})'**
  String f05FilterUnread(int count);

  /// No description provided for @f05Today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get f05Today;

  /// No description provided for @f05ExpertReplied.
  ///
  /// In en, this message translates to:
  /// **'Expert replied'**
  String get f05ExpertReplied;

  /// No description provided for @f05New.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get f05New;

  /// No description provided for @f05Footer.
  ///
  /// In en, this message translates to:
  /// **'Only expert replies appear here.'**
  String get f05Footer;

  /// No description provided for @f05EmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get f05EmptyTitle;

  /// No description provided for @f05EmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Expert replies will appear here.'**
  String get f05EmptyBody;

  /// No description provided for @f05ViewCases.
  ///
  /// In en, this message translates to:
  /// **'View my cases'**
  String get f05ViewCases;

  /// No description provided for @f05LoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications. Check your connection.'**
  String get f05LoadError;

  /// No description provided for @f05Retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get f05Retry;

  /// No description provided for @f05Unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get f05Unread;

  /// No description provided for @listLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get listLoadMore;

  /// No description provided for @listLoadMoreError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more. Check your connection and try again.'**
  String get listLoadMoreError;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageAmharic.
  ///
  /// In en, this message translates to:
  /// **'አማርኛ'**
  String get languageAmharic;

  /// No description provided for @languageAfaanOromo.
  ///
  /// In en, this message translates to:
  /// **'Afaan Oromoo'**
  String get languageAfaanOromo;

  /// No description provided for @langScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get langScreenTitle;

  /// No description provided for @langScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in the app.'**
  String get langScreenSubtitle;

  /// No description provided for @langContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get langContinue;

  /// No description provided for @langEnglishSub.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglishSub;

  /// No description provided for @langAmharicSub.
  ///
  /// In en, this message translates to:
  /// **'Amharic'**
  String get langAmharicSub;

  /// No description provided for @langOromoSub.
  ///
  /// In en, this message translates to:
  /// **'Afan Oromo'**
  String get langOromoSub;

  /// No description provided for @navReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get navReview;

  /// No description provided for @e01AssignedArea.
  ///
  /// In en, this message translates to:
  /// **'Assigned area: {area}'**
  String e01AssignedArea(String area);

  /// No description provided for @e01WaitingForYou.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get e01WaitingForYou;

  /// No description provided for @e01ThisPeriod.
  ///
  /// In en, this message translates to:
  /// **'This period'**
  String get e01ThisPeriod;

  /// No description provided for @e01AnsweredCases.
  ///
  /// In en, this message translates to:
  /// **'Answered cases'**
  String get e01AnsweredCases;

  /// No description provided for @e01ReviewCases.
  ///
  /// In en, this message translates to:
  /// **'Review cases'**
  String get e01ReviewCases;

  /// No description provided for @e01LatestPending.
  ///
  /// In en, this message translates to:
  /// **'Latest pending'**
  String get e01LatestPending;

  /// No description provided for @e01NoPendingCases.
  ///
  /// In en, this message translates to:
  /// **'No cases waiting for review.'**
  String get e01NoPendingCases;

  /// No description provided for @e01OpenReportsLink.
  ///
  /// In en, this message translates to:
  /// **'Open reports'**
  String get e01OpenReportsLink;

  /// No description provided for @e02Heading.
  ///
  /// In en, this message translates to:
  /// **'Review cases'**
  String get e02Heading;

  /// No description provided for @e02PendingReview.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get e02PendingReview;

  /// No description provided for @e02ReferredLabel.
  ///
  /// In en, this message translates to:
  /// **'Referred'**
  String get e02ReferredLabel;

  /// No description provided for @e02ReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get e02ReasonLabel;

  /// No description provided for @e02ReasonAiUncertain.
  ///
  /// In en, this message translates to:
  /// **'AI uncertain'**
  String get e02ReasonAiUncertain;

  /// No description provided for @e02ReasonAiUnsupported.
  ///
  /// In en, this message translates to:
  /// **'AI unsupported'**
  String get e02ReasonAiUnsupported;

  /// No description provided for @e02ReasonAiFailed.
  ///
  /// In en, this message translates to:
  /// **'AI unavailable'**
  String get e02ReasonAiFailed;

  /// No description provided for @e02ReasonFarmerRequested.
  ///
  /// In en, this message translates to:
  /// **'Farmer requested'**
  String get e02ReasonFarmerRequested;

  /// No description provided for @e02EmptyPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'No cases waiting for review.'**
  String get e02EmptyPendingTitle;

  /// No description provided for @e02EmptyPendingBody.
  ///
  /// In en, this message translates to:
  /// **'New referrals from your woreda will show here.'**
  String get e02EmptyPendingBody;

  /// No description provided for @e02EmptyAnsweredTitle.
  ///
  /// In en, this message translates to:
  /// **'No answered cases yet'**
  String get e02EmptyAnsweredTitle;

  /// No description provided for @e02EmptyAnsweredBody.
  ///
  /// In en, this message translates to:
  /// **'Cases you have replied to will show up here.'**
  String get e02EmptyAnsweredBody;

  /// No description provided for @e03PreliminaryOutcome.
  ///
  /// In en, this message translates to:
  /// **'Preliminary AI outcome'**
  String get e03PreliminaryOutcome;

  /// No description provided for @e03ReplyToFarmer.
  ///
  /// In en, this message translates to:
  /// **'Reply to farmer'**
  String get e03ReplyToFarmer;

  /// No description provided for @e03ResponseType.
  ///
  /// In en, this message translates to:
  /// **'Response type'**
  String get e03ResponseType;

  /// No description provided for @e03ChooseResponseType.
  ///
  /// In en, this message translates to:
  /// **'Choose a response type'**
  String get e03ChooseResponseType;

  /// No description provided for @e03MessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write your reply'**
  String get e03MessageHint;

  /// No description provided for @e03MessageHelper.
  ///
  /// In en, this message translates to:
  /// **'Explain the next step in plain language.'**
  String get e03MessageHelper;

  /// No description provided for @e03ReferralSummaryLine.
  ///
  /// In en, this message translates to:
  /// **'Referral reason: {reason}. Farmer said: {symptoms}'**
  String e03ReferralSummaryLine(String reason, String symptoms);

  /// No description provided for @e03SentHeading.
  ///
  /// In en, this message translates to:
  /// **'Reply sent.'**
  String get e03SentHeading;

  /// No description provided for @e03SentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The farmer will see it in the app.'**
  String get e03SentSubtitle;

  /// No description provided for @e03YourReply.
  ///
  /// In en, this message translates to:
  /// **'Your reply'**
  String get e03YourReply;

  /// No description provided for @e03SentMeta.
  ///
  /// In en, this message translates to:
  /// **'{action}, sent {timestamp}'**
  String e03SentMeta(String action, String timestamp);

  /// No description provided for @e03BackToQueue.
  ///
  /// In en, this message translates to:
  /// **'Back to queue'**
  String get e03BackToQueue;

  /// No description provided for @e03ViewDashboard.
  ///
  /// In en, this message translates to:
  /// **'View dashboard'**
  String get e03ViewDashboard;

  /// No description provided for @e03ReviewCaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review case'**
  String get e03ReviewCaseSubtitle;

  /// No description provided for @e04WaitingShort.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get e04WaitingShort;

  /// No description provided for @e04StatusPill.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String e04StatusPill(String status);

  /// No description provided for @f06Title.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get f06Title;

  /// No description provided for @f06RoleFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get f06RoleFarmer;

  /// No description provided for @e05RoleWorker.
  ///
  /// In en, this message translates to:
  /// **'Extension worker'**
  String get e05RoleWorker;

  /// No description provided for @f06EditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get f06EditProfile;

  /// No description provided for @f06SectionProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get f06SectionProfile;

  /// No description provided for @f06SectionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get f06SectionSettings;

  /// No description provided for @f06FullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get f06FullName;

  /// No description provided for @f06Phone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get f06Phone;

  /// No description provided for @f06Woreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get f06Woreda;

  /// No description provided for @f06NoWoreda.
  ///
  /// In en, this message translates to:
  /// **'Not assigned yet'**
  String get f06NoWoreda;

  /// No description provided for @e05StaffId.
  ///
  /// In en, this message translates to:
  /// **'Staff ID'**
  String get e05StaffId;

  /// No description provided for @e05StaffIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Not set yet'**
  String get e05StaffIdMissing;

  /// No description provided for @e05AssignedWoreda.
  ///
  /// In en, this message translates to:
  /// **'Assigned woreda (set by your office)'**
  String get e05AssignedWoreda;

  /// No description provided for @f06Language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get f06Language;

  /// No description provided for @f06Password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get f06Password;

  /// No description provided for @f06ChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get f06ChangePassword;

  /// No description provided for @f06LoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your account'**
  String get f06LoadError;

  /// No description provided for @f06LoadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get f06LoadErrorBody;

  /// No description provided for @f06Retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get f06Retry;

  /// No description provided for @sheetClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get sheetClose;

  /// No description provided for @f07Title.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get f07Title;

  /// No description provided for @f07NameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get f07NameRequired;

  /// No description provided for @f07PhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get f07PhoneHint;

  /// No description provided for @f07WoredaHelper.
  ///
  /// In en, this message translates to:
  /// **'Changes where your new reports are sent.'**
  String get f07WoredaHelper;

  /// No description provided for @f07ChooseRegion.
  ///
  /// In en, this message translates to:
  /// **'Choose region'**
  String get f07ChooseRegion;

  /// No description provided for @f07ChooseZone.
  ///
  /// In en, this message translates to:
  /// **'Choose zone'**
  String get f07ChooseZone;

  /// No description provided for @f07ChooseWoreda.
  ///
  /// In en, this message translates to:
  /// **'Choose woreda'**
  String get f07ChooseWoreda;

  /// No description provided for @f07Save.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get f07Save;

  /// No description provided for @f07Saved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get f07Saved;

  /// No description provided for @f07PhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'Another account already uses this phone number.'**
  String get f07PhoneTaken;

  /// No description provided for @f07SaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your changes. Check your connection and try again.'**
  String get f07SaveError;

  /// No description provided for @e06StaffIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Staff ID'**
  String get e06StaffIdLabel;

  /// No description provided for @e06WoredaLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned woreda'**
  String get e06WoredaLabel;

  /// No description provided for @e06OfficeHelper.
  ///
  /// In en, this message translates to:
  /// **'Ask your office to change your staff ID or woreda.'**
  String get e06OfficeHelper;

  /// No description provided for @f08Title.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get f08Title;

  /// No description provided for @f08Current.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get f08Current;

  /// No description provided for @f08CurrentHint.
  ///
  /// In en, this message translates to:
  /// **'Enter current password'**
  String get f08CurrentHint;

  /// No description provided for @f08New.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get f08New;

  /// No description provided for @f08NewHint.
  ///
  /// In en, this message translates to:
  /// **'Create a new password'**
  String get f08NewHint;

  /// No description provided for @f08NewHelper.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get f08NewHelper;

  /// No description provided for @f08Confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get f08Confirm;

  /// No description provided for @f08ConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Enter it again'**
  String get f08ConfirmHint;

  /// No description provided for @f08Submit.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get f08Submit;

  /// No description provided for @f08Updated.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get f08Updated;

  /// No description provided for @f08CurrentRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get f08CurrentRequired;

  /// No description provided for @f08TooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get f08TooShort;

  /// No description provided for @f08Mismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match.'**
  String get f08Mismatch;

  /// No description provided for @f08CurrentWrong.
  ///
  /// In en, this message translates to:
  /// **'Your current password is incorrect.'**
  String get f08CurrentWrong;

  /// No description provided for @f08SameAsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Choose a password you have not used here.'**
  String get f08SameAsCurrent;

  /// No description provided for @f08Error.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your password. Check your connection and try again.'**
  String get f08Error;

  /// No description provided for @f09Title.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get f09Title;

  /// No description provided for @f09Save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get f09Save;

  /// No description provided for @pushReplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Expert replied'**
  String get pushReplyTitle;

  /// No description provided for @pushReplyBody.
  ///
  /// In en, this message translates to:
  /// **'Your crop report has a reply.'**
  String get pushReplyBody;

  /// No description provided for @pushChannelName.
  ///
  /// In en, this message translates to:
  /// **'Expert replies'**
  String get pushChannelName;

  /// No description provided for @pushChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'When an expert answers your crop report.'**
  String get pushChannelDescription;

  /// No description provided for @e04SummaryChartHeading.
  ///
  /// In en, this message translates to:
  /// **'Case summary'**
  String get e04SummaryChartHeading;

  /// No description provided for @e04SummaryChartNote.
  ///
  /// In en, this message translates to:
  /// **'Pending and answered share of cases in this period.'**
  String get e04SummaryChartNote;

  /// No description provided for @e04AvgReplyScale.
  ///
  /// In en, this message translates to:
  /// **'Average reply bar is scaled to 2 days.'**
  String get e04AvgReplyScale;

  /// No description provided for @f04PhotoZoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom photo'**
  String get f04PhotoZoom;

  /// No description provided for @f04PhotoZoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch or double-tap to zoom'**
  String get f04PhotoZoomHint;

  /// No description provided for @f02SwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get f02SwitchCamera;

  /// No description provided for @a01ForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get a01ForgotPassword;

  /// No description provided for @a06Title.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get a06Title;

  /// No description provided for @a06Subtitle.
  ///
  /// In en, this message translates to:
  /// **'We will send a 6-digit code by SMS if this phone number is registered.'**
  String get a06Subtitle;

  /// No description provided for @a06SendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get a06SendCode;

  /// No description provided for @a06CodeSent.
  ///
  /// In en, this message translates to:
  /// **'If this phone number is registered, a code has been sent by SMS. Enter it below.'**
  String get a06CodeSent;

  /// No description provided for @a06CodeLabel.
  ///
  /// In en, this message translates to:
  /// **'SMS code'**
  String get a06CodeLabel;

  /// No description provided for @a06CodeHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get a06CodeHint;

  /// No description provided for @a06CodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get a06CodeRequired;

  /// No description provided for @a06Submit.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get a06Submit;

  /// No description provided for @a06Done.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Sign in with your new password.'**
  String get a06Done;

  /// No description provided for @a06InvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not valid. Request a new code and try again.'**
  String get a06InvalidCode;

  /// No description provided for @a06Error.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reset your password. Check your connection and try again.'**
  String get a06Error;

  /// No description provided for @a06Resend.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get a06Resend;

  /// No description provided for @a06BackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get a06BackToSignIn;

  /// No description provided for @e03CorrectAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct AI feedback'**
  String get e03CorrectAiTitle;

  /// No description provided for @e03CorrectAiQuestion.
  ///
  /// In en, this message translates to:
  /// **'Is the AI feedback right?'**
  String get e03CorrectAiQuestion;

  /// No description provided for @e03VerdictCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get e03VerdictCorrect;

  /// No description provided for @e03VerdictPartly.
  ///
  /// In en, this message translates to:
  /// **'Partly correct'**
  String get e03VerdictPartly;

  /// No description provided for @e03VerdictIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get e03VerdictIncorrect;

  /// No description provided for @e03CorrectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct issue'**
  String get e03CorrectedLabel;

  /// No description provided for @e03CorrectedLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Name the correct issue'**
  String get e03CorrectedLabelHint;

  /// No description provided for @e03CorrectedLabelRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the correct issue.'**
  String get e03CorrectedLabelRequired;

  /// No description provided for @e03CorrectionNote.
  ///
  /// In en, this message translates to:
  /// **'Note for the project team (optional)'**
  String get e03CorrectionNote;

  /// No description provided for @e03CorrectionNoteHelper.
  ///
  /// In en, this message translates to:
  /// **'The farmer sees your reply, not this note.'**
  String get e03CorrectionNoteHelper;

  /// No description provided for @e03CorrectionSaved.
  ///
  /// In en, this message translates to:
  /// **'Corrected issue saved with the case: {label}'**
  String e03CorrectionSaved(String label);

  /// No description provided for @f04CorrectedIssue.
  ///
  /// In en, this message translates to:
  /// **'Corrected issue'**
  String get f04CorrectedIssue;

  /// No description provided for @f04CorrectedByWorker.
  ///
  /// In en, this message translates to:
  /// **'The extension worker corrected the preliminary AI feedback.'**
  String get f04CorrectedByWorker;

  /// No description provided for @f04AiTipsHeading.
  ///
  /// In en, this message translates to:
  /// **'Preliminary tips'**
  String get f04AiTipsHeading;

  /// No description provided for @f04AiTipsNote.
  ///
  /// In en, this message translates to:
  /// **'General tips for this preliminary result. They are not expert advice.'**
  String get f04AiTipsNote;

  /// No description provided for @f04AiTipHealthy.
  ///
  /// In en, this message translates to:
  /// **'No clear problem was seen. Keep checking the crop and report again if signs appear.'**
  String get f04AiTipHealthy;

  /// No description provided for @f04AiTipBlight.
  ///
  /// In en, this message translates to:
  /// **'Remove badly affected leaves from the field, avoid moving from sick to healthy plants, and wash hands and tools after handling them.'**
  String get f04AiTipBlight;

  /// No description provided for @f04AiTipRust.
  ///
  /// In en, this message translates to:
  /// **'Check the undersides of leaves for more spots, avoid wetting the leaves when watering, and keep space between plants for air.'**
  String get f04AiTipRust;

  /// No description provided for @f04AiTipWilt.
  ///
  /// In en, this message translates to:
  /// **'Check whether the soil is very dry or very wet, mark the wilting plants, and do not add extra water until an expert confirms.'**
  String get f04AiTipWilt;

  /// No description provided for @f04AiTipLeafSpot.
  ///
  /// In en, this message translates to:
  /// **'Pick up fallen affected leaves, avoid watering over the leaves, and check whether spots are spreading to new leaves.'**
  String get f04AiTipLeafSpot;

  /// No description provided for @f04AiTipPest.
  ///
  /// In en, this message translates to:
  /// **'Look under the leaves for insects or eggs and note how many plants are affected. Avoid spraying until an expert confirms.'**
  String get f04AiTipPest;

  /// No description provided for @f04AiTipNutrient.
  ///
  /// In en, this message translates to:
  /// **'Note the yellowing pattern and recent rain or fertiliser use. Do not add fertiliser until an expert confirms.'**
  String get f04AiTipNutrient;

  /// No description provided for @f04AiTipGeneric.
  ///
  /// In en, this message translates to:
  /// **'Mark the affected plants, check nearby plants for the same signs, and take a new photo if it spreads.'**
  String get f04AiTipGeneric;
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
      <String>['am', 'en', 'om'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'om':
      return AppLocalizationsOm();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
