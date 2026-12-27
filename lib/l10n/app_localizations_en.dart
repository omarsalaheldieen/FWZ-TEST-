// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FWZ';

  @override
  String get welcomeText => 'Mora';

  @override
  String get changeLanguage => 'Change Language';

  @override
  String get changeTheme => 'Change Theme';

  @override
  String get continueText => 'Continue';

  @override
  String get onboardingDescription => 'Welcome to FWZ';

  @override
  String get onboardingTitle1 => 'EVERY EVENT.\nONE APP.';

  @override
  String get onboardingDesc1 =>
      'Esports nights, festivals and pro tournaments — all hosted on FWZ.';

  @override
  String get onboardingTitle2 => 'BUY IT.\nCLAIM IT.';

  @override
  String get onboardingDesc2 =>
      'Grab a ticket in seconds or claim yours with an invite code. Scan your QR at the gate.';

  @override
  String get onboardingTitle3 => 'PLAY.\nWIN BIG.';

  @override
  String get onboardingDesc3 =>
      'Join tournaments, activations and raffles — climb the live leaderboard.';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get signUpForFree => 'Sign Up For Free.';

  @override
  String get createAccount => 'Create Account';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get loginToYourAccount => 'Sign In to your account';

  @override
  String get invalidUserName => 'Username contains invalid characters';

  @override
  String get userName => 'User Name';

  @override
  String get userNameHint => 'Enter your user name';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'Enter your Email';

  @override
  String get mobileNumber => 'Mobile No.';

  @override
  String get loginIdentifier => 'User Name / Email';

  @override
  String get loginIdentifierHint => 'Enter your user name or email';

  @override
  String get password => 'Password';

  @override
  String get enterPassword => 'Enter your Password';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgetPassword => 'Forget Password?';

  @override
  String get invalidPasswordCharacters => 'Password has invalid characters';

  @override
  String get signUp => 'Sign Up';

  @override
  String get signIn => 'Sign In';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get didntHaveAccount => 'Don\'t have an account?';

  @override
  String get signUpWithGoogle => 'Sign Up With Google';

  @override
  String get selectVerificationMethod => 'Select Verification Method';

  @override
  String get verification => 'Verification';

  @override
  String get verifyCode => 'Verify Code';

  @override
  String get copyRight => 'Copyright 2026 FWZ ©';

  @override
  String get help => 'Help';

  @override
  String get privacy => 'Privacy';

  @override
  String get terms => 'Terms';

  @override
  String get requiredField => 'Required';

  @override
  String get verificationCode => 'Verification Code';

  @override
  String get verificationSubtitle =>
      'Choose how you\'d like to receive your\n verification code';

  @override
  String get send => 'Send Verification Code';

  @override
  String get needHelp => 'Need help?';

  @override
  String get contactSupport => 'Contact Support';

  @override
  String get insertUserName => 'Insert User Name';

  @override
  String get nameMinLength => 'Name must be at least 4 characters';

  @override
  String get nameStartsWithNumber => 'Username cannot start with a number';

  @override
  String get insertEmail => 'Insert Email';

  @override
  String get invalidEmail => 'Invalid Email';

  @override
  String get insertOtp => 'Insert OTP';

  @override
  String get invalidOtp => 'Invalid OTP format';

  @override
  String get insertMobile => 'Insert Mobile Number';

  @override
  String get invalidMobile => 'Invalid Mobile number';

  @override
  String get passwordMinLength => 'Password must be at least 8 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get insertDiscordUsername => 'Insert Discord username';

  @override
  String get invalidDiscordUsername => 'Invalid Discord username';

  @override
  String get insertInGameUid => 'Insert In-Game UID';

  @override
  String get invalidUid => 'Invalid UID (must be 6–12 digits)';

  @override
  String fieldCannotBeEmpty(Object fieldName) {
    return '$fieldName cannot be empty';
  }

  @override
  String get enterCodeTitle => 'Enter Code';

  @override
  String get verificationSent => 'We sent a verification code to';

  @override
  String get timer => '00:00';

  @override
  String get verifyButton => 'Verify';

  @override
  String get didntReceiveCode => 'Didn\'t receive the code?';

  @override
  String get resend => 'Resend';

  @override
  String get createPasswordTitle => 'Create Your Password';

  @override
  String get securePassword => 'Set up a secure password for';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get enterNewPassword => 'Enter new password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get passwordStrength => 'Password strength';

  @override
  String get minCharacters => 'At least 8 characters';

  @override
  String get oneUppercase => 'One uppercase letter';

  @override
  String get oneLowercase => 'One lowercase letter';

  @override
  String get oneNumber => 'One number';

  @override
  String get passwordsMatch => 'Passwords match';

  @override
  String get passwordStrengthNone => 'None';

  @override
  String get passwordStrengthEasy => 'Easy';

  @override
  String get passwordStrengthWeak => 'Weak';

  @override
  String get passwordStrengthMedium => 'Medium';

  @override
  String get passwordStrengthStrong => 'Strong';

  @override
  String get passwordStrengthVeryStrong => 'Very Strong';

  @override
  String get refundPolicyTitle => 'Refund Policy';

  @override
  String get ticketConfirmationTitle => '1. Ticket Confirmation';

  @override
  String get ticketConfirmationBody =>
      'You will receive your ticket purchase confirmation on your email.';

  @override
  String get ticketRefundTitle => '2. Ticket Refund';

  @override
  String get ticketRefundBody => 'All Sales are final and non-refundable.';

  @override
  String get eventCancellationTitle => '3. Event Cancellation or Postponement';

  @override
  String get eventCancellationBody =>
      'If an event is cancelled by the organizer, all ticket holders will receive a full refund automatically. If an event is postponed, your ticket will remain valid for the new date. If you are unable to attend the rescheduled event, you may request a full refund within 7 days of the postponement announcement.';

  @override
  String get refundRequestTitle => '4. How to Request a Refund?';

  @override
  String get refundRequestBody =>
      'To submit a refund request, go to our Online Portals or contact our support team at info@fwz.gg with your order number. The refund will be processed through your original payment method.';

  @override
  String get shippingPolicyTitle => 'Shipping Policy';

  @override
  String get digitalProductsTitle => '1. Digital Products';

  @override
  String get digitalProductsBody =>
      'All tickets and digital products sold through FWZ are delivered electronically. There is no physical shipping involved.';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get whoWeAreTitle => '1. WHO WE ARE';

  @override
  String get fwzServicesTitle => '1.1 FWZ Services';

  @override
  String get fwzServicesBody =>
      'FWZ is an esports organization founded to bridge the gap between brands and the younger, tech-savvy, and loyal audience of gamers and esports enthusiasts through immersive and impactful experiences.\n\nFWZ\'s products, features, and offerings are available:\n\n1. Online through official FWZ website: fwz.gg\n2. Through online portals and official social media channels.\n\nTogether, these are referred to as \"FWZ Properties\" or the \"Services\".';

  @override
  String get whosWhoTitle => '1.2 Who\'s Who';

  @override
  String get whosWhoBody =>
      'When this Privacy Policy uses the term \"Organizers\", it refers to FWZ and affiliated partners.\n\n\"Consumers\" are individuals using the Services to register for tournaments, attend live events, purchase tickets, or view broadcasts.\n\nOrganizers, Consumers, and third parties using our Services are collectively referred to in this Policy as \"Users,\" \"you,\" or \"your.\"\n\nFWZ, headquartered in Cairo, Egypt, is the primary data controller for information collected through FWZ online portals.\n\nIf you have questions or concerns, please contact us at: info@fwz.gg';

  @override
  String get privacyStatementTitle => '2. OUR PRIVACY STATEMENT';

  @override
  String get fwzPortalsTitle => '2.1 FWZ Online Portals';

  @override
  String get fwzPortalsBody =>
      'This Privacy Policy sets out our practices regarding personal information (\"Personal Data\") that identifies you or could be used to identify you, and which we collect when you use our Services.\n\nMoreover, we collect Non-Personal Data, which cannot be used to identify you. We take your privacy seriously and encourage you to read this Policy very carefully.';

  @override
  String get personalDataTitle => '3. PERSONAL DATA THAT WE COLLECT';

  @override
  String get allUsersDataTitle => '3.1 Information Collected from All Users';

  @override
  String get allUsersDataBody =>
      '• Information you provide directly: name, email, phone number, password, gamer tag, team affiliation, age, preferences, survey responses, or inquiries.\n• Automatic data: IP address, browser type, crash reports, browsing history on our Sites, and data collected through cookies, pixels, or other tracking technologies.';

  @override
  String get consumersDataTitle => '3.2 Information Collected from Consumers';

  @override
  String get consumersDataBody =>
      'If you are a participant or attendee:\n\n• Ticketing & registration data: event registration forms, ticket purchase details, seat assignments, or attendance confirmations.\n• Financial data: payment card details processed securely by third-party providers.\n• Tournament-specific data: eligibility confirmations, match results, gamer IDs.';

  @override
  String get thirdPartyDataTitle => '3.3 Information from Third Parties';

  @override
  String get thirdPartyDataBody =>
      'We may collect or receive data from:\n\n• Social media logins (Facebook, Google, Apple, etc.).\n• Payment processors and ticketing partners.\n• Tournament partners and event venues.';

  @override
  String get howWeUseTitle => '4. HOW WE USE YOUR PERSONAL DATA';

  @override
  String get howWeUseBody =>
      'We use your Personal Data in the following ways:\n\n1. To provide the Services: process registrations, validate tickets, confirm tournament eligibility.\n2. To communicate with you: send schedules, updates, results, customer support messages.\n3. For internal operations: improve performance, prevent fraud, enforce Terms of Service.\n4. For marketing (with consent): share news about FWZ, future tournaments, and relevant esports promotions.\n5. For organizer communications: allow organizers to contact registered players or attendees.\n6. For compliance: meet legal, tax, and security obligations.';

  @override
  String get howWeShareTitle => '5. HOW WE SHARE & DISCLOSE YOUR PERSONAL DATA';

  @override
  String get howWeShareBody =>
      'We do not sell your Personal Data. We may share it with:\n\n• Tournament partners & organizers: to validate eligibility, deliver prizes, or manage registrations.\n• Venues and security providers: to manage event access and safety.\n• Legal authorities: if required to comply with law, regulations, or valid requests.';

  @override
  String get privacyLastUpdated => 'Last Updated';

  @override
  String get privacyLastUpdatedDate => 'Thursday, 19th February, 2026';

  @override
  String get privacySection1Title => '1. Definition of Personal Data';

  @override
  String get privacySection1Body =>
      '\"Personal Data\" means any information that directly or indirectly identifies an individual, including, but not limited to:\n\n• Full legal name\n• Gamer alias\n• Email address\n• Phone number (including WhatsApp)\n• Payment transaction identifiers\n• IP address and device identifiers\n• Competition records and rankings\n• Any other data capable of identifying an individual';

  @override
  String get privacySection2Title => '2. What Personal Data We Collect';

  @override
  String get privacySection2Body =>
      'In accordance with the principle of data minimization, FWZ collects only the data necessary to operate esports events and the Platform.\n\n2.1 Identity & Account Data\n• Legal full name\n• Gamer alias\n• Email address\n• WhatsApp number\n• Login authentication data (OTP verification)\n\n2.2 Event & Competition Data\n• Tournament registrations\n• Match results, scores, and rankings\n• Participation history\n• Ticket purchases and check-in records\n\n2.3 Payment Data\n• Transaction references and confirmations\n*FWZ does not store full payment card details. Payments are processed through secure third-party providers.\n\n2.4 Technical & Usage Data\n• IP address, device type, and browser type\n• Operating system and session logs\n• Time zone and interaction data within the Platform\n\n2.5 Communications Data\n• Messages sent to support\n• Event-related communications\n• Notification preferences';

  @override
  String get privacySection3Title => '3. How We Collect Your Personal Data';

  @override
  String get privacySection3Body =>
      'We collect personal data:\n\n• Directly from you (during registration, ticket purchase, tournament entry).\n• Automatically via technology (cookies, session logs, IP tracking).\n• From payment providers (transaction confirmations).\n• From event organizers, where applicable.';

  @override
  String get privacySection4Title => '4. Legal Basis for Processing';

  @override
  String get privacySection4Body =>
      'We process personal data based on:\n\n• Performance of a contract (event participation, ticketing, prize distribution).\n• Legitimate interests (platform improvement, fraud prevention).\n• Legal obligations (tax and regulatory compliance).\n• Your consent (where expressly required).\n\nWe will not process personal data beyond the purpose for which it was collected, unless legally permitted.';

  @override
  String get privacySection5Title => '5. Why We Use Your Personal Data';

  @override
  String get privacySection5Body =>
      'We use personal data to:\n\n• Create and manage user accounts\n• Operate tournaments and scoring systems\n• Display leaderboards and rankings\n• Process ticketing and payments\n• Distribute prizes and verify winners\n• Prevent fraud and generate anonymized analytics\n• Comply with legal obligations';

  @override
  String get privacySection6Title => '6. Refund Policy';

  @override
  String get privacySection6Body =>
      'Event Postponement\n\n• If an event is postponed, your ticket(s) will remain valid for the rescheduled event date.\n• If you are unable to attend the rescheduled date, you may request a refund within 3 to 5 days from the announcement.\n• After the stated refund period ends, FWZ is under no obligation to issue a refund.\n\nEvent Cancellation\n\n• If an event is cancelled, all tickets will be refunded.';

  @override
  String get privacySection7Title => '7. Sponsor & Third-Party Data Sharing';

  @override
  String get privacySection7Body =>
      'FWZ may share aggregated, anonymized analytics and event performance reports.\n\nPersonally identifiable data will only be shared with sponsors if you provide explicit consent, it is necessary for prize fulfillment, or required by law.\n\nWe share data with:\n• Payment processors\n• Cloud hosting and IT service providers\n• Notification providers\n• Event organizers\n\nAll third parties are contractually required to implement security safeguards. FWZ does not sell personal data.';

  @override
  String get privacySection8Title => '8. Disclosure to Authorities';

  @override
  String get privacySection8Body =>
      'We may disclose personal data without consent where legally required, including:\n\n• Judicial orders or law enforcement requests\n• Regulatory compliance\n• Protection of life, health, or national security\n\nAll disclosures are made strictly in accordance with Egyptian law.';

  @override
  String get privacySection9Title => '9. Data Retention';

  @override
  String get privacySection9Body =>
      'We retain personal data for as long as accounts remain active, or for:\n\n• Legal, tax, or regulatory compliance\n• Fraud prevention and audit purposes\n• Prize dispute resolution\n\nData is deleted when no longer necessary unless connected to an ongoing legal claim.';

  @override
  String get privacySection10Title => '10. Data Security Measures';

  @override
  String get privacySection10Body =>
      'FWZ implements safeguards, including:\n\n• Encrypted authentication and audit logs\n• Role-based access controls\n• Secure hosting and internal data restrictions\n• Staff confidentiality training\n\nWhile we take reasonable measures, no system can guarantee absolute security.';

  @override
  String get privacySection11Title => '11. Public Event Participation';

  @override
  String get privacySection11Body =>
      'By entering tournaments or activations, you acknowledge and agree that the following may be publicly displayed within the Platform and event environments:\n\n• Your gamer alias\n• Rankings and scores\n• Achievements';

  @override
  String get privacySection12Title => '12. Your Rights';

  @override
  String get privacySection12Body =>
      'Under applicable Egyptian data protection regulations, you may have the right to:\n\n• Right to Be Informed: To understand how and why your personal data is processed.\n• Right to Access: To request access to your personal data and obtain a copy.\n• Right to Correction: To request correction of inaccurate or incomplete personal data.\n• Right to Deletion: To request deletion of your personal data under certain circumstances.\n• Right to Withdraw Consent: Where processing is based solely on consent, you may withdraw consent at any time.\n\nRequests may be submitted to: info@fwz.gg\n\nWe may request identity verification before fulfilling requests.';

  @override
  String get privacySection13Title => '13. Cookies & Tracking Technologies';

  @override
  String get privacySection13Body =>
      'FWZ uses cookies and similar technologies to:\n\n• Maintain secure sessions\n• Improve platform performance\n• Analyze usage patterns\n\nYou may disable cookies in your browser settings, but some features of the Platform may not function properly.';

  @override
  String get privacySection14Title => '14. Third-Party Links';

  @override
  String get privacySection14Body =>
      'The Platform may include links to third-party websites (e.g., streaming platforms).\n\nFWZ is not responsible for the privacy practices of such external websites.\n\nUsers should review third-party privacy policies independently.';

  @override
  String get privacySection15Title => '15. Updates to This Privacy Policy';

  @override
  String get privacySection15Body =>
      'We reserve the right to update this Privacy Policy at any time to reflect changes in:\n\n• Law\n• Regulatory requirements\n• Platform functionality\n• Business operations\n\nUpdates become effective upon posting. Continued use of the Platform constitutes acceptance.';

  @override
  String get privacySection16Title => '16. Contact Information';

  @override
  String get privacySection16Body =>
      'For privacy-related inquiries, please contact us at:\n\ninfo@fwz.gg';

  @override
  String get helpCenter => 'Help Center';

  @override
  String get searchHelpHint => 'Search for help...';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get liveChat => 'Live Chat';

  @override
  String get chatWithSupport => 'Chat with our support team';

  @override
  String get emailSupport => 'Email Support';

  @override
  String get emailSupportDesc => 'Send us your questions via email';

  @override
  String get callSupport => 'Call Support';

  @override
  String get callSupportDesc => 'Speak directly with our team';

  @override
  String get faqTitle => 'Frequently Asked Questions';

  @override
  String get faqCreateAccountQ => 'How do I create an account?';

  @override
  String get faqCreateAccountA =>
      'Click on the Sign Up button and fill in your details. You will need to verify your email or phone number.';

  @override
  String get faqVerifyAccountQ => 'How do I verify my account?';

  @override
  String get faqVerifyAccountA =>
      'After signing up, enter the verification code sent to your email or phone number.';

  @override
  String get termsTitle => 'Terms & Conditions';

  @override
  String get termsLastUpdated => 'Last Updated';

  @override
  String get termsLastUpdatedDate => 'Thursday, 19th February, 2026';

  @override
  String get termsSection1Title => '1. Purpose of the Platform';

  @override
  String get termsSection1Body =>
      'These Terms of Use (\"Agreement\") constitute a legally binding agreement between you (\"User,\" \"you\") and FWZ (\"FWZ,\" \"we,\" \"us,\" \"our\") governing your access to and use of the FWZ mobile application, website, administrative dashboards, and related services (collectively, the \"Platform\").\n\nBy accessing or using FWZ, you confirm that you have read, understood, and agree to be bound by this Agreement. If you do not agree, you must not access or use the Platform.\n\nFWZ is a unified esports and event operations platform that enables:\n\n• User registration and authentication\n• Tournament and event participation\n• Real-time scoring and leaderboards\n• Ticketing and payment processing\n• Prize pool competitions\n• Queue management and activations\n• Event administration and analytics\n\nFWZ is not:\n• A standalone game\n• A streaming platform\n• A marketing-only tool\n\nFWZ is an operational esports platform built to run real events at scale.';

  @override
  String get termsSection2Title => '2. Lawful Use of the Platform';

  @override
  String get termsSection2Body =>
      'You agree to use FWZ only for lawful purposes and in compliance with Egyptian law and applicable international regulations.\n\nYou agree NOT to:\n\n• Violate any applicable law\n• Impersonate FWZ, its employees, sponsors, or other users\n• Use multiple accounts to manipulate competitions\n• Engage in cheating, collusion, or match-fixing\n• Introduce malware, bots, scripts, or exploit code\n• Attempt to bypass security systems\n• Conduct scraping or automated data extraction\n• Interfere with platform performance\n• Conduct spam or unsolicited advertising\n• Reverse engineer or replicate platform systems\n\nFWZ reserves absolute discretion to determine violations.';

  @override
  String get termsSection3Title => '3. Account Registration & Identity';

  @override
  String get termsSection3Body =>
      'You must provide accurate legal name and valid contact information and maintain the security of your account.\n\nFor prize pool tournaments, FWZ may require identity verification, including government-issued identification.\n\nFailure to comply may result in:\n\n• Suspension\n• Disqualification\n• Forfeiture of prizes';

  @override
  String get termsSection4Title => '4. Competitions & Prize Pools';

  @override
  String get termsSection4Body =>
      'FWZ may host skill-based tournaments with prize pools.\n\nAll competitions are based strictly on skill.\n\nPrizes are subject to:\n\n• Compliance with tournament rules\n• Identity verification\n• Anti-fraud screening\n• Applicable tax compliance\n\nFWZ reserves the right to delay or withhold prizes during investigations and may cancel competitions in case of technical or integrity issues.\n\nAdministrative decisions are final.';

  @override
  String get termsSection5Title => '5. Ticketing & Payments';

  @override
  String get termsSection5Body =>
      'FWZ supports both paid and free ticketing.\n\nPayments are processed through secure third-party providers.\n\nFWZ is not liable for:\n\n• Payment gateway outages\n• Banking errors\n• Chargeback abuse\n\nAll purchases are final. Tickets are non-refundable and non-transferable, and may not be resold or redeemed by any account other than the original purchaser.';

  @override
  String get termsSection6Title => '6. Leaderboards & Public Display';

  @override
  String get termsSection6Body =>
      'By participating in events, you acknowledge that the following may be publicly displayed:\n\n• Your gamer alias\n• Scores\n• Rankings\n• Achievements\n\nFWZ is not responsible for third-party sharing of publicly visible leaderboard data.';

  @override
  String get termsSection7Title => '7. Intellectual Property';

  @override
  String get termsSection7Body =>
      'All Platform systems, including software architecture, scoring algorithms, tournament structures, branding, designs, and analytics dashboards are the exclusive property of FWZ or its licensors.\n\nUnauthorized reproduction, distribution, or commercial use is strictly prohibited.';

  @override
  String get termsSection8Title => '8. Sponsor & Advertising Content';

  @override
  String get termsSection8Body =>
      'Events may include sponsor branding and advertising placements.\n\nFWZ may share aggregated analytics and non-identifiable engagement statistics.\n\nPersonally identifiable data will not be shared without explicit consent unless required by law.\n\nFWZ is not responsible for sponsor content accuracy.';

  @override
  String get termsSection9Title => '9. Disclaimer of Warranties';

  @override
  String get termsSection9Body =>
      'The Platform is provided \"as is\" and \"as available\" without warranties of any kind, express or implied, including continuous availability, error-free operation, or uninterrupted service.\n\nUse of the Platform is at your own risk.';

  @override
  String get termsSection10Title => '10. Limitation of Liability';

  @override
  String get termsSection10Body =>
      'To the maximum extent permitted by Egyptian law, FWZ and its affiliates shall not be liable for:\n\n• Indirect or consequential damages\n• Loss of profits\n• Loss of data\n• Event cancellations\n• Prize disputes caused by third parties\n• Technical disruptions\n• User device failures';

  @override
  String get termsSection11Title => '11. Indemnification';

  @override
  String get termsSection11Body =>
      'You agree to indemnify and hold harmless FWZ, its officers, directors, employees, sponsors, and partners from any claims arising from:\n\n• Misuse of the Platform\n• Violations of this Agreement\n• Fraud or cheating\n• Intellectual property violations';

  @override
  String get termsSection12Title => '12. Termination & Suspension';

  @override
  String get termsSection12Body =>
      'FWZ may suspend or terminate access without prior notice if:\n\n• You violate these Terms\n• Fraud is suspected\n• Security risks arise\n• Required by law\n\nFWZ\'s decision is final.';

  @override
  String get termsSection13Title => '13. Changes to These Terms';

  @override
  String get termsSection13Body =>
      'FWZ may update these Terms at any time. Updated Terms become effective upon posting.\n\nContinued use of the Platform constitutes acceptance.';

  @override
  String get termsSection14Title => '14. Governing Law & Jurisdiction';

  @override
  String get termsSection14Body =>
      'This Agreement shall be governed by and construed in accordance with the laws of the Arab Republic of Egypt.\n\nAll disputes shall be subject to the exclusive jurisdiction of Egyptian courts.';

  @override
  String get termsSection15Title => '15. Contact Information';

  @override
  String get termsSection15Body =>
      'For questions regarding these Terms, please contact us at info@fwz.gg.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSectionAccount => 'Account';

  @override
  String get profileSectionPreferences => 'Preferences';

  @override
  String get profileSectionSupport => 'Support';

  @override
  String get profilePersonalInfo => 'Personal Info';

  @override
  String get profileCompleted => 'completed';

  @override
  String get profileChangePassword => 'Change Password';

  @override
  String get profileChangeEmailOrPhone => 'Change Email / Mobile No';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileTickets => 'Tickets';

  @override
  String get profileOrders => 'My Orders';

  @override
  String get orderDetails => 'Order Details';

  @override
  String get profileYourRank => 'Your Rank';

  @override
  String get profileAppUpdates => 'App Updates';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileDarkMode => 'Dark Mode';

  @override
  String get profileDevices => 'Devices';

  @override
  String get profileHelp => 'Helps & FAQs';

  @override
  String get profilePrivacy => 'Privacy';

  @override
  String get profileTerms => 'Terms & Conditions';

  @override
  String get profileContactUs => 'Contact Us';

  @override
  String get profileSignOut => 'Sign Out';

  @override
  String get profileSignOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get profileSignOutCancel => 'Cancel';

  @override
  String get contactUsTitle => 'Contact Us';

  @override
  String get contactUsSubtitle => 'We\'d love to hear from you';

  @override
  String get contactUsEmail => 'info@fwz.gg';

  @override
  String get langEnglish => 'English';

  @override
  String get langArabic => 'Arabic';

  @override
  String get navHome => 'HOME';

  @override
  String get navQueue => 'QUEUE';

  @override
  String get navPrizes => 'PRIZES';

  @override
  String get navProfile => 'PROFILE';

  @override
  String get navMore => 'MORE';

  @override
  String get welcomeGreeting => 'Welcome,';

  @override
  String get globalRank => 'Rank';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get yourQrCode => 'Your QR Code';

  @override
  String get close => 'Close';

  @override
  String get otpVerifyEmailTitle => 'Verify Your Email';

  @override
  String get otpVerifyPhoneTitle => 'Verify Your Mobile No.';

  @override
  String get otpSubtitleEmail => 'We sent a verification code to your email';

  @override
  String get otpSubtitlePhone => 'We sent a verification code to your phone';

  @override
  String get username_exists => 'This username is already taken';

  @override
  String get email_exists => 'An account with this email already exists';

  @override
  String get phone_exists => 'Phone number already registered';

  @override
  String get invalid_credentials => 'Incorrect username or password.';

  @override
  String get login_locked => 'Account temporarily locked. Try again later.';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetPasswordDescription =>
      'Enter your email address and we will send you a verification code';

  @override
  String get mobileNo => 'Mobile No';

  @override
  String get enterYourEmail => 'Enter Your Email';

  @override
  String get enterYourMobileNumber => 'Enter Your Mobile Number';

  @override
  String get sendCode => 'Send Code';

  @override
  String get rememberYourPassword => 'Remember your password?';

  @override
  String get backToLogin => 'Back to Login';

  @override
  String get resetAccountNotFound =>
      'No account found with this email or phone number.';

  @override
  String get resetYourPass => 'Reset Your Password';

  @override
  String get changePasswordTitle => 'Change Password';

  @override
  String get changePasswordSubtitle =>
      'Update your password to keep your account secure.';

  @override
  String get changePasswordCurrent => 'Current Password';

  @override
  String get changePasswordEnterCurrent => 'Enter current password';

  @override
  String get changePasswordButton => 'Change Password';

  @override
  String get changePasswordErrorInvalidCurrent =>
      'Current password is incorrect.';

  @override
  String get changePasswordErrorSamePassword =>
      'New password must be different from current password.';

  @override
  String get changePasswordSuccessTitle => 'Password Changed Successfully';

  @override
  String get changePasswordSuccessSubtitle =>
      'Your password has been changed\nsuccessfully. Please proceed to login.';

  @override
  String get changePasswordGoToSignIn => 'Go to Sign In';

  @override
  String get devicesSecurityTitle => 'Devices & Security';

  @override
  String get devicesSecurityDesc =>
      'Your sessions are encrypted and protected. Each session is tied to your device and IP address for enhanced security.';

  @override
  String get devicesActiveNow => 'Active now';

  @override
  String get devicesMinutesAgo => 'minutes ago';

  @override
  String get devicesHoursAgo => 'hours ago';

  @override
  String get devicesDaysAgo => 'days ago';

  @override
  String get devicesTitle => 'Devices';

  @override
  String get devicesSubtitle => 'Sessions currently logged into your account.';

  @override
  String get devicesLoadError => 'Failed to load devices.';

  @override
  String get devicesRetry => 'Retry';

  @override
  String get devicesRevokeAll => 'Revoke All';

  @override
  String get devicesRevokeAllConfirm =>
      'Are you sure you want to revoke all sessions?';

  @override
  String get devicesCancel => 'Cancel';

  @override
  String get editPersonalInfoTitle => 'Edit Personal Info';

  @override
  String get personalInfoTitle => 'Personal Info';

  @override
  String get personalInfoUsername => 'Username';

  @override
  String get personalInfoNickname => 'Nickname';

  @override
  String get personalInfoEmail => 'Email';

  @override
  String get personalInfoPhone => 'Mobile No.';

  @override
  String get personalInfoFirstName => 'First Name';

  @override
  String get personalInfoLastName => 'Last Name';

  @override
  String get personalInfoGender => 'Gender';

  @override
  String get personalInfoDateOfBirth => 'Date of Birth';

  @override
  String get personalInfoAddress => 'Address';

  @override
  String get personalInfoCountry => 'Country/Region';

  @override
  String get personalInfoLocation => 'Location';

  @override
  String get personalInfoCity => 'City';

  @override
  String get birthdayDay => 'Day';

  @override
  String get birthdayMonth => 'Month';

  @override
  String get birthdayYear => 'Year';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Prefer not to say';

  @override
  String get save => 'Save';

  @override
  String get selectCountry => 'Select Country/Region';

  @override
  String get searchCountryRegion => 'Search Country/Region';

  @override
  String get selectCity => 'Select city';

  @override
  String get selectCountryFirst => 'Select a country first';

  @override
  String nowSelectCity(Object country) {
    return 'Now select a city from $country';
  }

  @override
  String get noCityAvailable => 'No City for this country';

  @override
  String get failedToSave => 'Failed to save. Please try again.';

  @override
  String get contactUsSendEmail => 'Send Email';

  @override
  String get contactUsSendEmailDesc => 'Send Email to our support team';

  @override
  String get contactUsMobileNo => 'Mobile No.';

  @override
  String get contactUsMobileNoDesc => 'Call Us on 0100 0000 000';

  @override
  String get contactUsDiscord => 'Discord Chat';

  @override
  String get contactUsDiscordDesc => 'Chat with our support team';

  @override
  String get changeEmail => 'Change Email';

  @override
  String get changeMobileNo => 'Change Mobile No.';

  @override
  String get reauthTitle => 'Confirm Your Identity';

  @override
  String get reauthSubtitle =>
      'For your security, please enter your password to continue.';

  @override
  String get resendLimitMessage =>
      'Maximum resend attempts reached. Try again in an hour.';

  @override
  String get sendVerificationCode => 'Send Verification Code';

  @override
  String get currentEmail => 'Current Email';

  @override
  String get currentMobileNo => 'Current Mobile No.';

  @override
  String get verified => 'Verified';

  @override
  String get changeContactBanner =>
      'Update your email address or phone number. Changes require verification via OTP.';

  @override
  String get errorSignupExpired =>
      'Signup session expired. Please start again.';

  @override
  String get errorTransactionalTokenInvalid =>
      'Verification session expired. Please register again.';

  @override
  String get errorInvalidCredentials => 'Invalid email or password.';

  @override
  String get errorAccountNotFound =>
      'No account found with this email or phone number.';

  @override
  String get errorResourceNotFound => 'Resource not found.';

  @override
  String get errorTokenInvalid => 'Session expired. Please login again.';

  @override
  String get errorOtpInvalid => 'Invalid verification code. Please try again.';

  @override
  String errorLoginLockedWithTime(Object seconds) {
    return 'Too many failed attempts. Try again in $seconds seconds.';
  }

  @override
  String get errorLoginLocked =>
      'Too many failed login attempts. Please try again later.';

  @override
  String get errorAccountLocked => 'Account suspended. Contact support.';

  @override
  String get errorValidation => 'Invalid input. Please check your data.';

  @override
  String get errorPasswordRequirements =>
      'Password must have at least 8 characters, one uppercase letter, one lowercase letter and one number.';

  @override
  String get errorEmailAlreadyExists =>
      'An account with this email already exists.';

  @override
  String get errorPhoneAlreadyExists =>
      'An account with this phone number already exists.';

  @override
  String get errorResourceAlreadyExists => 'Resource already exists.';

  @override
  String get errorPasswordUnchanged =>
      'New password must be different from your current password.';

  @override
  String get errorSameEmail => 'This is already your current email address.';

  @override
  String get errorSamePhone => 'This is already your current phone number.';

  @override
  String get errorIncorrectPassword => 'Incorrect password. Please try again.';

  @override
  String get errorGeneral => 'If the problem persists, please contact support.';

  @override
  String get errorRateOtpLimitExceeded =>
      'Too many code requests. Please try again later.';

  @override
  String errorRateOtpLimitExceededWithTime(Object seconds) {
    return 'Too many requests. Try again in $seconds seconds.';
  }

  @override
  String get qrSheetTitle => 'Scan QR Code';

  @override
  String get qrSheetPoints => 'Points';

  @override
  String get qrSheetGlobalRank => 'Rank';

  @override
  String get qrSheetGetTicketNow => 'Get A Ticket Now';

  @override
  String get qrSheetScanQuest => 'Scan Quest';

  @override
  String get noInternetTitle => 'No Internet Connection';

  @override
  String get noInternetSubtitle =>
      'It seems you\'re offline. Check your Wi-Fi or mobile data and try again.';

  @override
  String get noInternetRetry => 'Try Again';

  @override
  String get noInternetSwitchAnimation => 'Switch Animation';

  @override
  String get serverDownTitle => 'Server Unavailable';

  @override
  String get serverDownSubtitle =>
      'Our servers are temporarily down. Please try again in a moment.';

  @override
  String get serverDownRetry => 'Try Again';

  @override
  String get homeEventTag => 'Main Event';

  @override
  String get homeEventTitle => 'The Grand Stage Awaits';

  @override
  String get homeEventSubtitle =>
      'Witness the world finals live from Stockholm.';

  @override
  String get homeEventCta => 'BUY\nTICKETS';

  @override
  String get homeActionMap => 'Map';

  @override
  String get venueMapTitle => 'Venue Map';

  @override
  String get liveEventBadge => 'LIVE';

  @override
  String get homeActionAgenda => 'Agenda';

  @override
  String get homeActionShop => 'Shop';

  @override
  String get homeActivationTitle => 'ACTIVATION DISCOVERY';

  @override
  String get homeActivationDesc =>
      'Test your skills in the Valorant aim challenge and win...';

  @override
  String get homeSeeAll => 'See All';

  @override
  String get homeActiveQuest => 'ACTIVE QUEST';

  @override
  String get homeQuestTitle => 'The Quests Hunt';

  @override
  String get homeQuestProgress => 'PROGRESS';

  @override
  String get homeQuestProgressLabel => 'Quests Finished';

  @override
  String get homeQuestDescription =>
      'Complete the next quest at Booth B to unlock a Mystery Prize!';

  @override
  String get homeQuestHighlight => 'Booth B';

  @override
  String get homeOpenMapQuests => 'Open Quests';

  @override
  String get homeLeaderboardTitle => 'GLOBAL LEADERBOARD';

  @override
  String get leaderboardTitle => 'Leaderboard';

  @override
  String get homeLeaderboardUpdated => 'Updated 2m ago';

  @override
  String get homeSponsorsTitle => 'Sponsors';

  @override
  String get deleteAccountTitle => 'Delete Account';

  @override
  String get deleteAccountConfirm =>
      'Your account deletion request will be submitted. Your account and all data will be permanently deleted after 30 days and cannot be recovered.';

  @override
  String get deleteAccountButton => 'Delete Account';

  @override
  String get deleteAccountCancel => 'Cancel';

  @override
  String get ticketsHeroSubtitle =>
      'Browse ticket tiers and select your day.\nOnly 1 ticket per day — mix tiers freely.';

  @override
  String get ticketsChooseTitle => 'Choose Your Ticket';

  @override
  String get ticketsChooseSubtitle =>
      'Select one ticket per day — mix tiers freely.';

  @override
  String get ticketsTabAll => 'All';

  @override
  String get ticketsTabGold => 'Gold';

  @override
  String get ticketsTabPlatinum => 'Platinum';

  @override
  String get ticketsTabPremium => 'Premium';

  @override
  String get ticketsTabVip => 'VIP';

  @override
  String get ticketsIncluded => 'Included';

  @override
  String get ticketsSoldOut => 'SOLD OUT';

  @override
  String get ticketsInactive => 'INACTIVE';

  @override
  String get ticketsAddItem => 'Add item';

  @override
  String get ticketsEarlyBird => 'EARLY BIRD';

  @override
  String get ticketsViewDetails => 'View Details';

  @override
  String get ticketsAddToCart => 'Add To Cart';

  @override
  String get ticketsAddedToCart => 'Added ✓';

  @override
  String get ticketsSwap => 'Swap';

  @override
  String get ticketsOwned => 'Purchased';

  @override
  String get ticketsUpgrade => 'Upgrade';

  @override
  String ticketsDayBookedTier(String tier) {
    return 'Day booked · $tier in cart';
  }

  @override
  String get ticketsDetailSponsors => 'Sponsors';

  @override
  String get ticketsDetailPerks => 'What\'s Included';

  @override
  String get ticketsDetailAgenda => 'Day Agenda';

  @override
  String get ticketsDetailFeatures => 'Features';

  @override
  String ticketsDetailSaveWith(String amount, String banner) {
    return 'Save $amount with $banner';
  }

  @override
  String get ticketsDetailStart => 'Start:';

  @override
  String ticketsViewCart(int count) {
    return '$count in Cart';
  }

  @override
  String get ticketsEmptyTitle => 'No tickets yet';

  @override
  String get ticketsEmptyBody => 'Tickets appear here as soon as sales open.';

  @override
  String get ticketsEmptyFiltered => 'No tickets for your filters';

  @override
  String get ticketsEmptyFilteredBody =>
      'Nothing matches your filters. Try another day or clear your filters to see every tier.';

  @override
  String get ticketsClearFilters => 'Clear filters';

  @override
  String get cartTitle => 'Cart';

  @override
  String get cartEmptyLabel => 'No Items Added Yet';

  @override
  String cartItemsLabel(int count) {
    return '$count TICKETS';
  }

  @override
  String get cartRedemptionCodeLabel => 'Redemption Code';

  @override
  String get cartRedemptionHint => 'Enter redeem code';

  @override
  String get cartRedeemButton => 'Redeem';

  @override
  String get cartRedemptionDisclaimer =>
      'One code per ticket - Cannot combine with other discounts';

  @override
  String get cartOrderSummaryTitle => 'Order Summary';

  @override
  String cartSubtotalLabel(int count) {
    return 'Subtotal ($count tickets)';
  }

  @override
  String get cartTotalAmount => 'Total Amount';

  @override
  String get cartDiscountLabel => 'Accumulative Discount';

  @override
  String get cartDiscountProgressLabel => 'Discount Progress';

  @override
  String get cartTicketDiscountLabel => 'Ticket Discount';

  @override
  String get cartProceedToCheckout => 'Proceed to Checkout';

  @override
  String get cartContinueShopping => 'Continue Shopping';

  @override
  String get cartPayWithValuLabel => 'Pay with';

  @override
  String get cartPayWithValuCardLabel => 'PREPAID CARD';

  @override
  String get cartPayWithValuMoneyback => '20% Moneyback on Valu Prepaid Card';

  @override
  String cartDiscountBadge(String percent) {
    return '$percent% off';
  }

  @override
  String cartDiscountProgressUnlockMore(String percent) {
    return 'Add 1 more ticket → unlock $percent%';
  }

  @override
  String get cartDiscountProgressMaxUnlocked => 'Maximum discount unlocked!';

  @override
  String get accountRestoredTitle => 'Account Restored Successfully';

  @override
  String get accountRestoredDescription =>
      'Welcome to our esports community! Your account has been successfully Restored.';

  @override
  String get accountRestoredButton => 'Get Started';

  @override
  String get paymentSecurePayment => 'Secure Payment';

  @override
  String get paymentPreparingCheckout => 'Preparing your payment...';

  @override
  String get paymentPreparingCheckoutSub =>
      'Creating a secure session. This takes a moment.';

  @override
  String get paymentOpeningCheckout => 'Opening secure checkout';

  @override
  String get paymentOpeningCheckoutSub =>
      'You\'ll be directed to the payment screen now.';

  @override
  String get paymentBackToCart => 'Back to Cart';

  @override
  String get paymentSessionError => 'Unable to start payment session';

  @override
  String get paymentSuccessTitle => 'Payment Successful';

  @override
  String get paymentSuccessSubtitle => 'Your ticket has been confirmed';

  @override
  String get paymentFailTitle => 'Payment Failed';

  @override
  String get paymentFailSubtitle =>
      'Your payment could not be processed.\nNo receipt has been generated.';

  @override
  String get paymentFailError =>
      'Unable to generate receipt,\nno charge was made.';

  @override
  String get paymentFailErrorTitle => 'Unable to generate receipt,';

  @override
  String get paymentFailErrorSubtitle => 'no charge was made.';

  @override
  String get paymentPaidUnconfirmedTitle =>
      'Your payment went through, but your order was not confirmed automatically';

  @override
  String get paymentPaidUnconfirmedSubtitleLine1 => 'Please do not pay again';

  @override
  String get paymentPaidUnconfirmedSubtitleLine2 => 'Contact Our support team';

  @override
  String get paymentPaidUnconfirmedButton => 'Go To Help Center';

  @override
  String get paymentTransactionReceipt => 'Transaction Receipt';

  @override
  String get paymentEventName => 'Event Name:';

  @override
  String get paymentTicketType => 'Ticket Type:';

  @override
  String get paymentTicketTitle => 'Ticket Title:';

  @override
  String get paymentEventDay => 'Event Day:';

  @override
  String get paymentTransactionDate => 'Transaction Date:';

  @override
  String get paymentStatus => 'Payment Status:';

  @override
  String get paymentTotalAmount => 'Total Amount';

  @override
  String get paymentViewMyTickets => 'View My Tickets';

  @override
  String get paymentTryAgain => 'Try Again';

  @override
  String get paymentBackToTickets => 'Back to Tickets';

  @override
  String get paymentReceiptGeneratedTitle => 'Receipt generated successfully';

  @override
  String get paymentReceiptGeneratedSubtitle =>
      'Your receipt has been saved to purchase history';

  @override
  String get avatarSheetTitle => 'Profile Picture';

  @override
  String get avatarSheetSubtitle => 'Choose how to update your photo';

  @override
  String get avatarTakePhoto => 'Take Photo';

  @override
  String get avatarChooseFromLibrary => 'Choose from Library';

  @override
  String get avatarRemovePhoto => 'Remove Current Photo';

  @override
  String get avatarCancel => 'Cancel';

  @override
  String get avatarCropRotate => 'Rotate';

  @override
  String get avatarCropFlip => 'Flip';

  @override
  String get avatarCropReset => 'Reset';

  @override
  String get avatarCropSave => 'Save';

  @override
  String get myTicketsTitle => 'My Tickets';

  @override
  String get availableTicketsTitle => 'Available Tickets';

  @override
  String get myTicketsActiveTab => 'Active Tickets';

  @override
  String get myTicketsHistoryTab => 'History Tickets';

  @override
  String get myTicketsSearchHint => 'Search your tickets...';

  @override
  String get myTicketsEmptySearch => 'No tickets match your search.';

  @override
  String get myTicketsEmptyActive =>
      'You have no active tickets.\nBuy a ticket to get started!';

  @override
  String get myTicketsEmptyHistory => 'No ticket history yet.';

  @override
  String get myTicketsStatusActive => 'Active';

  @override
  String get myTicketsStatusUsed => 'Used';

  @override
  String get myTicketsStatusExpired => 'Expired';

  @override
  String get myTicketsStatusCancelled => 'Cancelled';

  @override
  String get myTicketsStatusRefunded => 'Refunded';

  @override
  String get myTicketsStatusTransferred => 'Sent as a Gift';

  @override
  String get myTicketsStatusSwitchedOut => 'was upgraded';

  @override
  String get myTicketsStatusUnknown => 'Unknown';

  @override
  String get myTicketsAgendaLabel => 'Agenda';

  @override
  String get myTicketsFailedToLoadDetails => 'Failed to load ticket details';

  @override
  String get ticketsHubMyTickets => 'My Tickets';

  @override
  String get ticketsHubTransaction => 'Ticket Transaction';

  @override
  String get ticketsHubCancelRefund => 'Cancel & Refund Tickets';

  @override
  String get errorUploadSizeExceeded =>
      'Image is too large. Please choose a smaller file.';

  @override
  String get errorCartLimitReached => 'Cart limit reached';

  @override
  String get errorParticipationNotEnteredToday =>
      'Please enter the event first, then join activations.';

  @override
  String get errorScoreNotEnteredToday =>
      'You must enter the event before adjusting your score.';

  @override
  String get errorEventNotActive =>
      'There is no active event day to scan against right now.';

  @override
  String get errorCartLimitReachedBody =>
      'You\'ve hit the ticket limit for this item. Check out now, or remove a ticket to add a different one.';

  @override
  String get cartLimitCheckOut => 'Check Out';

  @override
  String get cartLimitManageTickets => 'Manage Tickets';

  @override
  String get errorTicketNoLongerAvailable =>
      'This ticket is no longer available';

  @override
  String get cartUnavailableTicketTitle => 'Unavailable Ticket';

  @override
  String get errorCouldNotOpen => 'Could not open. Please try again.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsEmpty => 'You\'re all caught up!';

  @override
  String get notificationsEmptySubtitle => 'No new notifications right now.';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get orderDiscountsTitle => 'Discounts & Redemption';

  @override
  String get notifJustNow => 'Just now';

  @override
  String get notifYesterday => 'Yesterday';

  @override
  String get notifViewOrder => 'View order details';

  @override
  String get notifViewTicket => 'View my ticket';

  @override
  String get venueDetailsTitle => 'Venue Details';

  @override
  String get venueDetailsDescription => 'Venue Description';

  @override
  String get venueDetailsRules => 'Venue Rules';

  @override
  String get venueFacilities => 'Facilities';

  @override
  String get eventRulesTitle => 'Event Rules & Regulations';

  @override
  String get ticketsTabByType => 'By Type';

  @override
  String get ticketsTabByDay => 'By Day';

  @override
  String get cartRedemptionCodeDiscountLabel => 'Redemption';

  @override
  String get cartOwnedTicketLabel => 'Owned Ticket';

  @override
  String get cartRedemptionApplied => 'Code applied!';

  @override
  String get cartRedemptionRemoveButton => 'Remove';

  @override
  String get cartRedemptionRemoveCode => 'Remove code';

  @override
  String cartUpgradeFromLabel(String ticket, String type) {
    return 'Upgrade from $ticket ($type)';
  }

  @override
  String cartRedeemedSectionLabel(int count) {
    return '$count REDEEMED';
  }

  @override
  String get dismiss => 'Dismiss';

  @override
  String cartRedemptionCodeBadge(String percent) {
    return '$percent% off with code';
  }

  @override
  String get cartRedemptionTicketNotInCart => 'Ticket not in cart';

  @override
  String cartRedemptionTicketNotInCartBody(String title) {
    return 'This code applies to \"$title\". Add it to your cart first, then apply the code.';
  }

  @override
  String get cartRedemptionGoToTickets => 'Go to Tickets';

  @override
  String get cartRedemptionAddToApply =>
      'Add the ticket below and your code will be applied automatically.';

  @override
  String get cartRedemptionValidationError =>
      'Code must be 7–8 letters or numbers';

  @override
  String get cartRedemptionInactive => 'This code is no longer active';

  @override
  String get cartRedemptionExpired => 'This code has expired';

  @override
  String get cartRedemptionAlreadyUsed => 'This code has already been used';

  @override
  String get cartRedemptionNotStarted => 'This code is not active yet';

  @override
  String get cartRedemptionUserAlreadyUsed => 'You\'ve already used this code';

  @override
  String get cartRedemptionUserUsage => 'This code has reached its usage limit';

  @override
  String get cartRedemptionAlreadyApplied =>
      'This code is already applied to a ticket in your cart';

  @override
  String get cartRedemptionAlreadyOwned => 'You already own this ticket';

  @override
  String get cartRedemptionEventDayPassed =>
      'This ticket\'s event day has already passed';

  @override
  String get cartRedemptionInvalidCode => 'Invalid redemption code';

  @override
  String get cartRedemptionCannotReplace =>
      'This code can\'t be applied to your cart';

  @override
  String get cartRedemptionCannotReplaceTitle => 'Code Can\'t Be Applied';

  @override
  String get cartRedemptionCannotReplaceReasonTitle =>
      'This ticket can\'t be replaced';

  @override
  String get cartRedemptionCannotReplaceReasonBody =>
      'You already hold an equal or higher-tier ticket for this event day. Redemption codes can\'t be used to downgrade or replace it, so this code hasn\'t been applied.';

  @override
  String get cartRedemptionCannotReplaceGotIt => 'Got It';

  @override
  String get cartRedemptionConfirmAddTitle => 'Add Ticket & Apply Code';

  @override
  String cartRedemptionConfirmAddBody(String ticket) {
    return 'This code will add \"$ticket\" to your cart and apply the discount to it.';
  }

  @override
  String get cartRedemptionConfirmReplaceCartTitle =>
      'Replace Ticket & Apply Code';

  @override
  String cartRedemptionConfirmReplaceCartBody(String current, String ticket) {
    return 'This code will replace \"$current\" in your cart with \"$ticket\" and apply the discount.';
  }

  @override
  String get cartRedemptionSwitchTitle => 'Switch Ticket & Confirm Redemption';

  @override
  String cartRedemptionSwitchHigherBody(String target, String current) {
    return '$target is a higher tier\nYou already have in your cart a lower-tier $current ticket. Redemption code will be applied to the new ticket';
  }

  @override
  String cartRedemptionSwitchLowerBody(String target, String current) {
    return '$target is a lower tier\nYou already have in your cart a higher-tier $current ticket. Redemption code will be applied to the new ticket';
  }

  @override
  String get cartRedemptionSwitchConfirmButton => 'Yes, Add & Apply';

  @override
  String get cartRedemptionSwitchCancelButton => 'Cancel';

  @override
  String get cartRedemptionConfirmReplaceOwnedTitle => 'Confirm Your Upgrade';

  @override
  String cartRedemptionConfirmReplaceOwnedBody(String current, String ticket) {
    return 'This code will replace your owned ticket \"$current\" with \"$ticket\" and apply the discount.';
  }

  @override
  String get cartRedemptionConfirmButton => 'Confirm & Apply';

  @override
  String get cartCompleteProfileTitle => 'Complete You Account';

  @override
  String get cartCompleteProfileBody =>
      'Complete your First and Last Name to \nget verified and complete your Checkout';

  @override
  String get cartCompleteProfileButton => 'Go To Account Profile';

  @override
  String get errorNotAuthorized => 'You don\'t have permission to access this';

  @override
  String get qrFabSheetTitle => 'Choose an action';

  @override
  String get qrFabMyCodeTitle => 'My QR Code';

  @override
  String get qrFabMyCodeSubtitle => 'Show your personal code';

  @override
  String get qrFabScanTitle => 'Scan Ticket';

  @override
  String get qrFabScanSubtitle => 'Check attendees in at the gate';

  @override
  String get ticketScanTitle => 'Check-in · Live scan';

  @override
  String get ticketScanHint => 'Point the camera at the attendee\'s QR code';

  @override
  String get ticketScanLiveStatus => 'SCANNING';

  @override
  String get scanResultSuccessTitle => 'Checked In';

  @override
  String get scanResultSuccessMessage => 'Ticket verified successfully';

  @override
  String get scanResultFailureTitle => 'Scan Failed';

  @override
  String get scanResultNextButton => 'Scan Next';

  @override
  String get scanReasonNoUser => 'This QR code isn\'t linked to any account';

  @override
  String get scanReasonNoTicket => 'No ticket found for this attendee';

  @override
  String get scanReasonWrongEvent => 'This ticket is not valid for this event';

  @override
  String get scanReasonWrongDay => 'This ticket is not valid for this day';

  @override
  String get scanReasonOutsideWindow => 'Scanning is not open yet for this day';

  @override
  String get scanReasonAlreadyUsed => 'This ticket has already been checked in';

  @override
  String get scanReasonTicketInvalidated =>
      'This ticket belongs to a different day';

  @override
  String get scanReasonDuplicateScan => 'This ticket was just scanned';

  @override
  String get scanReasonUnknown => 'This ticket could not be verified';

  @override
  String get scanReasonRequestError =>
      'Couldn\'t reach the server. Please try again.';

  @override
  String scanPreviousScanAt(String time) {
    return 'Previously scanned at $time';
  }

  @override
  String get ticketScanNoActiveDay =>
      'No active event day to scan against right now.';

  @override
  String get scanTitleNotFound => 'Ticket Not Found';

  @override
  String get scanTitleWrongEvent => 'Wrong Event';

  @override
  String get scanTitleWrongDay => 'Wrong Day';

  @override
  String get scanTitleOutsideWindow => 'Scan Not Open';

  @override
  String get scanTitleAlreadyUsed => 'Already Used';

  @override
  String get scanTitleInvalidated => 'Ticket Invalid';

  @override
  String get scanTitleDuplicate => 'Duplicate Scan';

  @override
  String get scanTitleUnknown => 'Scan Failed';

  @override
  String get scanAccessGranted => 'Access granted';

  @override
  String get scanCardTicketLabel => 'TICKET ID';

  @override
  String get scanCardHolderLabel => 'HOLDER';

  @override
  String get scanCardPurchasedLabel => 'PURCHASED';

  @override
  String get scanCardFirstEntryLabel => 'First entry · No prior scans';

  @override
  String get scanCardReasonLabel => 'REASON';

  @override
  String get scanCardPossibleReasonsLabel => 'POSSIBLE REASONS';

  @override
  String get scanPossibleReasonNotIssued => 'Not issued for this event';

  @override
  String get scanPossibleReasonDamaged => 'QR code damaged or unreadable';

  @override
  String get scanPossibleReasonCounterfeit => 'Counterfeit ticket suspected';

  @override
  String get staffHomeModeLabel => 'STAFF ACCESS';

  @override
  String get staffHomeJobsLabel => 'Select what you\'d like to do';

  @override
  String get staffHomeNoJobsAssigned =>
      'No actions are assigned to your account yet. Contact an admin if this looks wrong.';

  @override
  String get staffRoleTicketScan => 'Entry Scan Staff';

  @override
  String get staffRoleFeatureScan => 'Feature Scan Staff';

  @override
  String get staffFeatureScanTitle => 'Feature Scan';

  @override
  String get staffFeatureScanSubtitle => 'Scan ticket features at your booth';

  @override
  String get featureScanTitle => 'Feature Check · Live scan';

  @override
  String get featureScanHint => 'Point the camera at the attendee\'s QR code';

  @override
  String get featureScanNoFeatures =>
      'No scannable ticket features are set up for this event yet.';

  @override
  String get featureScanLoadError =>
      'Couldn\'t load ticket features. Please try again.';

  @override
  String get featureScanSuccessTitle => 'Feature Granted';

  @override
  String get featureScanAccessGranted => 'Scan verified successfully';

  @override
  String get featureScanTitleUnknown => 'Scan Failed';

  @override
  String get featureScanReasonUnknown => 'This scan could not be verified';

  @override
  String get featureScanTitleNotEntered => 'Not Entered Yet';

  @override
  String get featureScanReasonNotEntered =>
      'This attendee hasn\'t checked in to the event yet';

  @override
  String get featureScanTitleNotEntitled => 'Not Entitled';

  @override
  String get featureScanReasonNotEntitled =>
      'This attendee\'s ticket doesn\'t include this feature';

  @override
  String get featureScanTitleAlreadyFullyUsed => 'Fully Used';

  @override
  String get featureScanReasonAlreadyFullyUsed =>
      'This feature has already been fully redeemed';

  @override
  String get featureScanTitleWrongDay => 'Wrong Day';

  @override
  String get featureScanReasonWrongDay =>
      'This feature is not valid for this event day';

  @override
  String get featureScanTitleDuplicateScan => 'Already Scanned';

  @override
  String get featureScanReasonDuplicateScan =>
      'This attendee has already scanned this feature';

  @override
  String get featureScanCardFeatureLabel => 'FEATURE';

  @override
  String get featureScanCardRemainingLabel => 'REMAINING';

  @override
  String get forceUpdateTitle => 'Update Required';

  @override
  String get forceUpdateMessage =>
      'A new version of this app is available. Please update to continue using it.';

  @override
  String get forceUpdateButton => 'Update Now';

  @override
  String get softUpdateTitle => 'Update Available';

  @override
  String get softUpdateMessage =>
      'A new version of FWZ is available with improvements and fixes.';

  @override
  String get softUpdateButtonUpdate => 'Update Now';

  @override
  String get softUpdateButtonLater => 'Later';

  @override
  String get giftTicketButton => 'Gift This Ticket';

  @override
  String get giftMethodTitle => 'Gift This Ticket';

  @override
  String get giftMethodQuestion => 'How do you want to send it?';

  @override
  String get giftMethodSubtitle =>
      'Choose one of two ways to identify the recipient.';

  @override
  String get giftMethodQrTitle => 'Scan recipient\'s QR';

  @override
  String get giftMethodQrSubtitle =>
      'Use their personal FWZ QR code to find them instantly.';

  @override
  String get giftMethodQrBadge => 'Recommended';

  @override
  String get giftMethodUsernameTitle => 'Enter username';

  @override
  String get giftMethodUsernameSubtitle =>
      'Type the recipient\'s FWZ username. They\'ll receive a notification.';

  @override
  String get giftOrDivider => 'OR';

  @override
  String get giftWarningTitle => 'Once gifted, you\'ll lose access';

  @override
  String get giftWarningBody => 'The ticket moves to the recipient\'s account.';

  @override
  String get giftYoureGiftingLabel => 'YOU\'RE GIFTING';

  @override
  String get giftUsernameLabel => 'RECIPIENT\'S USERNAME';

  @override
  String get giftUsernameHint => 'Enter recipient\'s username';

  @override
  String get giftUsernameCaseInsensitive => 'Usernames are case-insensitive.';

  @override
  String get giftContinueButton => 'Continue';

  @override
  String get giftScanTitle => 'Scan to Gift';

  @override
  String get giftScanInstruction => 'Position the QR inside the frame';

  @override
  String get giftScanLooking => 'Looking for QR…';

  @override
  String get giftScanFound => 'QR code found — processing…';

  @override
  String get giftScanSwitchToUsername => 'Switch to username instead';

  @override
  String get giftConfirmTitle => 'Confirm Gift';

  @override
  String get giftFromLabel => 'FROM';

  @override
  String get giftToLabel => 'TO';

  @override
  String get giftTheTicketLabel => 'THE TICKET';

  @override
  String get giftToUsernamePending =>
      'Not verified yet — confirmed after sending';

  @override
  String giftConfirmUsernameMethodLabel(String username) {
    return 'Sending to @$username';
  }

  @override
  String get giftConfirmQrMethodLabel => 'Recipient identified via QR code';

  @override
  String get giftConfirmPermanentTitle => 'This transfer is permanent';

  @override
  String get giftConfirmPermanentBody =>
      'You\'ll lose access to this ticket immediately, and it can\'t be reversed.';

  @override
  String get giftSendButton => 'Send Gift';

  @override
  String get giftSuccessTitle => 'Gift Sent!';

  @override
  String giftSuccessMessage(String name) {
    return 'Your ticket has been sent to $name.';
  }

  @override
  String get giftViewMyTickets => 'Back to My Tickets';

  @override
  String get giftManageSectionLabel => 'Manage This Ticket';

  @override
  String get giftRowSubtitle => 'Send to another user — they\'ll receive it';

  @override
  String get errorTicketAlreadyTransferred =>
      'This ticket has already been transferred.';

  @override
  String get errorRecipientNotFound =>
      'No user found with that username or QR code.';

  @override
  String get giftScanAgainButton => 'Scan Again';

  @override
  String get giftRecipientNotFoundTitle => 'Recipient Not Found';

  @override
  String get giftVerifyingRecipient => 'Verifying recipient…';

  @override
  String get switchTicketButton => 'Switch / Upgrade Ticket';

  @override
  String get switchRowSubtitle => 'Change to another available ticket';

  @override
  String get myTicketsUpgradedBadge => 'Upgraded';

  @override
  String get myTicketsSwitchedBadge => 'Switched';

  @override
  String get switchPageTitle => 'Switch / Upgrade Ticket';

  @override
  String get switchCurrentlyHoldingLabel => 'CURRENTLY HOLDING';

  @override
  String get switchAvailableTicketsLabel => 'Available tickets';

  @override
  String get switchAvailableTicketsSubtitle => 'Same or higher price only';

  @override
  String get switchPillSamePrice => 'Same price';

  @override
  String get switchPillUpgrade => 'Upgrade';

  @override
  String switchPillPlusAmount(String currency, String amount) {
    return '+ $currency $amount';
  }

  @override
  String get switchIneligibleLowerPrice => 'Not eligible — lower price';

  @override
  String get switchNoChargeLabel => '≈ no charge';

  @override
  String switchPayDiffLabel(String currency, String amount) {
    return 'Pay $currency $amount diff.';
  }

  @override
  String get switchContinueButton => 'Continue';

  @override
  String get switchEmptyTitle => 'No Other Tickets Available';

  @override
  String get switchEmptySubtitle =>
      'There are no eligible tickets to switch to for this day right now.';

  @override
  String get confirmSwitchTitle => 'Confirm Switch';

  @override
  String get confirmSwitchReviewLabel => 'Review the change';

  @override
  String get confirmSwitchFromLabel => 'FROM';

  @override
  String get confirmSwitchToLabel => 'To';

  @override
  String get confirmSwitchWillBeInvalid => 'Will be invalid';

  @override
  String get confirmSwitchNewTicketBadge => 'New ticket';

  @override
  String get confirmSwitchPaymentSummaryTitle => 'Payment Summary';

  @override
  String get confirmSwitchOriginalPrice => 'Original ticket price';

  @override
  String get confirmSwitchNewPrice => 'New ticket price';

  @override
  String get confirmSwitchOwnedTicketPriceLabel => 'Owned ticket price';

  @override
  String get confirmSwitchRedeemCodeLabel => 'Redeem Code';

  @override
  String get confirmSwitchDifferenceToPay => 'Difference to pay';

  @override
  String get confirmSwitchOnlyPayDifference => 'You only pay the difference';

  @override
  String get confirmSwitchWhatsNextTitle => 'What happens next';

  @override
  String get confirmSwitchWhatsNextOld => 'Your old ticket becomes invalid';

  @override
  String get confirmSwitchWhatsNextNew => 'Your new ticket is issued instantly';

  @override
  String get confirmSwitchWhatsNextPaymentFail =>
      'If payment fails, the switch is canceled';

  @override
  String get confirmSwitchNoPaymentTitle => 'No payment required';

  @override
  String get confirmSwitchNoPaymentBody =>
      'Same price — switch happens instantly';

  @override
  String confirmSwitchButtonPay(String currency, String amount) {
    return 'Confirm & Pay $currency $amount';
  }

  @override
  String get confirmSwitchButtonFree => 'Confirm Switch';

  @override
  String get switchResultSuccessTitle => 'Ticket Switched!';

  @override
  String get switchResultSuccessSubtitle => 'Your new ticket is ready.';

  @override
  String get switchResultFailTitle => 'Switch Failed';

  @override
  String get switchResultFailSubtitle =>
      'Your ticket switch could not be completed.\nNo charge was made if payment was required.';

  @override
  String get switchResultViewTicket => 'View My Tickets';

  @override
  String get switchResultTryAgain => 'Try Again';

  @override
  String get switchResultVerifying => 'Confirming your switch…';

  @override
  String get errorTicketSwitchConflict =>
      'This ticket has already been switched or is no longer eligible.';

  @override
  String get errorTicketSwitchTargetUnavailable =>
      'That ticket is no longer available.';

  @override
  String get prizesLeftToSpend => 'LEFT TO SPEND';

  @override
  String get prizesPtsUnit => 'PTS';

  @override
  String prizesAccountBalance(String points) {
    return 'Account balance · $points pts';
  }

  @override
  String get prizesDeductedAtDesk => 'Deducted only at the desk';

  @override
  String get prizesPickTitle => 'Pick your Prizes';

  @override
  String prizesAvailableSubtitle(int count) {
    return '$count prizes available';
  }

  @override
  String prizesNeedPoints(String points) {
    return 'Need $points pts';
  }

  @override
  String get prizesAddButton => 'Add';

  @override
  String prizesEligibleFor(String tiers) {
    return 'Eligible: $tiers';
  }

  @override
  String prizesMaxPerUser(int count) {
    return 'Max $count each';
  }

  @override
  String get prizesEmptyTitle => 'No prizes yet';

  @override
  String get prizesEmptyBody =>
      'Prizes appear here once the organizer adds them. Keep earning points in the meantime.';

  @override
  String get prizesLoadError => 'Could not load prizes. Please try again.';

  @override
  String get prizesRetry => 'Retry';

  @override
  String get prizesRequiredLabel => 'REQUIRED';

  @override
  String get prizesYourBalanceLabel => 'YOUR BALANCE';

  @override
  String get prizesRemoveFromSelection => 'Remove from selection';

  @override
  String get homeTickerPlatform => 'FWZ Platform';

  @override
  String homeTickerHosting(String event) {
    return 'Now hosting: $event';
  }

  @override
  String get homeTicketTiers => 'Ticket Tiers';

  @override
  String get homeTiersHeadline => 'Pick your loadout.';

  @override
  String get homeBuyTickets => 'Buy Tickets';

  @override
  String get homeTierCurrency => 'EGP';

  @override
  String get priceFree => 'Free';

  @override
  String get homeTierPerDay => 'per day';

  @override
  String get homeTierPer2Days => 'per 2 days';

  @override
  String get homeTierPopular => 'Popular';

  @override
  String get homeFeaturedGames => 'Featured Games';

  @override
  String homeLevelBadge(int level) {
    return 'LVL $level';
  }

  @override
  String get homeRafflesTitle => 'RAFFLES';

  @override
  String homeRaffleEntries(String count) {
    return '$count entries';
  }

  @override
  String homeRaffleEnter(String xp) {
    return 'Enter · $xp XP';
  }

  @override
  String homeRaffleTimeLeft(String time) {
    return '$time left';
  }

  @override
  String get homeRaffleBadgeHot => 'Hot';

  @override
  String get homeRaffleBadgeNew => 'New';

  @override
  String get homeRaffleBadgeVip => 'VIP';

  @override
  String get homeTournamentsTitle => 'TOURNAMENTS';

  @override
  String get homeTournamentsRegistration =>
      'Registration starts September 2026';

  @override
  String get homeHighlightsBadge => 'Highlights';

  @override
  String get homeHighlightsTitle => 'Five editions\nof memories';

  @override
  String get homeHighlightsMainArena => 'Main Stage';

  @override
  String get homeSponsorsMadeBy => 'Made Possible By';

  @override
  String get homeLeaderboardYou => '(You)';

  @override
  String get homeBannerPrizesWorth => 'PRIZES WORTH';

  @override
  String get homeGetTicketNow => 'GET YOUR TICKET NOW';

  @override
  String get homeTimerDays => 'DAYS';

  @override
  String get homeTimerHrs => 'HRS';

  @override
  String get homeTimerMin => 'MIN';

  @override
  String get homeTimerSec => 'SEC';

  @override
  String get homeFooterNote =>
      'ESS is the first event on FWZ — more coming soon.';

  @override
  String get homeFooterCopyright => '© 2026 FWZ. All rights reserved.';

  @override
  String get homeActivationViewAll => 'View All';

  @override
  String get activationsPageTitle => 'ACTIVATIONS';

  @override
  String get activationsDetailTitle => 'Activation';

  @override
  String get activationsSectionFeatured => 'Featured';

  @override
  String get activationsSectionAll => 'ALL ACTIVATIONS';

  @override
  String get activationsFilterAllGames => 'All Games';

  @override
  String get activationsFilterFeatured => 'Featured';

  @override
  String get activationsFilterShortestWait => 'Shortest Wait';

  @override
  String get activationsFilterMostPlayed => 'Most Played';

  @override
  String get activationsSortByTitle => 'Sort by';

  @override
  String get activationsSortWinPoints => 'Win Points';

  @override
  String get activationsSortWaitQueue => 'Shorties Wait Queue';

  @override
  String get activationsSortHighToLow => 'High To Low';

  @override
  String get activationsSortLowToHigh => 'Low To High';

  @override
  String get activationsSearchHint => 'Search activations...';

  @override
  String get activationsFeaturedBadge => 'FEATURED';

  @override
  String get activationsBonusBadge => 'Bonus';

  @override
  String get activationsInactiveBadge => 'Inactive';

  @override
  String get activationsJoinButton => 'Join';

  @override
  String get activationsJoinComingSoon => 'Joining will be available soon.';

  @override
  String get activationsLeaveButton => 'Leave';

  @override
  String activationsInQueuePosition(String number) {
    return 'You\'re in the queue — #$number';
  }

  @override
  String get activationsJoinFailed =>
      'Couldn\'t join the queue. Please try again.';

  @override
  String get activationsLeaveFailed =>
      'Couldn\'t leave the queue. Please try again.';

  @override
  String get activationsActionErrorTitle => 'Action Failed';

  @override
  String get activationsMaxQueuesTitle => 'Maximum Queues Reached';

  @override
  String activationsMaxQueuesMessage(String max) {
    return 'You can only be in $max queues at the same time. Leave one to join another.';
  }

  @override
  String get activationsQueueCalled => 'It\'s your turn — head to the booth!';

  @override
  String get activationsQueueWaitingArea =>
      'You\'re up next — head to the waiting area';

  @override
  String get activationsQueuePlaying => 'You\'re playing now';

  @override
  String get activationsResultWin => 'You won! 🏆';

  @override
  String get activationsResultLose => 'Better luck next time';

  @override
  String get activationsResultDraw => 'It\'s a draw';

  @override
  String get activationsCooldownActive =>
      'You need to wait before joining this activation again.';

  @override
  String activationsCooldownCountdown(String time) {
    return 'You can join again in $time';
  }

  @override
  String get activationsCannotLeavePlaying =>
      'You can\'t leave while you\'re playing.';

  @override
  String get activationsStatusInQueue => 'In queue';

  @override
  String get activationsStatusPlaying => 'Playing';

  @override
  String activationsCapacity(String count) {
    return '$count in queue';
  }

  @override
  String get activationsEmptyTitle => 'No activations yet';

  @override
  String get activationsEmptyBody =>
      'Activations open during the event — check back soon.';

  @override
  String get activationsErrorTitle => 'Could not load activations';

  @override
  String get activationsRetry => 'Retry';

  @override
  String get activationsDetailPlatformLabel => 'Platform';

  @override
  String get activationsDetailScoreLabel => 'Points';

  @override
  String get activationsScoreWin => 'Win';

  @override
  String get activationsScoreLose => 'Lose';

  @override
  String get activationsScoreDraw => 'Draw';

  @override
  String activationsMaxScoreNote(String max) {
    return 'Capped at $max points per player';
  }

  @override
  String activationsWaitingCapacity(String count) {
    return '$count in queue';
  }

  @override
  String activationsPlayingCapacity(String count) {
    return '$count playing capacity';
  }

  @override
  String get activationsJoinRequirementsTitle => 'Join Requirements';

  @override
  String get activationsReqTicketEligible => 'Requires an eligible ticket tier';

  @override
  String get activationsReqCooldown => 'Subject to a cooldown between plays';

  @override
  String get activationsReqQueueLimit => 'Limited by booth queue capacity';

  @override
  String get activationsInfoNote =>
      'You\'ll be notified when it\'s your turn to play. Arrive on time or you may lose your spot in the queue.';

  @override
  String get onboardingExploreEvents => 'Explore Events';

  @override
  String get ticketFeatureScanned => 'Scanned';

  @override
  String get ticketFeatureScan => 'Scan';

  @override
  String get ticketFeatureViewCode => 'View Code';

  @override
  String get ticketFeatureComingSoon => 'Coming Soon';

  @override
  String get ticketFeatureCodeSheetTitle => 'Your Code';

  @override
  String ticketFeatureCodeSheetTitleFor(String name) {
    return '$name Code';
  }

  @override
  String get ticketFeatureCodeCopyButton => 'Copy Code';

  @override
  String get ticketFeatureCodeCopied => 'Code copied';

  @override
  String get ticketFeatureRevealError =>
      'Couldn\'t reveal the code. Try again.';

  @override
  String get ticketFeatureViewMore => 'View more';

  @override
  String get ticketFeatureHideCode => 'Hide';

  @override
  String get ticketFeatureCodeLabel => 'CODE';

  @override
  String get ticketFeatureCodeHint => 'Use this code to redeem your reward.';

  @override
  String get qrSheetViewTicketFeature => 'View Ticket Feature';

  @override
  String get staffRoleActivationAdmin => 'Activation Admin';

  @override
  String get staffOperateTitle => 'Manage Queue';

  @override
  String get staffOperateSubtitle => 'Call players and record results';

  @override
  String get operateTabWaiting => 'Waiting Area';

  @override
  String get operateTabPlaying => 'Playing Area';

  @override
  String get operateStatusActive => 'Active';

  @override
  String get operateCallNextButton => 'CALL NEXT PLAYER';

  @override
  String operateWaitingCount(int count) {
    return '$count WAITING';
  }

  @override
  String operatePlayingCount(int count) {
    return '$count PLAYING';
  }

  @override
  String operateQueueNumber(String number) {
    return '#Q$number';
  }

  @override
  String get operatePlayButton => 'Play';

  @override
  String get operateCancelButton => 'Cancel';

  @override
  String get operateReportButton => 'Report';

  @override
  String get operateWinButton => 'Win';

  @override
  String get operateLoseButton => 'Lose';

  @override
  String get operateDrawButton => 'Draw';

  @override
  String get operateDeleteButton => 'Delete';

  @override
  String get operateComingSoonMessage => 'This action isn\'t available yet';

  @override
  String get operateEmptyWaiting =>
      'No one is waiting — tap Call Next Player to bring someone up';

  @override
  String get operateEmptyPlaying => 'No one is currently playing';

  @override
  String get operateNoAssignedActivations =>
      'No activations have been assigned to your account yet';

  @override
  String get operateSelectActivation => 'Select an activation';

  @override
  String get operateCallNextFailed =>
      'Couldn\'t call the next player. Please try again.';

  @override
  String get operatePlayFailed => 'Couldn\'t start the game. Please try again.';

  @override
  String get operateResultFailed =>
      'Couldn\'t record the result. Please try again.';

  @override
  String get operateLoadAssignedFailed =>
      'Couldn\'t load your assigned activations.';

  @override
  String get operateWaitingAreaFullTitle => 'Waiting Area is Full';

  @override
  String operateWaitingAreaFullMessage(int occupancy, int capacity) {
    return '$occupancy/$capacity slots occupied — move a player to Playing before calling the next one.';
  }

  @override
  String get operateQueueEmptyTitle => 'No Players in Queue';

  @override
  String get operateQueueEmptyMessage =>
      'There\'s no one waiting to be called right now.';

  @override
  String get operateSheetCloseButton => 'Close';

  @override
  String get operateReportSheetTitle => 'Report Participant';

  @override
  String get operateReportReasonNoShow => 'No Show';

  @override
  String get operateReportReasonRuleViolation => 'Rule Violation';

  @override
  String get operateReportReasonTechnicalIssue => 'Technical Issue';

  @override
  String get operateReportReasonDisruptiveBehavior => 'Disruptive Behavior';

  @override
  String get operateReportReasonOther => 'Other';

  @override
  String get operateReportDetailsLabel => 'ADDITIONAL DETAILS';

  @override
  String get operateReportDetailsHint => 'Add details about the incident...';

  @override
  String get operateReportSubmitButton => 'Submit Report';

  @override
  String get operateRemoveConfirmTitle => 'Remove Player from Queue?';

  @override
  String get operateRemoveConfirmMessage =>
      'Are you sure you want to remove this player?';

  @override
  String get operateRemoveConfirmYes => 'Yes';

  @override
  String get operateRemoveConfirmNo => 'No';

  @override
  String get operateWinConfirmTitle => 'Mark as Win?';

  @override
  String get operateLoseConfirmTitle => 'Mark as Loss?';

  @override
  String get operateDrawConfirmTitle => 'Mark as Draw?';

  @override
  String get operateCancelConfirmTitle => 'Cancel Player\'s Turn?';

  @override
  String operateResultConfirmMessage(String player) {
    return 'Are you sure you want to record this result for $player?';
  }

  @override
  String operateCancelConfirmMessage(String player) {
    return 'Are you sure you want to cancel the turn of $player?';
  }

  @override
  String get operateCancelFailed =>
      'Couldn\'t cancel this player. Please try again.';

  @override
  String get operateReportFailed =>
      'Couldn\'t submit the report. Please try again.';

  @override
  String get operateRemoveFailed =>
      'Couldn\'t remove this player. Please try again.';

  @override
  String get operateStaleParticipationMessage =>
      'This player\'s status already changed — the list has been updated.';

  @override
  String get operateLoadRosterFailed =>
      'Couldn\'t load the current queue. Please try again.';

  @override
  String get staffRedemptionReviewTitle => 'Redeem Prizes';

  @override
  String get staffRedemptionReviewSubtitle =>
      'Scan & confirm prize redemptions';

  @override
  String get redemptionReviewScanTitle => 'Redeem';

  @override
  String get redemptionReviewHint =>
      'Point the camera at the attendee\'s QR code';

  @override
  String get redemptionReviewNoActiveEvent =>
      'No active event to review redemptions against right now.';

  @override
  String get redemptionReviewNoPendingTitle => 'No Pending Request';

  @override
  String get redemptionReviewNoPendingMessage =>
      'This attendee doesn\'t have a confirmed redemption request to fulfill yet.';

  @override
  String get redemptionReviewIneligibleTitle => 'Not Eligible';

  @override
  String get redemptionConfirmSheetTitle => 'Confirm Redemption';

  @override
  String redemptionConfirmBalanceLabel(Object balance) {
    return '$balance pts available';
  }

  @override
  String redemptionConfirmQtyLine(Object quantity, Object points) {
    return 'QTY $quantity · ${points}pts';
  }

  @override
  String get redemptionConfirmAvailableBadge => 'Available';

  @override
  String get redemptionConfirmUnavailableBadge => 'Not Available';

  @override
  String get redemptionConfirmTotalLabel => 'Total Points';

  @override
  String redemptionConfirmTotalValue(Object points) {
    return '$points pts';
  }

  @override
  String get redemptionConfirmRedeemButton => 'Redeem';

  @override
  String get redemptionConfirmCancelButton => 'Cancel';

  @override
  String get redemptionConfirmCloseButton => 'Close';

  @override
  String get redemptionConfirmNoItemsMessage =>
      'No items to redeem for this attendee yet.';

  @override
  String get redemptionConfirmInsufficientPoints =>
      'Not enough points to redeem this request.';

  @override
  String get redemptionConfirmSuccessTitle => 'Redemption Confirmed';

  @override
  String get redemptionConfirmSuccessMessage =>
      'The prize(s) have been redeemed successfully.';

  @override
  String get redemptionSuccessRedeemedBadge => 'Redeemed';

  @override
  String get redemptionConfirmErrorNoLongerOpen =>
      'This request is no longer open. It may have already been fulfilled, cancelled, or expired.';

  @override
  String get redemptionConfirmErrorGenericTitle => 'Request No Longer Open';

  @override
  String get redemptionConfirmErrorCancelledTitle => 'Request Cancelled';

  @override
  String get redemptionConfirmErrorCancelledMessage =>
      'This request was cancelled and can no longer be redeemed.';

  @override
  String get redemptionConfirmErrorFulfilledTitle => 'Already Redeemed';

  @override
  String get redemptionConfirmErrorFulfilledMessage =>
      'This request has already been fulfilled — possibly at another desk.';

  @override
  String get redemptionConfirmErrorExpiredTitle => 'Request Expired';

  @override
  String get redemptionConfirmErrorExpiredMessage =>
      'This request has expired and can no longer be redeemed.';

  @override
  String get redemptionConfirmDialogTitle => 'Confirm Redeeming Request';

  @override
  String redemptionConfirmDialogMessage(Object name) {
    return 'Are you sure you want to Confirm Redeeming Request for $name';
  }

  @override
  String get myQueuesTitle => 'My Queues';

  @override
  String get myQueuesGuestTitle => 'Queues';

  @override
  String get myQueuesGuestMessage =>
      'Log in or create an account to start joining activation queues, track your spot in line and get notified when it is your turn.';

  @override
  String get myQueuesSectionActive => 'Active';

  @override
  String get myQueuesSectionInQueue => 'In queue for';

  @override
  String get myQueuesSectionCompleted => 'Completed';

  @override
  String get myQueuesStatusQueued => 'Queued';

  @override
  String get myQueuesStatusCompleted => 'Completed';

  @override
  String get myQueuesStatusCalled => 'Called';

  @override
  String get myQueuesStatusReported => 'Reported';

  @override
  String get myQueuesStatusCancelled => 'Cancelled';

  @override
  String get myQueuesStatusLeft => 'Left';

  @override
  String get myQueuesStatusRemoved => 'Removed';

  @override
  String myQueuesQueueNumber(String number) {
    return '#Q$number';
  }

  @override
  String get myQueuesEmptyTitle => 'No queues yet';

  @override
  String get myQueuesEmptyBody =>
      'Join an activation to see your queue position and results here.';

  @override
  String get emptyActionBrowseActivations => 'Browse activations';

  @override
  String get myQueuesLoadFailed =>
      'Couldn\'t load your queues. Please try again.';

  @override
  String get myQueuesResultsNote =>
      'Results are reported by the game admin when the match ends. You\'ll see it here automatically.';

  @override
  String get activationsToggleAllActivations => 'All Activations';

  @override
  String get leaderboardInfoBanner =>
      'All eligible users ranked by total score. Rankings update automatically.';

  @override
  String get leaderboardEmptyTitle => 'No scores yet — be the first!';

  @override
  String get prizesPageTitle => 'Prizes';

  @override
  String get prizesSearchHint => 'Search prizes...';

  @override
  String get prizesAvailablePoints => 'Available points';

  @override
  String get prizesPointsResetNotice =>
      'All points will be reset after the event day ends';

  @override
  String get prizesNotEnoughPoints => 'Not enough points';

  @override
  String get prizesRedemptionBlocked =>
      'Redeeming prizes isn\'t available for your account right now.';

  @override
  String get prizesAvailableSection => 'Available Prizes';

  @override
  String get prizesSearchEmpty => 'No prizes match your search.';

  @override
  String get prizesGenericError => 'Something went wrong. Please try again.';

  @override
  String get prizesSoldOutPill => 'Sold Out';

  @override
  String get prizesUpgradeToUnlock => 'Upgrade to unlock';

  @override
  String get prizesUpgradeButton => 'Upgrade';

  @override
  String get prizesUpgradeTicketTitle => 'Upgrade your ticket to redeem';

  @override
  String get prizesUpgradeTicketBody =>
      'Your current ticket isn\'t eligible for this prize.';

  @override
  String prizesRedeemedPill(int redeemed, int max) {
    return '$redeemed/$max Redeemed';
  }

  @override
  String prizesAddedCount(int count) {
    return '$count Added';
  }

  @override
  String prizesLimitPerAttendee(int count) {
    return 'Limit $count per attendee';
  }

  @override
  String prizesPointsWithUnit(int points) {
    return '$points pts';
  }

  @override
  String get prizesRequestTitle => 'Prizes Request';

  @override
  String prizesItemsCount(int count) {
    return '$count Items';
  }

  @override
  String get prizesTotalLabel => 'Total';

  @override
  String get prizesConfirmRequest => 'Confirm Request';

  @override
  String get prizesContinueShopping => 'Continue Shopping';

  @override
  String get prizesRequestEmpty => 'You haven\'t added any prizes yet.';

  @override
  String get prizesRequestDoneTitle => 'Your Request is Done Successfully';

  @override
  String get prizesRequestDoneBody =>
      'Go to the admin desk as soon as possible\nThis is not a reservation\nLimited quantity are available';

  @override
  String get prizesCountdownMinutes => 'MIN';

  @override
  String get prizesCountdownSeconds => 'SEC';

  @override
  String get prizesCancelRequest => 'Cancel Request';

  @override
  String get prizesConfirmYes => 'YES';

  @override
  String get prizesConfirmNo => 'NO';

  @override
  String get prizesConfirmRemovalTitle => 'Confirm Removal';

  @override
  String prizesConfirmRemovalBody(String title) {
    return '$title will be removed from your request. This can\'t be undone.';
  }

  @override
  String get prizesCancelRequestTitle => 'Cancel Request';

  @override
  String get prizesCancelRequestBody =>
      'Your whole request will be cancelled and the prizes released. This can\'t be undone.';

  @override
  String get prizesSelectionInvalidTitle => 'Selection Needs Updating';

  @override
  String get prizesSelectionInvalidIntro =>
      'Your selection couldn\'t be saved because of the following:';

  @override
  String prizesSelectionInvalidMaxPerUser(
    Object claimed,
    Object max,
    String title,
  ) {
    return 'You\'ve already claimed the maximum ($claimed/$max) for \"$title\".';
  }

  @override
  String prizesSelectionInvalidGeneric(String title) {
    return '\"$title\" is no longer available in your selection.';
  }

  @override
  String prizesSelectionInvalidInsufficientStock(int remaining, String title) {
    return 'Only $remaining left in stock for \"$title\".';
  }

  @override
  String get prizesSelectionInvalidCloseButton => 'Close';

  @override
  String get operatePlayingAreaFullTitle => 'Playing Area is Full';

  @override
  String operatePlayingAreaFullMessage(int occupancy, int capacity) {
    return '$occupancy/$capacity slots occupied — finish a match before moving another player to Playing.';
  }

  @override
  String operateSlotAvailable(int occupied, int capacity) {
    return '$occupied/$capacity SLOT AVAILABLE';
  }

  @override
  String get homeLeaderboardUpdatedJustNow => 'Updated just now';

  @override
  String homeLeaderboardUpdatedAgo(String time) {
    return 'Updated $time ago';
  }

  @override
  String rafflePrizesCount(int count) {
    return '$count prizes';
  }

  @override
  String raffleTimeD(int count) {
    return '${count}d';
  }

  @override
  String raffleTimeH(int count) {
    return '${count}h';
  }

  @override
  String raffleTimeM(int count) {
    return '${count}m';
  }

  @override
  String raffleOpensIn(String time) {
    return 'Opens in $time';
  }

  @override
  String get raffleClosed => 'Closed';

  @override
  String get raffleAttendance => 'Attendance';

  @override
  String get raffleDetailsCta => 'View details';

  @override
  String get rafflesViewAll => 'View All';

  @override
  String get rafflesEmpty => 'No raffles yet';

  @override
  String get rafflesEmptyBody => 'Raffles appear here as soon as they go live.';

  @override
  String get raffleHowToWinTitle => 'How to win';

  @override
  String get rafflePrizesTitle => 'Prizes';

  @override
  String get raffleRequiredTiers => 'Requires';

  @override
  String raffleQuantity(int count) {
    return 'x$count';
  }

  @override
  String get raffleEntryUnavailable =>
      'Entering from the app isn\'t available yet';

  @override
  String get raffleEnterCta => 'Enter';

  @override
  String get raffleAppliedCta => 'Applied';

  @override
  String get raffleApplyCta => 'Apply';

  @override
  String get rafflesPageTitle => 'Raffles';

  @override
  String get rafflesTabAll => 'All Raffles';

  @override
  String get rafflesTabMine => 'My Raffles';

  @override
  String get rafflesEmptyMine => 'No raffles joined yet';

  @override
  String get rafflesEmptyMineBody => 'Apply to a raffle to track it here.';

  @override
  String get rafflesBrowseAction => 'Browse raffles';

  @override
  String get raffleOpenToAll => 'Open to all tickets';

  @override
  String get raffleActivePill => 'Active';

  @override
  String get raffleLockedPill => 'Locked';

  @override
  String get raffleDrawnPill => 'Drawn';

  @override
  String get raffleWonPill => 'Won';

  @override
  String get raffleLostPill => 'Not selected';

  @override
  String get raffleScanCta => 'Scan Raffle';

  @override
  String get raffleScanTitle => 'Scan Raffle';

  @override
  String get raffleScanHint => 'Point the camera at the raffle QR code';

  @override
  String get raffleScanSubtitle =>
      'Scanning enters you into the raffle straight away.';

  @override
  String get raffleHowItWorks => 'How it works';

  @override
  String rafflePrizesAvailable(int count) {
    return '$count Available';
  }

  @override
  String get raffleInactiveBadge => 'Inactive';

  @override
  String raffleEndsIn(String time) {
    return 'Ends in $time';
  }

  @override
  String get raffleNotStarted => 'Not started';

  @override
  String get raffleScanShort => 'Scan';

  @override
  String get raffleEnded => 'Ended';

  @override
  String get raffleAppliedSheetTitle => 'You\'re In!';

  @override
  String raffleAppliedSheetSubtitle(String title) {
    return 'You\'ve successfully applied for $title';
  }

  @override
  String get raffleAppliedSheetBody =>
      'Winners are announced by push notification\nkeep an eye on your phone!';

  @override
  String get raffleAppliedSheetViewButton => 'View Raffle Details';

  @override
  String get raffleAlreadyAppliedSheetTitle => 'Already Applied';

  @override
  String get raffleAlreadyAppliedSheetBody =>
      'You already applied to this raffle today. Winners are announced by push notification!';

  @override
  String get staffRaffleDrawTitle => 'Raffle Draw';

  @override
  String get staffRaffleDrawSubtitle => 'Draw and verify raffle winners';

  @override
  String get staffRoleRaffleScan => 'Raffle Scan';

  @override
  String get staffRoleScoreAdmin => 'Score Admin';

  @override
  String get staffScoreAdminTitle => 'Score Admin';

  @override
  String get staffScoreAdminSubtitle => 'Scan attendees to adjust their score';

  @override
  String get scoreAdminScanTitle => 'Score Admin';

  @override
  String get scoreAdminScanHint =>
      'Scan the attendee\'s QR code to view and adjust their score';

  @override
  String get scoreAdminUserNameLabel => 'User Name';

  @override
  String get scoreAdminTicketTypeLabel => 'Ticket Type';

  @override
  String get scoreAdminScoreLabel => 'Score';

  @override
  String get scoreAdminAddButton => 'Add';

  @override
  String get scoreAdminDeductButton => 'Deduct';

  @override
  String get scoreAdminAddingTitle => 'Adding Score?';

  @override
  String scoreAdminAddingBody(int amount, String name) {
    return 'Are you sure you want to ADD $amount pts score to $name';
  }

  @override
  String get scoreAdminDeductingTitle => 'Deducting Score?';

  @override
  String scoreAdminDeductingBody(int amount, String name) {
    return 'Are you sure you want to DEDUCT $amount pts score from $name';
  }

  @override
  String get scoreAdminScanFailed =>
      'Couldn\'t load this attendee\'s score. Please try again.';

  @override
  String get scoreAdminUsersTitle => 'Score Admin';

  @override
  String get scoreAdminUsersScanCta => 'Scan';

  @override
  String get scoreAdminUsersSearchHint =>
      'Search by username, email, phone, or name...';

  @override
  String get scoreAdminUsersColumnUsername => 'Username';

  @override
  String get scoreAdminUsersColumnName => 'Name';

  @override
  String get scoreAdminUsersEmpty => 'No users found.';

  @override
  String get scoreAdminUsersSearchEmpty => 'No users match your search.';

  @override
  String get scoreAdminUsersLoadFailed =>
      'Couldn\'t load users. Please try again.';

  @override
  String get scoreAdminNoActiveEvent =>
      'No active event to adjust scores for right now.';

  @override
  String get raffleDrawTitle => 'Raffle Draw';

  @override
  String get raffleDrawFabLabel => 'Draw A Lucky One';

  @override
  String get raffleDrawTabPool => 'Pool';

  @override
  String get raffleDrawTabCards => 'Cards';

  @override
  String get raffleDrawSelectRaffle => 'Select a raffle';

  @override
  String get raffleDrawLoadRafflesFailed => 'Could not load raffles.';

  @override
  String get raffleDrawNoRaffles => 'No raffles available.';

  @override
  String get raffleDrawLoadPoolFailed => 'Could not load the pool.';

  @override
  String get raffleDrawEmptyPool => 'No one is in the pool yet.';

  @override
  String raffleDrawPoolSize(int count) {
    return '$count in pool';
  }

  @override
  String get raffleDrawLoadCardsFailed => 'Could not load draw cards.';

  @override
  String get raffleDrawEmptyCards => 'No winners drawn yet.';

  @override
  String get raffleDrawResolveFailed =>
      'Could not resolve this entry. Try again.';

  @override
  String get raffleDrawDrawFailed => 'Could not complete the draw. Try again.';

  @override
  String get raffleDrawRandomOption => 'Random draw';

  @override
  String get raffleDrawManualOption => 'Manual draw';

  @override
  String get raffleDrawRandomSheetTitle => 'Random draw';

  @override
  String get raffleDrawManualSheetTitle => 'Manual draw';

  @override
  String get raffleDrawPrizeLabel => 'Prize';

  @override
  String get raffleDrawNoPrizes => 'This raffle has no prizes to draw for.';

  @override
  String get raffleDrawCountLabel => 'Number of winners';

  @override
  String get raffleDrawDrawButton => 'Draw';

  @override
  String get raffleDrawSelectMember => 'Select a pool member';

  @override
  String raffleDrawResultTitle(int count) {
    return '$count winners drawn';
  }

  @override
  String raffleDrawResultPartial(int requested, int drawn) {
    return 'Requested $requested, only $drawn could be drawn.';
  }

  @override
  String get raffleDrawStatusDrawn => 'Drawn';

  @override
  String get raffleDrawVerified => 'Verified';

  @override
  String get raffleDrawUnverified => 'Not verified';

  @override
  String get raffleDrawNotWinnable => 'Not winnable';

  @override
  String get raffleDrawResolveWon => 'Won';

  @override
  String get raffleDrawResolveLost => 'Lost';

  @override
  String get raffleDrawScanTitle => 'Verify Winner';

  @override
  String get raffleDrawScanHint => 'Scan the winner\'s ticket QR';

  @override
  String get raffleDrawScanVerifiedGeneric => 'Ticket verified.';

  @override
  String get raffleDrawScanVerifiedTitle => 'Participant Verified';

  @override
  String get raffleDrawScanHolderLabel => 'Holder';

  @override
  String get raffleDrawSearchHint => 'Search by name';

  @override
  String get raffleDrawRafflesSearchHint => 'Search raffles...';

  @override
  String get raffleDrawRafflesSearchEmpty => 'No raffles match your search.';

  @override
  String raffleDrawDrawingFor(String name) {
    return 'Drawing for $name';
  }

  @override
  String get raffleDrawReportButton => 'Report';

  @override
  String get raffleDrawReportUnavailable =>
      'Reporting isn\'t available for raffles yet.';

  @override
  String get raffleDrawConfirmWinTitle => 'Are You Sure This Is The Winner?';

  @override
  String get raffleDrawConfirmLoseTitle => 'Are You Sure This Person Lost?';

  @override
  String get raffleDrawConfirmReportTitle => 'Report This Participant?';

  @override
  String get raffleDrawNoteLabel => 'Note';

  @override
  String get raffleDrawNoteHint => 'Add Note';

  @override
  String get raffleDrawSubmitButton => 'Submit';

  @override
  String get raffleDrawConfirmNoButton => 'No';

  @override
  String get raffleDrawToggleRafflesList => 'Raffles List';

  @override
  String get raffleDrawToggleWinnersList => 'Winners List';

  @override
  String raffleDrawQtyLabel(int count) {
    return 'Qty : $count';
  }

  @override
  String get raffleDrawScanInvalidTitle => 'Invalid QR Code';

  @override
  String get raffleDrawScanInvalidSubtitle => 'This code isn\'t recognized';

  @override
  String get raffleDrawScanNoEntryTitle => 'User Name Is Invalid';

  @override
  String get raffleDrawScanNoEntrySubtitle =>
      'User name is invalid or user is not joined yet';

  @override
  String get raffleDrawScanAlreadyWonTitle => 'Already Won This Draw';

  @override
  String get raffleDrawScanAlreadyWonSubtitle =>
      'This application already won a prize in this draw. The same entry can\'t win twice — select a different winner.';

  @override
  String get raffleDrawScanNextButton => 'Next Scan';

  @override
  String get raffleDrawStatusReported => 'Reported';

  @override
  String get raffleWinTitle => 'You Won!';

  @override
  String get raffleWinSubtitle => 'Congratulations';

  @override
  String get raffleWinHowItWorks => 'HOW IT WORKS';

  @override
  String get raffleWinHowItWorksBody =>
      '1. Scan the raffle QR code to enter.\n2. A winner is drawn at random.\n3. Collect your prize at the booth within 30 minutes.';

  @override
  String get raffleWinClaimMessage =>
      'You won! Head to the booth to claim.\nShow your QR code to the raffle admin.';

  @override
  String get raffleWinClaimTitle => 'You won! Head to the booth to claim.';

  @override
  String get raffleWinClaimSubtitle => 'Show your QR code to the raffle admin.';

  @override
  String get raffleWinNeedHelp => 'Need help?';

  @override
  String get raffleWinContactSupport => 'Contact Support';

  @override
  String get errorRafflePrizeExhausted => 'This prize has no units left';

  @override
  String get raffleDrawPrizeExhaustedTitle => 'No Prizes Left';

  @override
  String get errorRafflePoolEmpty => 'Nobody is drawable right now';

  @override
  String get errorRaffleQrInvalid => 'This code is not a raffle stand.';

  @override
  String get errorRaffleNotApplicable =>
      'This raffle draws from everyone at the event — there\'s nothing to apply to.';

  @override
  String get errorRaffleNotEnteredToday =>
      'Please enter the event first, then join raffles.';

  @override
  String get errorQuestNotVisible => 'This quest is no longer available.';

  @override
  String get errorInvalidQrCode => 'Invalid QR code. Please try again.';

  @override
  String get errorQuestQrMismatch =>
      'This QR code belongs to a different quest.';

  @override
  String get raffleDrawPoolEmptyTitle => 'No One Left To Draw';

  @override
  String get raffleDrawActionErrorTitle => 'Action Failed';

  @override
  String get raffleDrawOkButton => 'Close';

  @override
  String get rafflesLoadError => 'Could not load raffles. Please try again.';

  @override
  String get questsPageTitle => 'Quests';

  @override
  String get questsPageSubtitle => 'Earn points while completing your quests';

  @override
  String get questsSearchHint => 'Search quests...';

  @override
  String get questsTabAll => 'All Quests';

  @override
  String get questsTabFinished => 'Finished Quests';

  @override
  String get questsScanButton => 'Scan';

  @override
  String questsClaimButton(int score) {
    return 'Claim $score';
  }

  @override
  String get questsClaimedButton => 'Claimed';

  @override
  String get questsEmpty => 'No quests yet';

  @override
  String get questsEmptyBody =>
      'Quests appear here during the event. Check back soon to start earning points.';

  @override
  String get questsEmptyFinished => 'No finished quests yet';

  @override
  String get questsEmptyFinishedBody => 'Complete a quest to see it here.';

  @override
  String get questsLoadError => 'Could not load quests. Please try again.';

  @override
  String get questsSearchEmpty => 'No quests match your search.';

  @override
  String get questsClaimFailed =>
      'Could not claim this quest. Please try again.';

  @override
  String get questScanTitle => 'Scan Quest';

  @override
  String get questScanHint => 'Position the QR inside the frame';

  @override
  String get questScanSuccessTitle => 'Scanned Successfully';

  @override
  String questScanSuccessBody(int score) {
    return '$score points now are ready to be claimed';
  }

  @override
  String get questClaimPausedTitle => 'Claiming Paused';

  @override
  String get questClaimPausedBody => 'Claiming is currently paused';

  @override
  String get questScanAlreadyCompletedTitle => 'Already Completed';

  @override
  String get questScanAlreadyCompletedBody =>
      'You already completed this quest today. Come back tomorrow!';

  @override
  String get homeOpenQuests => 'Open Quests';

  @override
  String get receiptOrderNo => 'Order No.';

  @override
  String get receiptOrderDate => 'Order Date:';

  @override
  String get receiptPaymentMethod => 'Payment Method:';

  @override
  String get receiptTransactionDetails => 'Transaction Details';

  @override
  String receiptTicketsCount(int count) {
    return 'Tickets ($count)';
  }

  @override
  String get receiptPaymentBreakdown => 'Payment Breakdown';

  @override
  String receiptSubtotalTickets(int count) {
    return 'Subtotal ($count tickets)';
  }

  @override
  String get receiptServiceFee => 'Service Fee';

  @override
  String get receiptProcessingFee => 'Processing Fee';

  @override
  String get receiptRedeemed => 'Redeemed';

  @override
  String receiptSavedAmount(String amount) {
    return 'Saved $amount';
  }

  @override
  String receiptAccumulativeDiscountLabel(
    String percent,
    String currency,
    String amount,
  ) {
    return 'Accumulative $percent% −$currency $amount';
  }

  @override
  String receiptRedemptionDiscountLabel(
    String code,
    String percent,
    String currency,
    String amount,
  ) {
    return '$code · $percent% −$currency $amount';
  }

  @override
  String receiptGenericDiscountLabel(
    String percent,
    String currency,
    String amount,
  ) {
    return '$percent% −$currency $amount';
  }

  @override
  String get orderStatusSuccess => 'Success';

  @override
  String get orderStatusPending => 'Pending';

  @override
  String get orderStatusFailed => 'Failed';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderStatusExpired => 'Expired';

  @override
  String get devicesRevokeSessionFailed =>
      'Could not remove device. Please try again.';

  @override
  String get devicesRevokeAllFailed =>
      'Could not sign out all devices. Please try again.';

  @override
  String get devicesLastActiveLabel => 'Last active:';

  @override
  String get devicesActiveLabel => 'Active';

  @override
  String get devicesRevokeButton => 'Revoke';

  @override
  String get devicesIpAddressLabel => 'IP Address';

  @override
  String get devicesLastActivityLabel => 'Last Activity';

  @override
  String get devicesSessionStartedLabel => 'Session Started';

  @override
  String get devicesActiveSessionsLabel => 'Active Sessions';

  @override
  String get notifViewActivation => 'View activation';

  @override
  String get notifViewRaffle => 'View raffle';

  @override
  String get codePushReadyTitle => 'Update ready';

  @override
  String get codePushReadyBodyRestart =>
      'We\'ve downloaded improvements for FWZ. Restart the app to start using them.';

  @override
  String get codePushReadyBodyReopen =>
      'We\'ve downloaded improvements for FWZ. Close the app fully and open it again to start using them.';

  @override
  String get codePushRequiredTitle => 'Restart required';

  @override
  String get codePushRequiredBodyRestart =>
      'An important fix is ready. Restart FWZ to keep using the app.';

  @override
  String get codePushRequiredBodyReopen =>
      'An important fix is ready. Close FWZ fully and open it again to keep using the app.';

  @override
  String get codePushRestartNow => 'Restart now';

  @override
  String get codePushLater => 'Later';

  @override
  String get codePushGotIt => 'Got it';

  @override
  String get authGateTitle => 'Log in to continue';

  @override
  String get authGateMessage =>
      'Create a free account or log in to buy tickets, join activations and win prizes.';

  @override
  String get authGateLogin => 'Log in';

  @override
  String get authGateSignup => 'Create account';

  @override
  String get authGateNotNow => 'Not now';

  @override
  String get guestUnlockTitle => 'Unlock the full experience';

  @override
  String get guestUnlockMessage =>
      'Log in to join activations, complete quests, climb the leaderboard and enter raffles.';

  @override
  String get eventsHomeLogin => 'Login';

  @override
  String get eventsHomeMenu => 'Menu';

  @override
  String get eventsHomeLanguage => 'Language';

  @override
  String get eventsHomeDisplayMode => 'Display mode';

  @override
  String get eventsHomeThemeDark => 'Dark';

  @override
  String get eventsHomeThemeLight => 'Light';

  @override
  String get eventsHomeLogout => 'Log out';

  @override
  String get eventsHomeAllEvents => 'All events';

  @override
  String get eventsHomeTagLive => 'Live now';

  @override
  String get eventsHomeTagOnSale => 'Tickets on sale';

  @override
  String get eventsHomeTagComingSoon => 'Coming soon';

  @override
  String get eventsHomeTagEnded => 'Ended';

  @override
  String get eventsHomeCtaEnter => 'Enter event';

  @override
  String get eventsHomeCtaView => 'View event';

  @override
  String get eventsHomeGetTickets => 'Get tickets';

  @override
  String get eventsHomeUnitDays => 'Days';

  @override
  String get eventsHomeUnitHours => 'Hrs';

  @override
  String get eventsHomeUnitMinutes => 'Min';

  @override
  String get eventsHomeUnitSeconds => 'Sec';

  @override
  String get eventsHomeUpcomingTitle => 'Upcoming events';

  @override
  String get eventsHomeSeeAll => 'See all';

  @override
  String get eventsHomeShowLess => 'Show less';

  @override
  String get eventsHomeNoUpcoming =>
      'No upcoming events right now. Check back soon.';

  @override
  String get eventsHomeStubDate => 'Date';

  @override
  String get eventsHomeStubSoon => 'Soon';

  @override
  String get eventsHomeVenueTba => 'Venue TBA';

  @override
  String get eventsHomeOurEventsTitle => 'Our events';

  @override
  String get eventsHomeFollowUs => 'Follow us';

  @override
  String get eventsHomeErrorTitle => 'Couldn\'t load events';

  @override
  String get eventsHomeErrorMessage => 'Check your connection and try again.';

  @override
  String get eventsHomeRetry => 'Try again';

  @override
  String get eventsHomeEmptyTitle => 'No events yet';

  @override
  String get eventsHomeEmptyMessage =>
      'New events will appear here as soon as they\'re announced.';

  @override
  String get qrGuestTitle => 'Your QR Code is waiting';

  @override
  String get qrGuestMessage =>
      'Log in or create an account to view your personal QR code.';

  @override
  String get guestLoginRegisterCta => 'LOGIN / REGISTER NOW';

  @override
  String get moreSectionSettings => 'Settings';

  @override
  String get moreSectionGeneral => 'General';

  @override
  String get moreFwzPlatform => 'FWZ\nPlatform';

  @override
  String get moreBackToFwz => 'Back To FWZ';

  @override
  String get profileGuestWelcome => 'Welcome, Guest';

  @override
  String get profileGuestSubtitle => 'Log in to unlock your rank & QR';

  @override
  String get eventsHomeEntering => 'ENTERING';

  @override
  String get eventsHomeEnteringLoading => 'Loading…';

  @override
  String eventsHomeEnteringPass(String tier) {
    return 'Loading your $tier ticket…';
  }

  @override
  String get errorSystemOverloaded =>
      'The server is busy right now. Please try again shortly.';

  @override
  String get serverBusyTitle => 'Server is busy';

  @override
  String get serverBusyRetryShortly => 'Please try again shortly.';

  @override
  String errorSystemOverloadedWithTime(String seconds) {
    return 'The server is busy right now. Please try again in ${seconds}s.';
  }

  @override
  String serverBusyRetryIn(String seconds) {
    return 'Please try again in ${seconds}s.';
  }

  @override
  String get homeLoginRegister => 'Login / Register';

  @override
  String get staffSelectEventTitle => 'Select event';

  @override
  String get staffSelectEventSubtitle =>
      'Choose the event you’re managing today — you can switch anytime from Home.';

  @override
  String get staffSelectEventFilterAll => 'All';

  @override
  String get staffSelectEventFilterLive => 'Live';

  @override
  String get staffSelectEventGroupLive => 'Live now';

  @override
  String get staffSelectEventGroupUpcoming => 'Upcoming';

  @override
  String get staffSelectEventStatusLive => 'Live now';

  @override
  String get staffSelectEventStatusUpcoming => 'Upcoming';

  @override
  String get staffSelectEventAssignedNote =>
      'Only events you’re assigned to as staff appear here.';

  @override
  String get staffSelectEventEmpty => 'No live or upcoming events right now.';

  @override
  String get staffSelectEventEmptyLive => 'No events are live right now.';

  @override
  String get staffSelectEventLoadError =>
      'Couldn’t load events. Check your connection and try again.';

  @override
  String get staffSelectEventRetry => 'Retry';

  @override
  String get staffCurrentEventLabel => 'Managing';

  @override
  String get staffSwitchEvent => 'Switch';

  @override
  String get ticketScanCheckpointNotSet => 'Set checkpoint';

  @override
  String get ticketScanCheckpointSheetTitle => 'Checkpoint';

  @override
  String get ticketScanCheckpointSheetSubtitle =>
      'The gate this device scans at. It’s sent with every check-in.';

  @override
  String get ticketScanCheckpointHint => 'e.g. Gate A - South';

  @override
  String get ticketScanCheckpointSave => 'Save';

  @override
  String get ticketScanCheckpointClear => 'Clear checkpoint';

  @override
  String get qrScannerLooking => 'Looking for a QR code…';

  @override
  String get qrScannerChecking => 'Checking the code…';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonGoToHome => 'Go to Home';

  @override
  String get commonGuest => 'Guest';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonReset => 'Reset';

  @override
  String get myTicketsBadgeGift => 'Gift';

  @override
  String get notifViewMore => 'View more';

  @override
  String get notifViewLess => 'View less';

  @override
  String notifMinutesAgo(Object count) {
    return '${count}m ago';
  }

  @override
  String notifHoursAgo(Object count) {
    return '${count}h ago';
  }

  @override
  String notifDaysAgo(Object count) {
    return '${count}d ago';
  }

  @override
  String get paymentVerifyFailedTitle => 'Could not verify payment';

  @override
  String get paymentVerifyFailedBody =>
      'Your payment may have been processed. Tap retry to check the status.';

  @override
  String get paymentStillProcessing =>
      'Payment is still being processed. Please tap retry in a moment.';

  @override
  String get paymentVerifyRetryError =>
      'Could not verify payment. Please tap retry.';

  @override
  String get paymentStartError => 'Could not start payment. Please try again.';

  @override
  String get paymentNotCompletedError =>
      'Payment could not be completed. Please try again.';

  @override
  String get avatarCropTitle => 'Crop Photo';

  @override
  String get avatarCropUsePhoto => 'Use Photo';

  @override
  String get profileUpdateError =>
      'Could not update profile. Please try again.';

  @override
  String get pickerNoItems => 'No items available.';

  @override
  String pickerNoResults(Object query) {
    return 'No results for \"$query\"';
  }

  @override
  String get searchCityHint => 'Search city...';

  @override
  String get loadingCities => 'Loading cities...';

  @override
  String get contactVerifyAndUpdate => 'Verify & Update';

  @override
  String get contactSecurityNoticeTitle => 'Security Notice';

  @override
  String get contactSecurityOtp => 'OTP verification required for all changes';

  @override
  String get contactSecurityLogged => 'All updates are logged for security';

  @override
  String get contactSecurityExpiry => 'Verification code expires in 5 minutes';

  @override
  String get contactSecurityUnique => 'Email must be unique to your account';

  @override
  String get ordersLoadErrorTitle => 'Could not load orders';

  @override
  String get ordersLoadError => 'Could not load orders. Please try again.';

  @override
  String get orderLoadErrorTitle => 'Could not load order';

  @override
  String get orderDetailsLoadError =>
      'Could not load order details. Please try again.';

  @override
  String get ordersEmptyTitle => 'No orders yet';

  @override
  String get ordersEmptyBody => 'Your order history will appear here.';

  @override
  String get ordersGroupToday => 'TODAY';

  @override
  String get ordersGroupThisWeek => 'THIS WEEK';

  @override
  String get ordersGroupThisMonth => 'THIS MONTH';

  @override
  String get ordersGroupEarlier => 'EARLIER';

  @override
  String get ticketsDefaultEventTitle => 'Esports Event 2026';

  @override
  String get ticketsDefaultEventDescription =>
      'Get your tickets for the ultimate esports experience.';

  @override
  String get ticketsDateTba => 'Date TBA';

  @override
  String get ticketsSearchHint => 'Search tickets...';

  @override
  String get ticketsPickDate => 'Pick a date';

  @override
  String get ticketsConfirmRange => 'Confirm range';

  @override
  String get ticketsFilterTitle => 'Filter Tickets';

  @override
  String get ticketsFilterDay => 'Day';

  @override
  String get ticketsShowingFor => 'Showing tickets for ';

  @override
  String get ticketsShowOneResult => 'Show 1 result';

  @override
  String ticketsShowResults(Object count) {
    return 'Show $count results';
  }

  @override
  String get ticketsDayToday => 'Today';

  @override
  String get ticketsDayTomorrow => 'Tomorrow';

  @override
  String get ticketsDayThisWeekend => 'This Weekend';

  @override
  String get ticketsDayCustom => 'Custom date';

  @override
  String get ticketsIncludedLabel => 'Included:';

  @override
  String get ticketsSeeMore => 'see more';

  @override
  String get activationLoadError =>
      'Could not load this activation. Please try again.';

  @override
  String get activationsLoadError =>
      'Could not load activations. Please try again.';

  @override
  String get bannersLoadError => 'Could not load banners.';

  @override
  String get eventLoadError => 'Could not load event data. Please try again.';

  @override
  String get ticketsLoadError => 'Could not load tickets. Please try again.';

  @override
  String get prizesConfirmRequestError =>
      'Could not confirm your request. Please try again.';

  @override
  String get prizesUpdateRequestError =>
      'Could not update your request. Please try again.';

  @override
  String get prizesCancelRequestError =>
      'Could not cancel your request. Please try again.';

  @override
  String get prizesSaveSelectionError =>
      'Could not save your selection. Please try again.';

  @override
  String get queueChannelName => 'Queue status';

  @override
  String get queueChannelDescription => 'Live activation queue status';

  @override
  String get ticketsRangeFrom => 'FROM';

  @override
  String get ticketsRangeTo => 'TO';

  @override
  String get shakeWellCardTitle => 'Play';

  @override
  String get shakeWellCardText =>
      'Ride a giant can down the mountain. In 3D, right on your phone.';

  @override
  String get shakeWellCardPlay => 'Play now';

  @override
  String shakeWellCardBest(String score) {
    return 'Best: $score';
  }

  @override
  String get shakeWellPause => 'Pause';

  @override
  String get shakeWellExit => 'Back to FWZ';

  @override
  String get shakeWellSoundOn => 'Turn sound on';

  @override
  String get shakeWellSoundOff => 'Turn sound off';

  @override
  String get shakeWellPlay => 'Play';

  @override
  String get shakeWellModes => 'Modes';

  @override
  String get shakeWellHowTo => 'How to play';

  @override
  String get shakeWellPrevCan => 'Previous can';

  @override
  String get shakeWellNextCan => 'Next can';

  @override
  String get shakeWellFailed => 'Did not load. Tap to try again';

  @override
  String get shakeWellNo3d => 'This phone cannot show 3D';

  @override
  String get shakeWellDragHint => 'Drag to turn';

  @override
  String shakeWellCount(String i, String n) {
    return '$i of $n';
  }

  @override
  String shakeWellCanLabel(String can) {
    return 'The $can can. Drag to turn it, tap another can to choose it';
  }

  @override
  String get shakeWellSeeTitle => 'Seven cans on a snow course at sunset';

  @override
  String get shakeWellSeeRun => 'The run, seen from behind the racer';

  @override
  String get shakeWellPaused => 'Paused';

  @override
  String get shakeWellPausedText => 'The can keeps its pressure.';

  @override
  String get shakeWellResume => 'Resume';

  @override
  String get shakeWellRestart => 'Restart';

  @override
  String get shakeWellMenu => 'Menu';

  @override
  String get shakeWellClose => 'Close';

  @override
  String get shakeWellResult => 'Result';

  @override
  String get shakeWellFinish => 'Finish';

  @override
  String get shakeWellCrushed => 'Crushed';

  @override
  String get shakeWellNewBest => 'New best';

  @override
  String get shakeWellGoAgain => 'Go again';

  @override
  String get shakeWellLineMedal => 'Shaken, not dented past repair.';

  @override
  String get shakeWellLineSlow => 'The clock was faster this time.';

  @override
  String get shakeWellLineNoTime => 'No time without a finish line.';

  @override
  String get shakeWellLineCrushed =>
      'Three dents. That one goes in the recycling.';

  @override
  String get shakeWellGold => 'Gold medal';

  @override
  String get shakeWellSilver => 'Silver medal';

  @override
  String get shakeWellBronze => 'Bronze medal';

  @override
  String get shakeWellDistance => 'Distance';

  @override
  String get shakeWellCans => 'Cans';

  @override
  String get shakeWellRolls => 'Rolls';

  @override
  String get shakeWellBestPop => 'Best pop';

  @override
  String get shakeWellNone => 'None';

  @override
  String get shakeWellBest => 'Best';

  @override
  String get shakeWellNoRun => 'No run yet';

  @override
  String get shakeWellSeconds => 's';

  @override
  String get shakeWellMetres => 'm';

  @override
  String get shakeWellKmh => 'km/h';

  @override
  String get shakeWellDentsLabel => 'Dents, three end the run';

  @override
  String get shakeWellGaugeLabel => 'Pressure and how much points count';

  @override
  String get shakeWellPop => 'Pop';

  @override
  String get shakeWellPopTab => 'Pop the tab';

  @override
  String get shakeWellJump => 'Jump';

  @override
  String get shakeWellJumpLabel => 'Jump, hold to glide';

  @override
  String get shakeWellGlide => 'Glide';

  @override
  String get shakeWellSteer => 'Steer';

  @override
  String get shakeWellSteerText => 'Slide your left thumb.';

  @override
  String get shakeWellHop => 'Hop';

  @override
  String get shakeWellHopText => 'Tap anywhere on the right half.';

  @override
  String get shakeWellGlideText => 'Keep holding in the air. The wings open.';

  @override
  String get shakeWellRoll => 'Roll';

  @override
  String get shakeWellRollText => 'Flick sideways in the air.';

  @override
  String get shakeWellHow1 =>
      'Tricks and clean landings shake the can. More pressure, more points.';

  @override
  String get shakeWellHow2 =>
      'Pop the tab to turn pressure into speed. Barriers and crates break.';

  @override
  String get shakeWellHow3 =>
      'Rock does not break. Three dents and the can is crushed.';

  @override
  String get shakeWellHintSteer => 'Slide your left thumb to steer';

  @override
  String get shakeWellHintHop => 'Tap on the right to hop';

  @override
  String get shakeWellHintRoll => 'Flick sideways to roll';

  @override
  String get shakeWellHintGlide => 'Hold on the right to glide';

  @override
  String get shakeWellGo => 'Go';

  @override
  String get shakeWellFlat => 'Not enough pressure';

  @override
  String get shakeWellRedline => 'Redline pop';

  @override
  String get shakeWellBurst => 'Burst. Pop it sooner';

  @override
  String get shakeWellGap => 'Hold to glide';

  @override
  String get shakeWellLid => 'Landed on the lid';

  @override
  String get shakeWellSoft => 'Pop breaks those';

  @override
  String get shakeWellRock => 'Rock wins';

  @override
  String get shakeWellClean => 'Clean landing';

  @override
  String get shakeWellAgain => 'Another roll';

  @override
  String get shakeWellGate => 'Gate';

  @override
  String get shakeWellSmash => 'Smash';

  @override
  String get shakeWellNear => 'Close';

  @override
  String get shakeWellCanOriginal => 'Energy Drink';

  @override
  String get shakeWellCanOriginalTaste => 'The original';

  @override
  String get shakeWellCanOriginalLine => 'The one everybody knows.';

  @override
  String get shakeWellCanZero => 'Zero';

  @override
  String get shakeWellCanZeroTaste => 'Zero sugar, low calories';

  @override
  String get shakeWellCanZeroLine => 'Nothing in it but speed.';

  @override
  String get shakeWellCanSugarfree => 'Sugarfree';

  @override
  String get shakeWellCanSugarfreeTaste => 'No sugar';

  @override
  String get shakeWellCanSugarfreeLine => 'No sugar, no excuses.';

  @override
  String get shakeWellCanWinter => 'Winter Edition';

  @override
  String get shakeWellCanWinterTaste => 'Pomelo';

  @override
  String get shakeWellCanWinterLine => 'Best served with snow.';

  @override
  String get shakeWellCanSeablue => 'Sea Blue Edition';

  @override
  String get shakeWellCanSeablueTaste => 'Cherry and wild berries';

  @override
  String get shakeWellCanSeablueLine => 'No sea in sight.';

  @override
  String get shakeWellCanWhite => 'White Edition';

  @override
  String get shakeWellCanWhiteTaste => 'Coconut and berry';

  @override
  String get shakeWellCanWhiteLine => 'Hard to find in a snowstorm.';

  @override
  String get shakeWellCanPurple => 'Purple Edition';

  @override
  String get shakeWellCanPurpleTaste => 'Açai berry';

  @override
  String get shakeWellCanPurpleLine => 'Looks fast standing still.';

  @override
  String get shakeWellModeDescent => 'Descent';

  @override
  String get shakeWellModeDescentText =>
      'No finish line. It gets faster, three dents end it.';

  @override
  String get shakeWellModeDaily => 'Daily: Low Gravity';

  @override
  String get shakeWellModeDailyText =>
      'A new course every day, the same for everybody. Things fall three quarters as fast.';

  @override
  String get shakeWellModeTrial => 'Trial: First Light';

  @override
  String get shakeWellModeTrialText =>
      '1,500 m against the clock. Gold under 46 s, silver under 49 s, bronze under 53 s.';
}
