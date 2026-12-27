// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FWZ'**
  String get appTitle;

  /// No description provided for @welcomeText.
  ///
  /// In en, this message translates to:
  /// **'Mora'**
  String get welcomeText;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @changeTheme.
  ///
  /// In en, this message translates to:
  /// **'Change Theme'**
  String get changeTheme;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @onboardingDescription.
  ///
  /// In en, this message translates to:
  /// **'Welcome to FWZ'**
  String get onboardingDescription;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'EVERY EVENT.\nONE APP.'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'Esports nights, festivals and pro tournaments — all hosted on FWZ.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'BUY IT.\nCLAIM IT.'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Grab a ticket in seconds or claim yours with an invite code. Scan your QR at the gate.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'PLAY.\nWIN BIG.'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Join tournaments, activations and raffles — climb the live leaderboard.'**
  String get onboardingDesc3;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @signUpForFree.
  ///
  /// In en, this message translates to:
  /// **'Sign Up For Free.'**
  String get signUpForFree;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @loginToYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign In to your account'**
  String get loginToYourAccount;

  /// No description provided for @invalidUserName.
  ///
  /// In en, this message translates to:
  /// **'Username contains invalid characters'**
  String get invalidUserName;

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'User Name'**
  String get userName;

  /// No description provided for @userNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your user name'**
  String get userNameHint;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your Email'**
  String get emailHint;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile No.'**
  String get mobileNumber;

  /// No description provided for @loginIdentifier.
  ///
  /// In en, this message translates to:
  /// **'User Name / Email'**
  String get loginIdentifier;

  /// No description provided for @loginIdentifierHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your user name or email'**
  String get loginIdentifierHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your Password'**
  String get enterPassword;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgetPassword.
  ///
  /// In en, this message translates to:
  /// **'Forget Password?'**
  String get forgetPassword;

  /// No description provided for @invalidPasswordCharacters.
  ///
  /// In en, this message translates to:
  /// **'Password has invalid characters'**
  String get invalidPasswordCharacters;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @didntHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get didntHaveAccount;

  /// No description provided for @signUpWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign Up With Google'**
  String get signUpWithGoogle;

  /// No description provided for @selectVerificationMethod.
  ///
  /// In en, this message translates to:
  /// **'Select Verification Method'**
  String get selectVerificationMethod;

  /// No description provided for @verification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get verification;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get verifyCode;

  /// No description provided for @copyRight.
  ///
  /// In en, this message translates to:
  /// **'Copyright 2026 FWZ ©'**
  String get copyRight;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get verificationCode;

  /// No description provided for @verificationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how you\'d like to receive your\n verification code'**
  String get verificationSubtitle;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get send;

  /// No description provided for @needHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get needHelp;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;

  /// No description provided for @insertUserName.
  ///
  /// In en, this message translates to:
  /// **'Insert User Name'**
  String get insertUserName;

  /// No description provided for @nameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 4 characters'**
  String get nameMinLength;

  /// No description provided for @nameStartsWithNumber.
  ///
  /// In en, this message translates to:
  /// **'Username cannot start with a number'**
  String get nameStartsWithNumber;

  /// No description provided for @insertEmail.
  ///
  /// In en, this message translates to:
  /// **'Insert Email'**
  String get insertEmail;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid Email'**
  String get invalidEmail;

  /// No description provided for @insertOtp.
  ///
  /// In en, this message translates to:
  /// **'Insert OTP'**
  String get insertOtp;

  /// No description provided for @invalidOtp.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP format'**
  String get invalidOtp;

  /// No description provided for @insertMobile.
  ///
  /// In en, this message translates to:
  /// **'Insert Mobile Number'**
  String get insertMobile;

  /// No description provided for @invalidMobile.
  ///
  /// In en, this message translates to:
  /// **'Invalid Mobile number'**
  String get invalidMobile;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @insertDiscordUsername.
  ///
  /// In en, this message translates to:
  /// **'Insert Discord username'**
  String get insertDiscordUsername;

  /// No description provided for @invalidDiscordUsername.
  ///
  /// In en, this message translates to:
  /// **'Invalid Discord username'**
  String get invalidDiscordUsername;

  /// No description provided for @insertInGameUid.
  ///
  /// In en, this message translates to:
  /// **'Insert In-Game UID'**
  String get insertInGameUid;

  /// No description provided for @invalidUid.
  ///
  /// In en, this message translates to:
  /// **'Invalid UID (must be 6–12 digits)'**
  String get invalidUid;

  /// No description provided for @fieldCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'{fieldName} cannot be empty'**
  String fieldCannotBeEmpty(Object fieldName);

  /// No description provided for @enterCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Code'**
  String get enterCodeTitle;

  /// No description provided for @verificationSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification code to'**
  String get verificationSent;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'00:00'**
  String get timer;

  /// No description provided for @verifyButton.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyButton;

  /// No description provided for @didntReceiveCode.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the code?'**
  String get didntReceiveCode;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resend;

  /// No description provided for @createPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Your Password'**
  String get createPasswordTitle;

  /// No description provided for @securePassword.
  ///
  /// In en, this message translates to:
  /// **'Set up a secure password for'**
  String get securePassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @enterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get enterNewPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @passwordStrength.
  ///
  /// In en, this message translates to:
  /// **'Password strength'**
  String get passwordStrength;

  /// No description provided for @minCharacters.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get minCharacters;

  /// No description provided for @oneUppercase.
  ///
  /// In en, this message translates to:
  /// **'One uppercase letter'**
  String get oneUppercase;

  /// No description provided for @oneLowercase.
  ///
  /// In en, this message translates to:
  /// **'One lowercase letter'**
  String get oneLowercase;

  /// No description provided for @oneNumber.
  ///
  /// In en, this message translates to:
  /// **'One number'**
  String get oneNumber;

  /// No description provided for @passwordsMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords match'**
  String get passwordsMatch;

  /// No description provided for @passwordStrengthNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get passwordStrengthNone;

  /// No description provided for @passwordStrengthEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get passwordStrengthEasy;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get passwordStrengthMedium;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get passwordStrengthStrong;

  /// No description provided for @passwordStrengthVeryStrong.
  ///
  /// In en, this message translates to:
  /// **'Very Strong'**
  String get passwordStrengthVeryStrong;

  /// No description provided for @refundPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund Policy'**
  String get refundPolicyTitle;

  /// No description provided for @ticketConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'1. Ticket Confirmation'**
  String get ticketConfirmationTitle;

  /// No description provided for @ticketConfirmationBody.
  ///
  /// In en, this message translates to:
  /// **'You will receive your ticket purchase confirmation on your email.'**
  String get ticketConfirmationBody;

  /// No description provided for @ticketRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'2. Ticket Refund'**
  String get ticketRefundTitle;

  /// No description provided for @ticketRefundBody.
  ///
  /// In en, this message translates to:
  /// **'All Sales are final and non-refundable.'**
  String get ticketRefundBody;

  /// No description provided for @eventCancellationTitle.
  ///
  /// In en, this message translates to:
  /// **'3. Event Cancellation or Postponement'**
  String get eventCancellationTitle;

  /// No description provided for @eventCancellationBody.
  ///
  /// In en, this message translates to:
  /// **'If an event is cancelled by the organizer, all ticket holders will receive a full refund automatically. If an event is postponed, your ticket will remain valid for the new date. If you are unable to attend the rescheduled event, you may request a full refund within 7 days of the postponement announcement.'**
  String get eventCancellationBody;

  /// No description provided for @refundRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'4. How to Request a Refund?'**
  String get refundRequestTitle;

  /// No description provided for @refundRequestBody.
  ///
  /// In en, this message translates to:
  /// **'To submit a refund request, go to our Online Portals or contact our support team at info@fwz.gg with your order number. The refund will be processed through your original payment method.'**
  String get refundRequestBody;

  /// No description provided for @shippingPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Shipping Policy'**
  String get shippingPolicyTitle;

  /// No description provided for @digitalProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'1. Digital Products'**
  String get digitalProductsTitle;

  /// No description provided for @digitalProductsBody.
  ///
  /// In en, this message translates to:
  /// **'All tickets and digital products sold through FWZ are delivered electronically. There is no physical shipping involved.'**
  String get digitalProductsBody;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @whoWeAreTitle.
  ///
  /// In en, this message translates to:
  /// **'1. WHO WE ARE'**
  String get whoWeAreTitle;

  /// No description provided for @fwzServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'1.1 FWZ Services'**
  String get fwzServicesTitle;

  /// No description provided for @fwzServicesBody.
  ///
  /// In en, this message translates to:
  /// **'FWZ is an esports organization founded to bridge the gap between brands and the younger, tech-savvy, and loyal audience of gamers and esports enthusiasts through immersive and impactful experiences.\n\nFWZ\'s products, features, and offerings are available:\n\n1. Online through official FWZ website: fwz.gg\n2. Through online portals and official social media channels.\n\nTogether, these are referred to as \"FWZ Properties\" or the \"Services\".'**
  String get fwzServicesBody;

  /// No description provided for @whosWhoTitle.
  ///
  /// In en, this message translates to:
  /// **'1.2 Who\'s Who'**
  String get whosWhoTitle;

  /// No description provided for @whosWhoBody.
  ///
  /// In en, this message translates to:
  /// **'When this Privacy Policy uses the term \"Organizers\", it refers to FWZ and affiliated partners.\n\n\"Consumers\" are individuals using the Services to register for tournaments, attend live events, purchase tickets, or view broadcasts.\n\nOrganizers, Consumers, and third parties using our Services are collectively referred to in this Policy as \"Users,\" \"you,\" or \"your.\"\n\nFWZ, headquartered in Cairo, Egypt, is the primary data controller for information collected through FWZ online portals.\n\nIf you have questions or concerns, please contact us at: info@fwz.gg'**
  String get whosWhoBody;

  /// No description provided for @privacyStatementTitle.
  ///
  /// In en, this message translates to:
  /// **'2. OUR PRIVACY STATEMENT'**
  String get privacyStatementTitle;

  /// No description provided for @fwzPortalsTitle.
  ///
  /// In en, this message translates to:
  /// **'2.1 FWZ Online Portals'**
  String get fwzPortalsTitle;

  /// No description provided for @fwzPortalsBody.
  ///
  /// In en, this message translates to:
  /// **'This Privacy Policy sets out our practices regarding personal information (\"Personal Data\") that identifies you or could be used to identify you, and which we collect when you use our Services.\n\nMoreover, we collect Non-Personal Data, which cannot be used to identify you. We take your privacy seriously and encourage you to read this Policy very carefully.'**
  String get fwzPortalsBody;

  /// No description provided for @personalDataTitle.
  ///
  /// In en, this message translates to:
  /// **'3. PERSONAL DATA THAT WE COLLECT'**
  String get personalDataTitle;

  /// No description provided for @allUsersDataTitle.
  ///
  /// In en, this message translates to:
  /// **'3.1 Information Collected from All Users'**
  String get allUsersDataTitle;

  /// No description provided for @allUsersDataBody.
  ///
  /// In en, this message translates to:
  /// **'• Information you provide directly: name, email, phone number, password, gamer tag, team affiliation, age, preferences, survey responses, or inquiries.\n• Automatic data: IP address, browser type, crash reports, browsing history on our Sites, and data collected through cookies, pixels, or other tracking technologies.'**
  String get allUsersDataBody;

  /// No description provided for @consumersDataTitle.
  ///
  /// In en, this message translates to:
  /// **'3.2 Information Collected from Consumers'**
  String get consumersDataTitle;

  /// No description provided for @consumersDataBody.
  ///
  /// In en, this message translates to:
  /// **'If you are a participant or attendee:\n\n• Ticketing & registration data: event registration forms, ticket purchase details, seat assignments, or attendance confirmations.\n• Financial data: payment card details processed securely by third-party providers.\n• Tournament-specific data: eligibility confirmations, match results, gamer IDs.'**
  String get consumersDataBody;

  /// No description provided for @thirdPartyDataTitle.
  ///
  /// In en, this message translates to:
  /// **'3.3 Information from Third Parties'**
  String get thirdPartyDataTitle;

  /// No description provided for @thirdPartyDataBody.
  ///
  /// In en, this message translates to:
  /// **'We may collect or receive data from:\n\n• Social media logins (Facebook, Google, Apple, etc.).\n• Payment processors and ticketing partners.\n• Tournament partners and event venues.'**
  String get thirdPartyDataBody;

  /// No description provided for @howWeUseTitle.
  ///
  /// In en, this message translates to:
  /// **'4. HOW WE USE YOUR PERSONAL DATA'**
  String get howWeUseTitle;

  /// No description provided for @howWeUseBody.
  ///
  /// In en, this message translates to:
  /// **'We use your Personal Data in the following ways:\n\n1. To provide the Services: process registrations, validate tickets, confirm tournament eligibility.\n2. To communicate with you: send schedules, updates, results, customer support messages.\n3. For internal operations: improve performance, prevent fraud, enforce Terms of Service.\n4. For marketing (with consent): share news about FWZ, future tournaments, and relevant esports promotions.\n5. For organizer communications: allow organizers to contact registered players or attendees.\n6. For compliance: meet legal, tax, and security obligations.'**
  String get howWeUseBody;

  /// No description provided for @howWeShareTitle.
  ///
  /// In en, this message translates to:
  /// **'5. HOW WE SHARE & DISCLOSE YOUR PERSONAL DATA'**
  String get howWeShareTitle;

  /// No description provided for @howWeShareBody.
  ///
  /// In en, this message translates to:
  /// **'We do not sell your Personal Data. We may share it with:\n\n• Tournament partners & organizers: to validate eligibility, deliver prizes, or manage registrations.\n• Venues and security providers: to manage event access and safety.\n• Legal authorities: if required to comply with law, regulations, or valid requests.'**
  String get howWeShareBody;

  /// No description provided for @privacyLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get privacyLastUpdated;

  /// No description provided for @privacyLastUpdatedDate.
  ///
  /// In en, this message translates to:
  /// **'Thursday, 19th February, 2026'**
  String get privacyLastUpdatedDate;

  /// No description provided for @privacySection1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Definition of Personal Data'**
  String get privacySection1Title;

  /// No description provided for @privacySection1Body.
  ///
  /// In en, this message translates to:
  /// **'\"Personal Data\" means any information that directly or indirectly identifies an individual, including, but not limited to:\n\n• Full legal name\n• Gamer alias\n• Email address\n• Phone number (including WhatsApp)\n• Payment transaction identifiers\n• IP address and device identifiers\n• Competition records and rankings\n• Any other data capable of identifying an individual'**
  String get privacySection1Body;

  /// No description provided for @privacySection2Title.
  ///
  /// In en, this message translates to:
  /// **'2. What Personal Data We Collect'**
  String get privacySection2Title;

  /// No description provided for @privacySection2Body.
  ///
  /// In en, this message translates to:
  /// **'In accordance with the principle of data minimization, FWZ collects only the data necessary to operate esports events and the Platform.\n\n2.1 Identity & Account Data\n• Legal full name\n• Gamer alias\n• Email address\n• WhatsApp number\n• Login authentication data (OTP verification)\n\n2.2 Event & Competition Data\n• Tournament registrations\n• Match results, scores, and rankings\n• Participation history\n• Ticket purchases and check-in records\n\n2.3 Payment Data\n• Transaction references and confirmations\n*FWZ does not store full payment card details. Payments are processed through secure third-party providers.\n\n2.4 Technical & Usage Data\n• IP address, device type, and browser type\n• Operating system and session logs\n• Time zone and interaction data within the Platform\n\n2.5 Communications Data\n• Messages sent to support\n• Event-related communications\n• Notification preferences'**
  String get privacySection2Body;

  /// No description provided for @privacySection3Title.
  ///
  /// In en, this message translates to:
  /// **'3. How We Collect Your Personal Data'**
  String get privacySection3Title;

  /// No description provided for @privacySection3Body.
  ///
  /// In en, this message translates to:
  /// **'We collect personal data:\n\n• Directly from you (during registration, ticket purchase, tournament entry).\n• Automatically via technology (cookies, session logs, IP tracking).\n• From payment providers (transaction confirmations).\n• From event organizers, where applicable.'**
  String get privacySection3Body;

  /// No description provided for @privacySection4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Legal Basis for Processing'**
  String get privacySection4Title;

  /// No description provided for @privacySection4Body.
  ///
  /// In en, this message translates to:
  /// **'We process personal data based on:\n\n• Performance of a contract (event participation, ticketing, prize distribution).\n• Legitimate interests (platform improvement, fraud prevention).\n• Legal obligations (tax and regulatory compliance).\n• Your consent (where expressly required).\n\nWe will not process personal data beyond the purpose for which it was collected, unless legally permitted.'**
  String get privacySection4Body;

  /// No description provided for @privacySection5Title.
  ///
  /// In en, this message translates to:
  /// **'5. Why We Use Your Personal Data'**
  String get privacySection5Title;

  /// No description provided for @privacySection5Body.
  ///
  /// In en, this message translates to:
  /// **'We use personal data to:\n\n• Create and manage user accounts\n• Operate tournaments and scoring systems\n• Display leaderboards and rankings\n• Process ticketing and payments\n• Distribute prizes and verify winners\n• Prevent fraud and generate anonymized analytics\n• Comply with legal obligations'**
  String get privacySection5Body;

  /// No description provided for @privacySection6Title.
  ///
  /// In en, this message translates to:
  /// **'6. Refund Policy'**
  String get privacySection6Title;

  /// No description provided for @privacySection6Body.
  ///
  /// In en, this message translates to:
  /// **'Event Postponement\n\n• If an event is postponed, your ticket(s) will remain valid for the rescheduled event date.\n• If you are unable to attend the rescheduled date, you may request a refund within 3 to 5 days from the announcement.\n• After the stated refund period ends, FWZ is under no obligation to issue a refund.\n\nEvent Cancellation\n\n• If an event is cancelled, all tickets will be refunded.'**
  String get privacySection6Body;

  /// No description provided for @privacySection7Title.
  ///
  /// In en, this message translates to:
  /// **'7. Sponsor & Third-Party Data Sharing'**
  String get privacySection7Title;

  /// No description provided for @privacySection7Body.
  ///
  /// In en, this message translates to:
  /// **'FWZ may share aggregated, anonymized analytics and event performance reports.\n\nPersonally identifiable data will only be shared with sponsors if you provide explicit consent, it is necessary for prize fulfillment, or required by law.\n\nWe share data with:\n• Payment processors\n• Cloud hosting and IT service providers\n• Notification providers\n• Event organizers\n\nAll third parties are contractually required to implement security safeguards. FWZ does not sell personal data.'**
  String get privacySection7Body;

  /// No description provided for @privacySection8Title.
  ///
  /// In en, this message translates to:
  /// **'8. Disclosure to Authorities'**
  String get privacySection8Title;

  /// No description provided for @privacySection8Body.
  ///
  /// In en, this message translates to:
  /// **'We may disclose personal data without consent where legally required, including:\n\n• Judicial orders or law enforcement requests\n• Regulatory compliance\n• Protection of life, health, or national security\n\nAll disclosures are made strictly in accordance with Egyptian law.'**
  String get privacySection8Body;

  /// No description provided for @privacySection9Title.
  ///
  /// In en, this message translates to:
  /// **'9. Data Retention'**
  String get privacySection9Title;

  /// No description provided for @privacySection9Body.
  ///
  /// In en, this message translates to:
  /// **'We retain personal data for as long as accounts remain active, or for:\n\n• Legal, tax, or regulatory compliance\n• Fraud prevention and audit purposes\n• Prize dispute resolution\n\nData is deleted when no longer necessary unless connected to an ongoing legal claim.'**
  String get privacySection9Body;

  /// No description provided for @privacySection10Title.
  ///
  /// In en, this message translates to:
  /// **'10. Data Security Measures'**
  String get privacySection10Title;

  /// No description provided for @privacySection10Body.
  ///
  /// In en, this message translates to:
  /// **'FWZ implements safeguards, including:\n\n• Encrypted authentication and audit logs\n• Role-based access controls\n• Secure hosting and internal data restrictions\n• Staff confidentiality training\n\nWhile we take reasonable measures, no system can guarantee absolute security.'**
  String get privacySection10Body;

  /// No description provided for @privacySection11Title.
  ///
  /// In en, this message translates to:
  /// **'11. Public Event Participation'**
  String get privacySection11Title;

  /// No description provided for @privacySection11Body.
  ///
  /// In en, this message translates to:
  /// **'By entering tournaments or activations, you acknowledge and agree that the following may be publicly displayed within the Platform and event environments:\n\n• Your gamer alias\n• Rankings and scores\n• Achievements'**
  String get privacySection11Body;

  /// No description provided for @privacySection12Title.
  ///
  /// In en, this message translates to:
  /// **'12. Your Rights'**
  String get privacySection12Title;

  /// No description provided for @privacySection12Body.
  ///
  /// In en, this message translates to:
  /// **'Under applicable Egyptian data protection regulations, you may have the right to:\n\n• Right to Be Informed: To understand how and why your personal data is processed.\n• Right to Access: To request access to your personal data and obtain a copy.\n• Right to Correction: To request correction of inaccurate or incomplete personal data.\n• Right to Deletion: To request deletion of your personal data under certain circumstances.\n• Right to Withdraw Consent: Where processing is based solely on consent, you may withdraw consent at any time.\n\nRequests may be submitted to: info@fwz.gg\n\nWe may request identity verification before fulfilling requests.'**
  String get privacySection12Body;

  /// No description provided for @privacySection13Title.
  ///
  /// In en, this message translates to:
  /// **'13. Cookies & Tracking Technologies'**
  String get privacySection13Title;

  /// No description provided for @privacySection13Body.
  ///
  /// In en, this message translates to:
  /// **'FWZ uses cookies and similar technologies to:\n\n• Maintain secure sessions\n• Improve platform performance\n• Analyze usage patterns\n\nYou may disable cookies in your browser settings, but some features of the Platform may not function properly.'**
  String get privacySection13Body;

  /// No description provided for @privacySection14Title.
  ///
  /// In en, this message translates to:
  /// **'14. Third-Party Links'**
  String get privacySection14Title;

  /// No description provided for @privacySection14Body.
  ///
  /// In en, this message translates to:
  /// **'The Platform may include links to third-party websites (e.g., streaming platforms).\n\nFWZ is not responsible for the privacy practices of such external websites.\n\nUsers should review third-party privacy policies independently.'**
  String get privacySection14Body;

  /// No description provided for @privacySection15Title.
  ///
  /// In en, this message translates to:
  /// **'15. Updates to This Privacy Policy'**
  String get privacySection15Title;

  /// No description provided for @privacySection15Body.
  ///
  /// In en, this message translates to:
  /// **'We reserve the right to update this Privacy Policy at any time to reflect changes in:\n\n• Law\n• Regulatory requirements\n• Platform functionality\n• Business operations\n\nUpdates become effective upon posting. Continued use of the Platform constitutes acceptance.'**
  String get privacySection15Body;

  /// No description provided for @privacySection16Title.
  ///
  /// In en, this message translates to:
  /// **'16. Contact Information'**
  String get privacySection16Title;

  /// No description provided for @privacySection16Body.
  ///
  /// In en, this message translates to:
  /// **'For privacy-related inquiries, please contact us at:\n\ninfo@fwz.gg'**
  String get privacySection16Body;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// No description provided for @searchHelpHint.
  ///
  /// In en, this message translates to:
  /// **'Search for help...'**
  String get searchHelpHint;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @liveChat.
  ///
  /// In en, this message translates to:
  /// **'Live Chat'**
  String get liveChat;

  /// No description provided for @chatWithSupport.
  ///
  /// In en, this message translates to:
  /// **'Chat with our support team'**
  String get chatWithSupport;

  /// No description provided for @emailSupport.
  ///
  /// In en, this message translates to:
  /// **'Email Support'**
  String get emailSupport;

  /// No description provided for @emailSupportDesc.
  ///
  /// In en, this message translates to:
  /// **'Send us your questions via email'**
  String get emailSupportDesc;

  /// No description provided for @callSupport.
  ///
  /// In en, this message translates to:
  /// **'Call Support'**
  String get callSupport;

  /// No description provided for @callSupportDesc.
  ///
  /// In en, this message translates to:
  /// **'Speak directly with our team'**
  String get callSupportDesc;

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get faqTitle;

  /// No description provided for @faqCreateAccountQ.
  ///
  /// In en, this message translates to:
  /// **'How do I create an account?'**
  String get faqCreateAccountQ;

  /// No description provided for @faqCreateAccountA.
  ///
  /// In en, this message translates to:
  /// **'Click on the Sign Up button and fill in your details. You will need to verify your email or phone number.'**
  String get faqCreateAccountA;

  /// No description provided for @faqVerifyAccountQ.
  ///
  /// In en, this message translates to:
  /// **'How do I verify my account?'**
  String get faqVerifyAccountQ;

  /// No description provided for @faqVerifyAccountA.
  ///
  /// In en, this message translates to:
  /// **'After signing up, enter the verification code sent to your email or phone number.'**
  String get faqVerifyAccountA;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsTitle;

  /// No description provided for @termsLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get termsLastUpdated;

  /// No description provided for @termsLastUpdatedDate.
  ///
  /// In en, this message translates to:
  /// **'Thursday, 19th February, 2026'**
  String get termsLastUpdatedDate;

  /// No description provided for @termsSection1Title.
  ///
  /// In en, this message translates to:
  /// **'1. Purpose of the Platform'**
  String get termsSection1Title;

  /// No description provided for @termsSection1Body.
  ///
  /// In en, this message translates to:
  /// **'These Terms of Use (\"Agreement\") constitute a legally binding agreement between you (\"User,\" \"you\") and FWZ (\"FWZ,\" \"we,\" \"us,\" \"our\") governing your access to and use of the FWZ mobile application, website, administrative dashboards, and related services (collectively, the \"Platform\").\n\nBy accessing or using FWZ, you confirm that you have read, understood, and agree to be bound by this Agreement. If you do not agree, you must not access or use the Platform.\n\nFWZ is a unified esports and event operations platform that enables:\n\n• User registration and authentication\n• Tournament and event participation\n• Real-time scoring and leaderboards\n• Ticketing and payment processing\n• Prize pool competitions\n• Queue management and activations\n• Event administration and analytics\n\nFWZ is not:\n• A standalone game\n• A streaming platform\n• A marketing-only tool\n\nFWZ is an operational esports platform built to run real events at scale.'**
  String get termsSection1Body;

  /// No description provided for @termsSection2Title.
  ///
  /// In en, this message translates to:
  /// **'2. Lawful Use of the Platform'**
  String get termsSection2Title;

  /// No description provided for @termsSection2Body.
  ///
  /// In en, this message translates to:
  /// **'You agree to use FWZ only for lawful purposes and in compliance with Egyptian law and applicable international regulations.\n\nYou agree NOT to:\n\n• Violate any applicable law\n• Impersonate FWZ, its employees, sponsors, or other users\n• Use multiple accounts to manipulate competitions\n• Engage in cheating, collusion, or match-fixing\n• Introduce malware, bots, scripts, or exploit code\n• Attempt to bypass security systems\n• Conduct scraping or automated data extraction\n• Interfere with platform performance\n• Conduct spam or unsolicited advertising\n• Reverse engineer or replicate platform systems\n\nFWZ reserves absolute discretion to determine violations.'**
  String get termsSection2Body;

  /// No description provided for @termsSection3Title.
  ///
  /// In en, this message translates to:
  /// **'3. Account Registration & Identity'**
  String get termsSection3Title;

  /// No description provided for @termsSection3Body.
  ///
  /// In en, this message translates to:
  /// **'You must provide accurate legal name and valid contact information and maintain the security of your account.\n\nFor prize pool tournaments, FWZ may require identity verification, including government-issued identification.\n\nFailure to comply may result in:\n\n• Suspension\n• Disqualification\n• Forfeiture of prizes'**
  String get termsSection3Body;

  /// No description provided for @termsSection4Title.
  ///
  /// In en, this message translates to:
  /// **'4. Competitions & Prize Pools'**
  String get termsSection4Title;

  /// No description provided for @termsSection4Body.
  ///
  /// In en, this message translates to:
  /// **'FWZ may host skill-based tournaments with prize pools.\n\nAll competitions are based strictly on skill.\n\nPrizes are subject to:\n\n• Compliance with tournament rules\n• Identity verification\n• Anti-fraud screening\n• Applicable tax compliance\n\nFWZ reserves the right to delay or withhold prizes during investigations and may cancel competitions in case of technical or integrity issues.\n\nAdministrative decisions are final.'**
  String get termsSection4Body;

  /// No description provided for @termsSection5Title.
  ///
  /// In en, this message translates to:
  /// **'5. Ticketing & Payments'**
  String get termsSection5Title;

  /// No description provided for @termsSection5Body.
  ///
  /// In en, this message translates to:
  /// **'FWZ supports both paid and free ticketing.\n\nPayments are processed through secure third-party providers.\n\nFWZ is not liable for:\n\n• Payment gateway outages\n• Banking errors\n• Chargeback abuse\n\nAll purchases are final. Tickets are non-refundable and non-transferable, and may not be resold or redeemed by any account other than the original purchaser.'**
  String get termsSection5Body;

  /// No description provided for @termsSection6Title.
  ///
  /// In en, this message translates to:
  /// **'6. Leaderboards & Public Display'**
  String get termsSection6Title;

  /// No description provided for @termsSection6Body.
  ///
  /// In en, this message translates to:
  /// **'By participating in events, you acknowledge that the following may be publicly displayed:\n\n• Your gamer alias\n• Scores\n• Rankings\n• Achievements\n\nFWZ is not responsible for third-party sharing of publicly visible leaderboard data.'**
  String get termsSection6Body;

  /// No description provided for @termsSection7Title.
  ///
  /// In en, this message translates to:
  /// **'7. Intellectual Property'**
  String get termsSection7Title;

  /// No description provided for @termsSection7Body.
  ///
  /// In en, this message translates to:
  /// **'All Platform systems, including software architecture, scoring algorithms, tournament structures, branding, designs, and analytics dashboards are the exclusive property of FWZ or its licensors.\n\nUnauthorized reproduction, distribution, or commercial use is strictly prohibited.'**
  String get termsSection7Body;

  /// No description provided for @termsSection8Title.
  ///
  /// In en, this message translates to:
  /// **'8. Sponsor & Advertising Content'**
  String get termsSection8Title;

  /// No description provided for @termsSection8Body.
  ///
  /// In en, this message translates to:
  /// **'Events may include sponsor branding and advertising placements.\n\nFWZ may share aggregated analytics and non-identifiable engagement statistics.\n\nPersonally identifiable data will not be shared without explicit consent unless required by law.\n\nFWZ is not responsible for sponsor content accuracy.'**
  String get termsSection8Body;

  /// No description provided for @termsSection9Title.
  ///
  /// In en, this message translates to:
  /// **'9. Disclaimer of Warranties'**
  String get termsSection9Title;

  /// No description provided for @termsSection9Body.
  ///
  /// In en, this message translates to:
  /// **'The Platform is provided \"as is\" and \"as available\" without warranties of any kind, express or implied, including continuous availability, error-free operation, or uninterrupted service.\n\nUse of the Platform is at your own risk.'**
  String get termsSection9Body;

  /// No description provided for @termsSection10Title.
  ///
  /// In en, this message translates to:
  /// **'10. Limitation of Liability'**
  String get termsSection10Title;

  /// No description provided for @termsSection10Body.
  ///
  /// In en, this message translates to:
  /// **'To the maximum extent permitted by Egyptian law, FWZ and its affiliates shall not be liable for:\n\n• Indirect or consequential damages\n• Loss of profits\n• Loss of data\n• Event cancellations\n• Prize disputes caused by third parties\n• Technical disruptions\n• User device failures'**
  String get termsSection10Body;

  /// No description provided for @termsSection11Title.
  ///
  /// In en, this message translates to:
  /// **'11. Indemnification'**
  String get termsSection11Title;

  /// No description provided for @termsSection11Body.
  ///
  /// In en, this message translates to:
  /// **'You agree to indemnify and hold harmless FWZ, its officers, directors, employees, sponsors, and partners from any claims arising from:\n\n• Misuse of the Platform\n• Violations of this Agreement\n• Fraud or cheating\n• Intellectual property violations'**
  String get termsSection11Body;

  /// No description provided for @termsSection12Title.
  ///
  /// In en, this message translates to:
  /// **'12. Termination & Suspension'**
  String get termsSection12Title;

  /// No description provided for @termsSection12Body.
  ///
  /// In en, this message translates to:
  /// **'FWZ may suspend or terminate access without prior notice if:\n\n• You violate these Terms\n• Fraud is suspected\n• Security risks arise\n• Required by law\n\nFWZ\'s decision is final.'**
  String get termsSection12Body;

  /// No description provided for @termsSection13Title.
  ///
  /// In en, this message translates to:
  /// **'13. Changes to These Terms'**
  String get termsSection13Title;

  /// No description provided for @termsSection13Body.
  ///
  /// In en, this message translates to:
  /// **'FWZ may update these Terms at any time. Updated Terms become effective upon posting.\n\nContinued use of the Platform constitutes acceptance.'**
  String get termsSection13Body;

  /// No description provided for @termsSection14Title.
  ///
  /// In en, this message translates to:
  /// **'14. Governing Law & Jurisdiction'**
  String get termsSection14Title;

  /// No description provided for @termsSection14Body.
  ///
  /// In en, this message translates to:
  /// **'This Agreement shall be governed by and construed in accordance with the laws of the Arab Republic of Egypt.\n\nAll disputes shall be subject to the exclusive jurisdiction of Egyptian courts.'**
  String get termsSection14Body;

  /// No description provided for @termsSection15Title.
  ///
  /// In en, this message translates to:
  /// **'15. Contact Information'**
  String get termsSection15Title;

  /// No description provided for @termsSection15Body.
  ///
  /// In en, this message translates to:
  /// **'For questions regarding these Terms, please contact us at info@fwz.gg.'**
  String get termsSection15Body;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileSectionAccount;

  /// No description provided for @profileSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profileSectionPreferences;

  /// No description provided for @profileSectionSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSectionSupport;

  /// No description provided for @profilePersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Info'**
  String get profilePersonalInfo;

  /// No description provided for @profileCompleted.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get profileCompleted;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get profileChangePassword;

  /// No description provided for @profileChangeEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Change Email / Mobile No'**
  String get profileChangeEmailOrPhone;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @profileTickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get profileTickets;

  /// No description provided for @profileOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get profileOrders;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @profileYourRank.
  ///
  /// In en, this message translates to:
  /// **'Your Rank'**
  String get profileYourRank;

  /// No description provided for @profileAppUpdates.
  ///
  /// In en, this message translates to:
  /// **'App Updates'**
  String get profileAppUpdates;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get profileDarkMode;

  /// No description provided for @profileDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get profileDevices;

  /// No description provided for @profileHelp.
  ///
  /// In en, this message translates to:
  /// **'Helps & FAQs'**
  String get profileHelp;

  /// No description provided for @profilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get profilePrivacy;

  /// No description provided for @profileTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get profileTerms;

  /// No description provided for @profileContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get profileContactUs;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get profileSignOut;

  /// No description provided for @profileSignOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get profileSignOutConfirm;

  /// No description provided for @profileSignOutCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profileSignOutCancel;

  /// No description provided for @contactUsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUsTitle;

  /// No description provided for @contactUsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'d love to hear from you'**
  String get contactUsSubtitle;

  /// No description provided for @contactUsEmail.
  ///
  /// In en, this message translates to:
  /// **'info@fwz.gg'**
  String get contactUsEmail;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get langArabic;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'HOME'**
  String get navHome;

  /// No description provided for @navQueue.
  ///
  /// In en, this message translates to:
  /// **'QUEUE'**
  String get navQueue;

  /// No description provided for @navPrizes.
  ///
  /// In en, this message translates to:
  /// **'PRIZES'**
  String get navPrizes;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'PROFILE'**
  String get navProfile;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'MORE'**
  String get navMore;

  /// No description provided for @welcomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome,'**
  String get welcomeGreeting;

  /// No description provided for @globalRank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get globalRank;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @yourQrCode.
  ///
  /// In en, this message translates to:
  /// **'Your QR Code'**
  String get yourQrCode;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @otpVerifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Email'**
  String get otpVerifyEmailTitle;

  /// No description provided for @otpVerifyPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Mobile No.'**
  String get otpVerifyPhoneTitle;

  /// No description provided for @otpSubtitleEmail.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification code to your email'**
  String get otpSubtitleEmail;

  /// No description provided for @otpSubtitlePhone.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification code to your phone'**
  String get otpSubtitlePhone;

  /// No description provided for @username_exists.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken'**
  String get username_exists;

  /// No description provided for @email_exists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists'**
  String get email_exists;

  /// No description provided for @phone_exists.
  ///
  /// In en, this message translates to:
  /// **'Phone number already registered'**
  String get phone_exists;

  /// No description provided for @invalid_credentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect username or password.'**
  String get invalid_credentials;

  /// No description provided for @login_locked.
  ///
  /// In en, this message translates to:
  /// **'Account temporarily locked. Try again later.'**
  String get login_locked;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we will send you a verification code'**
  String get resetPasswordDescription;

  /// No description provided for @mobileNo.
  ///
  /// In en, this message translates to:
  /// **'Mobile No'**
  String get mobileNo;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Email'**
  String get enterYourEmail;

  /// No description provided for @enterYourMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Mobile Number'**
  String get enterYourMobileNumber;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get sendCode;

  /// No description provided for @rememberYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Remember your password?'**
  String get rememberYourPassword;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @resetAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found with this email or phone number.'**
  String get resetAccountNotFound;

  /// No description provided for @resetYourPass.
  ///
  /// In en, this message translates to:
  /// **'Reset Your Password'**
  String get resetYourPass;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your password to keep your account secure.'**
  String get changePasswordSubtitle;

  /// No description provided for @changePasswordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get changePasswordCurrent;

  /// No description provided for @changePasswordEnterCurrent.
  ///
  /// In en, this message translates to:
  /// **'Enter current password'**
  String get changePasswordEnterCurrent;

  /// No description provided for @changePasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordButton;

  /// No description provided for @changePasswordErrorInvalidCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect.'**
  String get changePasswordErrorInvalidCurrent;

  /// No description provided for @changePasswordErrorSamePassword.
  ///
  /// In en, this message translates to:
  /// **'New password must be different from current password.'**
  String get changePasswordErrorSamePassword;

  /// No description provided for @changePasswordSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Password Changed Successfully'**
  String get changePasswordSuccessTitle;

  /// No description provided for @changePasswordSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your password has been changed\nsuccessfully. Please proceed to login.'**
  String get changePasswordSuccessSubtitle;

  /// No description provided for @changePasswordGoToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Go to Sign In'**
  String get changePasswordGoToSignIn;

  /// No description provided for @devicesSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices & Security'**
  String get devicesSecurityTitle;

  /// No description provided for @devicesSecurityDesc.
  ///
  /// In en, this message translates to:
  /// **'Your sessions are encrypted and protected. Each session is tied to your device and IP address for enhanced security.'**
  String get devicesSecurityDesc;

  /// No description provided for @devicesActiveNow.
  ///
  /// In en, this message translates to:
  /// **'Active now'**
  String get devicesActiveNow;

  /// No description provided for @devicesMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'minutes ago'**
  String get devicesMinutesAgo;

  /// No description provided for @devicesHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'hours ago'**
  String get devicesHoursAgo;

  /// No description provided for @devicesDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'days ago'**
  String get devicesDaysAgo;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devicesTitle;

  /// No description provided for @devicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sessions currently logged into your account.'**
  String get devicesSubtitle;

  /// No description provided for @devicesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load devices.'**
  String get devicesLoadError;

  /// No description provided for @devicesRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get devicesRetry;

  /// No description provided for @devicesRevokeAll.
  ///
  /// In en, this message translates to:
  /// **'Revoke All'**
  String get devicesRevokeAll;

  /// No description provided for @devicesRevokeAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to revoke all sessions?'**
  String get devicesRevokeAllConfirm;

  /// No description provided for @devicesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get devicesCancel;

  /// No description provided for @editPersonalInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Personal Info'**
  String get editPersonalInfoTitle;

  /// No description provided for @personalInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Info'**
  String get personalInfoTitle;

  /// No description provided for @personalInfoUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get personalInfoUsername;

  /// No description provided for @personalInfoNickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get personalInfoNickname;

  /// No description provided for @personalInfoEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get personalInfoEmail;

  /// No description provided for @personalInfoPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile No.'**
  String get personalInfoPhone;

  /// No description provided for @personalInfoFirstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get personalInfoFirstName;

  /// No description provided for @personalInfoLastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get personalInfoLastName;

  /// No description provided for @personalInfoGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get personalInfoGender;

  /// No description provided for @personalInfoDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get personalInfoDateOfBirth;

  /// No description provided for @personalInfoAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get personalInfoAddress;

  /// No description provided for @personalInfoCountry.
  ///
  /// In en, this message translates to:
  /// **'Country/Region'**
  String get personalInfoCountry;

  /// No description provided for @personalInfoLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get personalInfoLocation;

  /// No description provided for @personalInfoCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get personalInfoCity;

  /// No description provided for @birthdayDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get birthdayDay;

  /// No description provided for @birthdayMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get birthdayMonth;

  /// No description provided for @birthdayYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get birthdayYear;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get genderOther;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Country/Region'**
  String get selectCountry;

  /// No description provided for @searchCountryRegion.
  ///
  /// In en, this message translates to:
  /// **'Search Country/Region'**
  String get searchCountryRegion;

  /// No description provided for @selectCity.
  ///
  /// In en, this message translates to:
  /// **'Select city'**
  String get selectCity;

  /// No description provided for @selectCountryFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a country first'**
  String get selectCountryFirst;

  /// No description provided for @nowSelectCity.
  ///
  /// In en, this message translates to:
  /// **'Now select a city from {country}'**
  String nowSelectCity(Object country);

  /// No description provided for @noCityAvailable.
  ///
  /// In en, this message translates to:
  /// **'No City for this country'**
  String get noCityAvailable;

  /// No description provided for @failedToSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save. Please try again.'**
  String get failedToSave;

  /// No description provided for @contactUsSendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send Email'**
  String get contactUsSendEmail;

  /// No description provided for @contactUsSendEmailDesc.
  ///
  /// In en, this message translates to:
  /// **'Send Email to our support team'**
  String get contactUsSendEmailDesc;

  /// No description provided for @contactUsMobileNo.
  ///
  /// In en, this message translates to:
  /// **'Mobile No.'**
  String get contactUsMobileNo;

  /// No description provided for @contactUsMobileNoDesc.
  ///
  /// In en, this message translates to:
  /// **'Call Us on 0100 0000 000'**
  String get contactUsMobileNoDesc;

  /// No description provided for @contactUsDiscord.
  ///
  /// In en, this message translates to:
  /// **'Discord Chat'**
  String get contactUsDiscord;

  /// No description provided for @contactUsDiscordDesc.
  ///
  /// In en, this message translates to:
  /// **'Chat with our support team'**
  String get contactUsDiscordDesc;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change Email'**
  String get changeEmail;

  /// No description provided for @changeMobileNo.
  ///
  /// In en, this message translates to:
  /// **'Change Mobile No.'**
  String get changeMobileNo;

  /// No description provided for @reauthTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Your Identity'**
  String get reauthTitle;

  /// No description provided for @reauthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For your security, please enter your password to continue.'**
  String get reauthSubtitle;

  /// No description provided for @resendLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'Maximum resend attempts reached. Try again in an hour.'**
  String get resendLimitMessage;

  /// No description provided for @sendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get sendVerificationCode;

  /// No description provided for @currentEmail.
  ///
  /// In en, this message translates to:
  /// **'Current Email'**
  String get currentEmail;

  /// No description provided for @currentMobileNo.
  ///
  /// In en, this message translates to:
  /// **'Current Mobile No.'**
  String get currentMobileNo;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @changeContactBanner.
  ///
  /// In en, this message translates to:
  /// **'Update your email address or phone number. Changes require verification via OTP.'**
  String get changeContactBanner;

  /// No description provided for @errorSignupExpired.
  ///
  /// In en, this message translates to:
  /// **'Signup session expired. Please start again.'**
  String get errorSignupExpired;

  /// No description provided for @errorTransactionalTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'Verification session expired. Please register again.'**
  String get errorTransactionalTokenInvalid;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found with this email or phone number.'**
  String get errorAccountNotFound;

  /// No description provided for @errorResourceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Resource not found.'**
  String get errorResourceNotFound;

  /// No description provided for @errorTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please login again.'**
  String get errorTokenInvalid;

  /// No description provided for @errorOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid verification code. Please try again.'**
  String get errorOtpInvalid;

  /// No description provided for @errorLoginLockedWithTime.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Try again in {seconds} seconds.'**
  String errorLoginLockedWithTime(Object seconds);

  /// No description provided for @errorLoginLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many failed login attempts. Please try again later.'**
  String get errorLoginLocked;

  /// No description provided for @errorAccountLocked.
  ///
  /// In en, this message translates to:
  /// **'Account suspended. Contact support.'**
  String get errorAccountLocked;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Invalid input. Please check your data.'**
  String get errorValidation;

  /// No description provided for @errorPasswordRequirements.
  ///
  /// In en, this message translates to:
  /// **'Password must have at least 8 characters, one uppercase letter, one lowercase letter and one number.'**
  String get errorPasswordRequirements;

  /// No description provided for @errorEmailAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get errorEmailAlreadyExists;

  /// No description provided for @errorPhoneAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this phone number already exists.'**
  String get errorPhoneAlreadyExists;

  /// No description provided for @errorResourceAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Resource already exists.'**
  String get errorResourceAlreadyExists;

  /// No description provided for @errorPasswordUnchanged.
  ///
  /// In en, this message translates to:
  /// **'New password must be different from your current password.'**
  String get errorPasswordUnchanged;

  /// No description provided for @errorSameEmail.
  ///
  /// In en, this message translates to:
  /// **'This is already your current email address.'**
  String get errorSameEmail;

  /// No description provided for @errorSamePhone.
  ///
  /// In en, this message translates to:
  /// **'This is already your current phone number.'**
  String get errorSamePhone;

  /// No description provided for @errorIncorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get errorIncorrectPassword;

  /// No description provided for @errorGeneral.
  ///
  /// In en, this message translates to:
  /// **'If the problem persists, please contact support.'**
  String get errorGeneral;

  /// No description provided for @errorRateOtpLimitExceeded.
  ///
  /// In en, this message translates to:
  /// **'Too many code requests. Please try again later.'**
  String get errorRateOtpLimitExceeded;

  /// No description provided for @errorRateOtpLimitExceededWithTime.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again in {seconds} seconds.'**
  String errorRateOtpLimitExceededWithTime(Object seconds);

  /// No description provided for @qrSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get qrSheetTitle;

  /// No description provided for @qrSheetPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get qrSheetPoints;

  /// No description provided for @qrSheetGlobalRank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get qrSheetGlobalRank;

  /// No description provided for @qrSheetGetTicketNow.
  ///
  /// In en, this message translates to:
  /// **'Get A Ticket Now'**
  String get qrSheetGetTicketNow;

  /// No description provided for @qrSheetScanQuest.
  ///
  /// In en, this message translates to:
  /// **'Scan Quest'**
  String get qrSheetScanQuest;

  /// No description provided for @noInternetTitle.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noInternetTitle;

  /// No description provided for @noInternetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It seems you\'re offline. Check your Wi-Fi or mobile data and try again.'**
  String get noInternetSubtitle;

  /// No description provided for @noInternetRetry.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get noInternetRetry;

  /// No description provided for @noInternetSwitchAnimation.
  ///
  /// In en, this message translates to:
  /// **'Switch Animation'**
  String get noInternetSwitchAnimation;

  /// No description provided for @serverDownTitle.
  ///
  /// In en, this message translates to:
  /// **'Server Unavailable'**
  String get serverDownTitle;

  /// No description provided for @serverDownSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Our servers are temporarily down. Please try again in a moment.'**
  String get serverDownSubtitle;

  /// No description provided for @serverDownRetry.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get serverDownRetry;

  /// No description provided for @homeEventTag.
  ///
  /// In en, this message translates to:
  /// **'Main Event'**
  String get homeEventTag;

  /// No description provided for @homeEventTitle.
  ///
  /// In en, this message translates to:
  /// **'The Grand Stage Awaits'**
  String get homeEventTitle;

  /// No description provided for @homeEventSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Witness the world finals live from Stockholm.'**
  String get homeEventSubtitle;

  /// No description provided for @homeEventCta.
  ///
  /// In en, this message translates to:
  /// **'BUY\nTICKETS'**
  String get homeEventCta;

  /// No description provided for @homeActionMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get homeActionMap;

  /// No description provided for @venueMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Venue Map'**
  String get venueMapTitle;

  /// No description provided for @liveEventBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveEventBadge;

  /// No description provided for @homeActionAgenda.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get homeActionAgenda;

  /// No description provided for @homeActionShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get homeActionShop;

  /// No description provided for @homeActivationTitle.
  ///
  /// In en, this message translates to:
  /// **'ACTIVATION DISCOVERY'**
  String get homeActivationTitle;

  /// No description provided for @homeActivationDesc.
  ///
  /// In en, this message translates to:
  /// **'Test your skills in the Valorant aim challenge and win...'**
  String get homeActivationDesc;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get homeSeeAll;

  /// No description provided for @homeActiveQuest.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE QUEST'**
  String get homeActiveQuest;

  /// No description provided for @homeQuestTitle.
  ///
  /// In en, this message translates to:
  /// **'The Quests Hunt'**
  String get homeQuestTitle;

  /// No description provided for @homeQuestProgress.
  ///
  /// In en, this message translates to:
  /// **'PROGRESS'**
  String get homeQuestProgress;

  /// No description provided for @homeQuestProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Quests Finished'**
  String get homeQuestProgressLabel;

  /// No description provided for @homeQuestDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete the next quest at Booth B to unlock a Mystery Prize!'**
  String get homeQuestDescription;

  /// No description provided for @homeQuestHighlight.
  ///
  /// In en, this message translates to:
  /// **'Booth B'**
  String get homeQuestHighlight;

  /// No description provided for @homeOpenMapQuests.
  ///
  /// In en, this message translates to:
  /// **'Open Quests'**
  String get homeOpenMapQuests;

  /// No description provided for @homeLeaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'GLOBAL LEADERBOARD'**
  String get homeLeaderboardTitle;

  /// No description provided for @leaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboardTitle;

  /// No description provided for @homeLeaderboardUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated 2m ago'**
  String get homeLeaderboardUpdated;

  /// No description provided for @homeSponsorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sponsors'**
  String get homeSponsorsTitle;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your account deletion request will be submitted. Your account and all data will be permanently deleted after 30 days and cannot be recovered.'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountButton;

  /// No description provided for @deleteAccountCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get deleteAccountCancel;

  /// No description provided for @ticketsHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse ticket tiers and select your day.\nOnly 1 ticket per day — mix tiers freely.'**
  String get ticketsHeroSubtitle;

  /// No description provided for @ticketsChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Ticket'**
  String get ticketsChooseTitle;

  /// No description provided for @ticketsChooseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select one ticket per day — mix tiers freely.'**
  String get ticketsChooseSubtitle;

  /// No description provided for @ticketsTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get ticketsTabAll;

  /// No description provided for @ticketsTabGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get ticketsTabGold;

  /// No description provided for @ticketsTabPlatinum.
  ///
  /// In en, this message translates to:
  /// **'Platinum'**
  String get ticketsTabPlatinum;

  /// No description provided for @ticketsTabPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get ticketsTabPremium;

  /// No description provided for @ticketsTabVip.
  ///
  /// In en, this message translates to:
  /// **'VIP'**
  String get ticketsTabVip;

  /// No description provided for @ticketsIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get ticketsIncluded;

  /// No description provided for @ticketsSoldOut.
  ///
  /// In en, this message translates to:
  /// **'SOLD OUT'**
  String get ticketsSoldOut;

  /// No description provided for @ticketsInactive.
  ///
  /// In en, this message translates to:
  /// **'INACTIVE'**
  String get ticketsInactive;

  /// No description provided for @ticketsAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get ticketsAddItem;

  /// No description provided for @ticketsEarlyBird.
  ///
  /// In en, this message translates to:
  /// **'EARLY BIRD'**
  String get ticketsEarlyBird;

  /// No description provided for @ticketsViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get ticketsViewDetails;

  /// No description provided for @ticketsAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add To Cart'**
  String get ticketsAddToCart;

  /// No description provided for @ticketsAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added ✓'**
  String get ticketsAddedToCart;

  /// No description provided for @ticketsSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get ticketsSwap;

  /// No description provided for @ticketsOwned.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get ticketsOwned;

  /// No description provided for @ticketsUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get ticketsUpgrade;

  /// No description provided for @ticketsDayBookedTier.
  ///
  /// In en, this message translates to:
  /// **'Day booked · {tier} in cart'**
  String ticketsDayBookedTier(String tier);

  /// No description provided for @ticketsDetailSponsors.
  ///
  /// In en, this message translates to:
  /// **'Sponsors'**
  String get ticketsDetailSponsors;

  /// No description provided for @ticketsDetailPerks.
  ///
  /// In en, this message translates to:
  /// **'What\'s Included'**
  String get ticketsDetailPerks;

  /// No description provided for @ticketsDetailAgenda.
  ///
  /// In en, this message translates to:
  /// **'Day Agenda'**
  String get ticketsDetailAgenda;

  /// No description provided for @ticketsDetailFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get ticketsDetailFeatures;

  /// No description provided for @ticketsDetailSaveWith.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} with {banner}'**
  String ticketsDetailSaveWith(String amount, String banner);

  /// No description provided for @ticketsDetailStart.
  ///
  /// In en, this message translates to:
  /// **'Start:'**
  String get ticketsDetailStart;

  /// No description provided for @ticketsViewCart.
  ///
  /// In en, this message translates to:
  /// **'{count} in Cart'**
  String ticketsViewCart(int count);

  /// No description provided for @ticketsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get ticketsEmptyTitle;

  /// No description provided for @ticketsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tickets appear here as soon as sales open.'**
  String get ticketsEmptyBody;

  /// No description provided for @ticketsEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No tickets for your filters'**
  String get ticketsEmptyFiltered;

  /// No description provided for @ticketsEmptyFilteredBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your filters. Try another day or clear your filters to see every tier.'**
  String get ticketsEmptyFilteredBody;

  /// No description provided for @ticketsClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get ticketsClearFilters;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cartTitle;

  /// No description provided for @cartEmptyLabel.
  ///
  /// In en, this message translates to:
  /// **'No Items Added Yet'**
  String get cartEmptyLabel;

  /// No description provided for @cartItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} TICKETS'**
  String cartItemsLabel(int count);

  /// No description provided for @cartRedemptionCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Redemption Code'**
  String get cartRedemptionCodeLabel;

  /// No description provided for @cartRedemptionHint.
  ///
  /// In en, this message translates to:
  /// **'Enter redeem code'**
  String get cartRedemptionHint;

  /// No description provided for @cartRedeemButton.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get cartRedeemButton;

  /// No description provided for @cartRedemptionDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'One code per ticket - Cannot combine with other discounts'**
  String get cartRedemptionDisclaimer;

  /// No description provided for @cartOrderSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Summary'**
  String get cartOrderSummaryTitle;

  /// No description provided for @cartSubtotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtotal ({count} tickets)'**
  String cartSubtotalLabel(int count);

  /// No description provided for @cartTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get cartTotalAmount;

  /// No description provided for @cartDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Accumulative Discount'**
  String get cartDiscountLabel;

  /// No description provided for @cartDiscountProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount Progress'**
  String get cartDiscountProgressLabel;

  /// No description provided for @cartTicketDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Ticket Discount'**
  String get cartTicketDiscountLabel;

  /// No description provided for @cartProceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Checkout'**
  String get cartProceedToCheckout;

  /// No description provided for @cartContinueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue Shopping'**
  String get cartContinueShopping;

  /// No description provided for @cartPayWithValuLabel.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get cartPayWithValuLabel;

  /// No description provided for @cartPayWithValuCardLabel.
  ///
  /// In en, this message translates to:
  /// **'PREPAID CARD'**
  String get cartPayWithValuCardLabel;

  /// No description provided for @cartPayWithValuMoneyback.
  ///
  /// In en, this message translates to:
  /// **'20% Moneyback on Valu Prepaid Card'**
  String get cartPayWithValuMoneyback;

  /// No description provided for @cartDiscountBadge.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String cartDiscountBadge(String percent);

  /// No description provided for @cartDiscountProgressUnlockMore.
  ///
  /// In en, this message translates to:
  /// **'Add 1 more ticket → unlock {percent}%'**
  String cartDiscountProgressUnlockMore(String percent);

  /// No description provided for @cartDiscountProgressMaxUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Maximum discount unlocked!'**
  String get cartDiscountProgressMaxUnlocked;

  /// No description provided for @accountRestoredTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Restored Successfully'**
  String get accountRestoredTitle;

  /// No description provided for @accountRestoredDescription.
  ///
  /// In en, this message translates to:
  /// **'Welcome to our esports community! Your account has been successfully Restored.'**
  String get accountRestoredDescription;

  /// No description provided for @accountRestoredButton.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get accountRestoredButton;

  /// No description provided for @paymentSecurePayment.
  ///
  /// In en, this message translates to:
  /// **'Secure Payment'**
  String get paymentSecurePayment;

  /// No description provided for @paymentPreparingCheckout.
  ///
  /// In en, this message translates to:
  /// **'Preparing your payment...'**
  String get paymentPreparingCheckout;

  /// No description provided for @paymentPreparingCheckoutSub.
  ///
  /// In en, this message translates to:
  /// **'Creating a secure session. This takes a moment.'**
  String get paymentPreparingCheckoutSub;

  /// No description provided for @paymentOpeningCheckout.
  ///
  /// In en, this message translates to:
  /// **'Opening secure checkout'**
  String get paymentOpeningCheckout;

  /// No description provided for @paymentOpeningCheckoutSub.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be directed to the payment screen now.'**
  String get paymentOpeningCheckoutSub;

  /// No description provided for @paymentBackToCart.
  ///
  /// In en, this message translates to:
  /// **'Back to Cart'**
  String get paymentBackToCart;

  /// No description provided for @paymentSessionError.
  ///
  /// In en, this message translates to:
  /// **'Unable to start payment session'**
  String get paymentSessionError;

  /// No description provided for @paymentSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful'**
  String get paymentSuccessTitle;

  /// No description provided for @paymentSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your ticket has been confirmed'**
  String get paymentSuccessSubtitle;

  /// No description provided for @paymentFailTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Failed'**
  String get paymentFailTitle;

  /// No description provided for @paymentFailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your payment could not be processed.\nNo receipt has been generated.'**
  String get paymentFailSubtitle;

  /// No description provided for @paymentFailError.
  ///
  /// In en, this message translates to:
  /// **'Unable to generate receipt,\nno charge was made.'**
  String get paymentFailError;

  /// No description provided for @paymentFailErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to generate receipt,'**
  String get paymentFailErrorTitle;

  /// No description provided for @paymentFailErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'no charge was made.'**
  String get paymentFailErrorSubtitle;

  /// No description provided for @paymentPaidUnconfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your payment went through, but your order was not confirmed automatically'**
  String get paymentPaidUnconfirmedTitle;

  /// No description provided for @paymentPaidUnconfirmedSubtitleLine1.
  ///
  /// In en, this message translates to:
  /// **'Please do not pay again'**
  String get paymentPaidUnconfirmedSubtitleLine1;

  /// No description provided for @paymentPaidUnconfirmedSubtitleLine2.
  ///
  /// In en, this message translates to:
  /// **'Contact Our support team'**
  String get paymentPaidUnconfirmedSubtitleLine2;

  /// No description provided for @paymentPaidUnconfirmedButton.
  ///
  /// In en, this message translates to:
  /// **'Go To Help Center'**
  String get paymentPaidUnconfirmedButton;

  /// No description provided for @paymentTransactionReceipt.
  ///
  /// In en, this message translates to:
  /// **'Transaction Receipt'**
  String get paymentTransactionReceipt;

  /// No description provided for @paymentEventName.
  ///
  /// In en, this message translates to:
  /// **'Event Name:'**
  String get paymentEventName;

  /// No description provided for @paymentTicketType.
  ///
  /// In en, this message translates to:
  /// **'Ticket Type:'**
  String get paymentTicketType;

  /// No description provided for @paymentTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Ticket Title:'**
  String get paymentTicketTitle;

  /// No description provided for @paymentEventDay.
  ///
  /// In en, this message translates to:
  /// **'Event Day:'**
  String get paymentEventDay;

  /// No description provided for @paymentTransactionDate.
  ///
  /// In en, this message translates to:
  /// **'Transaction Date:'**
  String get paymentTransactionDate;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status:'**
  String get paymentStatus;

  /// No description provided for @paymentTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get paymentTotalAmount;

  /// No description provided for @paymentViewMyTickets.
  ///
  /// In en, this message translates to:
  /// **'View My Tickets'**
  String get paymentViewMyTickets;

  /// No description provided for @paymentTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get paymentTryAgain;

  /// No description provided for @paymentBackToTickets.
  ///
  /// In en, this message translates to:
  /// **'Back to Tickets'**
  String get paymentBackToTickets;

  /// No description provided for @paymentReceiptGeneratedTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt generated successfully'**
  String get paymentReceiptGeneratedTitle;

  /// No description provided for @paymentReceiptGeneratedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your receipt has been saved to purchase history'**
  String get paymentReceiptGeneratedSubtitle;

  /// No description provided for @avatarSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile Picture'**
  String get avatarSheetTitle;

  /// No description provided for @avatarSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how to update your photo'**
  String get avatarSheetSubtitle;

  /// No description provided for @avatarTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get avatarTakePhoto;

  /// No description provided for @avatarChooseFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from Library'**
  String get avatarChooseFromLibrary;

  /// No description provided for @avatarRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Current Photo'**
  String get avatarRemovePhoto;

  /// No description provided for @avatarCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get avatarCancel;

  /// No description provided for @avatarCropRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get avatarCropRotate;

  /// No description provided for @avatarCropFlip.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get avatarCropFlip;

  /// No description provided for @avatarCropReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get avatarCropReset;

  /// No description provided for @avatarCropSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get avatarCropSave;

  /// No description provided for @myTicketsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Tickets'**
  String get myTicketsTitle;

  /// No description provided for @availableTicketsTitle.
  ///
  /// In en, this message translates to:
  /// **'Available Tickets'**
  String get availableTicketsTitle;

  /// No description provided for @myTicketsActiveTab.
  ///
  /// In en, this message translates to:
  /// **'Active Tickets'**
  String get myTicketsActiveTab;

  /// No description provided for @myTicketsHistoryTab.
  ///
  /// In en, this message translates to:
  /// **'History Tickets'**
  String get myTicketsHistoryTab;

  /// No description provided for @myTicketsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search your tickets...'**
  String get myTicketsSearchHint;

  /// No description provided for @myTicketsEmptySearch.
  ///
  /// In en, this message translates to:
  /// **'No tickets match your search.'**
  String get myTicketsEmptySearch;

  /// No description provided for @myTicketsEmptyActive.
  ///
  /// In en, this message translates to:
  /// **'You have no active tickets.\nBuy a ticket to get started!'**
  String get myTicketsEmptyActive;

  /// No description provided for @myTicketsEmptyHistory.
  ///
  /// In en, this message translates to:
  /// **'No ticket history yet.'**
  String get myTicketsEmptyHistory;

  /// No description provided for @myTicketsStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get myTicketsStatusActive;

  /// No description provided for @myTicketsStatusUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get myTicketsStatusUsed;

  /// No description provided for @myTicketsStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get myTicketsStatusExpired;

  /// No description provided for @myTicketsStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get myTicketsStatusCancelled;

  /// No description provided for @myTicketsStatusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get myTicketsStatusRefunded;

  /// No description provided for @myTicketsStatusTransferred.
  ///
  /// In en, this message translates to:
  /// **'Sent as a Gift'**
  String get myTicketsStatusTransferred;

  /// No description provided for @myTicketsStatusSwitchedOut.
  ///
  /// In en, this message translates to:
  /// **'was upgraded'**
  String get myTicketsStatusSwitchedOut;

  /// No description provided for @myTicketsStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get myTicketsStatusUnknown;

  /// No description provided for @myTicketsAgendaLabel.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get myTicketsAgendaLabel;

  /// No description provided for @myTicketsFailedToLoadDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to load ticket details'**
  String get myTicketsFailedToLoadDetails;

  /// No description provided for @ticketsHubMyTickets.
  ///
  /// In en, this message translates to:
  /// **'My Tickets'**
  String get ticketsHubMyTickets;

  /// No description provided for @ticketsHubTransaction.
  ///
  /// In en, this message translates to:
  /// **'Ticket Transaction'**
  String get ticketsHubTransaction;

  /// No description provided for @ticketsHubCancelRefund.
  ///
  /// In en, this message translates to:
  /// **'Cancel & Refund Tickets'**
  String get ticketsHubCancelRefund;

  /// No description provided for @errorUploadSizeExceeded.
  ///
  /// In en, this message translates to:
  /// **'Image is too large. Please choose a smaller file.'**
  String get errorUploadSizeExceeded;

  /// No description provided for @errorCartLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Cart limit reached'**
  String get errorCartLimitReached;

  /// No description provided for @errorParticipationNotEnteredToday.
  ///
  /// In en, this message translates to:
  /// **'Please enter the event first, then join activations.'**
  String get errorParticipationNotEnteredToday;

  /// No description provided for @errorScoreNotEnteredToday.
  ///
  /// In en, this message translates to:
  /// **'You must enter the event before adjusting your score.'**
  String get errorScoreNotEnteredToday;

  /// No description provided for @errorEventNotActive.
  ///
  /// In en, this message translates to:
  /// **'There is no active event day to scan against right now.'**
  String get errorEventNotActive;

  /// No description provided for @errorCartLimitReachedBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve hit the ticket limit for this item. Check out now, or remove a ticket to add a different one.'**
  String get errorCartLimitReachedBody;

  /// No description provided for @cartLimitCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Check Out'**
  String get cartLimitCheckOut;

  /// No description provided for @cartLimitManageTickets.
  ///
  /// In en, this message translates to:
  /// **'Manage Tickets'**
  String get cartLimitManageTickets;

  /// No description provided for @errorTicketNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This ticket is no longer available'**
  String get errorTicketNoLongerAvailable;

  /// No description provided for @cartUnavailableTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Unavailable Ticket'**
  String get cartUnavailableTicketTitle;

  /// No description provided for @errorCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open. Please try again.'**
  String get errorCouldNotOpen;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up!'**
  String get notificationsEmpty;

  /// No description provided for @notificationsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'No new notifications right now.'**
  String get notificationsEmptySubtitle;

  /// No description provided for @notificationsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsToday;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @orderDiscountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Discounts & Redemption'**
  String get orderDiscountsTitle;

  /// No description provided for @notifJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get notifJustNow;

  /// No description provided for @notifYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notifYesterday;

  /// No description provided for @notifViewOrder.
  ///
  /// In en, this message translates to:
  /// **'View order details'**
  String get notifViewOrder;

  /// No description provided for @notifViewTicket.
  ///
  /// In en, this message translates to:
  /// **'View my ticket'**
  String get notifViewTicket;

  /// No description provided for @venueDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Venue Details'**
  String get venueDetailsTitle;

  /// No description provided for @venueDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'Venue Description'**
  String get venueDetailsDescription;

  /// No description provided for @venueDetailsRules.
  ///
  /// In en, this message translates to:
  /// **'Venue Rules'**
  String get venueDetailsRules;

  /// No description provided for @venueFacilities.
  ///
  /// In en, this message translates to:
  /// **'Facilities'**
  String get venueFacilities;

  /// No description provided for @eventRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Event Rules & Regulations'**
  String get eventRulesTitle;

  /// No description provided for @ticketsTabByType.
  ///
  /// In en, this message translates to:
  /// **'By Type'**
  String get ticketsTabByType;

  /// No description provided for @ticketsTabByDay.
  ///
  /// In en, this message translates to:
  /// **'By Day'**
  String get ticketsTabByDay;

  /// No description provided for @cartRedemptionCodeDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Redemption'**
  String get cartRedemptionCodeDiscountLabel;

  /// No description provided for @cartOwnedTicketLabel.
  ///
  /// In en, this message translates to:
  /// **'Owned Ticket'**
  String get cartOwnedTicketLabel;

  /// No description provided for @cartRedemptionApplied.
  ///
  /// In en, this message translates to:
  /// **'Code applied!'**
  String get cartRedemptionApplied;

  /// No description provided for @cartRedemptionRemoveButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cartRedemptionRemoveButton;

  /// No description provided for @cartRedemptionRemoveCode.
  ///
  /// In en, this message translates to:
  /// **'Remove code'**
  String get cartRedemptionRemoveCode;

  /// No description provided for @cartUpgradeFromLabel.
  ///
  /// In en, this message translates to:
  /// **'Upgrade from {ticket} ({type})'**
  String cartUpgradeFromLabel(String ticket, String type);

  /// No description provided for @cartRedeemedSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} REDEEMED'**
  String cartRedeemedSectionLabel(int count);

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @cartRedemptionCodeBadge.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off with code'**
  String cartRedemptionCodeBadge(String percent);

  /// No description provided for @cartRedemptionTicketNotInCart.
  ///
  /// In en, this message translates to:
  /// **'Ticket not in cart'**
  String get cartRedemptionTicketNotInCart;

  /// No description provided for @cartRedemptionTicketNotInCartBody.
  ///
  /// In en, this message translates to:
  /// **'This code applies to \"{title}\". Add it to your cart first, then apply the code.'**
  String cartRedemptionTicketNotInCartBody(String title);

  /// No description provided for @cartRedemptionGoToTickets.
  ///
  /// In en, this message translates to:
  /// **'Go to Tickets'**
  String get cartRedemptionGoToTickets;

  /// No description provided for @cartRedemptionAddToApply.
  ///
  /// In en, this message translates to:
  /// **'Add the ticket below and your code will be applied automatically.'**
  String get cartRedemptionAddToApply;

  /// No description provided for @cartRedemptionValidationError.
  ///
  /// In en, this message translates to:
  /// **'Code must be 7–8 letters or numbers'**
  String get cartRedemptionValidationError;

  /// No description provided for @cartRedemptionInactive.
  ///
  /// In en, this message translates to:
  /// **'This code is no longer active'**
  String get cartRedemptionInactive;

  /// No description provided for @cartRedemptionExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired'**
  String get cartRedemptionExpired;

  /// No description provided for @cartRedemptionAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'This code has already been used'**
  String get cartRedemptionAlreadyUsed;

  /// No description provided for @cartRedemptionNotStarted.
  ///
  /// In en, this message translates to:
  /// **'This code is not active yet'**
  String get cartRedemptionNotStarted;

  /// No description provided for @cartRedemptionUserAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already used this code'**
  String get cartRedemptionUserAlreadyUsed;

  /// No description provided for @cartRedemptionUserUsage.
  ///
  /// In en, this message translates to:
  /// **'This code has reached its usage limit'**
  String get cartRedemptionUserUsage;

  /// No description provided for @cartRedemptionAlreadyApplied.
  ///
  /// In en, this message translates to:
  /// **'This code is already applied to a ticket in your cart'**
  String get cartRedemptionAlreadyApplied;

  /// No description provided for @cartRedemptionAlreadyOwned.
  ///
  /// In en, this message translates to:
  /// **'You already own this ticket'**
  String get cartRedemptionAlreadyOwned;

  /// No description provided for @cartRedemptionEventDayPassed.
  ///
  /// In en, this message translates to:
  /// **'This ticket\'s event day has already passed'**
  String get cartRedemptionEventDayPassed;

  /// No description provided for @cartRedemptionInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid redemption code'**
  String get cartRedemptionInvalidCode;

  /// No description provided for @cartRedemptionCannotReplace.
  ///
  /// In en, this message translates to:
  /// **'This code can\'t be applied to your cart'**
  String get cartRedemptionCannotReplace;

  /// No description provided for @cartRedemptionCannotReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Code Can\'t Be Applied'**
  String get cartRedemptionCannotReplaceTitle;

  /// No description provided for @cartRedemptionCannotReplaceReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'This ticket can\'t be replaced'**
  String get cartRedemptionCannotReplaceReasonTitle;

  /// No description provided for @cartRedemptionCannotReplaceReasonBody.
  ///
  /// In en, this message translates to:
  /// **'You already hold an equal or higher-tier ticket for this event day. Redemption codes can\'t be used to downgrade or replace it, so this code hasn\'t been applied.'**
  String get cartRedemptionCannotReplaceReasonBody;

  /// No description provided for @cartRedemptionCannotReplaceGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got It'**
  String get cartRedemptionCannotReplaceGotIt;

  /// No description provided for @cartRedemptionConfirmAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Ticket & Apply Code'**
  String get cartRedemptionConfirmAddTitle;

  /// No description provided for @cartRedemptionConfirmAddBody.
  ///
  /// In en, this message translates to:
  /// **'This code will add \"{ticket}\" to your cart and apply the discount to it.'**
  String cartRedemptionConfirmAddBody(String ticket);

  /// No description provided for @cartRedemptionConfirmReplaceCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace Ticket & Apply Code'**
  String get cartRedemptionConfirmReplaceCartTitle;

  /// No description provided for @cartRedemptionConfirmReplaceCartBody.
  ///
  /// In en, this message translates to:
  /// **'This code will replace \"{current}\" in your cart with \"{ticket}\" and apply the discount.'**
  String cartRedemptionConfirmReplaceCartBody(String current, String ticket);

  /// No description provided for @cartRedemptionSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch Ticket & Confirm Redemption'**
  String get cartRedemptionSwitchTitle;

  /// No description provided for @cartRedemptionSwitchHigherBody.
  ///
  /// In en, this message translates to:
  /// **'{target} is a higher tier\nYou already have in your cart a lower-tier {current} ticket. Redemption code will be applied to the new ticket'**
  String cartRedemptionSwitchHigherBody(String target, String current);

  /// No description provided for @cartRedemptionSwitchLowerBody.
  ///
  /// In en, this message translates to:
  /// **'{target} is a lower tier\nYou already have in your cart a higher-tier {current} ticket. Redemption code will be applied to the new ticket'**
  String cartRedemptionSwitchLowerBody(String target, String current);

  /// No description provided for @cartRedemptionSwitchConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Yes, Add & Apply'**
  String get cartRedemptionSwitchConfirmButton;

  /// No description provided for @cartRedemptionSwitchCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cartRedemptionSwitchCancelButton;

  /// No description provided for @cartRedemptionConfirmReplaceOwnedTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Your Upgrade'**
  String get cartRedemptionConfirmReplaceOwnedTitle;

  /// No description provided for @cartRedemptionConfirmReplaceOwnedBody.
  ///
  /// In en, this message translates to:
  /// **'This code will replace your owned ticket \"{current}\" with \"{ticket}\" and apply the discount.'**
  String cartRedemptionConfirmReplaceOwnedBody(String current, String ticket);

  /// No description provided for @cartRedemptionConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Apply'**
  String get cartRedemptionConfirmButton;

  /// No description provided for @cartCompleteProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete You Account'**
  String get cartCompleteProfileTitle;

  /// No description provided for @cartCompleteProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Complete your First and Last Name to \nget verified and complete your Checkout'**
  String get cartCompleteProfileBody;

  /// No description provided for @cartCompleteProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Go To Account Profile'**
  String get cartCompleteProfileButton;

  /// No description provided for @errorNotAuthorized.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to access this'**
  String get errorNotAuthorized;

  /// No description provided for @qrFabSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an action'**
  String get qrFabSheetTitle;

  /// No description provided for @qrFabMyCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'My QR Code'**
  String get qrFabMyCodeTitle;

  /// No description provided for @qrFabMyCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show your personal code'**
  String get qrFabMyCodeSubtitle;

  /// No description provided for @qrFabScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Ticket'**
  String get qrFabScanTitle;

  /// No description provided for @qrFabScanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check attendees in at the gate'**
  String get qrFabScanSubtitle;

  /// No description provided for @ticketScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-in · Live scan'**
  String get ticketScanTitle;

  /// No description provided for @ticketScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the attendee\'s QR code'**
  String get ticketScanHint;

  /// No description provided for @ticketScanLiveStatus.
  ///
  /// In en, this message translates to:
  /// **'SCANNING'**
  String get ticketScanLiveStatus;

  /// No description provided for @scanResultSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Checked In'**
  String get scanResultSuccessTitle;

  /// No description provided for @scanResultSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Ticket verified successfully'**
  String get scanResultSuccessMessage;

  /// No description provided for @scanResultFailureTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Failed'**
  String get scanResultFailureTitle;

  /// No description provided for @scanResultNextButton.
  ///
  /// In en, this message translates to:
  /// **'Scan Next'**
  String get scanResultNextButton;

  /// No description provided for @scanReasonNoUser.
  ///
  /// In en, this message translates to:
  /// **'This QR code isn\'t linked to any account'**
  String get scanReasonNoUser;

  /// No description provided for @scanReasonNoTicket.
  ///
  /// In en, this message translates to:
  /// **'No ticket found for this attendee'**
  String get scanReasonNoTicket;

  /// No description provided for @scanReasonWrongEvent.
  ///
  /// In en, this message translates to:
  /// **'This ticket is not valid for this event'**
  String get scanReasonWrongEvent;

  /// No description provided for @scanReasonWrongDay.
  ///
  /// In en, this message translates to:
  /// **'This ticket is not valid for this day'**
  String get scanReasonWrongDay;

  /// No description provided for @scanReasonOutsideWindow.
  ///
  /// In en, this message translates to:
  /// **'Scanning is not open yet for this day'**
  String get scanReasonOutsideWindow;

  /// No description provided for @scanReasonAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'This ticket has already been checked in'**
  String get scanReasonAlreadyUsed;

  /// No description provided for @scanReasonTicketInvalidated.
  ///
  /// In en, this message translates to:
  /// **'This ticket belongs to a different day'**
  String get scanReasonTicketInvalidated;

  /// No description provided for @scanReasonDuplicateScan.
  ///
  /// In en, this message translates to:
  /// **'This ticket was just scanned'**
  String get scanReasonDuplicateScan;

  /// No description provided for @scanReasonUnknown.
  ///
  /// In en, this message translates to:
  /// **'This ticket could not be verified'**
  String get scanReasonUnknown;

  /// No description provided for @scanReasonRequestError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Please try again.'**
  String get scanReasonRequestError;

  /// No description provided for @scanPreviousScanAt.
  ///
  /// In en, this message translates to:
  /// **'Previously scanned at {time}'**
  String scanPreviousScanAt(String time);

  /// No description provided for @ticketScanNoActiveDay.
  ///
  /// In en, this message translates to:
  /// **'No active event day to scan against right now.'**
  String get ticketScanNoActiveDay;

  /// No description provided for @scanTitleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Ticket Not Found'**
  String get scanTitleNotFound;

  /// No description provided for @scanTitleWrongEvent.
  ///
  /// In en, this message translates to:
  /// **'Wrong Event'**
  String get scanTitleWrongEvent;

  /// No description provided for @scanTitleWrongDay.
  ///
  /// In en, this message translates to:
  /// **'Wrong Day'**
  String get scanTitleWrongDay;

  /// No description provided for @scanTitleOutsideWindow.
  ///
  /// In en, this message translates to:
  /// **'Scan Not Open'**
  String get scanTitleOutsideWindow;

  /// No description provided for @scanTitleAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'Already Used'**
  String get scanTitleAlreadyUsed;

  /// No description provided for @scanTitleInvalidated.
  ///
  /// In en, this message translates to:
  /// **'Ticket Invalid'**
  String get scanTitleInvalidated;

  /// No description provided for @scanTitleDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate Scan'**
  String get scanTitleDuplicate;

  /// No description provided for @scanTitleUnknown.
  ///
  /// In en, this message translates to:
  /// **'Scan Failed'**
  String get scanTitleUnknown;

  /// No description provided for @scanAccessGranted.
  ///
  /// In en, this message translates to:
  /// **'Access granted'**
  String get scanAccessGranted;

  /// No description provided for @scanCardTicketLabel.
  ///
  /// In en, this message translates to:
  /// **'TICKET ID'**
  String get scanCardTicketLabel;

  /// No description provided for @scanCardHolderLabel.
  ///
  /// In en, this message translates to:
  /// **'HOLDER'**
  String get scanCardHolderLabel;

  /// No description provided for @scanCardPurchasedLabel.
  ///
  /// In en, this message translates to:
  /// **'PURCHASED'**
  String get scanCardPurchasedLabel;

  /// No description provided for @scanCardFirstEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'First entry · No prior scans'**
  String get scanCardFirstEntryLabel;

  /// No description provided for @scanCardReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'REASON'**
  String get scanCardReasonLabel;

  /// No description provided for @scanCardPossibleReasonsLabel.
  ///
  /// In en, this message translates to:
  /// **'POSSIBLE REASONS'**
  String get scanCardPossibleReasonsLabel;

  /// No description provided for @scanPossibleReasonNotIssued.
  ///
  /// In en, this message translates to:
  /// **'Not issued for this event'**
  String get scanPossibleReasonNotIssued;

  /// No description provided for @scanPossibleReasonDamaged.
  ///
  /// In en, this message translates to:
  /// **'QR code damaged or unreadable'**
  String get scanPossibleReasonDamaged;

  /// No description provided for @scanPossibleReasonCounterfeit.
  ///
  /// In en, this message translates to:
  /// **'Counterfeit ticket suspected'**
  String get scanPossibleReasonCounterfeit;

  /// No description provided for @staffHomeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'STAFF ACCESS'**
  String get staffHomeModeLabel;

  /// No description provided for @staffHomeJobsLabel.
  ///
  /// In en, this message translates to:
  /// **'Select what you\'d like to do'**
  String get staffHomeJobsLabel;

  /// No description provided for @staffHomeNoJobsAssigned.
  ///
  /// In en, this message translates to:
  /// **'No actions are assigned to your account yet. Contact an admin if this looks wrong.'**
  String get staffHomeNoJobsAssigned;

  /// No description provided for @staffRoleTicketScan.
  ///
  /// In en, this message translates to:
  /// **'Entry Scan Staff'**
  String get staffRoleTicketScan;

  /// No description provided for @staffRoleFeatureScan.
  ///
  /// In en, this message translates to:
  /// **'Feature Scan Staff'**
  String get staffRoleFeatureScan;

  /// No description provided for @staffFeatureScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Feature Scan'**
  String get staffFeatureScanTitle;

  /// No description provided for @staffFeatureScanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan ticket features at your booth'**
  String get staffFeatureScanSubtitle;

  /// No description provided for @featureScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Feature Check · Live scan'**
  String get featureScanTitle;

  /// No description provided for @featureScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the attendee\'s QR code'**
  String get featureScanHint;

  /// No description provided for @featureScanNoFeatures.
  ///
  /// In en, this message translates to:
  /// **'No scannable ticket features are set up for this event yet.'**
  String get featureScanNoFeatures;

  /// No description provided for @featureScanLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load ticket features. Please try again.'**
  String get featureScanLoadError;

  /// No description provided for @featureScanSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Feature Granted'**
  String get featureScanSuccessTitle;

  /// No description provided for @featureScanAccessGranted.
  ///
  /// In en, this message translates to:
  /// **'Scan verified successfully'**
  String get featureScanAccessGranted;

  /// No description provided for @featureScanTitleUnknown.
  ///
  /// In en, this message translates to:
  /// **'Scan Failed'**
  String get featureScanTitleUnknown;

  /// No description provided for @featureScanReasonUnknown.
  ///
  /// In en, this message translates to:
  /// **'This scan could not be verified'**
  String get featureScanReasonUnknown;

  /// No description provided for @featureScanTitleNotEntered.
  ///
  /// In en, this message translates to:
  /// **'Not Entered Yet'**
  String get featureScanTitleNotEntered;

  /// No description provided for @featureScanReasonNotEntered.
  ///
  /// In en, this message translates to:
  /// **'This attendee hasn\'t checked in to the event yet'**
  String get featureScanReasonNotEntered;

  /// No description provided for @featureScanTitleNotEntitled.
  ///
  /// In en, this message translates to:
  /// **'Not Entitled'**
  String get featureScanTitleNotEntitled;

  /// No description provided for @featureScanReasonNotEntitled.
  ///
  /// In en, this message translates to:
  /// **'This attendee\'s ticket doesn\'t include this feature'**
  String get featureScanReasonNotEntitled;

  /// No description provided for @featureScanTitleAlreadyFullyUsed.
  ///
  /// In en, this message translates to:
  /// **'Fully Used'**
  String get featureScanTitleAlreadyFullyUsed;

  /// No description provided for @featureScanReasonAlreadyFullyUsed.
  ///
  /// In en, this message translates to:
  /// **'This feature has already been fully redeemed'**
  String get featureScanReasonAlreadyFullyUsed;

  /// No description provided for @featureScanTitleWrongDay.
  ///
  /// In en, this message translates to:
  /// **'Wrong Day'**
  String get featureScanTitleWrongDay;

  /// No description provided for @featureScanReasonWrongDay.
  ///
  /// In en, this message translates to:
  /// **'This feature is not valid for this event day'**
  String get featureScanReasonWrongDay;

  /// No description provided for @featureScanTitleDuplicateScan.
  ///
  /// In en, this message translates to:
  /// **'Already Scanned'**
  String get featureScanTitleDuplicateScan;

  /// No description provided for @featureScanReasonDuplicateScan.
  ///
  /// In en, this message translates to:
  /// **'This attendee has already scanned this feature'**
  String get featureScanReasonDuplicateScan;

  /// No description provided for @featureScanCardFeatureLabel.
  ///
  /// In en, this message translates to:
  /// **'FEATURE'**
  String get featureScanCardFeatureLabel;

  /// No description provided for @featureScanCardRemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'REMAINING'**
  String get featureScanCardRemainingLabel;

  /// No description provided for @forceUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Required'**
  String get forceUpdateTitle;

  /// No description provided for @forceUpdateMessage.
  ///
  /// In en, this message translates to:
  /// **'A new version of this app is available. Please update to continue using it.'**
  String get forceUpdateMessage;

  /// No description provided for @forceUpdateButton.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get forceUpdateButton;

  /// No description provided for @softUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Available'**
  String get softUpdateTitle;

  /// No description provided for @softUpdateMessage.
  ///
  /// In en, this message translates to:
  /// **'A new version of FWZ is available with improvements and fixes.'**
  String get softUpdateMessage;

  /// No description provided for @softUpdateButtonUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get softUpdateButtonUpdate;

  /// No description provided for @softUpdateButtonLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get softUpdateButtonLater;

  /// No description provided for @giftTicketButton.
  ///
  /// In en, this message translates to:
  /// **'Gift This Ticket'**
  String get giftTicketButton;

  /// No description provided for @giftMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'Gift This Ticket'**
  String get giftMethodTitle;

  /// No description provided for @giftMethodQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do you want to send it?'**
  String get giftMethodQuestion;

  /// No description provided for @giftMethodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose one of two ways to identify the recipient.'**
  String get giftMethodSubtitle;

  /// No description provided for @giftMethodQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan recipient\'s QR'**
  String get giftMethodQrTitle;

  /// No description provided for @giftMethodQrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use their personal FWZ QR code to find them instantly.'**
  String get giftMethodQrSubtitle;

  /// No description provided for @giftMethodQrBadge.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get giftMethodQrBadge;

  /// No description provided for @giftMethodUsernameTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter username'**
  String get giftMethodUsernameTitle;

  /// No description provided for @giftMethodUsernameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Type the recipient\'s FWZ username. They\'ll receive a notification.'**
  String get giftMethodUsernameSubtitle;

  /// No description provided for @giftOrDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get giftOrDivider;

  /// No description provided for @giftWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Once gifted, you\'ll lose access'**
  String get giftWarningTitle;

  /// No description provided for @giftWarningBody.
  ///
  /// In en, this message translates to:
  /// **'The ticket moves to the recipient\'s account.'**
  String get giftWarningBody;

  /// No description provided for @giftYoureGiftingLabel.
  ///
  /// In en, this message translates to:
  /// **'YOU\'RE GIFTING'**
  String get giftYoureGiftingLabel;

  /// No description provided for @giftUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'RECIPIENT\'S USERNAME'**
  String get giftUsernameLabel;

  /// No description provided for @giftUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter recipient\'s username'**
  String get giftUsernameHint;

  /// No description provided for @giftUsernameCaseInsensitive.
  ///
  /// In en, this message translates to:
  /// **'Usernames are case-insensitive.'**
  String get giftUsernameCaseInsensitive;

  /// No description provided for @giftContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get giftContinueButton;

  /// No description provided for @giftScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan to Gift'**
  String get giftScanTitle;

  /// No description provided for @giftScanInstruction.
  ///
  /// In en, this message translates to:
  /// **'Position the QR inside the frame'**
  String get giftScanInstruction;

  /// No description provided for @giftScanLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking for QR…'**
  String get giftScanLooking;

  /// No description provided for @giftScanFound.
  ///
  /// In en, this message translates to:
  /// **'QR code found — processing…'**
  String get giftScanFound;

  /// No description provided for @giftScanSwitchToUsername.
  ///
  /// In en, this message translates to:
  /// **'Switch to username instead'**
  String get giftScanSwitchToUsername;

  /// No description provided for @giftConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Gift'**
  String get giftConfirmTitle;

  /// No description provided for @giftFromLabel.
  ///
  /// In en, this message translates to:
  /// **'FROM'**
  String get giftFromLabel;

  /// No description provided for @giftToLabel.
  ///
  /// In en, this message translates to:
  /// **'TO'**
  String get giftToLabel;

  /// No description provided for @giftTheTicketLabel.
  ///
  /// In en, this message translates to:
  /// **'THE TICKET'**
  String get giftTheTicketLabel;

  /// No description provided for @giftToUsernamePending.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet — confirmed after sending'**
  String get giftToUsernamePending;

  /// No description provided for @giftConfirmUsernameMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Sending to @{username}'**
  String giftConfirmUsernameMethodLabel(String username);

  /// No description provided for @giftConfirmQrMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient identified via QR code'**
  String get giftConfirmQrMethodLabel;

  /// No description provided for @giftConfirmPermanentTitle.
  ///
  /// In en, this message translates to:
  /// **'This transfer is permanent'**
  String get giftConfirmPermanentTitle;

  /// No description provided for @giftConfirmPermanentBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll lose access to this ticket immediately, and it can\'t be reversed.'**
  String get giftConfirmPermanentBody;

  /// No description provided for @giftSendButton.
  ///
  /// In en, this message translates to:
  /// **'Send Gift'**
  String get giftSendButton;

  /// No description provided for @giftSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Gift Sent!'**
  String get giftSuccessTitle;

  /// No description provided for @giftSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your ticket has been sent to {name}.'**
  String giftSuccessMessage(String name);

  /// No description provided for @giftViewMyTickets.
  ///
  /// In en, this message translates to:
  /// **'Back to My Tickets'**
  String get giftViewMyTickets;

  /// No description provided for @giftManageSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Manage This Ticket'**
  String get giftManageSectionLabel;

  /// No description provided for @giftRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send to another user — they\'ll receive it'**
  String get giftRowSubtitle;

  /// No description provided for @errorTicketAlreadyTransferred.
  ///
  /// In en, this message translates to:
  /// **'This ticket has already been transferred.'**
  String get errorTicketAlreadyTransferred;

  /// No description provided for @errorRecipientNotFound.
  ///
  /// In en, this message translates to:
  /// **'No user found with that username or QR code.'**
  String get errorRecipientNotFound;

  /// No description provided for @giftScanAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Scan Again'**
  String get giftScanAgainButton;

  /// No description provided for @giftRecipientNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipient Not Found'**
  String get giftRecipientNotFoundTitle;

  /// No description provided for @giftVerifyingRecipient.
  ///
  /// In en, this message translates to:
  /// **'Verifying recipient…'**
  String get giftVerifyingRecipient;

  /// No description provided for @switchTicketButton.
  ///
  /// In en, this message translates to:
  /// **'Switch / Upgrade Ticket'**
  String get switchTicketButton;

  /// No description provided for @switchRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change to another available ticket'**
  String get switchRowSubtitle;

  /// No description provided for @myTicketsUpgradedBadge.
  ///
  /// In en, this message translates to:
  /// **'Upgraded'**
  String get myTicketsUpgradedBadge;

  /// No description provided for @myTicketsSwitchedBadge.
  ///
  /// In en, this message translates to:
  /// **'Switched'**
  String get myTicketsSwitchedBadge;

  /// No description provided for @switchPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch / Upgrade Ticket'**
  String get switchPageTitle;

  /// No description provided for @switchCurrentlyHoldingLabel.
  ///
  /// In en, this message translates to:
  /// **'CURRENTLY HOLDING'**
  String get switchCurrentlyHoldingLabel;

  /// No description provided for @switchAvailableTicketsLabel.
  ///
  /// In en, this message translates to:
  /// **'Available tickets'**
  String get switchAvailableTicketsLabel;

  /// No description provided for @switchAvailableTicketsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Same or higher price only'**
  String get switchAvailableTicketsSubtitle;

  /// No description provided for @switchPillSamePrice.
  ///
  /// In en, this message translates to:
  /// **'Same price'**
  String get switchPillSamePrice;

  /// No description provided for @switchPillUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get switchPillUpgrade;

  /// No description provided for @switchPillPlusAmount.
  ///
  /// In en, this message translates to:
  /// **'+ {currency} {amount}'**
  String switchPillPlusAmount(String currency, String amount);

  /// No description provided for @switchIneligibleLowerPrice.
  ///
  /// In en, this message translates to:
  /// **'Not eligible — lower price'**
  String get switchIneligibleLowerPrice;

  /// No description provided for @switchNoChargeLabel.
  ///
  /// In en, this message translates to:
  /// **'≈ no charge'**
  String get switchNoChargeLabel;

  /// No description provided for @switchPayDiffLabel.
  ///
  /// In en, this message translates to:
  /// **'Pay {currency} {amount} diff.'**
  String switchPayDiffLabel(String currency, String amount);

  /// No description provided for @switchContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get switchContinueButton;

  /// No description provided for @switchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Other Tickets Available'**
  String get switchEmptyTitle;

  /// No description provided for @switchEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'There are no eligible tickets to switch to for this day right now.'**
  String get switchEmptySubtitle;

  /// No description provided for @confirmSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Switch'**
  String get confirmSwitchTitle;

  /// No description provided for @confirmSwitchReviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Review the change'**
  String get confirmSwitchReviewLabel;

  /// No description provided for @confirmSwitchFromLabel.
  ///
  /// In en, this message translates to:
  /// **'FROM'**
  String get confirmSwitchFromLabel;

  /// No description provided for @confirmSwitchToLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get confirmSwitchToLabel;

  /// No description provided for @confirmSwitchWillBeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Will be invalid'**
  String get confirmSwitchWillBeInvalid;

  /// No description provided for @confirmSwitchNewTicketBadge.
  ///
  /// In en, this message translates to:
  /// **'New ticket'**
  String get confirmSwitchNewTicketBadge;

  /// No description provided for @confirmSwitchPaymentSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Summary'**
  String get confirmSwitchPaymentSummaryTitle;

  /// No description provided for @confirmSwitchOriginalPrice.
  ///
  /// In en, this message translates to:
  /// **'Original ticket price'**
  String get confirmSwitchOriginalPrice;

  /// No description provided for @confirmSwitchNewPrice.
  ///
  /// In en, this message translates to:
  /// **'New ticket price'**
  String get confirmSwitchNewPrice;

  /// No description provided for @confirmSwitchOwnedTicketPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Owned ticket price'**
  String get confirmSwitchOwnedTicketPriceLabel;

  /// No description provided for @confirmSwitchRedeemCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Redeem Code'**
  String get confirmSwitchRedeemCodeLabel;

  /// No description provided for @confirmSwitchDifferenceToPay.
  ///
  /// In en, this message translates to:
  /// **'Difference to pay'**
  String get confirmSwitchDifferenceToPay;

  /// No description provided for @confirmSwitchOnlyPayDifference.
  ///
  /// In en, this message translates to:
  /// **'You only pay the difference'**
  String get confirmSwitchOnlyPayDifference;

  /// No description provided for @confirmSwitchWhatsNextTitle.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get confirmSwitchWhatsNextTitle;

  /// No description provided for @confirmSwitchWhatsNextOld.
  ///
  /// In en, this message translates to:
  /// **'Your old ticket becomes invalid'**
  String get confirmSwitchWhatsNextOld;

  /// No description provided for @confirmSwitchWhatsNextNew.
  ///
  /// In en, this message translates to:
  /// **'Your new ticket is issued instantly'**
  String get confirmSwitchWhatsNextNew;

  /// No description provided for @confirmSwitchWhatsNextPaymentFail.
  ///
  /// In en, this message translates to:
  /// **'If payment fails, the switch is canceled'**
  String get confirmSwitchWhatsNextPaymentFail;

  /// No description provided for @confirmSwitchNoPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'No payment required'**
  String get confirmSwitchNoPaymentTitle;

  /// No description provided for @confirmSwitchNoPaymentBody.
  ///
  /// In en, this message translates to:
  /// **'Same price — switch happens instantly'**
  String get confirmSwitchNoPaymentBody;

  /// No description provided for @confirmSwitchButtonPay.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Pay {currency} {amount}'**
  String confirmSwitchButtonPay(String currency, String amount);

  /// No description provided for @confirmSwitchButtonFree.
  ///
  /// In en, this message translates to:
  /// **'Confirm Switch'**
  String get confirmSwitchButtonFree;

  /// No description provided for @switchResultSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Ticket Switched!'**
  String get switchResultSuccessTitle;

  /// No description provided for @switchResultSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your new ticket is ready.'**
  String get switchResultSuccessSubtitle;

  /// No description provided for @switchResultFailTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch Failed'**
  String get switchResultFailTitle;

  /// No description provided for @switchResultFailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your ticket switch could not be completed.\nNo charge was made if payment was required.'**
  String get switchResultFailSubtitle;

  /// No description provided for @switchResultViewTicket.
  ///
  /// In en, this message translates to:
  /// **'View My Tickets'**
  String get switchResultViewTicket;

  /// No description provided for @switchResultTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get switchResultTryAgain;

  /// No description provided for @switchResultVerifying.
  ///
  /// In en, this message translates to:
  /// **'Confirming your switch…'**
  String get switchResultVerifying;

  /// No description provided for @errorTicketSwitchConflict.
  ///
  /// In en, this message translates to:
  /// **'This ticket has already been switched or is no longer eligible.'**
  String get errorTicketSwitchConflict;

  /// No description provided for @errorTicketSwitchTargetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That ticket is no longer available.'**
  String get errorTicketSwitchTargetUnavailable;

  /// No description provided for @prizesLeftToSpend.
  ///
  /// In en, this message translates to:
  /// **'LEFT TO SPEND'**
  String get prizesLeftToSpend;

  /// No description provided for @prizesPtsUnit.
  ///
  /// In en, this message translates to:
  /// **'PTS'**
  String get prizesPtsUnit;

  /// No description provided for @prizesAccountBalance.
  ///
  /// In en, this message translates to:
  /// **'Account balance · {points} pts'**
  String prizesAccountBalance(String points);

  /// No description provided for @prizesDeductedAtDesk.
  ///
  /// In en, this message translates to:
  /// **'Deducted only at the desk'**
  String get prizesDeductedAtDesk;

  /// No description provided for @prizesPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick your Prizes'**
  String get prizesPickTitle;

  /// No description provided for @prizesAvailableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} prizes available'**
  String prizesAvailableSubtitle(int count);

  /// No description provided for @prizesNeedPoints.
  ///
  /// In en, this message translates to:
  /// **'Need {points} pts'**
  String prizesNeedPoints(String points);

  /// No description provided for @prizesAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get prizesAddButton;

  /// No description provided for @prizesEligibleFor.
  ///
  /// In en, this message translates to:
  /// **'Eligible: {tiers}'**
  String prizesEligibleFor(String tiers);

  /// No description provided for @prizesMaxPerUser.
  ///
  /// In en, this message translates to:
  /// **'Max {count} each'**
  String prizesMaxPerUser(int count);

  /// No description provided for @prizesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No prizes yet'**
  String get prizesEmptyTitle;

  /// No description provided for @prizesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Prizes appear here once the organizer adds them. Keep earning points in the meantime.'**
  String get prizesEmptyBody;

  /// No description provided for @prizesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load prizes. Please try again.'**
  String get prizesLoadError;

  /// No description provided for @prizesRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get prizesRetry;

  /// No description provided for @prizesRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'REQUIRED'**
  String get prizesRequiredLabel;

  /// No description provided for @prizesYourBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'YOUR BALANCE'**
  String get prizesYourBalanceLabel;

  /// No description provided for @prizesRemoveFromSelection.
  ///
  /// In en, this message translates to:
  /// **'Remove from selection'**
  String get prizesRemoveFromSelection;

  /// No description provided for @homeTickerPlatform.
  ///
  /// In en, this message translates to:
  /// **'FWZ Platform'**
  String get homeTickerPlatform;

  /// No description provided for @homeTickerHosting.
  ///
  /// In en, this message translates to:
  /// **'Now hosting: {event}'**
  String homeTickerHosting(String event);

  /// No description provided for @homeTicketTiers.
  ///
  /// In en, this message translates to:
  /// **'Ticket Tiers'**
  String get homeTicketTiers;

  /// No description provided for @homeTiersHeadline.
  ///
  /// In en, this message translates to:
  /// **'Pick your loadout.'**
  String get homeTiersHeadline;

  /// No description provided for @homeBuyTickets.
  ///
  /// In en, this message translates to:
  /// **'Buy Tickets'**
  String get homeBuyTickets;

  /// No description provided for @homeTierCurrency.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get homeTierCurrency;

  /// No description provided for @priceFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get priceFree;

  /// No description provided for @homeTierPerDay.
  ///
  /// In en, this message translates to:
  /// **'per day'**
  String get homeTierPerDay;

  /// No description provided for @homeTierPer2Days.
  ///
  /// In en, this message translates to:
  /// **'per 2 days'**
  String get homeTierPer2Days;

  /// No description provided for @homeTierPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get homeTierPopular;

  /// No description provided for @homeFeaturedGames.
  ///
  /// In en, this message translates to:
  /// **'Featured Games'**
  String get homeFeaturedGames;

  /// No description provided for @homeLevelBadge.
  ///
  /// In en, this message translates to:
  /// **'LVL {level}'**
  String homeLevelBadge(int level);

  /// No description provided for @homeRafflesTitle.
  ///
  /// In en, this message translates to:
  /// **'RAFFLES'**
  String get homeRafflesTitle;

  /// No description provided for @homeRaffleEntries.
  ///
  /// In en, this message translates to:
  /// **'{count} entries'**
  String homeRaffleEntries(String count);

  /// No description provided for @homeRaffleEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter · {xp} XP'**
  String homeRaffleEnter(String xp);

  /// No description provided for @homeRaffleTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String homeRaffleTimeLeft(String time);

  /// No description provided for @homeRaffleBadgeHot.
  ///
  /// In en, this message translates to:
  /// **'Hot'**
  String get homeRaffleBadgeHot;

  /// No description provided for @homeRaffleBadgeNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get homeRaffleBadgeNew;

  /// No description provided for @homeRaffleBadgeVip.
  ///
  /// In en, this message translates to:
  /// **'VIP'**
  String get homeRaffleBadgeVip;

  /// No description provided for @homeTournamentsTitle.
  ///
  /// In en, this message translates to:
  /// **'TOURNAMENTS'**
  String get homeTournamentsTitle;

  /// No description provided for @homeTournamentsRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration starts September 2026'**
  String get homeTournamentsRegistration;

  /// No description provided for @homeHighlightsBadge.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get homeHighlightsBadge;

  /// No description provided for @homeHighlightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Five editions\nof memories'**
  String get homeHighlightsTitle;

  /// No description provided for @homeHighlightsMainArena.
  ///
  /// In en, this message translates to:
  /// **'Main Stage'**
  String get homeHighlightsMainArena;

  /// No description provided for @homeSponsorsMadeBy.
  ///
  /// In en, this message translates to:
  /// **'Made Possible By'**
  String get homeSponsorsMadeBy;

  /// No description provided for @homeLeaderboardYou.
  ///
  /// In en, this message translates to:
  /// **'(You)'**
  String get homeLeaderboardYou;

  /// No description provided for @homeBannerPrizesWorth.
  ///
  /// In en, this message translates to:
  /// **'PRIZES WORTH'**
  String get homeBannerPrizesWorth;

  /// No description provided for @homeGetTicketNow.
  ///
  /// In en, this message translates to:
  /// **'GET YOUR TICKET NOW'**
  String get homeGetTicketNow;

  /// No description provided for @homeTimerDays.
  ///
  /// In en, this message translates to:
  /// **'DAYS'**
  String get homeTimerDays;

  /// No description provided for @homeTimerHrs.
  ///
  /// In en, this message translates to:
  /// **'HRS'**
  String get homeTimerHrs;

  /// No description provided for @homeTimerMin.
  ///
  /// In en, this message translates to:
  /// **'MIN'**
  String get homeTimerMin;

  /// No description provided for @homeTimerSec.
  ///
  /// In en, this message translates to:
  /// **'SEC'**
  String get homeTimerSec;

  /// No description provided for @homeFooterNote.
  ///
  /// In en, this message translates to:
  /// **'ESS is the first event on FWZ — more coming soon.'**
  String get homeFooterNote;

  /// No description provided for @homeFooterCopyright.
  ///
  /// In en, this message translates to:
  /// **'© 2026 FWZ. All rights reserved.'**
  String get homeFooterCopyright;

  /// No description provided for @homeActivationViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get homeActivationViewAll;

  /// No description provided for @activationsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'ACTIVATIONS'**
  String get activationsPageTitle;

  /// No description provided for @activationsDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Activation'**
  String get activationsDetailTitle;

  /// No description provided for @activationsSectionFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get activationsSectionFeatured;

  /// No description provided for @activationsSectionAll.
  ///
  /// In en, this message translates to:
  /// **'ALL ACTIVATIONS'**
  String get activationsSectionAll;

  /// No description provided for @activationsFilterAllGames.
  ///
  /// In en, this message translates to:
  /// **'All Games'**
  String get activationsFilterAllGames;

  /// No description provided for @activationsFilterFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get activationsFilterFeatured;

  /// No description provided for @activationsFilterShortestWait.
  ///
  /// In en, this message translates to:
  /// **'Shortest Wait'**
  String get activationsFilterShortestWait;

  /// No description provided for @activationsFilterMostPlayed.
  ///
  /// In en, this message translates to:
  /// **'Most Played'**
  String get activationsFilterMostPlayed;

  /// No description provided for @activationsSortByTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get activationsSortByTitle;

  /// No description provided for @activationsSortWinPoints.
  ///
  /// In en, this message translates to:
  /// **'Win Points'**
  String get activationsSortWinPoints;

  /// No description provided for @activationsSortWaitQueue.
  ///
  /// In en, this message translates to:
  /// **'Shorties Wait Queue'**
  String get activationsSortWaitQueue;

  /// No description provided for @activationsSortHighToLow.
  ///
  /// In en, this message translates to:
  /// **'High To Low'**
  String get activationsSortHighToLow;

  /// No description provided for @activationsSortLowToHigh.
  ///
  /// In en, this message translates to:
  /// **'Low To High'**
  String get activationsSortLowToHigh;

  /// No description provided for @activationsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search activations...'**
  String get activationsSearchHint;

  /// No description provided for @activationsFeaturedBadge.
  ///
  /// In en, this message translates to:
  /// **'FEATURED'**
  String get activationsFeaturedBadge;

  /// No description provided for @activationsBonusBadge.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get activationsBonusBadge;

  /// No description provided for @activationsInactiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get activationsInactiveBadge;

  /// No description provided for @activationsJoinButton.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get activationsJoinButton;

  /// No description provided for @activationsJoinComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Joining will be available soon.'**
  String get activationsJoinComingSoon;

  /// No description provided for @activationsLeaveButton.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get activationsLeaveButton;

  /// No description provided for @activationsInQueuePosition.
  ///
  /// In en, this message translates to:
  /// **'You\'re in the queue — #{number}'**
  String activationsInQueuePosition(String number);

  /// No description provided for @activationsJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t join the queue. Please try again.'**
  String get activationsJoinFailed;

  /// No description provided for @activationsLeaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t leave the queue. Please try again.'**
  String get activationsLeaveFailed;

  /// No description provided for @activationsActionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Action Failed'**
  String get activationsActionErrorTitle;

  /// No description provided for @activationsMaxQueuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Maximum Queues Reached'**
  String get activationsMaxQueuesTitle;

  /// No description provided for @activationsMaxQueuesMessage.
  ///
  /// In en, this message translates to:
  /// **'You can only be in {max} queues at the same time. Leave one to join another.'**
  String activationsMaxQueuesMessage(String max);

  /// No description provided for @activationsQueueCalled.
  ///
  /// In en, this message translates to:
  /// **'It\'s your turn — head to the booth!'**
  String get activationsQueueCalled;

  /// No description provided for @activationsQueueWaitingArea.
  ///
  /// In en, this message translates to:
  /// **'You\'re up next — head to the waiting area'**
  String get activationsQueueWaitingArea;

  /// No description provided for @activationsQueuePlaying.
  ///
  /// In en, this message translates to:
  /// **'You\'re playing now'**
  String get activationsQueuePlaying;

  /// No description provided for @activationsResultWin.
  ///
  /// In en, this message translates to:
  /// **'You won! 🏆'**
  String get activationsResultWin;

  /// No description provided for @activationsResultLose.
  ///
  /// In en, this message translates to:
  /// **'Better luck next time'**
  String get activationsResultLose;

  /// No description provided for @activationsResultDraw.
  ///
  /// In en, this message translates to:
  /// **'It\'s a draw'**
  String get activationsResultDraw;

  /// No description provided for @activationsCooldownActive.
  ///
  /// In en, this message translates to:
  /// **'You need to wait before joining this activation again.'**
  String get activationsCooldownActive;

  /// No description provided for @activationsCooldownCountdown.
  ///
  /// In en, this message translates to:
  /// **'You can join again in {time}'**
  String activationsCooldownCountdown(String time);

  /// No description provided for @activationsCannotLeavePlaying.
  ///
  /// In en, this message translates to:
  /// **'You can\'t leave while you\'re playing.'**
  String get activationsCannotLeavePlaying;

  /// No description provided for @activationsStatusInQueue.
  ///
  /// In en, this message translates to:
  /// **'In queue'**
  String get activationsStatusInQueue;

  /// No description provided for @activationsStatusPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get activationsStatusPlaying;

  /// No description provided for @activationsCapacity.
  ///
  /// In en, this message translates to:
  /// **'{count} in queue'**
  String activationsCapacity(String count);

  /// No description provided for @activationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No activations yet'**
  String get activationsEmptyTitle;

  /// No description provided for @activationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Activations open during the event — check back soon.'**
  String get activationsEmptyBody;

  /// No description provided for @activationsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load activations'**
  String get activationsErrorTitle;

  /// No description provided for @activationsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get activationsRetry;

  /// No description provided for @activationsDetailPlatformLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get activationsDetailPlatformLabel;

  /// No description provided for @activationsDetailScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get activationsDetailScoreLabel;

  /// No description provided for @activationsScoreWin.
  ///
  /// In en, this message translates to:
  /// **'Win'**
  String get activationsScoreWin;

  /// No description provided for @activationsScoreLose.
  ///
  /// In en, this message translates to:
  /// **'Lose'**
  String get activationsScoreLose;

  /// No description provided for @activationsScoreDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get activationsScoreDraw;

  /// No description provided for @activationsMaxScoreNote.
  ///
  /// In en, this message translates to:
  /// **'Capped at {max} points per player'**
  String activationsMaxScoreNote(String max);

  /// No description provided for @activationsWaitingCapacity.
  ///
  /// In en, this message translates to:
  /// **'{count} in queue'**
  String activationsWaitingCapacity(String count);

  /// No description provided for @activationsPlayingCapacity.
  ///
  /// In en, this message translates to:
  /// **'{count} playing capacity'**
  String activationsPlayingCapacity(String count);

  /// No description provided for @activationsJoinRequirementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Requirements'**
  String get activationsJoinRequirementsTitle;

  /// No description provided for @activationsReqTicketEligible.
  ///
  /// In en, this message translates to:
  /// **'Requires an eligible ticket tier'**
  String get activationsReqTicketEligible;

  /// No description provided for @activationsReqCooldown.
  ///
  /// In en, this message translates to:
  /// **'Subject to a cooldown between plays'**
  String get activationsReqCooldown;

  /// No description provided for @activationsReqQueueLimit.
  ///
  /// In en, this message translates to:
  /// **'Limited by booth queue capacity'**
  String get activationsReqQueueLimit;

  /// No description provided for @activationsInfoNote.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified when it\'s your turn to play. Arrive on time or you may lose your spot in the queue.'**
  String get activationsInfoNote;

  /// No description provided for @onboardingExploreEvents.
  ///
  /// In en, this message translates to:
  /// **'Explore Events'**
  String get onboardingExploreEvents;

  /// No description provided for @ticketFeatureScanned.
  ///
  /// In en, this message translates to:
  /// **'Scanned'**
  String get ticketFeatureScanned;

  /// No description provided for @ticketFeatureScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get ticketFeatureScan;

  /// No description provided for @ticketFeatureViewCode.
  ///
  /// In en, this message translates to:
  /// **'View Code'**
  String get ticketFeatureViewCode;

  /// No description provided for @ticketFeatureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get ticketFeatureComingSoon;

  /// No description provided for @ticketFeatureCodeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Code'**
  String get ticketFeatureCodeSheetTitle;

  /// No description provided for @ticketFeatureCodeSheetTitleFor.
  ///
  /// In en, this message translates to:
  /// **'{name} Code'**
  String ticketFeatureCodeSheetTitleFor(String name);

  /// No description provided for @ticketFeatureCodeCopyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get ticketFeatureCodeCopyButton;

  /// No description provided for @ticketFeatureCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get ticketFeatureCodeCopied;

  /// No description provided for @ticketFeatureRevealError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reveal the code. Try again.'**
  String get ticketFeatureRevealError;

  /// No description provided for @ticketFeatureViewMore.
  ///
  /// In en, this message translates to:
  /// **'View more'**
  String get ticketFeatureViewMore;

  /// No description provided for @ticketFeatureHideCode.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get ticketFeatureHideCode;

  /// No description provided for @ticketFeatureCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'CODE'**
  String get ticketFeatureCodeLabel;

  /// No description provided for @ticketFeatureCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Use this code to redeem your reward.'**
  String get ticketFeatureCodeHint;

  /// No description provided for @qrSheetViewTicketFeature.
  ///
  /// In en, this message translates to:
  /// **'View Ticket Feature'**
  String get qrSheetViewTicketFeature;

  /// No description provided for @staffRoleActivationAdmin.
  ///
  /// In en, this message translates to:
  /// **'Activation Admin'**
  String get staffRoleActivationAdmin;

  /// No description provided for @staffOperateTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Queue'**
  String get staffOperateTitle;

  /// No description provided for @staffOperateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Call players and record results'**
  String get staffOperateSubtitle;

  /// No description provided for @operateTabWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting Area'**
  String get operateTabWaiting;

  /// No description provided for @operateTabPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing Area'**
  String get operateTabPlaying;

  /// No description provided for @operateStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get operateStatusActive;

  /// No description provided for @operateCallNextButton.
  ///
  /// In en, this message translates to:
  /// **'CALL NEXT PLAYER'**
  String get operateCallNextButton;

  /// No description provided for @operateWaitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} WAITING'**
  String operateWaitingCount(int count);

  /// No description provided for @operatePlayingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} PLAYING'**
  String operatePlayingCount(int count);

  /// No description provided for @operateQueueNumber.
  ///
  /// In en, this message translates to:
  /// **'#Q{number}'**
  String operateQueueNumber(String number);

  /// No description provided for @operatePlayButton.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get operatePlayButton;

  /// No description provided for @operateCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get operateCancelButton;

  /// No description provided for @operateReportButton.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get operateReportButton;

  /// No description provided for @operateWinButton.
  ///
  /// In en, this message translates to:
  /// **'Win'**
  String get operateWinButton;

  /// No description provided for @operateLoseButton.
  ///
  /// In en, this message translates to:
  /// **'Lose'**
  String get operateLoseButton;

  /// No description provided for @operateDrawButton.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get operateDrawButton;

  /// No description provided for @operateDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get operateDeleteButton;

  /// No description provided for @operateComingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'This action isn\'t available yet'**
  String get operateComingSoonMessage;

  /// No description provided for @operateEmptyWaiting.
  ///
  /// In en, this message translates to:
  /// **'No one is waiting — tap Call Next Player to bring someone up'**
  String get operateEmptyWaiting;

  /// No description provided for @operateEmptyPlaying.
  ///
  /// In en, this message translates to:
  /// **'No one is currently playing'**
  String get operateEmptyPlaying;

  /// No description provided for @operateNoAssignedActivations.
  ///
  /// In en, this message translates to:
  /// **'No activations have been assigned to your account yet'**
  String get operateNoAssignedActivations;

  /// No description provided for @operateSelectActivation.
  ///
  /// In en, this message translates to:
  /// **'Select an activation'**
  String get operateSelectActivation;

  /// No description provided for @operateCallNextFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t call the next player. Please try again.'**
  String get operateCallNextFailed;

  /// No description provided for @operatePlayFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the game. Please try again.'**
  String get operatePlayFailed;

  /// No description provided for @operateResultFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t record the result. Please try again.'**
  String get operateResultFailed;

  /// No description provided for @operateLoadAssignedFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your assigned activations.'**
  String get operateLoadAssignedFailed;

  /// No description provided for @operateWaitingAreaFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting Area is Full'**
  String get operateWaitingAreaFullTitle;

  /// No description provided for @operateWaitingAreaFullMessage.
  ///
  /// In en, this message translates to:
  /// **'{occupancy}/{capacity} slots occupied — move a player to Playing before calling the next one.'**
  String operateWaitingAreaFullMessage(int occupancy, int capacity);

  /// No description provided for @operateQueueEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Players in Queue'**
  String get operateQueueEmptyTitle;

  /// No description provided for @operateQueueEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'There\'s no one waiting to be called right now.'**
  String get operateQueueEmptyMessage;

  /// No description provided for @operateSheetCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get operateSheetCloseButton;

  /// No description provided for @operateReportSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Participant'**
  String get operateReportSheetTitle;

  /// No description provided for @operateReportReasonNoShow.
  ///
  /// In en, this message translates to:
  /// **'No Show'**
  String get operateReportReasonNoShow;

  /// No description provided for @operateReportReasonRuleViolation.
  ///
  /// In en, this message translates to:
  /// **'Rule Violation'**
  String get operateReportReasonRuleViolation;

  /// No description provided for @operateReportReasonTechnicalIssue.
  ///
  /// In en, this message translates to:
  /// **'Technical Issue'**
  String get operateReportReasonTechnicalIssue;

  /// No description provided for @operateReportReasonDisruptiveBehavior.
  ///
  /// In en, this message translates to:
  /// **'Disruptive Behavior'**
  String get operateReportReasonDisruptiveBehavior;

  /// No description provided for @operateReportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get operateReportReasonOther;

  /// No description provided for @operateReportDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'ADDITIONAL DETAILS'**
  String get operateReportDetailsLabel;

  /// No description provided for @operateReportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Add details about the incident...'**
  String get operateReportDetailsHint;

  /// No description provided for @operateReportSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit Report'**
  String get operateReportSubmitButton;

  /// No description provided for @operateRemoveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Player from Queue?'**
  String get operateRemoveConfirmTitle;

  /// No description provided for @operateRemoveConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this player?'**
  String get operateRemoveConfirmMessage;

  /// No description provided for @operateRemoveConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get operateRemoveConfirmYes;

  /// No description provided for @operateRemoveConfirmNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get operateRemoveConfirmNo;

  /// No description provided for @operateWinConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as Win?'**
  String get operateWinConfirmTitle;

  /// No description provided for @operateLoseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as Loss?'**
  String get operateLoseConfirmTitle;

  /// No description provided for @operateDrawConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as Draw?'**
  String get operateDrawConfirmTitle;

  /// No description provided for @operateCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Player\'s Turn?'**
  String get operateCancelConfirmTitle;

  /// No description provided for @operateResultConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to record this result for {player}?'**
  String operateResultConfirmMessage(String player);

  /// No description provided for @operateCancelConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel the turn of {player}?'**
  String operateCancelConfirmMessage(String player);

  /// No description provided for @operateCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t cancel this player. Please try again.'**
  String get operateCancelFailed;

  /// No description provided for @operateReportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t submit the report. Please try again.'**
  String get operateReportFailed;

  /// No description provided for @operateRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove this player. Please try again.'**
  String get operateRemoveFailed;

  /// No description provided for @operateStaleParticipationMessage.
  ///
  /// In en, this message translates to:
  /// **'This player\'s status already changed — the list has been updated.'**
  String get operateStaleParticipationMessage;

  /// No description provided for @operateLoadRosterFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the current queue. Please try again.'**
  String get operateLoadRosterFailed;

  /// No description provided for @staffRedemptionReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Redeem Prizes'**
  String get staffRedemptionReviewTitle;

  /// No description provided for @staffRedemptionReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan & confirm prize redemptions'**
  String get staffRedemptionReviewSubtitle;

  /// No description provided for @redemptionReviewScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get redemptionReviewScanTitle;

  /// No description provided for @redemptionReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the attendee\'s QR code'**
  String get redemptionReviewHint;

  /// No description provided for @redemptionReviewNoActiveEvent.
  ///
  /// In en, this message translates to:
  /// **'No active event to review redemptions against right now.'**
  String get redemptionReviewNoActiveEvent;

  /// No description provided for @redemptionReviewNoPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'No Pending Request'**
  String get redemptionReviewNoPendingTitle;

  /// No description provided for @redemptionReviewNoPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'This attendee doesn\'t have a confirmed redemption request to fulfill yet.'**
  String get redemptionReviewNoPendingMessage;

  /// No description provided for @redemptionReviewIneligibleTitle.
  ///
  /// In en, this message translates to:
  /// **'Not Eligible'**
  String get redemptionReviewIneligibleTitle;

  /// No description provided for @redemptionConfirmSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Redemption'**
  String get redemptionConfirmSheetTitle;

  /// No description provided for @redemptionConfirmBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'{balance} pts available'**
  String redemptionConfirmBalanceLabel(Object balance);

  /// No description provided for @redemptionConfirmQtyLine.
  ///
  /// In en, this message translates to:
  /// **'QTY {quantity} · {points}pts'**
  String redemptionConfirmQtyLine(Object quantity, Object points);

  /// No description provided for @redemptionConfirmAvailableBadge.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get redemptionConfirmAvailableBadge;

  /// No description provided for @redemptionConfirmUnavailableBadge.
  ///
  /// In en, this message translates to:
  /// **'Not Available'**
  String get redemptionConfirmUnavailableBadge;

  /// No description provided for @redemptionConfirmTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Points'**
  String get redemptionConfirmTotalLabel;

  /// No description provided for @redemptionConfirmTotalValue.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String redemptionConfirmTotalValue(Object points);

  /// No description provided for @redemptionConfirmRedeemButton.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get redemptionConfirmRedeemButton;

  /// No description provided for @redemptionConfirmCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get redemptionConfirmCancelButton;

  /// No description provided for @redemptionConfirmCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get redemptionConfirmCloseButton;

  /// No description provided for @redemptionConfirmNoItemsMessage.
  ///
  /// In en, this message translates to:
  /// **'No items to redeem for this attendee yet.'**
  String get redemptionConfirmNoItemsMessage;

  /// No description provided for @redemptionConfirmInsufficientPoints.
  ///
  /// In en, this message translates to:
  /// **'Not enough points to redeem this request.'**
  String get redemptionConfirmInsufficientPoints;

  /// No description provided for @redemptionConfirmSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Redemption Confirmed'**
  String get redemptionConfirmSuccessTitle;

  /// No description provided for @redemptionConfirmSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'The prize(s) have been redeemed successfully.'**
  String get redemptionConfirmSuccessMessage;

  /// No description provided for @redemptionSuccessRedeemedBadge.
  ///
  /// In en, this message translates to:
  /// **'Redeemed'**
  String get redemptionSuccessRedeemedBadge;

  /// No description provided for @redemptionConfirmErrorNoLongerOpen.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer open. It may have already been fulfilled, cancelled, or expired.'**
  String get redemptionConfirmErrorNoLongerOpen;

  /// No description provided for @redemptionConfirmErrorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Request No Longer Open'**
  String get redemptionConfirmErrorGenericTitle;

  /// No description provided for @redemptionConfirmErrorCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Cancelled'**
  String get redemptionConfirmErrorCancelledTitle;

  /// No description provided for @redemptionConfirmErrorCancelledMessage.
  ///
  /// In en, this message translates to:
  /// **'This request was cancelled and can no longer be redeemed.'**
  String get redemptionConfirmErrorCancelledMessage;

  /// No description provided for @redemptionConfirmErrorFulfilledTitle.
  ///
  /// In en, this message translates to:
  /// **'Already Redeemed'**
  String get redemptionConfirmErrorFulfilledTitle;

  /// No description provided for @redemptionConfirmErrorFulfilledMessage.
  ///
  /// In en, this message translates to:
  /// **'This request has already been fulfilled — possibly at another desk.'**
  String get redemptionConfirmErrorFulfilledMessage;

  /// No description provided for @redemptionConfirmErrorExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Expired'**
  String get redemptionConfirmErrorExpiredTitle;

  /// No description provided for @redemptionConfirmErrorExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This request has expired and can no longer be redeemed.'**
  String get redemptionConfirmErrorExpiredMessage;

  /// No description provided for @redemptionConfirmDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Redeeming Request'**
  String get redemptionConfirmDialogTitle;

  /// No description provided for @redemptionConfirmDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to Confirm Redeeming Request for {name}'**
  String redemptionConfirmDialogMessage(Object name);

  /// No description provided for @myQueuesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Queues'**
  String get myQueuesTitle;

  /// No description provided for @myQueuesGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Queues'**
  String get myQueuesGuestTitle;

  /// No description provided for @myQueuesGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'Log in or create an account to start joining activation queues, track your spot in line and get notified when it is your turn.'**
  String get myQueuesGuestMessage;

  /// No description provided for @myQueuesSectionActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get myQueuesSectionActive;

  /// No description provided for @myQueuesSectionInQueue.
  ///
  /// In en, this message translates to:
  /// **'In queue for'**
  String get myQueuesSectionInQueue;

  /// No description provided for @myQueuesSectionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get myQueuesSectionCompleted;

  /// No description provided for @myQueuesStatusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get myQueuesStatusQueued;

  /// No description provided for @myQueuesStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get myQueuesStatusCompleted;

  /// No description provided for @myQueuesStatusCalled.
  ///
  /// In en, this message translates to:
  /// **'Called'**
  String get myQueuesStatusCalled;

  /// No description provided for @myQueuesStatusReported.
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get myQueuesStatusReported;

  /// No description provided for @myQueuesStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get myQueuesStatusCancelled;

  /// No description provided for @myQueuesStatusLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get myQueuesStatusLeft;

  /// No description provided for @myQueuesStatusRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get myQueuesStatusRemoved;

  /// No description provided for @myQueuesQueueNumber.
  ///
  /// In en, this message translates to:
  /// **'#Q{number}'**
  String myQueuesQueueNumber(String number);

  /// No description provided for @myQueuesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No queues yet'**
  String get myQueuesEmptyTitle;

  /// No description provided for @myQueuesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Join an activation to see your queue position and results here.'**
  String get myQueuesEmptyBody;

  /// No description provided for @emptyActionBrowseActivations.
  ///
  /// In en, this message translates to:
  /// **'Browse activations'**
  String get emptyActionBrowseActivations;

  /// No description provided for @myQueuesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your queues. Please try again.'**
  String get myQueuesLoadFailed;

  /// No description provided for @myQueuesResultsNote.
  ///
  /// In en, this message translates to:
  /// **'Results are reported by the game admin when the match ends. You\'ll see it here automatically.'**
  String get myQueuesResultsNote;

  /// No description provided for @activationsToggleAllActivations.
  ///
  /// In en, this message translates to:
  /// **'All Activations'**
  String get activationsToggleAllActivations;

  /// No description provided for @leaderboardInfoBanner.
  ///
  /// In en, this message translates to:
  /// **'All eligible users ranked by total score. Rankings update automatically.'**
  String get leaderboardInfoBanner;

  /// No description provided for @leaderboardEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No scores yet — be the first!'**
  String get leaderboardEmptyTitle;

  /// No description provided for @prizesPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Prizes'**
  String get prizesPageTitle;

  /// No description provided for @prizesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search prizes...'**
  String get prizesSearchHint;

  /// No description provided for @prizesAvailablePoints.
  ///
  /// In en, this message translates to:
  /// **'Available points'**
  String get prizesAvailablePoints;

  /// No description provided for @prizesPointsResetNotice.
  ///
  /// In en, this message translates to:
  /// **'All points will be reset after the event day ends'**
  String get prizesPointsResetNotice;

  /// No description provided for @prizesNotEnoughPoints.
  ///
  /// In en, this message translates to:
  /// **'Not enough points'**
  String get prizesNotEnoughPoints;

  /// No description provided for @prizesRedemptionBlocked.
  ///
  /// In en, this message translates to:
  /// **'Redeeming prizes isn\'t available for your account right now.'**
  String get prizesRedemptionBlocked;

  /// No description provided for @prizesAvailableSection.
  ///
  /// In en, this message translates to:
  /// **'Available Prizes'**
  String get prizesAvailableSection;

  /// No description provided for @prizesSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No prizes match your search.'**
  String get prizesSearchEmpty;

  /// No description provided for @prizesGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get prizesGenericError;

  /// No description provided for @prizesSoldOutPill.
  ///
  /// In en, this message translates to:
  /// **'Sold Out'**
  String get prizesSoldOutPill;

  /// No description provided for @prizesUpgradeToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to unlock'**
  String get prizesUpgradeToUnlock;

  /// No description provided for @prizesUpgradeButton.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get prizesUpgradeButton;

  /// No description provided for @prizesUpgradeTicketTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade your ticket to redeem'**
  String get prizesUpgradeTicketTitle;

  /// No description provided for @prizesUpgradeTicketBody.
  ///
  /// In en, this message translates to:
  /// **'Your current ticket isn\'t eligible for this prize.'**
  String get prizesUpgradeTicketBody;

  /// No description provided for @prizesRedeemedPill.
  ///
  /// In en, this message translates to:
  /// **'{redeemed}/{max} Redeemed'**
  String prizesRedeemedPill(int redeemed, int max);

  /// No description provided for @prizesAddedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Added'**
  String prizesAddedCount(int count);

  /// No description provided for @prizesLimitPerAttendee.
  ///
  /// In en, this message translates to:
  /// **'Limit {count} per attendee'**
  String prizesLimitPerAttendee(int count);

  /// No description provided for @prizesPointsWithUnit.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String prizesPointsWithUnit(int points);

  /// No description provided for @prizesRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Prizes Request'**
  String get prizesRequestTitle;

  /// No description provided for @prizesItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Items'**
  String prizesItemsCount(int count);

  /// No description provided for @prizesTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get prizesTotalLabel;

  /// No description provided for @prizesConfirmRequest.
  ///
  /// In en, this message translates to:
  /// **'Confirm Request'**
  String get prizesConfirmRequest;

  /// No description provided for @prizesContinueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue Shopping'**
  String get prizesContinueShopping;

  /// No description provided for @prizesRequestEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any prizes yet.'**
  String get prizesRequestEmpty;

  /// No description provided for @prizesRequestDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Request is Done Successfully'**
  String get prizesRequestDoneTitle;

  /// No description provided for @prizesRequestDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Go to the admin desk as soon as possible\nThis is not a reservation\nLimited quantity are available'**
  String get prizesRequestDoneBody;

  /// No description provided for @prizesCountdownMinutes.
  ///
  /// In en, this message translates to:
  /// **'MIN'**
  String get prizesCountdownMinutes;

  /// No description provided for @prizesCountdownSeconds.
  ///
  /// In en, this message translates to:
  /// **'SEC'**
  String get prizesCountdownSeconds;

  /// No description provided for @prizesCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel Request'**
  String get prizesCancelRequest;

  /// No description provided for @prizesConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'YES'**
  String get prizesConfirmYes;

  /// No description provided for @prizesConfirmNo.
  ///
  /// In en, this message translates to:
  /// **'NO'**
  String get prizesConfirmNo;

  /// No description provided for @prizesConfirmRemovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Removal'**
  String get prizesConfirmRemovalTitle;

  /// No description provided for @prizesConfirmRemovalBody.
  ///
  /// In en, this message translates to:
  /// **'{title} will be removed from your request. This can\'t be undone.'**
  String prizesConfirmRemovalBody(String title);

  /// No description provided for @prizesCancelRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Request'**
  String get prizesCancelRequestTitle;

  /// No description provided for @prizesCancelRequestBody.
  ///
  /// In en, this message translates to:
  /// **'Your whole request will be cancelled and the prizes released. This can\'t be undone.'**
  String get prizesCancelRequestBody;

  /// No description provided for @prizesSelectionInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Selection Needs Updating'**
  String get prizesSelectionInvalidTitle;

  /// No description provided for @prizesSelectionInvalidIntro.
  ///
  /// In en, this message translates to:
  /// **'Your selection couldn\'t be saved because of the following:'**
  String get prizesSelectionInvalidIntro;

  /// No description provided for @prizesSelectionInvalidMaxPerUser.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already claimed the maximum ({claimed}/{max}) for \"{title}\".'**
  String prizesSelectionInvalidMaxPerUser(
    Object claimed,
    Object max,
    String title,
  );

  /// No description provided for @prizesSelectionInvalidGeneric.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is no longer available in your selection.'**
  String prizesSelectionInvalidGeneric(String title);

  /// No description provided for @prizesSelectionInvalidInsufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Only {remaining} left in stock for \"{title}\".'**
  String prizesSelectionInvalidInsufficientStock(int remaining, String title);

  /// No description provided for @prizesSelectionInvalidCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get prizesSelectionInvalidCloseButton;

  /// No description provided for @operatePlayingAreaFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Playing Area is Full'**
  String get operatePlayingAreaFullTitle;

  /// No description provided for @operatePlayingAreaFullMessage.
  ///
  /// In en, this message translates to:
  /// **'{occupancy}/{capacity} slots occupied — finish a match before moving another player to Playing.'**
  String operatePlayingAreaFullMessage(int occupancy, int capacity);

  /// No description provided for @operateSlotAvailable.
  ///
  /// In en, this message translates to:
  /// **'{occupied}/{capacity} SLOT AVAILABLE'**
  String operateSlotAvailable(int occupied, int capacity);

  /// No description provided for @homeLeaderboardUpdatedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Updated just now'**
  String get homeLeaderboardUpdatedJustNow;

  /// No description provided for @homeLeaderboardUpdatedAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {time} ago'**
  String homeLeaderboardUpdatedAgo(String time);

  /// No description provided for @rafflePrizesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} prizes'**
  String rafflePrizesCount(int count);

  /// No description provided for @raffleTimeD.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String raffleTimeD(int count);

  /// No description provided for @raffleTimeH.
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String raffleTimeH(int count);

  /// No description provided for @raffleTimeM.
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String raffleTimeM(int count);

  /// No description provided for @raffleOpensIn.
  ///
  /// In en, this message translates to:
  /// **'Opens in {time}'**
  String raffleOpensIn(String time);

  /// No description provided for @raffleClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get raffleClosed;

  /// No description provided for @raffleAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get raffleAttendance;

  /// No description provided for @raffleDetailsCta.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get raffleDetailsCta;

  /// No description provided for @rafflesViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get rafflesViewAll;

  /// No description provided for @rafflesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No raffles yet'**
  String get rafflesEmpty;

  /// No description provided for @rafflesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Raffles appear here as soon as they go live.'**
  String get rafflesEmptyBody;

  /// No description provided for @raffleHowToWinTitle.
  ///
  /// In en, this message translates to:
  /// **'How to win'**
  String get raffleHowToWinTitle;

  /// No description provided for @rafflePrizesTitle.
  ///
  /// In en, this message translates to:
  /// **'Prizes'**
  String get rafflePrizesTitle;

  /// No description provided for @raffleRequiredTiers.
  ///
  /// In en, this message translates to:
  /// **'Requires'**
  String get raffleRequiredTiers;

  /// No description provided for @raffleQuantity.
  ///
  /// In en, this message translates to:
  /// **'x{count}'**
  String raffleQuantity(int count);

  /// No description provided for @raffleEntryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Entering from the app isn\'t available yet'**
  String get raffleEntryUnavailable;

  /// No description provided for @raffleEnterCta.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get raffleEnterCta;

  /// No description provided for @raffleAppliedCta.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get raffleAppliedCta;

  /// No description provided for @raffleApplyCta.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get raffleApplyCta;

  /// No description provided for @rafflesPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Raffles'**
  String get rafflesPageTitle;

  /// No description provided for @rafflesTabAll.
  ///
  /// In en, this message translates to:
  /// **'All Raffles'**
  String get rafflesTabAll;

  /// No description provided for @rafflesTabMine.
  ///
  /// In en, this message translates to:
  /// **'My Raffles'**
  String get rafflesTabMine;

  /// No description provided for @rafflesEmptyMine.
  ///
  /// In en, this message translates to:
  /// **'No raffles joined yet'**
  String get rafflesEmptyMine;

  /// No description provided for @rafflesEmptyMineBody.
  ///
  /// In en, this message translates to:
  /// **'Apply to a raffle to track it here.'**
  String get rafflesEmptyMineBody;

  /// No description provided for @rafflesBrowseAction.
  ///
  /// In en, this message translates to:
  /// **'Browse raffles'**
  String get rafflesBrowseAction;

  /// No description provided for @raffleOpenToAll.
  ///
  /// In en, this message translates to:
  /// **'Open to all tickets'**
  String get raffleOpenToAll;

  /// No description provided for @raffleActivePill.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get raffleActivePill;

  /// No description provided for @raffleLockedPill.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get raffleLockedPill;

  /// No description provided for @raffleDrawnPill.
  ///
  /// In en, this message translates to:
  /// **'Drawn'**
  String get raffleDrawnPill;

  /// No description provided for @raffleWonPill.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get raffleWonPill;

  /// No description provided for @raffleLostPill.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get raffleLostPill;

  /// No description provided for @raffleScanCta.
  ///
  /// In en, this message translates to:
  /// **'Scan Raffle'**
  String get raffleScanCta;

  /// No description provided for @raffleScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Raffle'**
  String get raffleScanTitle;

  /// No description provided for @raffleScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the raffle QR code'**
  String get raffleScanHint;

  /// No description provided for @raffleScanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scanning enters you into the raffle straight away.'**
  String get raffleScanSubtitle;

  /// No description provided for @raffleHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get raffleHowItWorks;

  /// No description provided for @rafflePrizesAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} Available'**
  String rafflePrizesAvailable(int count);

  /// No description provided for @raffleInactiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get raffleInactiveBadge;

  /// No description provided for @raffleEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Ends in {time}'**
  String raffleEndsIn(String time);

  /// No description provided for @raffleNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get raffleNotStarted;

  /// No description provided for @raffleScanShort.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get raffleScanShort;

  /// No description provided for @raffleEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get raffleEnded;

  /// No description provided for @raffleAppliedSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re In!'**
  String get raffleAppliedSheetTitle;

  /// No description provided for @raffleAppliedSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve successfully applied for {title}'**
  String raffleAppliedSheetSubtitle(String title);

  /// No description provided for @raffleAppliedSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Winners are announced by push notification\nkeep an eye on your phone!'**
  String get raffleAppliedSheetBody;

  /// No description provided for @raffleAppliedSheetViewButton.
  ///
  /// In en, this message translates to:
  /// **'View Raffle Details'**
  String get raffleAppliedSheetViewButton;

  /// No description provided for @raffleAlreadyAppliedSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Already Applied'**
  String get raffleAlreadyAppliedSheetTitle;

  /// No description provided for @raffleAlreadyAppliedSheetBody.
  ///
  /// In en, this message translates to:
  /// **'You already applied to this raffle today. Winners are announced by push notification!'**
  String get raffleAlreadyAppliedSheetBody;

  /// No description provided for @staffRaffleDrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Raffle Draw'**
  String get staffRaffleDrawTitle;

  /// No description provided for @staffRaffleDrawSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Draw and verify raffle winners'**
  String get staffRaffleDrawSubtitle;

  /// No description provided for @staffRoleRaffleScan.
  ///
  /// In en, this message translates to:
  /// **'Raffle Scan'**
  String get staffRoleRaffleScan;

  /// No description provided for @staffRoleScoreAdmin.
  ///
  /// In en, this message translates to:
  /// **'Score Admin'**
  String get staffRoleScoreAdmin;

  /// No description provided for @staffScoreAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Score Admin'**
  String get staffScoreAdminTitle;

  /// No description provided for @staffScoreAdminSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan attendees to adjust their score'**
  String get staffScoreAdminSubtitle;

  /// No description provided for @scoreAdminScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Score Admin'**
  String get scoreAdminScanTitle;

  /// No description provided for @scoreAdminScanHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the attendee\'s QR code to view and adjust their score'**
  String get scoreAdminScanHint;

  /// No description provided for @scoreAdminUserNameLabel.
  ///
  /// In en, this message translates to:
  /// **'User Name'**
  String get scoreAdminUserNameLabel;

  /// No description provided for @scoreAdminTicketTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Ticket Type'**
  String get scoreAdminTicketTypeLabel;

  /// No description provided for @scoreAdminScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoreAdminScoreLabel;

  /// No description provided for @scoreAdminAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get scoreAdminAddButton;

  /// No description provided for @scoreAdminDeductButton.
  ///
  /// In en, this message translates to:
  /// **'Deduct'**
  String get scoreAdminDeductButton;

  /// No description provided for @scoreAdminAddingTitle.
  ///
  /// In en, this message translates to:
  /// **'Adding Score?'**
  String get scoreAdminAddingTitle;

  /// No description provided for @scoreAdminAddingBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to ADD {amount} pts score to {name}'**
  String scoreAdminAddingBody(int amount, String name);

  /// No description provided for @scoreAdminDeductingTitle.
  ///
  /// In en, this message translates to:
  /// **'Deducting Score?'**
  String get scoreAdminDeductingTitle;

  /// No description provided for @scoreAdminDeductingBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to DEDUCT {amount} pts score from {name}'**
  String scoreAdminDeductingBody(int amount, String name);

  /// No description provided for @scoreAdminScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this attendee\'s score. Please try again.'**
  String get scoreAdminScanFailed;

  /// No description provided for @scoreAdminUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Score Admin'**
  String get scoreAdminUsersTitle;

  /// No description provided for @scoreAdminUsersScanCta.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scoreAdminUsersScanCta;

  /// No description provided for @scoreAdminUsersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by username, email, phone, or name...'**
  String get scoreAdminUsersSearchHint;

  /// No description provided for @scoreAdminUsersColumnUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get scoreAdminUsersColumnUsername;

  /// No description provided for @scoreAdminUsersColumnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get scoreAdminUsersColumnName;

  /// No description provided for @scoreAdminUsersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get scoreAdminUsersEmpty;

  /// No description provided for @scoreAdminUsersSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No users match your search.'**
  String get scoreAdminUsersSearchEmpty;

  /// No description provided for @scoreAdminUsersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load users. Please try again.'**
  String get scoreAdminUsersLoadFailed;

  /// No description provided for @scoreAdminNoActiveEvent.
  ///
  /// In en, this message translates to:
  /// **'No active event to adjust scores for right now.'**
  String get scoreAdminNoActiveEvent;

  /// No description provided for @raffleDrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Raffle Draw'**
  String get raffleDrawTitle;

  /// No description provided for @raffleDrawFabLabel.
  ///
  /// In en, this message translates to:
  /// **'Draw A Lucky One'**
  String get raffleDrawFabLabel;

  /// No description provided for @raffleDrawTabPool.
  ///
  /// In en, this message translates to:
  /// **'Pool'**
  String get raffleDrawTabPool;

  /// No description provided for @raffleDrawTabCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get raffleDrawTabCards;

  /// No description provided for @raffleDrawSelectRaffle.
  ///
  /// In en, this message translates to:
  /// **'Select a raffle'**
  String get raffleDrawSelectRaffle;

  /// No description provided for @raffleDrawLoadRafflesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load raffles.'**
  String get raffleDrawLoadRafflesFailed;

  /// No description provided for @raffleDrawNoRaffles.
  ///
  /// In en, this message translates to:
  /// **'No raffles available.'**
  String get raffleDrawNoRaffles;

  /// No description provided for @raffleDrawLoadPoolFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the pool.'**
  String get raffleDrawLoadPoolFailed;

  /// No description provided for @raffleDrawEmptyPool.
  ///
  /// In en, this message translates to:
  /// **'No one is in the pool yet.'**
  String get raffleDrawEmptyPool;

  /// No description provided for @raffleDrawPoolSize.
  ///
  /// In en, this message translates to:
  /// **'{count} in pool'**
  String raffleDrawPoolSize(int count);

  /// No description provided for @raffleDrawLoadCardsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load draw cards.'**
  String get raffleDrawLoadCardsFailed;

  /// No description provided for @raffleDrawEmptyCards.
  ///
  /// In en, this message translates to:
  /// **'No winners drawn yet.'**
  String get raffleDrawEmptyCards;

  /// No description provided for @raffleDrawResolveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not resolve this entry. Try again.'**
  String get raffleDrawResolveFailed;

  /// No description provided for @raffleDrawDrawFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the draw. Try again.'**
  String get raffleDrawDrawFailed;

  /// No description provided for @raffleDrawRandomOption.
  ///
  /// In en, this message translates to:
  /// **'Random draw'**
  String get raffleDrawRandomOption;

  /// No description provided for @raffleDrawManualOption.
  ///
  /// In en, this message translates to:
  /// **'Manual draw'**
  String get raffleDrawManualOption;

  /// No description provided for @raffleDrawRandomSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Random draw'**
  String get raffleDrawRandomSheetTitle;

  /// No description provided for @raffleDrawManualSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Manual draw'**
  String get raffleDrawManualSheetTitle;

  /// No description provided for @raffleDrawPrizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Prize'**
  String get raffleDrawPrizeLabel;

  /// No description provided for @raffleDrawNoPrizes.
  ///
  /// In en, this message translates to:
  /// **'This raffle has no prizes to draw for.'**
  String get raffleDrawNoPrizes;

  /// No description provided for @raffleDrawCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of winners'**
  String get raffleDrawCountLabel;

  /// No description provided for @raffleDrawDrawButton.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get raffleDrawDrawButton;

  /// No description provided for @raffleDrawSelectMember.
  ///
  /// In en, this message translates to:
  /// **'Select a pool member'**
  String get raffleDrawSelectMember;

  /// No description provided for @raffleDrawResultTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} winners drawn'**
  String raffleDrawResultTitle(int count);

  /// No description provided for @raffleDrawResultPartial.
  ///
  /// In en, this message translates to:
  /// **'Requested {requested}, only {drawn} could be drawn.'**
  String raffleDrawResultPartial(int requested, int drawn);

  /// No description provided for @raffleDrawStatusDrawn.
  ///
  /// In en, this message translates to:
  /// **'Drawn'**
  String get raffleDrawStatusDrawn;

  /// No description provided for @raffleDrawVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get raffleDrawVerified;

  /// No description provided for @raffleDrawUnverified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get raffleDrawUnverified;

  /// No description provided for @raffleDrawNotWinnable.
  ///
  /// In en, this message translates to:
  /// **'Not winnable'**
  String get raffleDrawNotWinnable;

  /// No description provided for @raffleDrawResolveWon.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get raffleDrawResolveWon;

  /// No description provided for @raffleDrawResolveLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get raffleDrawResolveLost;

  /// No description provided for @raffleDrawScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Winner'**
  String get raffleDrawScanTitle;

  /// No description provided for @raffleDrawScanHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the winner\'s ticket QR'**
  String get raffleDrawScanHint;

  /// No description provided for @raffleDrawScanVerifiedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Ticket verified.'**
  String get raffleDrawScanVerifiedGeneric;

  /// No description provided for @raffleDrawScanVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Participant Verified'**
  String get raffleDrawScanVerifiedTitle;

  /// No description provided for @raffleDrawScanHolderLabel.
  ///
  /// In en, this message translates to:
  /// **'Holder'**
  String get raffleDrawScanHolderLabel;

  /// No description provided for @raffleDrawSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get raffleDrawSearchHint;

  /// No description provided for @raffleDrawRafflesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search raffles...'**
  String get raffleDrawRafflesSearchHint;

  /// No description provided for @raffleDrawRafflesSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No raffles match your search.'**
  String get raffleDrawRafflesSearchEmpty;

  /// No description provided for @raffleDrawDrawingFor.
  ///
  /// In en, this message translates to:
  /// **'Drawing for {name}'**
  String raffleDrawDrawingFor(String name);

  /// No description provided for @raffleDrawReportButton.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get raffleDrawReportButton;

  /// No description provided for @raffleDrawReportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reporting isn\'t available for raffles yet.'**
  String get raffleDrawReportUnavailable;

  /// No description provided for @raffleDrawConfirmWinTitle.
  ///
  /// In en, this message translates to:
  /// **'Are You Sure This Is The Winner?'**
  String get raffleDrawConfirmWinTitle;

  /// No description provided for @raffleDrawConfirmLoseTitle.
  ///
  /// In en, this message translates to:
  /// **'Are You Sure This Person Lost?'**
  String get raffleDrawConfirmLoseTitle;

  /// No description provided for @raffleDrawConfirmReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report This Participant?'**
  String get raffleDrawConfirmReportTitle;

  /// No description provided for @raffleDrawNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get raffleDrawNoteLabel;

  /// No description provided for @raffleDrawNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add Note'**
  String get raffleDrawNoteHint;

  /// No description provided for @raffleDrawSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get raffleDrawSubmitButton;

  /// No description provided for @raffleDrawConfirmNoButton.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get raffleDrawConfirmNoButton;

  /// No description provided for @raffleDrawToggleRafflesList.
  ///
  /// In en, this message translates to:
  /// **'Raffles List'**
  String get raffleDrawToggleRafflesList;

  /// No description provided for @raffleDrawToggleWinnersList.
  ///
  /// In en, this message translates to:
  /// **'Winners List'**
  String get raffleDrawToggleWinnersList;

  /// No description provided for @raffleDrawQtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Qty : {count}'**
  String raffleDrawQtyLabel(int count);

  /// No description provided for @raffleDrawScanInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid QR Code'**
  String get raffleDrawScanInvalidTitle;

  /// No description provided for @raffleDrawScanInvalidSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This code isn\'t recognized'**
  String get raffleDrawScanInvalidSubtitle;

  /// No description provided for @raffleDrawScanNoEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'User Name Is Invalid'**
  String get raffleDrawScanNoEntryTitle;

  /// No description provided for @raffleDrawScanNoEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'User name is invalid or user is not joined yet'**
  String get raffleDrawScanNoEntrySubtitle;

  /// No description provided for @raffleDrawScanAlreadyWonTitle.
  ///
  /// In en, this message translates to:
  /// **'Already Won This Draw'**
  String get raffleDrawScanAlreadyWonTitle;

  /// No description provided for @raffleDrawScanAlreadyWonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This application already won a prize in this draw. The same entry can\'t win twice — select a different winner.'**
  String get raffleDrawScanAlreadyWonSubtitle;

  /// No description provided for @raffleDrawScanNextButton.
  ///
  /// In en, this message translates to:
  /// **'Next Scan'**
  String get raffleDrawScanNextButton;

  /// No description provided for @raffleDrawStatusReported.
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get raffleDrawStatusReported;

  /// No description provided for @raffleWinTitle.
  ///
  /// In en, this message translates to:
  /// **'You Won!'**
  String get raffleWinTitle;

  /// No description provided for @raffleWinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Congratulations'**
  String get raffleWinSubtitle;

  /// No description provided for @raffleWinHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'HOW IT WORKS'**
  String get raffleWinHowItWorks;

  /// No description provided for @raffleWinHowItWorksBody.
  ///
  /// In en, this message translates to:
  /// **'1. Scan the raffle QR code to enter.\n2. A winner is drawn at random.\n3. Collect your prize at the booth within 30 minutes.'**
  String get raffleWinHowItWorksBody;

  /// No description provided for @raffleWinClaimMessage.
  ///
  /// In en, this message translates to:
  /// **'You won! Head to the booth to claim.\nShow your QR code to the raffle admin.'**
  String get raffleWinClaimMessage;

  /// No description provided for @raffleWinClaimTitle.
  ///
  /// In en, this message translates to:
  /// **'You won! Head to the booth to claim.'**
  String get raffleWinClaimTitle;

  /// No description provided for @raffleWinClaimSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show your QR code to the raffle admin.'**
  String get raffleWinClaimSubtitle;

  /// No description provided for @raffleWinNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get raffleWinNeedHelp;

  /// No description provided for @raffleWinContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get raffleWinContactSupport;

  /// No description provided for @errorRafflePrizeExhausted.
  ///
  /// In en, this message translates to:
  /// **'This prize has no units left'**
  String get errorRafflePrizeExhausted;

  /// No description provided for @raffleDrawPrizeExhaustedTitle.
  ///
  /// In en, this message translates to:
  /// **'No Prizes Left'**
  String get raffleDrawPrizeExhaustedTitle;

  /// No description provided for @errorRafflePoolEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody is drawable right now'**
  String get errorRafflePoolEmpty;

  /// No description provided for @errorRaffleQrInvalid.
  ///
  /// In en, this message translates to:
  /// **'This code is not a raffle stand.'**
  String get errorRaffleQrInvalid;

  /// No description provided for @errorRaffleNotApplicable.
  ///
  /// In en, this message translates to:
  /// **'This raffle draws from everyone at the event — there\'s nothing to apply to.'**
  String get errorRaffleNotApplicable;

  /// No description provided for @errorRaffleNotEnteredToday.
  ///
  /// In en, this message translates to:
  /// **'Please enter the event first, then join raffles.'**
  String get errorRaffleNotEnteredToday;

  /// No description provided for @errorQuestNotVisible.
  ///
  /// In en, this message translates to:
  /// **'This quest is no longer available.'**
  String get errorQuestNotVisible;

  /// No description provided for @errorInvalidQrCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid QR code. Please try again.'**
  String get errorInvalidQrCode;

  /// No description provided for @errorQuestQrMismatch.
  ///
  /// In en, this message translates to:
  /// **'This QR code belongs to a different quest.'**
  String get errorQuestQrMismatch;

  /// No description provided for @raffleDrawPoolEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No One Left To Draw'**
  String get raffleDrawPoolEmptyTitle;

  /// No description provided for @raffleDrawActionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Action Failed'**
  String get raffleDrawActionErrorTitle;

  /// No description provided for @raffleDrawOkButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get raffleDrawOkButton;

  /// No description provided for @rafflesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load raffles. Please try again.'**
  String get rafflesLoadError;

  /// No description provided for @questsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get questsPageTitle;

  /// No description provided for @questsPageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Earn points while completing your quests'**
  String get questsPageSubtitle;

  /// No description provided for @questsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search quests...'**
  String get questsSearchHint;

  /// No description provided for @questsTabAll.
  ///
  /// In en, this message translates to:
  /// **'All Quests'**
  String get questsTabAll;

  /// No description provided for @questsTabFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished Quests'**
  String get questsTabFinished;

  /// No description provided for @questsScanButton.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get questsScanButton;

  /// No description provided for @questsClaimButton.
  ///
  /// In en, this message translates to:
  /// **'Claim {score}'**
  String questsClaimButton(int score);

  /// No description provided for @questsClaimedButton.
  ///
  /// In en, this message translates to:
  /// **'Claimed'**
  String get questsClaimedButton;

  /// No description provided for @questsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No quests yet'**
  String get questsEmpty;

  /// No description provided for @questsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Quests appear here during the event. Check back soon to start earning points.'**
  String get questsEmptyBody;

  /// No description provided for @questsEmptyFinished.
  ///
  /// In en, this message translates to:
  /// **'No finished quests yet'**
  String get questsEmptyFinished;

  /// No description provided for @questsEmptyFinishedBody.
  ///
  /// In en, this message translates to:
  /// **'Complete a quest to see it here.'**
  String get questsEmptyFinishedBody;

  /// No description provided for @questsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load quests. Please try again.'**
  String get questsLoadError;

  /// No description provided for @questsSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No quests match your search.'**
  String get questsSearchEmpty;

  /// No description provided for @questsClaimFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not claim this quest. Please try again.'**
  String get questsClaimFailed;

  /// No description provided for @questScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Quest'**
  String get questScanTitle;

  /// No description provided for @questScanHint.
  ///
  /// In en, this message translates to:
  /// **'Position the QR inside the frame'**
  String get questScanHint;

  /// No description provided for @questScanSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Scanned Successfully'**
  String get questScanSuccessTitle;

  /// No description provided for @questScanSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'{score} points now are ready to be claimed'**
  String questScanSuccessBody(int score);

  /// No description provided for @questClaimPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Claiming Paused'**
  String get questClaimPausedTitle;

  /// No description provided for @questClaimPausedBody.
  ///
  /// In en, this message translates to:
  /// **'Claiming is currently paused'**
  String get questClaimPausedBody;

  /// No description provided for @questScanAlreadyCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Already Completed'**
  String get questScanAlreadyCompletedTitle;

  /// No description provided for @questScanAlreadyCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'You already completed this quest today. Come back tomorrow!'**
  String get questScanAlreadyCompletedBody;

  /// No description provided for @homeOpenQuests.
  ///
  /// In en, this message translates to:
  /// **'Open Quests'**
  String get homeOpenQuests;

  /// No description provided for @receiptOrderNo.
  ///
  /// In en, this message translates to:
  /// **'Order No.'**
  String get receiptOrderNo;

  /// No description provided for @receiptOrderDate.
  ///
  /// In en, this message translates to:
  /// **'Order Date:'**
  String get receiptOrderDate;

  /// No description provided for @receiptPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method:'**
  String get receiptPaymentMethod;

  /// No description provided for @receiptTransactionDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction Details'**
  String get receiptTransactionDetails;

  /// No description provided for @receiptTicketsCount.
  ///
  /// In en, this message translates to:
  /// **'Tickets ({count})'**
  String receiptTicketsCount(int count);

  /// No description provided for @receiptPaymentBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Payment Breakdown'**
  String get receiptPaymentBreakdown;

  /// No description provided for @receiptSubtotalTickets.
  ///
  /// In en, this message translates to:
  /// **'Subtotal ({count} tickets)'**
  String receiptSubtotalTickets(int count);

  /// No description provided for @receiptServiceFee.
  ///
  /// In en, this message translates to:
  /// **'Service Fee'**
  String get receiptServiceFee;

  /// No description provided for @receiptProcessingFee.
  ///
  /// In en, this message translates to:
  /// **'Processing Fee'**
  String get receiptProcessingFee;

  /// No description provided for @receiptRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Redeemed'**
  String get receiptRedeemed;

  /// No description provided for @receiptSavedAmount.
  ///
  /// In en, this message translates to:
  /// **'Saved {amount}'**
  String receiptSavedAmount(String amount);

  /// No description provided for @receiptAccumulativeDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Accumulative {percent}% −{currency} {amount}'**
  String receiptAccumulativeDiscountLabel(
    String percent,
    String currency,
    String amount,
  );

  /// No description provided for @receiptRedemptionDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'{code} · {percent}% −{currency} {amount}'**
  String receiptRedemptionDiscountLabel(
    String code,
    String percent,
    String currency,
    String amount,
  );

  /// No description provided for @receiptGenericDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'{percent}% −{currency} {amount}'**
  String receiptGenericDiscountLabel(
    String percent,
    String currency,
    String amount,
  );

  /// No description provided for @orderStatusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get orderStatusSuccess;

  /// No description provided for @orderStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get orderStatusPending;

  /// No description provided for @orderStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get orderStatusFailed;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @orderStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get orderStatusExpired;

  /// No description provided for @devicesRevokeSessionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove device. Please try again.'**
  String get devicesRevokeSessionFailed;

  /// No description provided for @devicesRevokeAllFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out all devices. Please try again.'**
  String get devicesRevokeAllFailed;

  /// No description provided for @devicesLastActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Last active:'**
  String get devicesLastActiveLabel;

  /// No description provided for @devicesActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get devicesActiveLabel;

  /// No description provided for @devicesRevokeButton.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get devicesRevokeButton;

  /// No description provided for @devicesIpAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'IP Address'**
  String get devicesIpAddressLabel;

  /// No description provided for @devicesLastActivityLabel.
  ///
  /// In en, this message translates to:
  /// **'Last Activity'**
  String get devicesLastActivityLabel;

  /// No description provided for @devicesSessionStartedLabel.
  ///
  /// In en, this message translates to:
  /// **'Session Started'**
  String get devicesSessionStartedLabel;

  /// No description provided for @devicesActiveSessionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Sessions'**
  String get devicesActiveSessionsLabel;

  /// No description provided for @notifViewActivation.
  ///
  /// In en, this message translates to:
  /// **'View activation'**
  String get notifViewActivation;

  /// No description provided for @notifViewRaffle.
  ///
  /// In en, this message translates to:
  /// **'View raffle'**
  String get notifViewRaffle;

  /// No description provided for @codePushReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Update ready'**
  String get codePushReadyTitle;

  /// No description provided for @codePushReadyBodyRestart.
  ///
  /// In en, this message translates to:
  /// **'We\'ve downloaded improvements for FWZ. Restart the app to start using them.'**
  String get codePushReadyBodyRestart;

  /// No description provided for @codePushReadyBodyReopen.
  ///
  /// In en, this message translates to:
  /// **'We\'ve downloaded improvements for FWZ. Close the app fully and open it again to start using them.'**
  String get codePushReadyBodyReopen;

  /// No description provided for @codePushRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart required'**
  String get codePushRequiredTitle;

  /// No description provided for @codePushRequiredBodyRestart.
  ///
  /// In en, this message translates to:
  /// **'An important fix is ready. Restart FWZ to keep using the app.'**
  String get codePushRequiredBodyRestart;

  /// No description provided for @codePushRequiredBodyReopen.
  ///
  /// In en, this message translates to:
  /// **'An important fix is ready. Close FWZ fully and open it again to keep using the app.'**
  String get codePushRequiredBodyReopen;

  /// No description provided for @codePushRestartNow.
  ///
  /// In en, this message translates to:
  /// **'Restart now'**
  String get codePushRestartNow;

  /// No description provided for @codePushLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get codePushLater;

  /// No description provided for @codePushGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get codePushGotIt;

  /// No description provided for @authGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue'**
  String get authGateTitle;

  /// No description provided for @authGateMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a free account or log in to buy tickets, join activations and win prizes.'**
  String get authGateMessage;

  /// No description provided for @authGateLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authGateLogin;

  /// No description provided for @authGateSignup.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authGateSignup;

  /// No description provided for @authGateNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get authGateNotNow;

  /// No description provided for @guestUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full experience'**
  String get guestUnlockTitle;

  /// No description provided for @guestUnlockMessage.
  ///
  /// In en, this message translates to:
  /// **'Log in to join activations, complete quests, climb the leaderboard and enter raffles.'**
  String get guestUnlockMessage;

  /// No description provided for @eventsHomeLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get eventsHomeLogin;

  /// No description provided for @eventsHomeMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get eventsHomeMenu;

  /// No description provided for @eventsHomeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get eventsHomeLanguage;

  /// No description provided for @eventsHomeDisplayMode.
  ///
  /// In en, this message translates to:
  /// **'Display mode'**
  String get eventsHomeDisplayMode;

  /// No description provided for @eventsHomeThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get eventsHomeThemeDark;

  /// No description provided for @eventsHomeThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get eventsHomeThemeLight;

  /// No description provided for @eventsHomeLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get eventsHomeLogout;

  /// No description provided for @eventsHomeAllEvents.
  ///
  /// In en, this message translates to:
  /// **'All events'**
  String get eventsHomeAllEvents;

  /// No description provided for @eventsHomeTagLive.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get eventsHomeTagLive;

  /// No description provided for @eventsHomeTagOnSale.
  ///
  /// In en, this message translates to:
  /// **'Tickets on sale'**
  String get eventsHomeTagOnSale;

  /// No description provided for @eventsHomeTagComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get eventsHomeTagComingSoon;

  /// No description provided for @eventsHomeTagEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get eventsHomeTagEnded;

  /// No description provided for @eventsHomeCtaEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter event'**
  String get eventsHomeCtaEnter;

  /// No description provided for @eventsHomeCtaView.
  ///
  /// In en, this message translates to:
  /// **'View event'**
  String get eventsHomeCtaView;

  /// No description provided for @eventsHomeGetTickets.
  ///
  /// In en, this message translates to:
  /// **'Get tickets'**
  String get eventsHomeGetTickets;

  /// No description provided for @eventsHomeUnitDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get eventsHomeUnitDays;

  /// No description provided for @eventsHomeUnitHours.
  ///
  /// In en, this message translates to:
  /// **'Hrs'**
  String get eventsHomeUnitHours;

  /// No description provided for @eventsHomeUnitMinutes.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get eventsHomeUnitMinutes;

  /// No description provided for @eventsHomeUnitSeconds.
  ///
  /// In en, this message translates to:
  /// **'Sec'**
  String get eventsHomeUnitSeconds;

  /// No description provided for @eventsHomeUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming events'**
  String get eventsHomeUpcomingTitle;

  /// No description provided for @eventsHomeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get eventsHomeSeeAll;

  /// No description provided for @eventsHomeShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get eventsHomeShowLess;

  /// No description provided for @eventsHomeNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events right now. Check back soon.'**
  String get eventsHomeNoUpcoming;

  /// No description provided for @eventsHomeStubDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get eventsHomeStubDate;

  /// No description provided for @eventsHomeStubSoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get eventsHomeStubSoon;

  /// No description provided for @eventsHomeVenueTba.
  ///
  /// In en, this message translates to:
  /// **'Venue TBA'**
  String get eventsHomeVenueTba;

  /// No description provided for @eventsHomeOurEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Our events'**
  String get eventsHomeOurEventsTitle;

  /// No description provided for @eventsHomeFollowUs.
  ///
  /// In en, this message translates to:
  /// **'Follow us'**
  String get eventsHomeFollowUs;

  /// No description provided for @eventsHomeErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load events'**
  String get eventsHomeErrorTitle;

  /// No description provided for @eventsHomeErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get eventsHomeErrorMessage;

  /// No description provided for @eventsHomeRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get eventsHomeRetry;

  /// No description provided for @eventsHomeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get eventsHomeEmptyTitle;

  /// No description provided for @eventsHomeEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'New events will appear here as soon as they\'re announced.'**
  String get eventsHomeEmptyMessage;

  /// No description provided for @qrGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Your QR Code is waiting'**
  String get qrGuestTitle;

  /// No description provided for @qrGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'Log in or create an account to view your personal QR code.'**
  String get qrGuestMessage;

  /// No description provided for @guestLoginRegisterCta.
  ///
  /// In en, this message translates to:
  /// **'LOGIN / REGISTER NOW'**
  String get guestLoginRegisterCta;

  /// No description provided for @moreSectionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get moreSectionSettings;

  /// No description provided for @moreSectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get moreSectionGeneral;

  /// No description provided for @moreFwzPlatform.
  ///
  /// In en, this message translates to:
  /// **'FWZ\nPlatform'**
  String get moreFwzPlatform;

  /// No description provided for @moreBackToFwz.
  ///
  /// In en, this message translates to:
  /// **'Back To FWZ'**
  String get moreBackToFwz;

  /// No description provided for @profileGuestWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Guest'**
  String get profileGuestWelcome;

  /// No description provided for @profileGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to unlock your rank & QR'**
  String get profileGuestSubtitle;

  /// No description provided for @eventsHomeEntering.
  ///
  /// In en, this message translates to:
  /// **'ENTERING'**
  String get eventsHomeEntering;

  /// No description provided for @eventsHomeEnteringLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get eventsHomeEnteringLoading;

  /// No description provided for @eventsHomeEnteringPass.
  ///
  /// In en, this message translates to:
  /// **'Loading your {tier} ticket…'**
  String eventsHomeEnteringPass(String tier);

  /// No description provided for @errorSystemOverloaded.
  ///
  /// In en, this message translates to:
  /// **'The server is busy right now. Please try again shortly.'**
  String get errorSystemOverloaded;

  /// No description provided for @serverBusyTitle.
  ///
  /// In en, this message translates to:
  /// **'Server is busy'**
  String get serverBusyTitle;

  /// No description provided for @serverBusyRetryShortly.
  ///
  /// In en, this message translates to:
  /// **'Please try again shortly.'**
  String get serverBusyRetryShortly;

  /// No description provided for @errorSystemOverloadedWithTime.
  ///
  /// In en, this message translates to:
  /// **'The server is busy right now. Please try again in {seconds}s.'**
  String errorSystemOverloadedWithTime(String seconds);

  /// No description provided for @serverBusyRetryIn.
  ///
  /// In en, this message translates to:
  /// **'Please try again in {seconds}s.'**
  String serverBusyRetryIn(String seconds);

  /// No description provided for @homeLoginRegister.
  ///
  /// In en, this message translates to:
  /// **'Login / Register'**
  String get homeLoginRegister;

  /// No description provided for @staffSelectEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Select event'**
  String get staffSelectEventTitle;

  /// No description provided for @staffSelectEventSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the event you’re managing today — you can switch anytime from Home.'**
  String get staffSelectEventSubtitle;

  /// No description provided for @staffSelectEventFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get staffSelectEventFilterAll;

  /// No description provided for @staffSelectEventFilterLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get staffSelectEventFilterLive;

  /// No description provided for @staffSelectEventGroupLive.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get staffSelectEventGroupLive;

  /// No description provided for @staffSelectEventGroupUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get staffSelectEventGroupUpcoming;

  /// No description provided for @staffSelectEventStatusLive.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get staffSelectEventStatusLive;

  /// No description provided for @staffSelectEventStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get staffSelectEventStatusUpcoming;

  /// No description provided for @staffSelectEventAssignedNote.
  ///
  /// In en, this message translates to:
  /// **'Only events you’re assigned to as staff appear here.'**
  String get staffSelectEventAssignedNote;

  /// No description provided for @staffSelectEventEmpty.
  ///
  /// In en, this message translates to:
  /// **'No live or upcoming events right now.'**
  String get staffSelectEventEmpty;

  /// No description provided for @staffSelectEventEmptyLive.
  ///
  /// In en, this message translates to:
  /// **'No events are live right now.'**
  String get staffSelectEventEmptyLive;

  /// No description provided for @staffSelectEventLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load events. Check your connection and try again.'**
  String get staffSelectEventLoadError;

  /// No description provided for @staffSelectEventRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get staffSelectEventRetry;

  /// No description provided for @staffCurrentEventLabel.
  ///
  /// In en, this message translates to:
  /// **'Managing'**
  String get staffCurrentEventLabel;

  /// No description provided for @staffSwitchEvent.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get staffSwitchEvent;

  /// No description provided for @ticketScanCheckpointNotSet.
  ///
  /// In en, this message translates to:
  /// **'Set checkpoint'**
  String get ticketScanCheckpointNotSet;

  /// No description provided for @ticketScanCheckpointSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint'**
  String get ticketScanCheckpointSheetTitle;

  /// No description provided for @ticketScanCheckpointSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The gate this device scans at. It’s sent with every check-in.'**
  String get ticketScanCheckpointSheetSubtitle;

  /// No description provided for @ticketScanCheckpointHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gate A - South'**
  String get ticketScanCheckpointHint;

  /// No description provided for @ticketScanCheckpointSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get ticketScanCheckpointSave;

  /// No description provided for @ticketScanCheckpointClear.
  ///
  /// In en, this message translates to:
  /// **'Clear checkpoint'**
  String get ticketScanCheckpointClear;

  /// No description provided for @qrScannerLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking for a QR code…'**
  String get qrScannerLooking;

  /// No description provided for @qrScannerChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the code…'**
  String get qrScannerChecking;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonGoToHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get commonGoToHome;

  /// No description provided for @commonGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get commonGuest;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get commonReset;

  /// No description provided for @myTicketsBadgeGift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get myTicketsBadgeGift;

  /// No description provided for @notifViewMore.
  ///
  /// In en, this message translates to:
  /// **'View more'**
  String get notifViewMore;

  /// No description provided for @notifViewLess.
  ///
  /// In en, this message translates to:
  /// **'View less'**
  String get notifViewLess;

  /// No description provided for @notifMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String notifMinutesAgo(Object count);

  /// No description provided for @notifHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String notifHoursAgo(Object count);

  /// No description provided for @notifDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String notifDaysAgo(Object count);

  /// No description provided for @paymentVerifyFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not verify payment'**
  String get paymentVerifyFailedTitle;

  /// No description provided for @paymentVerifyFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Your payment may have been processed. Tap retry to check the status.'**
  String get paymentVerifyFailedBody;

  /// No description provided for @paymentStillProcessing.
  ///
  /// In en, this message translates to:
  /// **'Payment is still being processed. Please tap retry in a moment.'**
  String get paymentStillProcessing;

  /// No description provided for @paymentVerifyRetryError.
  ///
  /// In en, this message translates to:
  /// **'Could not verify payment. Please tap retry.'**
  String get paymentVerifyRetryError;

  /// No description provided for @paymentStartError.
  ///
  /// In en, this message translates to:
  /// **'Could not start payment. Please try again.'**
  String get paymentStartError;

  /// No description provided for @paymentNotCompletedError.
  ///
  /// In en, this message translates to:
  /// **'Payment could not be completed. Please try again.'**
  String get paymentNotCompletedError;

  /// No description provided for @avatarCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop Photo'**
  String get avatarCropTitle;

  /// No description provided for @avatarCropUsePhoto.
  ///
  /// In en, this message translates to:
  /// **'Use Photo'**
  String get avatarCropUsePhoto;

  /// No description provided for @profileUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Could not update profile. Please try again.'**
  String get profileUpdateError;

  /// No description provided for @pickerNoItems.
  ///
  /// In en, this message translates to:
  /// **'No items available.'**
  String get pickerNoItems;

  /// No description provided for @pickerNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String pickerNoResults(Object query);

  /// No description provided for @searchCityHint.
  ///
  /// In en, this message translates to:
  /// **'Search city...'**
  String get searchCityHint;

  /// No description provided for @loadingCities.
  ///
  /// In en, this message translates to:
  /// **'Loading cities...'**
  String get loadingCities;

  /// No description provided for @contactVerifyAndUpdate.
  ///
  /// In en, this message translates to:
  /// **'Verify & Update'**
  String get contactVerifyAndUpdate;

  /// No description provided for @contactSecurityNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Security Notice'**
  String get contactSecurityNoticeTitle;

  /// No description provided for @contactSecurityOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP verification required for all changes'**
  String get contactSecurityOtp;

  /// No description provided for @contactSecurityLogged.
  ///
  /// In en, this message translates to:
  /// **'All updates are logged for security'**
  String get contactSecurityLogged;

  /// No description provided for @contactSecurityExpiry.
  ///
  /// In en, this message translates to:
  /// **'Verification code expires in 5 minutes'**
  String get contactSecurityExpiry;

  /// No description provided for @contactSecurityUnique.
  ///
  /// In en, this message translates to:
  /// **'Email must be unique to your account'**
  String get contactSecurityUnique;

  /// No description provided for @ordersLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load orders'**
  String get ordersLoadErrorTitle;

  /// No description provided for @ordersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load orders. Please try again.'**
  String get ordersLoadError;

  /// No description provided for @orderLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load order'**
  String get orderLoadErrorTitle;

  /// No description provided for @orderDetailsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load order details. Please try again.'**
  String get orderDetailsLoadError;

  /// No description provided for @ordersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get ordersEmptyTitle;

  /// No description provided for @ordersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your order history will appear here.'**
  String get ordersEmptyBody;

  /// No description provided for @ordersGroupToday.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get ordersGroupToday;

  /// No description provided for @ordersGroupThisWeek.
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK'**
  String get ordersGroupThisWeek;

  /// No description provided for @ordersGroupThisMonth.
  ///
  /// In en, this message translates to:
  /// **'THIS MONTH'**
  String get ordersGroupThisMonth;

  /// No description provided for @ordersGroupEarlier.
  ///
  /// In en, this message translates to:
  /// **'EARLIER'**
  String get ordersGroupEarlier;

  /// No description provided for @ticketsDefaultEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Esports Event 2026'**
  String get ticketsDefaultEventTitle;

  /// No description provided for @ticketsDefaultEventDescription.
  ///
  /// In en, this message translates to:
  /// **'Get your tickets for the ultimate esports experience.'**
  String get ticketsDefaultEventDescription;

  /// No description provided for @ticketsDateTba.
  ///
  /// In en, this message translates to:
  /// **'Date TBA'**
  String get ticketsDateTba;

  /// No description provided for @ticketsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tickets...'**
  String get ticketsSearchHint;

  /// No description provided for @ticketsPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get ticketsPickDate;

  /// No description provided for @ticketsConfirmRange.
  ///
  /// In en, this message translates to:
  /// **'Confirm range'**
  String get ticketsConfirmRange;

  /// No description provided for @ticketsFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Tickets'**
  String get ticketsFilterTitle;

  /// No description provided for @ticketsFilterDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get ticketsFilterDay;

  /// No description provided for @ticketsShowingFor.
  ///
  /// In en, this message translates to:
  /// **'Showing tickets for '**
  String get ticketsShowingFor;

  /// No description provided for @ticketsShowOneResult.
  ///
  /// In en, this message translates to:
  /// **'Show 1 result'**
  String get ticketsShowOneResult;

  /// No description provided for @ticketsShowResults.
  ///
  /// In en, this message translates to:
  /// **'Show {count} results'**
  String ticketsShowResults(Object count);

  /// No description provided for @ticketsDayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get ticketsDayToday;

  /// No description provided for @ticketsDayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get ticketsDayTomorrow;

  /// No description provided for @ticketsDayThisWeekend.
  ///
  /// In en, this message translates to:
  /// **'This Weekend'**
  String get ticketsDayThisWeekend;

  /// No description provided for @ticketsDayCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom date'**
  String get ticketsDayCustom;

  /// No description provided for @ticketsIncludedLabel.
  ///
  /// In en, this message translates to:
  /// **'Included:'**
  String get ticketsIncludedLabel;

  /// No description provided for @ticketsSeeMore.
  ///
  /// In en, this message translates to:
  /// **'see more'**
  String get ticketsSeeMore;

  /// No description provided for @activationLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this activation. Please try again.'**
  String get activationLoadError;

  /// No description provided for @activationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load activations. Please try again.'**
  String get activationsLoadError;

  /// No description provided for @bannersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load banners.'**
  String get bannersLoadError;

  /// No description provided for @eventLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load event data. Please try again.'**
  String get eventLoadError;

  /// No description provided for @ticketsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load tickets. Please try again.'**
  String get ticketsLoadError;

  /// No description provided for @prizesConfirmRequestError.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm your request. Please try again.'**
  String get prizesConfirmRequestError;

  /// No description provided for @prizesUpdateRequestError.
  ///
  /// In en, this message translates to:
  /// **'Could not update your request. Please try again.'**
  String get prizesUpdateRequestError;

  /// No description provided for @prizesCancelRequestError.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel your request. Please try again.'**
  String get prizesCancelRequestError;

  /// No description provided for @prizesSaveSelectionError.
  ///
  /// In en, this message translates to:
  /// **'Could not save your selection. Please try again.'**
  String get prizesSaveSelectionError;

  /// No description provided for @queueChannelName.
  ///
  /// In en, this message translates to:
  /// **'Queue status'**
  String get queueChannelName;

  /// No description provided for @queueChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Live activation queue status'**
  String get queueChannelDescription;

  /// No description provided for @ticketsRangeFrom.
  ///
  /// In en, this message translates to:
  /// **'FROM'**
  String get ticketsRangeFrom;

  /// No description provided for @ticketsRangeTo.
  ///
  /// In en, this message translates to:
  /// **'TO'**
  String get ticketsRangeTo;

  /// No description provided for @shakeWellCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get shakeWellCardTitle;

  /// No description provided for @shakeWellCardText.
  ///
  /// In en, this message translates to:
  /// **'Ride a giant can down the mountain. In 3D, right on your phone.'**
  String get shakeWellCardText;

  /// No description provided for @shakeWellCardPlay.
  ///
  /// In en, this message translates to:
  /// **'Play now'**
  String get shakeWellCardPlay;

  /// No description provided for @shakeWellCardBest.
  ///
  /// In en, this message translates to:
  /// **'Best: {score}'**
  String shakeWellCardBest(String score);

  /// No description provided for @shakeWellPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get shakeWellPause;

  /// No description provided for @shakeWellExit.
  ///
  /// In en, this message translates to:
  /// **'Back to FWZ'**
  String get shakeWellExit;

  /// No description provided for @shakeWellSoundOn.
  ///
  /// In en, this message translates to:
  /// **'Turn sound on'**
  String get shakeWellSoundOn;

  /// No description provided for @shakeWellSoundOff.
  ///
  /// In en, this message translates to:
  /// **'Turn sound off'**
  String get shakeWellSoundOff;

  /// No description provided for @shakeWellPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get shakeWellPlay;

  /// No description provided for @shakeWellModes.
  ///
  /// In en, this message translates to:
  /// **'Modes'**
  String get shakeWellModes;

  /// No description provided for @shakeWellHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get shakeWellHowTo;

  /// No description provided for @shakeWellPrevCan.
  ///
  /// In en, this message translates to:
  /// **'Previous can'**
  String get shakeWellPrevCan;

  /// No description provided for @shakeWellNextCan.
  ///
  /// In en, this message translates to:
  /// **'Next can'**
  String get shakeWellNextCan;

  /// No description provided for @shakeWellFailed.
  ///
  /// In en, this message translates to:
  /// **'Did not load. Tap to try again'**
  String get shakeWellFailed;

  /// No description provided for @shakeWellNo3d.
  ///
  /// In en, this message translates to:
  /// **'This phone cannot show 3D'**
  String get shakeWellNo3d;

  /// No description provided for @shakeWellDragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to turn'**
  String get shakeWellDragHint;

  /// No description provided for @shakeWellCount.
  ///
  /// In en, this message translates to:
  /// **'{i} of {n}'**
  String shakeWellCount(String i, String n);

  /// No description provided for @shakeWellCanLabel.
  ///
  /// In en, this message translates to:
  /// **'The {can} can. Drag to turn it, tap another can to choose it'**
  String shakeWellCanLabel(String can);

  /// No description provided for @shakeWellSeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Seven cans on a snow course at sunset'**
  String get shakeWellSeeTitle;

  /// No description provided for @shakeWellSeeRun.
  ///
  /// In en, this message translates to:
  /// **'The run, seen from behind the racer'**
  String get shakeWellSeeRun;

  /// No description provided for @shakeWellPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get shakeWellPaused;

  /// No description provided for @shakeWellPausedText.
  ///
  /// In en, this message translates to:
  /// **'The can keeps its pressure.'**
  String get shakeWellPausedText;

  /// No description provided for @shakeWellResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get shakeWellResume;

  /// No description provided for @shakeWellRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get shakeWellRestart;

  /// No description provided for @shakeWellMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get shakeWellMenu;

  /// No description provided for @shakeWellClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get shakeWellClose;

  /// No description provided for @shakeWellResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get shakeWellResult;

  /// No description provided for @shakeWellFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get shakeWellFinish;

  /// No description provided for @shakeWellCrushed.
  ///
  /// In en, this message translates to:
  /// **'Crushed'**
  String get shakeWellCrushed;

  /// No description provided for @shakeWellNewBest.
  ///
  /// In en, this message translates to:
  /// **'New best'**
  String get shakeWellNewBest;

  /// No description provided for @shakeWellGoAgain.
  ///
  /// In en, this message translates to:
  /// **'Go again'**
  String get shakeWellGoAgain;

  /// No description provided for @shakeWellLineMedal.
  ///
  /// In en, this message translates to:
  /// **'Shaken, not dented past repair.'**
  String get shakeWellLineMedal;

  /// No description provided for @shakeWellLineSlow.
  ///
  /// In en, this message translates to:
  /// **'The clock was faster this time.'**
  String get shakeWellLineSlow;

  /// No description provided for @shakeWellLineNoTime.
  ///
  /// In en, this message translates to:
  /// **'No time without a finish line.'**
  String get shakeWellLineNoTime;

  /// No description provided for @shakeWellLineCrushed.
  ///
  /// In en, this message translates to:
  /// **'Three dents. That one goes in the recycling.'**
  String get shakeWellLineCrushed;

  /// No description provided for @shakeWellGold.
  ///
  /// In en, this message translates to:
  /// **'Gold medal'**
  String get shakeWellGold;

  /// No description provided for @shakeWellSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver medal'**
  String get shakeWellSilver;

  /// No description provided for @shakeWellBronze.
  ///
  /// In en, this message translates to:
  /// **'Bronze medal'**
  String get shakeWellBronze;

  /// No description provided for @shakeWellDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get shakeWellDistance;

  /// No description provided for @shakeWellCans.
  ///
  /// In en, this message translates to:
  /// **'Cans'**
  String get shakeWellCans;

  /// No description provided for @shakeWellRolls.
  ///
  /// In en, this message translates to:
  /// **'Rolls'**
  String get shakeWellRolls;

  /// No description provided for @shakeWellBestPop.
  ///
  /// In en, this message translates to:
  /// **'Best pop'**
  String get shakeWellBestPop;

  /// No description provided for @shakeWellNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get shakeWellNone;

  /// No description provided for @shakeWellBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get shakeWellBest;

  /// No description provided for @shakeWellNoRun.
  ///
  /// In en, this message translates to:
  /// **'No run yet'**
  String get shakeWellNoRun;

  /// No description provided for @shakeWellSeconds.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get shakeWellSeconds;

  /// No description provided for @shakeWellMetres.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get shakeWellMetres;

  /// No description provided for @shakeWellKmh.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get shakeWellKmh;

  /// No description provided for @shakeWellDentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Dents, three end the run'**
  String get shakeWellDentsLabel;

  /// No description provided for @shakeWellGaugeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pressure and how much points count'**
  String get shakeWellGaugeLabel;

  /// No description provided for @shakeWellPop.
  ///
  /// In en, this message translates to:
  /// **'Pop'**
  String get shakeWellPop;

  /// No description provided for @shakeWellPopTab.
  ///
  /// In en, this message translates to:
  /// **'Pop the tab'**
  String get shakeWellPopTab;

  /// No description provided for @shakeWellJump.
  ///
  /// In en, this message translates to:
  /// **'Jump'**
  String get shakeWellJump;

  /// No description provided for @shakeWellJumpLabel.
  ///
  /// In en, this message translates to:
  /// **'Jump, hold to glide'**
  String get shakeWellJumpLabel;

  /// No description provided for @shakeWellGlide.
  ///
  /// In en, this message translates to:
  /// **'Glide'**
  String get shakeWellGlide;

  /// No description provided for @shakeWellSteer.
  ///
  /// In en, this message translates to:
  /// **'Steer'**
  String get shakeWellSteer;

  /// No description provided for @shakeWellSteerText.
  ///
  /// In en, this message translates to:
  /// **'Slide your left thumb.'**
  String get shakeWellSteerText;

  /// No description provided for @shakeWellHop.
  ///
  /// In en, this message translates to:
  /// **'Hop'**
  String get shakeWellHop;

  /// No description provided for @shakeWellHopText.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere on the right half.'**
  String get shakeWellHopText;

  /// No description provided for @shakeWellGlideText.
  ///
  /// In en, this message translates to:
  /// **'Keep holding in the air. The wings open.'**
  String get shakeWellGlideText;

  /// No description provided for @shakeWellRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get shakeWellRoll;

  /// No description provided for @shakeWellRollText.
  ///
  /// In en, this message translates to:
  /// **'Flick sideways in the air.'**
  String get shakeWellRollText;

  /// No description provided for @shakeWellHow1.
  ///
  /// In en, this message translates to:
  /// **'Tricks and clean landings shake the can. More pressure, more points.'**
  String get shakeWellHow1;

  /// No description provided for @shakeWellHow2.
  ///
  /// In en, this message translates to:
  /// **'Pop the tab to turn pressure into speed. Barriers and crates break.'**
  String get shakeWellHow2;

  /// No description provided for @shakeWellHow3.
  ///
  /// In en, this message translates to:
  /// **'Rock does not break. Three dents and the can is crushed.'**
  String get shakeWellHow3;

  /// No description provided for @shakeWellHintSteer.
  ///
  /// In en, this message translates to:
  /// **'Slide your left thumb to steer'**
  String get shakeWellHintSteer;

  /// No description provided for @shakeWellHintHop.
  ///
  /// In en, this message translates to:
  /// **'Tap on the right to hop'**
  String get shakeWellHintHop;

  /// No description provided for @shakeWellHintRoll.
  ///
  /// In en, this message translates to:
  /// **'Flick sideways to roll'**
  String get shakeWellHintRoll;

  /// No description provided for @shakeWellHintGlide.
  ///
  /// In en, this message translates to:
  /// **'Hold on the right to glide'**
  String get shakeWellHintGlide;

  /// No description provided for @shakeWellGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get shakeWellGo;

  /// No description provided for @shakeWellFlat.
  ///
  /// In en, this message translates to:
  /// **'Not enough pressure'**
  String get shakeWellFlat;

  /// No description provided for @shakeWellRedline.
  ///
  /// In en, this message translates to:
  /// **'Redline pop'**
  String get shakeWellRedline;

  /// No description provided for @shakeWellBurst.
  ///
  /// In en, this message translates to:
  /// **'Burst. Pop it sooner'**
  String get shakeWellBurst;

  /// No description provided for @shakeWellGap.
  ///
  /// In en, this message translates to:
  /// **'Hold to glide'**
  String get shakeWellGap;

  /// No description provided for @shakeWellLid.
  ///
  /// In en, this message translates to:
  /// **'Landed on the lid'**
  String get shakeWellLid;

  /// No description provided for @shakeWellSoft.
  ///
  /// In en, this message translates to:
  /// **'Pop breaks those'**
  String get shakeWellSoft;

  /// No description provided for @shakeWellRock.
  ///
  /// In en, this message translates to:
  /// **'Rock wins'**
  String get shakeWellRock;

  /// No description provided for @shakeWellClean.
  ///
  /// In en, this message translates to:
  /// **'Clean landing'**
  String get shakeWellClean;

  /// No description provided for @shakeWellAgain.
  ///
  /// In en, this message translates to:
  /// **'Another roll'**
  String get shakeWellAgain;

  /// No description provided for @shakeWellGate.
  ///
  /// In en, this message translates to:
  /// **'Gate'**
  String get shakeWellGate;

  /// No description provided for @shakeWellSmash.
  ///
  /// In en, this message translates to:
  /// **'Smash'**
  String get shakeWellSmash;

  /// No description provided for @shakeWellNear.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get shakeWellNear;

  /// No description provided for @shakeWellCanOriginal.
  ///
  /// In en, this message translates to:
  /// **'Energy Drink'**
  String get shakeWellCanOriginal;

  /// No description provided for @shakeWellCanOriginalTaste.
  ///
  /// In en, this message translates to:
  /// **'The original'**
  String get shakeWellCanOriginalTaste;

  /// No description provided for @shakeWellCanOriginalLine.
  ///
  /// In en, this message translates to:
  /// **'The one everybody knows.'**
  String get shakeWellCanOriginalLine;

  /// No description provided for @shakeWellCanZero.
  ///
  /// In en, this message translates to:
  /// **'Zero'**
  String get shakeWellCanZero;

  /// No description provided for @shakeWellCanZeroTaste.
  ///
  /// In en, this message translates to:
  /// **'Zero sugar, low calories'**
  String get shakeWellCanZeroTaste;

  /// No description provided for @shakeWellCanZeroLine.
  ///
  /// In en, this message translates to:
  /// **'Nothing in it but speed.'**
  String get shakeWellCanZeroLine;

  /// No description provided for @shakeWellCanSugarfree.
  ///
  /// In en, this message translates to:
  /// **'Sugarfree'**
  String get shakeWellCanSugarfree;

  /// No description provided for @shakeWellCanSugarfreeTaste.
  ///
  /// In en, this message translates to:
  /// **'No sugar'**
  String get shakeWellCanSugarfreeTaste;

  /// No description provided for @shakeWellCanSugarfreeLine.
  ///
  /// In en, this message translates to:
  /// **'No sugar, no excuses.'**
  String get shakeWellCanSugarfreeLine;

  /// No description provided for @shakeWellCanWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter Edition'**
  String get shakeWellCanWinter;

  /// No description provided for @shakeWellCanWinterTaste.
  ///
  /// In en, this message translates to:
  /// **'Pomelo'**
  String get shakeWellCanWinterTaste;

  /// No description provided for @shakeWellCanWinterLine.
  ///
  /// In en, this message translates to:
  /// **'Best served with snow.'**
  String get shakeWellCanWinterLine;

  /// No description provided for @shakeWellCanSeablue.
  ///
  /// In en, this message translates to:
  /// **'Sea Blue Edition'**
  String get shakeWellCanSeablue;

  /// No description provided for @shakeWellCanSeablueTaste.
  ///
  /// In en, this message translates to:
  /// **'Cherry and wild berries'**
  String get shakeWellCanSeablueTaste;

  /// No description provided for @shakeWellCanSeablueLine.
  ///
  /// In en, this message translates to:
  /// **'No sea in sight.'**
  String get shakeWellCanSeablueLine;

  /// No description provided for @shakeWellCanWhite.
  ///
  /// In en, this message translates to:
  /// **'White Edition'**
  String get shakeWellCanWhite;

  /// No description provided for @shakeWellCanWhiteTaste.
  ///
  /// In en, this message translates to:
  /// **'Coconut and berry'**
  String get shakeWellCanWhiteTaste;

  /// No description provided for @shakeWellCanWhiteLine.
  ///
  /// In en, this message translates to:
  /// **'Hard to find in a snowstorm.'**
  String get shakeWellCanWhiteLine;

  /// No description provided for @shakeWellCanPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple Edition'**
  String get shakeWellCanPurple;

  /// No description provided for @shakeWellCanPurpleTaste.
  ///
  /// In en, this message translates to:
  /// **'Açai berry'**
  String get shakeWellCanPurpleTaste;

  /// No description provided for @shakeWellCanPurpleLine.
  ///
  /// In en, this message translates to:
  /// **'Looks fast standing still.'**
  String get shakeWellCanPurpleLine;

  /// No description provided for @shakeWellModeDescent.
  ///
  /// In en, this message translates to:
  /// **'Descent'**
  String get shakeWellModeDescent;

  /// No description provided for @shakeWellModeDescentText.
  ///
  /// In en, this message translates to:
  /// **'No finish line. It gets faster, three dents end it.'**
  String get shakeWellModeDescentText;

  /// No description provided for @shakeWellModeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily: Low Gravity'**
  String get shakeWellModeDaily;

  /// No description provided for @shakeWellModeDailyText.
  ///
  /// In en, this message translates to:
  /// **'A new course every day, the same for everybody. Things fall three quarters as fast.'**
  String get shakeWellModeDailyText;

  /// No description provided for @shakeWellModeTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial: First Light'**
  String get shakeWellModeTrial;

  /// No description provided for @shakeWellModeTrialText.
  ///
  /// In en, this message translates to:
  /// **'1,500 m against the clock. Gold under 46 s, silver under 49 s, bronze under 53 s.'**
  String get shakeWellModeTrialText;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
