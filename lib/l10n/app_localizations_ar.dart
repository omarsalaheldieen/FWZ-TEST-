// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'فوز';

  @override
  String get welcomeText => 'مورا';

  @override
  String get changeLanguage => 'تغيير اللغة';

  @override
  String get changeTheme => 'تغيير المظهر';

  @override
  String get continueText => 'متابعة';

  @override
  String get onboardingDescription => 'مرحبًا بك في فوز';

  @override
  String get onboardingTitle1 => 'كل الفعاليات.\nتطبيق واحد.';

  @override
  String get onboardingDesc1 =>
      'ليالي الرياضات الإلكترونية والمهرجانات والبطولات الاحترافية — كلها على فوز.';

  @override
  String get onboardingTitle2 => 'اشترِها.\nاستلمها.';

  @override
  String get onboardingDesc2 =>
      'احجز تذكرتك في ثوانٍ أو استلمها بكود دعوة، وامسح الـ QR عند البوابة.';

  @override
  String get onboardingTitle3 => 'العب.\nوفُز بالكبير.';

  @override
  String get onboardingDesc3 =>
      'شارك في البطولات والأنشطة والسحوبات — وتصدّر لوحة الصدارة المباشرة.';

  @override
  String get back => 'رجوع';

  @override
  String get next => 'التالي';

  @override
  String get skip => 'تخطي';

  @override
  String get signUpForFree => 'إنشاء حساب مجاني';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get welcomeBack => 'مرحباً بعودتك';

  @override
  String get loginToYourAccount => 'تسجيل الدخول إلى حسابك';

  @override
  String get invalidUserName => 'اسم المستخدم يحتوي على أحرف غير صالحة';

  @override
  String get userName => 'اسم المستخدم';

  @override
  String get userNameHint => 'ادخل اسمك';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get emailHint => 'ادخل ايميلك';

  @override
  String get mobileNumber => 'رقم الهاتف';

  @override
  String get loginIdentifier => 'اسم المستخدم / البريد الالكتروني';

  @override
  String get loginIdentifierHint => 'ادخل اسم المستخدم او البريد الالكتروني';

  @override
  String get password => 'كلمة السر';

  @override
  String get enterPassword => 'ادخل كلمة السر';

  @override
  String get rememberMe => 'تذكرني';

  @override
  String get forgetPassword => 'نسيت كلمة السر؟';

  @override
  String get invalidPasswordCharacters =>
      'كلمة المرور تحتوي على أحرف غير صالحة';

  @override
  String get signUp => 'تسجيل';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get didntHaveAccount => 'ليس لدي حساب؟';

  @override
  String get signUpWithGoogle => 'التسجيل باستخدام Google';

  @override
  String get selectVerificationMethod => 'اختر طريقة التحقق';

  @override
  String get verification => 'التحقق';

  @override
  String get verifyCode => 'تأكيد الرمز';

  @override
  String get copyRight => 'حقوق النشر 2026 FWZ ©';

  @override
  String get help => 'المساعدة';

  @override
  String get privacy => 'الخصوصية';

  @override
  String get terms => 'الشروط';

  @override
  String get requiredField => 'مطلوب';

  @override
  String get verificationCode => 'رمز التحقق';

  @override
  String get verificationSubtitle =>
      'اختر الطريقة التي ترغب في استلام رمز التحقق من خلالها';

  @override
  String get send => 'إرسال رمز التحقق';

  @override
  String get needHelp => 'هل تحتاج مساعدة؟';

  @override
  String get contactSupport => 'تواصل مع الدعم';

  @override
  String get insertUserName => 'ادخل اسم المستخدم';

  @override
  String get nameMinLength => 'يجب أن يكون الاسم 4 أحرف على الأقل';

  @override
  String get nameStartsWithNumber => 'لا يمكن أن يبدأ اسم المستخدم برقم';

  @override
  String get insertEmail => 'ادخل البريد الإلكتروني';

  @override
  String get invalidEmail => 'بريد إلكتروني غير صالح';

  @override
  String get insertOtp => 'ادخل رمز التحقق';

  @override
  String get invalidOtp => 'تنسيق رمز التحقق غير صحيح';

  @override
  String get insertMobile => 'ادخل رقم الهاتف';

  @override
  String get invalidMobile => 'رقم هاتف غير صالح';

  @override
  String get passwordMinLength => 'يجب أن تكون كلمة المرور 8 أحرف على الأقل';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get insertDiscordUsername => 'ادخل اسم ديسكورد';

  @override
  String get invalidDiscordUsername => 'اسم ديسكورد غير صالح';

  @override
  String get insertInGameUid => 'ادخل رقم اللاعب';

  @override
  String get invalidUid => 'رقم غير صالح (يجب أن يكون 6–12 رقم)';

  @override
  String fieldCannotBeEmpty(Object fieldName) {
    return 'لا يمكن أن يكون $fieldName فارغًا';
  }

  @override
  String get enterCodeTitle => 'أدخل الرمز';

  @override
  String get verificationSent => 'أرسلنا رمز التحقق إلى';

  @override
  String get timer => '00:00';

  @override
  String get verifyButton => 'تحقق';

  @override
  String get didntReceiveCode => 'لم تستلم الرمز؟';

  @override
  String get resend => 'إعادة الإرسال';

  @override
  String get createPasswordTitle => 'أنشئ كلمة المرور';

  @override
  String get securePassword => 'قم بإعداد كلمة مرور آمنة ل';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get enterNewPassword => 'أدخل كلمة المرور';

  @override
  String get confirmNewPassword => 'أكد كلمة المرور';

  @override
  String get passwordStrength => 'قوة كلمة المرور';

  @override
  String get minCharacters => '8 أحرف على الأقل';

  @override
  String get oneUppercase => 'حرف كبير واحد';

  @override
  String get oneLowercase => 'حرف صغير واحد';

  @override
  String get oneNumber => 'رقم واحد';

  @override
  String get passwordsMatch => 'كلمتا المرور متطابقتان';

  @override
  String get passwordStrengthNone => 'عادي';

  @override
  String get passwordStrengthEasy => 'سهل';

  @override
  String get passwordStrengthWeak => 'ضعيف';

  @override
  String get passwordStrengthMedium => 'متوسط';

  @override
  String get passwordStrengthStrong => 'قوي';

  @override
  String get passwordStrengthVeryStrong => 'قوي جدًا';

  @override
  String get refundPolicyTitle => 'سياسة الاسترداد';

  @override
  String get ticketConfirmationTitle => '1. تأكيد التذكرة';

  @override
  String get ticketConfirmationBody =>
      'ستتلقى تأكيد شراء تذكرتك على بريدك الإلكتروني.';

  @override
  String get ticketRefundTitle => '2. استرداد قيمة التذكرة';

  @override
  String get ticketRefundBody => 'جميع المبيعات نهائية وغير قابلة للاسترداد.';

  @override
  String get eventCancellationTitle => '3. إلغاء الفعالية أو تأجيلها';

  @override
  String get eventCancellationBody =>
      'في حال إلغاء الفعالية من قِبل المنظم، سيحصل جميع حاملي التذاكر على استرداد كامل تلقائياً. في حال تأجيل الفعالية، ستظل تذكرتك صالحة للتاريخ الجديد. إذا لم تتمكن من حضور الفعالية في موعدها الجديد، يمكنك طلب استرداد كامل خلال 7 أيام من إعلان التأجيل.';

  @override
  String get refundRequestTitle => '4. كيفية طلب الاسترداد؟';

  @override
  String get refundRequestBody =>
      'لتقديم طلب استرداد، توجّه إلى بواباتنا الإلكترونية أو تواصل مع فريق الدعم على info@fwz.gg مع ذكر رقم طلبك. سيتم معالجة الاسترداد عبر وسيلة الدفع الأصلية.';

  @override
  String get shippingPolicyTitle => 'سياسة الشحن';

  @override
  String get digitalProductsTitle => '1. المنتجات الرقمية';

  @override
  String get digitalProductsBody =>
      'جميع التذاكر والمنتجات الرقمية المباعة عبر FWZ تُسلَّم إلكترونياً. لا يوجد شحن مادي.';

  @override
  String get privacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get whoWeAreTitle => '1. من نحن';

  @override
  String get fwzServicesTitle => '1.1 خدمات FWZ';

  @override
  String get fwzServicesBody =>
      'FWZ منظمة رياضية إلكترونية أُسست لردم الهوة بين العلامات التجارية والجمهور الأصغر سناً والمتمرس تقنياً والمخلص من عشاق الألعاب والرياضات الإلكترونية، وذلك من خلال تجارب غامرة ومؤثرة.\n\nمنتجات FWZ وميزاتها وعروضها متاحة:\n\n1. عبر الإنترنت من خلال الموقع الرسمي لـ FWZ: fwz.gg\n2. من خلال البوابات الإلكترونية وقنوات التواصل الاجتماعي الرسمية.\n\nيُشار إلى هذه مجتمعةً بـ \"ممتلكات FWZ\" أو \"الخدمات\".';

  @override
  String get whosWhoTitle => '1.2 التعريفات';

  @override
  String get whosWhoBody =>
      'عند استخدام سياسة الخصوصية هذه لمصطلح \"المنظمون\"، فإنها تشير إلى FWZ والشركاء التابعين لها.\n\n\"المستهلكون\" هم الأفراد الذين يستخدمون الخدمات للتسجيل في البطولات، أو حضور الفعاليات المباشرة، أو شراء التذاكر، أو مشاهدة البث.\n\nيُشار إلى المنظمين والمستهلكين وأطراف ثالثة تستخدم خدماتنا مجتمعين في هذه السياسة بـ \"المستخدمون\" أو \"أنت\" أو \"الخاص بك\".\n\nFWZ، التي يقع مقرها الرئيسي في القاهرة، مصر، هي المتحكم الأساسي في البيانات المُجمَّعة من خلال البوابات الإلكترونية لـ FWZ.\n\nإذا كانت لديك أسئلة أو استفسارات، يرجى التواصل معنا على: info@fwz.gg';

  @override
  String get privacyStatementTitle => '2. بيان الخصوصية';

  @override
  String get fwzPortalsTitle => '2.1 البوابات الإلكترونية لـ FWZ';

  @override
  String get fwzPortalsBody =>
      'تحدد سياسة الخصوصية هذه ممارساتنا فيما يتعلق بالمعلومات الشخصية (\"البيانات الشخصية\") التي تُعرِّفك أو يمكن استخدامها لتعريفك، والتي نجمعها عند استخدامك لخدماتنا.\n\nعلاوة على ذلك، نجمع بيانات غير شخصية لا يمكن استخدامها لتعريفك. نأخذ خصوصيتك على محمل الجد ونشجعك على قراءة هذه السياسة بعناية.';

  @override
  String get personalDataTitle => '3. البيانات الشخصية التي نجمعها';

  @override
  String get allUsersDataTitle => '3.1 المعلومات المُجمَّعة من جميع المستخدمين';

  @override
  String get allUsersDataBody =>
      '• المعلومات التي تقدمها مباشرةً: الاسم، البريد الإلكتروني، رقم الهاتف، كلمة المرور، الاسم المستعار في الألعاب، الانتماء للفريق، العمر، التفضيلات، ردود الاستطلاعات، أو الاستفسارات.\n• البيانات التلقائية: عنوان IP، نوع المتصفح، تقارير الأعطال، سجل التصفح على مواقعنا، والبيانات المُجمَّعة عبر ملفات تعريف الارتباط أو وحدات البكسل أو تقنيات التتبع الأخرى.';

  @override
  String get consumersDataTitle => '3.2 المعلومات المُجمَّعة من المستهلكين';

  @override
  String get consumersDataBody =>
      'إذا كنت مشاركاً أو حاضراً:\n\n• بيانات التذاكر والتسجيل: نماذج تسجيل الفعاليات، تفاصيل شراء التذاكر، تخصيصات المقاعد، أو تأكيدات الحضور.\n• البيانات المالية: تفاصيل بطاقة الدفع التي تتم معالجتها بأمان عبر مزودين خارجيين.\n• بيانات خاصة بالبطولات: تأكيدات الأهلية، نتائج المباريات، معرّفات اللاعبين.';

  @override
  String get thirdPartyDataTitle => '3.3 المعلومات من أطراف ثالثة';

  @override
  String get thirdPartyDataBody =>
      'قد نجمع بيانات أو نتلقاها من:\n\n• تسجيلات الدخول عبر وسائل التواصل الاجتماعي (فيسبوك، جوجل، آبل، وغيرها).\n• معالجي المدفوعات وشركاء التذاكر.\n• شركاء البطولات وأماكن إقامة الفعاليات.';

  @override
  String get howWeUseTitle => '4. كيف نستخدم بياناتك الشخصية';

  @override
  String get howWeUseBody =>
      'نستخدم بياناتك الشخصية بالطرق التالية:\n\n1. لتقديم الخدمات: معالجة التسجيلات، التحقق من صحة التذاكر، تأكيد أهلية المشاركة في البطولات.\n2. للتواصل معك: إرسال الجداول الزمنية والتحديثات والنتائج ورسائل دعم العملاء.\n3. للعمليات الداخلية: تحسين الأداء، ومنع الاحتيال، وتطبيق شروط الخدمة.\n4. للتسويق (بموافقتك): مشاركة أخبار FWZ والبطولات القادمة والعروض الترويجية ذات الصلة بالرياضات الإلكترونية.\n5. للتواصل مع المنظمين: السماح للمنظمين بالتواصل مع اللاعبين المسجلين أو الحاضرين.\n6. للامتثال: استيفاء الالتزامات القانونية والضريبية والأمنية.';

  @override
  String get howWeShareTitle => '5. كيف نشارك بياناتك الشخصية ونُفصح عنها';

  @override
  String get howWeShareBody =>
      'لا نبيع بياناتك الشخصية. قد نشاركها مع:\n\n• شركاء البطولات والمنظمين: للتحقق من الأهلية، أو تسليم الجوائز، أو إدارة التسجيلات.\n• أماكن الفعاليات ومزودي الأمن: لإدارة الوصول إلى الفعاليات والسلامة.\n• السلطات القانونية: إذا كان ذلك مطلوباً للامتثال للقانون أو اللوائح أو الطلبات المشروعة.';

  @override
  String get privacyLastUpdated => 'آخر تحديث';

  @override
  String get privacyLastUpdatedDate => 'الخميس، 19 فبراير 2026';

  @override
  String get privacySection1Title => '1. تعريف البيانات الشخصية';

  @override
  String get privacySection1Body =>
      '\"البيانات الشخصية\" تعني أي معلومات تحدد هوية فرد بشكل مباشر أو غير مباشر، بما في ذلك على سبيل المثال لا الحصر:\n\n• الاسم القانوني الكامل\n• اسم اللاعب (Gamer Alias)\n• البريد الإلكتروني\n• رقم الهاتف (بما في ذلك واتساب)\n• معرّفات المعاملات المالية\n• عنوان IP ومعرّفات الجهاز\n• سجلات المنافسات والترتيب\n• أي بيانات أخرى قادرة على تحديد هوية الفرد';

  @override
  String get privacySection2Title => '2. البيانات الشخصية التي نجمعها';

  @override
  String get privacySection2Body =>
      'وفقًا لمبدأ تقليل البيانات، تجمع FWZ فقط البيانات الضرورية لتشغيل فعاليات الرياضات الإلكترونية والمنصة.\n\n2.1 بيانات الهوية والحساب\n• الاسم القانوني الكامل\n• اسم اللاعب\n• البريد الإلكتروني\n• رقم واتساب\n• بيانات التحقق من تسجيل الدخول (رمز التحقق OTP)\n\n2.2 بيانات الفعاليات والمنافسات\n• التسجيل في البطولات\n• نتائج المباريات والدرجات والترتيب\n• سجل المشاركة\n• مشتريات التذاكر وسجلات الحضور\n\n2.3 بيانات الدفع\n• مراجع وتأكيدات المعاملات\n*لا تحتفظ FWZ ببيانات بطاقة الدفع الكاملة. تتم معالجة المدفوعات عبر مزودي خدمات دفع آمنين من جهات خارجية.\n\n2.4 البيانات التقنية وبيانات الاستخدام\n• عنوان IP، نوع الجهاز، ونوع المتصفح\n• نظام التشغيل وسجلات الجلسات\n• المنطقة الزمنية وبيانات التفاعل داخل المنصة\n\n2.5 بيانات التواصل\n• الرسائل المرسلة إلى الدعم\n• التواصل المتعلق بالفعاليات\n• تفضيلات الإشعارات';

  @override
  String get privacySection3Title => '3. كيف نجمع بياناتك الشخصية';

  @override
  String get privacySection3Body =>
      'نجمع البيانات الشخصية:\n\n• مباشرة منك (عند التسجيل، شراء التذاكر، أو الدخول في البطولات).\n• تلقائيًا عبر التقنية (ملفات تعريف الارتباط، سجلات الجلسات، تتبع عنوان IP).\n• من مزودي خدمات الدفع (تأكيدات المعاملات).\n• من منظمي الفعاليات، عند الاقتضاء.';

  @override
  String get privacySection4Title => '4. الأساس القانوني للمعالجة';

  @override
  String get privacySection4Body =>
      'نعالج البيانات الشخصية بناءً على:\n\n• تنفيذ عقد (المشاركة في الفعاليات، إصدار التذاكر، توزيع الجوائز).\n• المصالح المشروعة (تحسين المنصة، منع الاحتيال).\n• الالتزامات القانونية (الامتثال الضريبي والتنظيمي).\n• موافقتك (حيث يُطلب ذلك صريحًا).\n\nلن نعالج البيانات الشخصية بما يتجاوز الغرض الذي جُمعت من أجله، إلا إذا كان ذلك مسموحًا به قانونًا.';

  @override
  String get privacySection5Title => '5. لماذا نستخدم بياناتك الشخصية';

  @override
  String get privacySection5Body =>
      'نستخدم البيانات الشخصية لـ:\n\n• إنشاء وإدارة حسابات المستخدمين\n• تشغيل البطولات وأنظمة التسجيل\n• عرض لوحات الصدارة والترتيب\n• معالجة التذاكر والمدفوعات\n• توزيع الجوائز والتحقق من الفائزين\n• منع الاحتيال وإنشاء تحليلات مجهولة الهوية\n• الامتثال للالتزامات القانونية';

  @override
  String get privacySection6Title => '6. سياسة استرداد المبالغ';

  @override
  String get privacySection6Body =>
      'تأجيل الفعالية\n\n• في حال تأجيل الفعالية، ستظل التذكرة (أو التذاكر) صالحة لحضور الموعد الجديد.\n• إذا لم تتمكن من حضور الموعد الجديد، يمكنك طلب استرداد المبلغ خلال مدة تتراوح بين 3 و5 أيام من تاريخ إعلان التأجيل.\n• بعد انتهاء فترة طلب الاسترداد المحددة، لن تكون FWZ ملزمة بإصدار أي استرداد.\n\nإلغاء الفعالية\n\n• في حال إلغاء الفعالية، سيتم استرداد قيمة جميع التذاكر.';

  @override
  String get privacySection7Title =>
      '7. مشاركة البيانات مع الرعاة والجهات الخارجية';

  @override
  String get privacySection7Body =>
      'يجوز لـ FWZ مشاركة تحليلات مجمعة ومجهولة الهوية وتقارير أداء الفعاليات.\n\nلن تتم مشاركة البيانات القابلة لتحديد الهوية مع الرعاة إلا بموافقتك الصريحة، أو إذا كانت ضرورية لتسليم الجوائز، أو مطلوبة قانونًا.\n\nنشارك البيانات مع:\n• مزودي خدمات الدفع\n• مزودي الاستضافة السحابية وخدمات تكنولوجيا المعلومات\n• مزودي خدمات الإشعارات\n• منظمي الفعاليات\n\nيلتزم جميع الأطراف الثالثة تعاقديًا بتطبيق ضمانات أمان. لا تبيع FWZ البيانات الشخصية.';

  @override
  String get privacySection8Title => '8. الإفشاء للسلطات';

  @override
  String get privacySection8Body =>
      'يجوز لنا الإفشاء عن البيانات الشخصية دون موافقة عند الاقتضاء القانوني، بما في ذلك:\n\n• الأوامر القضائية أو طلبات جهات تطبيق القانون\n• الامتثال التنظيمي\n• حماية الحياة أو الصحة أو الأمن القومي\n\nيتم أي إفشاء بشكل صارم وفقًا للقانون المصري.';

  @override
  String get privacySection9Title => '9. الاحتفاظ بالبيانات';

  @override
  String get privacySection9Body =>
      'نحتفظ بالبيانات الشخصية طالما بقي الحساب نشطًا، أو لأغراض:\n\n• الامتثال القانوني أو الضريبي أو التنظيمي\n• منع الاحتيال وأغراض التدقيق\n• حل نزاعات الجوائز\n\nيتم حذف البيانات عندما لا تكون ضرورية بعد الآن، إلا إذا كانت مرتبطة بمطالبة قانونية جارية.';

  @override
  String get privacySection10Title => '10. تدابير أمان البيانات';

  @override
  String get privacySection10Body =>
      'تطبق FWZ ضمانات، تشمل:\n\n• مصادقة مشفرة وسجلات تدقيق\n• ضوابط وصول قائمة على الأدوار\n• استضافة آمنة وقيود داخلية على البيانات\n• تدريب الموظفين على السرية\n\nمع اتخاذنا تدابير معقولة، لا يمكن لأي نظام ضمان أمان مطلق.';

  @override
  String get privacySection11Title => '11. المشاركة في الفعاليات العامة';

  @override
  String get privacySection11Body =>
      'بدخولك البطولات أو التفعيلات، فإنك تقر وتوافق على أن ما يلي قد يُعرض علنًا داخل المنصة وبيئات الفعاليات:\n\n• اسم اللاعب الخاص بك\n• الترتيب والدرجات\n• الإنجازات';

  @override
  String get privacySection12Title => '12. حقوقك';

  @override
  String get privacySection12Body =>
      'وفقًا للوائح حماية البيانات المصرية المعمول بها، قد يكون لك الحق في:\n\n• الحق في العلم: لفهم كيفية ولماذا تتم معالجة بياناتك الشخصية.\n• الحق في الوصول: لطلب الوصول إلى بياناتك الشخصية والحصول على نسخة منها.\n• الحق في التصحيح: لطلب تصحيح بيانات شخصية غير دقيقة أو ناقصة.\n• الحق في الحذف: لطلب حذف بياناتك الشخصية في حالات معينة.\n• الحق في سحب الموافقة: عندما تكون المعالجة قائمة فقط على الموافقة، يمكنك سحب موافقتك في أي وقت.\n\nيمكن تقديم الطلبات إلى: info@fwz.gg\n\nقد نطلب التحقق من الهوية قبل تنفيذ الطلبات.';

  @override
  String get privacySection13Title => '13. ملفات تعريف الارتباط وتقنيات التتبع';

  @override
  String get privacySection13Body =>
      'تستخدم FWZ ملفات تعريف الارتباط والتقنيات المماثلة لـ:\n\n• الحفاظ على جلسات آمنة\n• تحسين أداء المنصة\n• تحليل أنماط الاستخدام\n\nيمكنك تعطيل ملفات تعريف الارتباط من إعدادات متصفحك، لكن بعض ميزات المنصة قد لا تعمل بشكل صحيح.';

  @override
  String get privacySection14Title => '14. روابط الجهات الخارجية';

  @override
  String get privacySection14Body =>
      'قد تتضمن المنصة روابط لمواقع تابعة لجهات خارجية (مثل منصات البث المباشر).\n\nلا تتحمل FWZ مسؤولية ممارسات الخصوصية لهذه المواقع الخارجية.\n\nيجب على المستخدمين مراجعة سياسات الخصوصية الخاصة بالجهات الخارجية بشكل مستقل.';

  @override
  String get privacySection15Title => '15. تحديثات سياسة الخصوصية هذه';

  @override
  String get privacySection15Body =>
      'نحتفظ بالحق في تحديث سياسة الخصوصية هذه في أي وقت لتعكس التغييرات في:\n\n• القانون\n• المتطلبات التنظيمية\n• وظائف المنصة\n• العمليات التجارية\n\nتصبح التحديثات سارية فور نشرها. يُعد استمرارك في استخدام المنصة موافقة عليها.';

  @override
  String get privacySection16Title => '16. معلومات التواصل';

  @override
  String get privacySection16Body =>
      'للاستفسارات المتعلقة بالخصوصية، يرجى التواصل معنا عبر:\n\ninfo@fwz.gg';

  @override
  String get helpCenter => 'مركز المساعدة';

  @override
  String get searchHelpHint => 'ابحث عن مساعدة...';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get liveChat => 'الدردشة المباشرة';

  @override
  String get chatWithSupport => 'تحدث مع فريق الدعم';

  @override
  String get emailSupport => 'الدعم عبر البريد';

  @override
  String get emailSupportDesc => 'أرسل لنا استفساراتك عبر البريد الإلكتروني';

  @override
  String get callSupport => 'الدعم عبر الهاتف';

  @override
  String get callSupportDesc => 'تحدث مباشرة مع فريقنا';

  @override
  String get faqTitle => 'الأسئلة الشائعة';

  @override
  String get faqCreateAccountQ => 'كيف يمكنني إنشاء حساب؟';

  @override
  String get faqCreateAccountA =>
      'اضغط على زر التسجيل وأدخل بياناتك. ستحتاج إلى التحقق من بريدك الإلكتروني أو رقم هاتفك.';

  @override
  String get faqVerifyAccountQ => 'كيف يمكنني توثيق حسابي؟';

  @override
  String get faqVerifyAccountA =>
      'بعد التسجيل، أدخل رمز التحقق المرسل إلى بريدك الإلكتروني أو هاتفك.';

  @override
  String get termsTitle => 'الشروط والأحكام';

  @override
  String get termsLastUpdated => 'آخر تحديث';

  @override
  String get termsLastUpdatedDate => 'الخميس، 19 فبراير 2026';

  @override
  String get termsSection1Title => '1. غرض المنصة';

  @override
  String get termsSection1Body =>
      'تشكل شروط الاستخدام هذه (\"الاتفاقية\") اتفاقًا قانونيًا ملزمًا بينك (\"المستخدم\") وبين FWZ (\"نحن\") وتنظم وصولك واستخدامك لتطبيق FWZ والموقع ولوحات الإدارة والخدمات المرتبطة بها (\"المنصة\").\n\nباستخدامك للمنصة فإنك تقر بأنك قرأت وفهمت ووافقت على الالتزام بهذه الاتفاقية. إذا لم توافق، يجب عليك عدم استخدام المنصة.\n\nFWZ هي منصة موحدة لإدارة عمليات الرياضات الإلكترونية والفعاليات وتتيح:\n\n• تسجيل المستخدمين والمصادقة\n• المشاركة في البطولات والفعاليات\n• عرض النتائج ولوحات الصدارة\n• إدارة التذاكر والمدفوعات\n• بطولات الجوائز المالية\n• إدارة الطوابير والتفعيلات\n• تحليلات وإدارة الفعاليات\n\nFWZ ليست:\n• لعبة مستقلة\n• منصة بث مباشر\n• أداة تسويق فقط\n\nFWZ منصة تشغيلية مصممة لإدارة فعاليات حقيقية على نطاق واسع.';

  @override
  String get termsSection2Title => '2. الاستخدام القانوني للمنصة';

  @override
  String get termsSection2Body =>
      'توافق على استخدام FWZ لأغراض قانونية فقط ووفقًا لقوانين جمهورية مصر العربية واللوائح المعمول بها.\n\nوتتعهد بعدم:\n\n• انتهاك أي قانون محلي أو دولي\n• انتحال صفة FWZ أو أحد موظفيها أو مستخدم آخر\n• استخدام حسابات متعددة للتلاعب بالبطولات\n• الغش أو التواطؤ أو التلاعب بالنتائج\n• إدخال فيروسات أو برمجيات خبيثة أو أدوات آلية\n• محاولة تجاوز أنظمة الأمان\n• استخراج البيانات أو جمعها بشكل آلي\n• تعطيل أداء المنصة\n• إرسال رسائل مزعجة أو إعلانات غير مصرح بها\n• إجراء هندسة عكسية أو نسخ أنظمة المنصة\n\nتحتفظ FWZ بالحق المطلق في تحديد المخالفات.';

  @override
  String get termsSection3Title => '3. تسجيل الحساب والتحقق من الهوية';

  @override
  String get termsSection3Body =>
      'يجب تقديم اسم قانوني صحيح ومعلومات اتصال دقيقة والحفاظ على سرية بيانات الحساب.\n\nقد تطلب FWZ التحقق من الهوية في بطولات الجوائز المالية بما في ذلك بطاقة هوية رسمية.\n\nقد يؤدي عدم الامتثال إلى:\n\n• إيقاف الحساب\n• الاستبعاد من البطولة\n• مصادرة الجوائز';

  @override
  String get termsSection4Title => '4. البطولات والجوائز';

  @override
  String get termsSection4Body =>
      'قد تنظم FWZ بطولات تعتمد على المهارة وتتضمن جوائز مالية.\n\nجميع المنافسات تعتمد على المهارة فقط.\n\nتخضع الجوائز إلى:\n\n• الالتزام بقواعد البطولة\n• التحقق من الهوية\n• فحص مكافحة الاحتيال\n• الالتزام بالضرائب إن وجدت\n\nيجوز لـ FWZ تأخير أو حجب الجوائز أثناء التحقيقات أو إلغاء البطولات عند وجود مشاكل تقنية أو تتعلق بالنزاهة.\n\nالقرارات الإدارية نهائية.';

  @override
  String get termsSection5Title => '5. التذاكر والمدفوعات';

  @override
  String get termsSection5Body =>
      'تدعم FWZ التذاكر المجانية والمدفوعة.\n\nتتم معالجة المدفوعات عبر مزودي خدمات دفع آمنين.\n\nلا تتحمل FWZ مسؤولية:\n\n• أعطال بوابات الدفع\n• الأخطاء البنكية\n• إساءة استخدام الاسترجاع البنكي\n\nجميع عمليات الشراء نهائية. التذاكر غير قابلة للاسترداد أو التحويل، ولا يجوز إعادة بيعها أو استخدامها من قبل أي حساب سوى حساب المشتري الأصلي.';

  @override
  String get termsSection6Title => '6. لوحات الصدارة والعرض العام';

  @override
  String get termsSection6Body =>
      'بمشاركتك في الفعاليات، فإنك توافق على إمكانية عرض ما يلي بشكل عام:\n\n• اسم اللاعب\n• النتائج\n• الترتيب\n• الإنجازات\n\nلا تتحمل FWZ مسؤولية مشاركة هذه البيانات من قبل أطراف ثالثة.';

  @override
  String get termsSection7Title => '7. الملكية الفكرية';

  @override
  String get termsSection7Body =>
      'جميع أنظمة المنصة بما في ذلك البنية البرمجية وخوارزميات التسجيل وهياكل البطولات والعلامات التجارية ولوحات التحليل هي ملك حصري لـ FWZ أو المرخصين لها.\n\nيُحظر النسخ أو الاستخدام التجاري دون تصريح.';

  @override
  String get termsSection8Title => '8. الرعاة والمحتوى الإعلاني';

  @override
  String get termsSection8Body =>
      'قد تتضمن الفعاليات رعاة وإعلانات.\n\nيجوز لـ FWZ مشاركة بيانات تحليلية مجمعة وغير قابلة لتحديد الهوية.\n\nلن يتم مشاركة البيانات الشخصية دون موافقة صريحة إلا إذا تطلب القانون ذلك.\n\nلا تتحمل FWZ مسؤولية دقة محتوى الرعاة.';

  @override
  String get termsSection9Title => '9. إخلاء المسؤولية';

  @override
  String get termsSection9Body =>
      'يتم تقديم المنصة \"كما هي\" و\"حسب التوفر\" دون أي ضمانات صريحة أو ضمنية، بما في ذلك الاستمرارية أو خلو الخدمة من الأخطاء.\n\nاستخدامك للمنصة على مسؤوليتك الخاصة.';

  @override
  String get termsSection10Title => '10. تحديد المسؤولية';

  @override
  String get termsSection10Body =>
      'إلى أقصى حد يسمح به القانون المصري، لا تتحمل FWZ أو الشركات التابعة لها مسؤولية:\n\n• الأضرار غير المباشرة\n• فقدان الأرباح\n• فقدان البيانات\n• إلغاء الفعاليات\n• نزاعات الجوائز الناتجة عن أطراف ثالثة\n• الأعطال التقنية\n• أعطال أجهزة المستخدم';

  @override
  String get termsSection11Title => '11. التعويض';

  @override
  String get termsSection11Body =>
      'توافق على تعويض FWZ وموظفيها وشركائها عن أي مطالبات تنشأ عن:\n\n• إساءة استخدام المنصة\n• مخالفة هذه الشروط\n• الاحتيال أو الغش\n• انتهاك حقوق الملكية الفكرية';

  @override
  String get termsSection12Title => '12. الإنهاء والإيقاف';

  @override
  String get termsSection12Body =>
      'يجوز لـ FWZ إيقاف أو إنهاء الوصول دون إشعار مسبق في حال:\n\n• مخالفة هذه الشروط\n• الاشتباه في الاحتيال\n• وجود مخاطر أمنية\n• طلب قانوني\n\nقرار FWZ نهائي.';

  @override
  String get termsSection13Title => '13. التعديلات على الشروط';

  @override
  String get termsSection13Body =>
      'يجوز لـ FWZ تحديث هذه الشروط في أي وقت ويصبح التحديث ساريًا عند نشره.\n\nيُعد استمرارك في استخدام المنصة موافقة على الشروط المعدلة.';

  @override
  String get termsSection14Title => '14. القانون والاختصاص القضائي';

  @override
  String get termsSection14Body =>
      'تخضع هذه الاتفاقية وتفسر وفقًا لقوانين جمهورية مصر العربية.\n\nتختص المحاكم المصرية حصريًا بالفصل في أي نزاع.';

  @override
  String get termsSection15Title => '15. معلومات التواصل';

  @override
  String get termsSection15Body =>
      'للاستفسارات المتعلقة بهذه الشروط، يرجى التواصل عبر info@fwz.gg.';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profileSectionAccount => 'الحساب';

  @override
  String get profileSectionPreferences => 'التفضيلات';

  @override
  String get profileSectionSupport => 'الدعم';

  @override
  String get profilePersonalInfo => 'المعلومات الشخصية';

  @override
  String get profileCompleted => 'مكتمل';

  @override
  String get profileChangePassword => 'تغيير كلمة المرور';

  @override
  String get profileChangeEmailOrPhone => 'تغيير الأيميل / رقم الموبايل';

  @override
  String get profileNotifications => 'الإشعارات';

  @override
  String get profileTickets => 'التذاكر';

  @override
  String get profileOrders => 'طلباتي';

  @override
  String get orderDetails => 'تفاصيل الطلب';

  @override
  String get profileYourRank => 'ترتيبك';

  @override
  String get profileAppUpdates => 'تحديثات التطبيق';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get profileDarkMode => 'الوضع المظلم';

  @override
  String get profileDevices => 'الأجهزة';

  @override
  String get profileHelp => 'المساعدة والأسئلة الشائعة';

  @override
  String get profilePrivacy => 'الخصوصية';

  @override
  String get profileTerms => 'الشروط والأحكام';

  @override
  String get profileContactUs => 'تواصل معنا';

  @override
  String get profileSignOut => 'تسجيل الخروج';

  @override
  String get profileSignOutConfirm => 'هل أنت متأكد من تسجيل الخروج؟';

  @override
  String get profileSignOutCancel => 'إلغاء';

  @override
  String get contactUsTitle => 'تواصل معنا';

  @override
  String get contactUsSubtitle => 'يسعدنا سماع رأيك';

  @override
  String get contactUsEmail => 'info@fwz.gg';

  @override
  String get langEnglish => 'English';

  @override
  String get langArabic => 'عربي';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navQueue => 'الدور';

  @override
  String get navPrizes => 'الجوائز';

  @override
  String get navProfile => 'الحساب';

  @override
  String get navMore => 'المزيد';

  @override
  String get welcomeGreeting => 'مرحباً،';

  @override
  String get globalRank => 'الترتيب';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get yourQrCode => 'رمز QR الخاص بك';

  @override
  String get close => 'إغلاق';

  @override
  String get otpVerifyEmailTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String get otpVerifyPhoneTitle => 'تحقق من رقم هاتفك';

  @override
  String get otpSubtitleEmail => 'لقد أرسلنا رمز التحقق إلى بريدك الإلكتروني';

  @override
  String get otpSubtitlePhone => 'لقد أرسلنا رمز التحقق إلى هاتفك';

  @override
  String get username_exists => 'اسم المستخدم هذا مستخدم بالفعل';

  @override
  String get email_exists => 'يوجد حساب بالفعل بهذا البريد الإلكتروني';

  @override
  String get phone_exists => 'رقم الهاتف مسجل بالفعل';

  @override
  String get invalid_credentials => 'اسم المستخدم أو كلمة المرور غير صحيحة.';

  @override
  String get login_locked => 'تم قفل الحساب مؤقتًا. حاول لاحقًا.';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get resetPasswordDescription =>
      'أدخل بريدك الإلكتروني وسنرسل لك رمز التحقق';

  @override
  String get mobileNo => 'رقم الهاتف';

  @override
  String get enterYourEmail => 'أدخل بريدك الإلكتروني';

  @override
  String get enterYourMobileNumber => 'أدخل رقم الهاتف';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get rememberYourPassword => 'تتذكر كلمة المرور؟';

  @override
  String get backToLogin => 'العودة لتسجيل الدخول';

  @override
  String get resetAccountNotFound =>
      'لا يوجد حساب مرتبط بهذا البريد الإلكتروني أو رقم الهاتف.';

  @override
  String get resetYourPass => 'أعادة ظبط كلمة المرور';

  @override
  String get changePasswordTitle => 'تغيير كلمة المرور';

  @override
  String get changePasswordSubtitle =>
      'قم بتحديث كلمة المرور للحفاظ على أمان حسابك.';

  @override
  String get changePasswordCurrent => 'كلمة المرور الحالية';

  @override
  String get changePasswordEnterCurrent => 'أدخل كلمة المرور الحالية';

  @override
  String get changePasswordButton => 'تغيير كلمة المرور';

  @override
  String get changePasswordErrorInvalidCurrent =>
      'كلمة المرور الحالية غير صحيحة.';

  @override
  String get changePasswordErrorSamePassword =>
      'يجب أن تكون كلمة المرور الجديدة مختلفة عن الحالية.';

  @override
  String get changePasswordSuccessTitle => 'تم تغيير كلمة المرور بنجاح';

  @override
  String get changePasswordSuccessSubtitle =>
      'تم تغيير كلمة المرور بنجاح. يرجى المتابعة لتسجيل الدخول.';

  @override
  String get changePasswordGoToSignIn => 'الذهاب لتسجيل الدخول';

  @override
  String get devicesSecurityTitle => 'الأجهزة والأمان';

  @override
  String get devicesSecurityDesc =>
      'جلساتك مشفرة ومحمية. كل جلسة مرتبطة بجهازك وعنوان IP الخاص بك لتعزيز الأمان.';

  @override
  String get devicesActiveNow => 'نشط الآن';

  @override
  String get devicesMinutesAgo => 'دقيقة مضت';

  @override
  String get devicesHoursAgo => 'ساعة مضت';

  @override
  String get devicesDaysAgo => 'يوم مضى';

  @override
  String get devicesTitle => 'أجهزتك';

  @override
  String get devicesSubtitle => 'الجلسات المسجلة حالياً في حسابك.';

  @override
  String get devicesLoadError => 'فشل تحميل الأجهزة.';

  @override
  String get devicesRetry => 'إعادة المحاولة';

  @override
  String get devicesRevokeAll => 'تسجيل الخروج من الجميع';

  @override
  String get devicesRevokeAllConfirm =>
      'هل أنت متأكد أنك تريد تسجيل الخروج من جميع الجلسات؟';

  @override
  String get devicesCancel => 'إلغاء';

  @override
  String get editPersonalInfoTitle => 'تعديل المعلومات الشخصية';

  @override
  String get personalInfoTitle => 'المعلومات الشخصية';

  @override
  String get personalInfoUsername => 'اسم المستخدم';

  @override
  String get personalInfoNickname => 'الاسم المعروض';

  @override
  String get personalInfoEmail => 'البريد الإلكتروني';

  @override
  String get personalInfoPhone => 'رقم الهاتف';

  @override
  String get personalInfoFirstName => 'الاسم الأول';

  @override
  String get personalInfoLastName => 'اسم العائلة';

  @override
  String get personalInfoGender => 'النوع';

  @override
  String get personalInfoDateOfBirth => 'تاريخ الميلاد';

  @override
  String get personalInfoAddress => 'العنوان';

  @override
  String get personalInfoCountry => 'الدولة/المنطقة';

  @override
  String get personalInfoLocation => 'العنوان';

  @override
  String get personalInfoCity => 'المدينة';

  @override
  String get birthdayDay => 'اليوم';

  @override
  String get birthdayMonth => 'الشهر';

  @override
  String get birthdayYear => 'السنة';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get genderOther => 'أفضّل عدم الإفصاح';

  @override
  String get save => 'حفظ';

  @override
  String get selectCountry => 'اختر الدولة/المنطقة';

  @override
  String get searchCountryRegion => 'بحث عن الدولة/المنطقة';

  @override
  String get selectCity => 'اختر المدينة';

  @override
  String get selectCountryFirst => 'اختر الدولة أولاً';

  @override
  String nowSelectCity(Object country) {
    return 'اختر مدينة من $country';
  }

  @override
  String get noCityAvailable =>
      'لا توجد مدينه لهذه الدولة — يمكنك الحفظ مباشرة';

  @override
  String get failedToSave => 'فشل الحفظ. يرجى المحاولة مرة أخرى.';

  @override
  String get contactUsSendEmail => 'إرسال بريد إلكتروني';

  @override
  String get contactUsSendEmailDesc => 'أرسل بريدًا إلكترونيًا لفريق الدعم';

  @override
  String get contactUsMobileNo => 'رقم الهاتف';

  @override
  String get contactUsMobileNoDesc => 'اتصل بنا على 0100 0000 000';

  @override
  String get contactUsDiscord => 'دردشة ديسكورد';

  @override
  String get contactUsDiscordDesc => 'تحدث مع فريق الدعم';

  @override
  String get changeEmail => 'تغيير البريد الإلكتروني';

  @override
  String get changeMobileNo => 'تغيير رقم الهاتف';

  @override
  String get reauthTitle => 'تأكيد هويتك';

  @override
  String get reauthSubtitle => 'لحمايتك، أدخل كلمة المرور للمتابعة.';

  @override
  String get resendLimitMessage =>
      'تم الوصول للحد الأقصى لإعادة الإرسال. حاول مرة أخرى خلال ساعة.';

  @override
  String get sendVerificationCode => 'إرسال رمز التحقق';

  @override
  String get currentEmail => 'البريد الإلكتروني الحالي';

  @override
  String get currentMobileNo => 'رقم الهاتف الحالي';

  @override
  String get verified => 'موثق';

  @override
  String get changeContactBanner =>
      'قم بتحديث بريدك الإلكتروني أو رقم هاتفك. التغييرات تتطلب التحقق عبر OTP.';

  @override
  String get errorSignupExpired => 'انتهت جلسة التسجيل. يرجى البدء من جديد.';

  @override
  String get errorTransactionalTokenInvalid =>
      'انتهت جلسة التحقق. يرجى التسجيل مجدداً.';

  @override
  String get errorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorAccountNotFound =>
      'لا يوجد حساب مرتبط بهذا البريد الإلكتروني أو رقم الهاتف.';

  @override
  String get errorResourceNotFound => 'العنصر غير موجود.';

  @override
  String get errorTokenInvalid => 'انتهت الجلسة. يرجى تسجيل الدخول مجدداً.';

  @override
  String get errorOtpInvalid => 'رمز التحقق غير صحيح. يرجى المحاولة مجدداً.';

  @override
  String errorLoginLockedWithTime(Object seconds) {
    return 'محاولات كثيرة. حاول مرة أخرى بعد $seconds ثانية.';
  }

  @override
  String get errorLoginLocked =>
      'تم تجاوز عدد المحاولات. يرجى المحاولة لاحقاً.';

  @override
  String get errorAccountLocked => 'تم إيقاف الحساب. يرجى التواصل مع الدعم.';

  @override
  String get errorValidation => 'بيانات غير صالحة. يرجى مراجعة المدخلات.';

  @override
  String get errorPasswordRequirements =>
      'يجب أن تحتوي كلمة المرور على 8 أحرف على الأقل وحرف كبير وحرف صغير ورقم.';

  @override
  String get errorEmailAlreadyExists =>
      'يوجد حساب بالفعل بهذا البريد الإلكتروني.';

  @override
  String get errorPhoneAlreadyExists => 'يوجد حساب بالفعل بهذا الرقم.';

  @override
  String get errorResourceAlreadyExists => 'العنصر موجود بالفعل.';

  @override
  String get errorPasswordUnchanged =>
      'يجب أن تكون كلمة المرور الجديدة مختلفة عن الحالية.';

  @override
  String get errorSameEmail => 'هذا هو بريدك الإلكتروني الحالي بالفعل.';

  @override
  String get errorSamePhone => 'هذا هو رقم هاتفك الحالي بالفعل.';

  @override
  String get errorIncorrectPassword =>
      'كلمة المرور غير صحيحة. يرجى المحاولة مجدداً.';

  @override
  String get errorGeneral => 'إذا استمرت المشكلة، يرجى الاتصال بالدعم الفني.';

  @override
  String get errorRateOtpLimitExceeded =>
      'طلبات كثيرة جداً. حاول مرة أخرى لاحقاً.';

  @override
  String errorRateOtpLimitExceededWithTime(Object seconds) {
    return 'طلبات كثيرة جداً. حاول مرة أخرى بعد $seconds ثانية.';
  }

  @override
  String get qrSheetTitle => 'مسح رمز QR';

  @override
  String get qrSheetPoints => 'النقاط';

  @override
  String get qrSheetGlobalRank => 'الترتيب';

  @override
  String get qrSheetGetTicketNow => 'احجز تذكرتك';

  @override
  String get qrSheetScanQuest => 'مسح المهمة';

  @override
  String get noInternetTitle => 'لا يوجد اتصال بالإنترنت';

  @override
  String get noInternetSubtitle =>
      'يبدو أنك غير متصل بالإنترنت. تحقق من شبكة Wi-Fi أو بيانات الهاتف وحاول مجددًا.';

  @override
  String get noInternetRetry => 'حاول مجددًا';

  @override
  String get noInternetSwitchAnimation => 'تبديل الحركة';

  @override
  String get serverDownTitle => 'الخادم غير متاح';

  @override
  String get serverDownSubtitle =>
      'خوادمنا معطلة مؤقتاً. يرجى المحاولة مرة أخرى بعد قليل.';

  @override
  String get serverDownRetry => 'حاول مجددًا';

  @override
  String get homeEventTag => 'الحدث الرئيسي';

  @override
  String get homeEventTitle => 'المسرح الكبير ينتظرك';

  @override
  String get homeEventSubtitle =>
      'شاهد النهائيات العالمية مباشرةً من ستوكهولم.';

  @override
  String get homeEventCta => 'اشتري\nالتذاكر';

  @override
  String get homeActionMap => 'الخريطة';

  @override
  String get venueMapTitle => 'خريطة الموقع';

  @override
  String get liveEventBadge => 'مباشر';

  @override
  String get homeActionAgenda => 'الجدول';

  @override
  String get homeActionShop => 'المتجر';

  @override
  String get homeActivationTitle => 'اكتشاف التفعيلات';

  @override
  String get homeActivationDesc =>
      'اختبر مهاراتك في تحدي Valorant وفُز بجوائز...';

  @override
  String get homeSeeAll => 'عرض الكل';

  @override
  String get homeActiveQuest => 'المهمة الحالية';

  @override
  String get homeQuestTitle => 'الكنز';

  @override
  String get homeQuestProgress => 'التقدم';

  @override
  String get homeQuestProgressLabel => 'المهام التي تم اكتشافها';

  @override
  String get homeQuestDescription =>
      'أكمل المهمة التالية عند الكشك Booth B لفتح جائزة سرية!';

  @override
  String get homeQuestHighlight => 'Booth B';

  @override
  String get homeOpenMapQuests => 'افتح المهام';

  @override
  String get homeLeaderboardTitle => 'المتصدرون عالمياً';

  @override
  String get leaderboardTitle => 'المتصدرون';

  @override
  String get homeLeaderboardUpdated => 'تحديث منذ دقيقتين';

  @override
  String get homeSponsorsTitle => 'الرعاة';

  @override
  String get deleteAccountTitle => 'حذف الحساب';

  @override
  String get deleteAccountConfirm =>
      'سيتم تقديم طلب حذف حسابك. سيتم حذف حسابك وجميع بياناتك بشكل نهائي بعد 30 يومًا. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get deleteAccountButton => 'حذف الحساب';

  @override
  String get deleteAccountCancel => 'إلغاء';

  @override
  String get ticketsHeroSubtitle =>
      'تصفح فئات التذاكر واختر يومك.\nتذكرة واحدة فقط في اليوم — يمكنك المزج بين الفئات.';

  @override
  String get ticketsChooseTitle => 'اختر تذكرتك';

  @override
  String get ticketsChooseSubtitle =>
      'اختر تذكرة واحدة يومياً — يمكنك المزج بين الفئات.';

  @override
  String get ticketsTabAll => 'الكل';

  @override
  String get ticketsTabGold => 'ذهبي';

  @override
  String get ticketsTabPlatinum => 'بلاتيني';

  @override
  String get ticketsTabPremium => 'بريميوم';

  @override
  String get ticketsTabVip => 'VIP';

  @override
  String get ticketsIncluded => 'مشمولة';

  @override
  String get ticketsSoldOut => 'نفذت التذاكر';

  @override
  String get ticketsInactive => 'غير متاح';

  @override
  String get ticketsAddItem => 'إضافة عنصر';

  @override
  String get ticketsEarlyBird => 'عرض مبكر';

  @override
  String get ticketsViewDetails => 'التفاصيل';

  @override
  String get ticketsAddToCart => 'أضف للسلة';

  @override
  String get ticketsAddedToCart => 'تمت الإضافة ✓';

  @override
  String get ticketsSwap => 'تبديل';

  @override
  String get ticketsOwned => 'تم الشراء';

  @override
  String get ticketsUpgrade => 'رفع الفئة';

  @override
  String ticketsDayBookedTier(String tier) {
    return 'اليوم محجوز · $tier في السلة';
  }

  @override
  String get ticketsDetailSponsors => 'الرعاة';

  @override
  String get ticketsDetailPerks => 'ما يشمله';

  @override
  String get ticketsDetailAgenda => 'جدول اليوم';

  @override
  String get ticketsDetailFeatures => 'المميزات';

  @override
  String ticketsDetailSaveWith(String amount, String banner) {
    return 'وفّر $amount مع $banner';
  }

  @override
  String get ticketsDetailStart => 'يبدأ:';

  @override
  String ticketsViewCart(int count) {
    return '$count في السلة';
  }

  @override
  String get ticketsEmptyTitle => 'لا توجد تذاكر بعد';

  @override
  String get ticketsEmptyBody => 'تظهر التذاكر هنا فور فتح باب البيع.';

  @override
  String get ticketsEmptyFiltered => 'لا توجد تذاكر تطابق الفلاتر';

  @override
  String get ticketsEmptyFilteredBody =>
      'لا شيء يطابق الفلاتر. جرّب يوماً آخر أو امسح الفلاتر لعرض كل الفئات.';

  @override
  String get ticketsClearFilters => 'مسح الفلاتر';

  @override
  String get cartTitle => 'السلة';

  @override
  String get cartEmptyLabel => 'لا توجد عناصر بعد';

  @override
  String cartItemsLabel(int count) {
    return '$count تذاكر';
  }

  @override
  String get cartRedemptionCodeLabel => 'كود الاسترداد';

  @override
  String get cartRedemptionHint => 'أدخل كود الخصم';

  @override
  String get cartRedeemButton => 'استرداد';

  @override
  String get cartRedemptionDisclaimer =>
      'كود واحد لكل تذكرة - لا يمكن دمجه مع خصومات أخرى';

  @override
  String get cartOrderSummaryTitle => 'ملخص الطلب';

  @override
  String cartSubtotalLabel(int count) {
    return 'المجموع ($count تذاكر)';
  }

  @override
  String get cartTotalAmount => 'المبلغ الإجمالي';

  @override
  String get cartDiscountLabel => 'خصم تراكمي';

  @override
  String get cartDiscountProgressLabel => 'تقدم الخصم';

  @override
  String get cartTicketDiscountLabel => 'خصم التذاكر';

  @override
  String get cartProceedToCheckout => 'المتابعة للدفع';

  @override
  String get cartContinueShopping => 'مواصلة التسوق';

  @override
  String get cartPayWithValuLabel => 'ادفع بـ';

  @override
  String get cartPayWithValuCardLabel => 'بطاقة مسبقة الدفع';

  @override
  String get cartPayWithValuMoneyback =>
      'استرداد نقدي 20% عند الدفع ببطاقة فالو مسبقة الدفع';

  @override
  String cartDiscountBadge(String percent) {
    return 'خصم $percent%';
  }

  @override
  String cartDiscountProgressUnlockMore(String percent) {
    return 'أضف تذكرة واحدة أخرى ← افتح $percent%';
  }

  @override
  String get cartDiscountProgressMaxUnlocked => 'تم فتح أقصى خصم!';

  @override
  String get accountRestoredTitle => 'تم استعادة الحساب بنجاح';

  @override
  String get accountRestoredDescription =>
      'مرحباً بك في مجتمعنا للرياضات الإلكترونية! تم استعادة حسابك بنجاح.';

  @override
  String get accountRestoredButton => 'ابدأ الآن';

  @override
  String get paymentSecurePayment => 'دفع آمن';

  @override
  String get paymentPreparingCheckout => 'جاري تجهيز الدفع...';

  @override
  String get paymentPreparingCheckoutSub =>
      'جاري إنشاء جلسة آمنة. يستغرق هذا لحظة.';

  @override
  String get paymentOpeningCheckout => 'فتح الدفع الآمن';

  @override
  String get paymentOpeningCheckoutSub => 'سيتم توجيهك إلى شاشة الدفع الآن.';

  @override
  String get paymentBackToCart => 'العودة للسلة';

  @override
  String get paymentSessionError => 'تعذّر بدء جلسة الدفع';

  @override
  String get paymentSuccessTitle => 'تم الدفع بنجاح';

  @override
  String get paymentSuccessSubtitle => 'تم تأكيد تذكرتك';

  @override
  String get paymentFailTitle => 'فشل الدفع';

  @override
  String get paymentFailSubtitle =>
      'تعذّر معالجة دفعتك.\nلم يتم إنشاء أي إيصال.';

  @override
  String get paymentFailError => 'تعذّر إنشاء الإيصال،\nلم يتم خصم أي مبلغ.';

  @override
  String get paymentFailErrorTitle => 'تعذّر إنشاء الإيصال،';

  @override
  String get paymentFailErrorSubtitle => 'لم يتم خصم أي مبلغ.';

  @override
  String get paymentPaidUnconfirmedTitle =>
      'تمت عملية الدفع بنجاح، لكن لم يتم تأكيد طلبك تلقائيًا';

  @override
  String get paymentPaidUnconfirmedSubtitleLine1 => 'من فضلك لا تدفع مرة أخرى';

  @override
  String get paymentPaidUnconfirmedSubtitleLine2 =>
      'تواصل مع فريق الدعم لإتمام طلبك';

  @override
  String get paymentPaidUnconfirmedButton => 'الذهاب إلى مركز المساعدة';

  @override
  String get paymentTransactionReceipt => 'إيصال المعاملة';

  @override
  String get paymentEventName => 'اسم الحدث:';

  @override
  String get paymentTicketType => 'نوع التذكرة:';

  @override
  String get paymentTicketTitle => 'عنوان التذكرة:';

  @override
  String get paymentEventDay => 'يوم الحدث:';

  @override
  String get paymentTransactionDate => 'تاريخ المعاملة:';

  @override
  String get paymentStatus => 'حالة الدفع:';

  @override
  String get paymentTotalAmount => 'المبلغ الإجمالي';

  @override
  String get paymentViewMyTickets => 'عرض تذاكري';

  @override
  String get paymentTryAgain => 'حاول مجدداً';

  @override
  String get paymentBackToTickets => 'العودة للتذاكر';

  @override
  String get paymentReceiptGeneratedTitle => 'تم إنشاء الإيصال بنجاح';

  @override
  String get paymentReceiptGeneratedSubtitle =>
      'تم حفظ إيصالك في سجل المشتريات';

  @override
  String get avatarSheetTitle => 'صورة الملف الشخصي';

  @override
  String get avatarSheetSubtitle => 'اختر طريقة تحديث صورتك';

  @override
  String get avatarTakePhoto => 'التقاط صورة';

  @override
  String get avatarChooseFromLibrary => 'اختيار من المكتبة';

  @override
  String get avatarRemovePhoto => 'حذف الصورة الحالية';

  @override
  String get avatarCancel => 'إلغاء';

  @override
  String get avatarCropRotate => 'تدوير';

  @override
  String get avatarCropFlip => 'قلب';

  @override
  String get avatarCropReset => 'إعادة تعيين';

  @override
  String get avatarCropSave => 'حفظ';

  @override
  String get myTicketsTitle => 'تذاكري';

  @override
  String get availableTicketsTitle => 'التذاكر المتاحة';

  @override
  String get myTicketsActiveTab => 'التذاكر النشطة';

  @override
  String get myTicketsHistoryTab => 'سجل التذاكر';

  @override
  String get myTicketsSearchHint => 'ابحث في تذاكرك...';

  @override
  String get myTicketsEmptySearch => 'لا توجد تذاكر تطابق بحثك.';

  @override
  String get myTicketsEmptyActive => 'لا توجد تذاكر نشطة.\nاشترِ تذكرة للبدء!';

  @override
  String get myTicketsEmptyHistory => 'لا يوجد سجل تذاكر حتى الآن.';

  @override
  String get myTicketsStatusActive => 'نشطة';

  @override
  String get myTicketsStatusUsed => 'مستخدمة';

  @override
  String get myTicketsStatusExpired => 'منتهية الصلاحية';

  @override
  String get myTicketsStatusCancelled => 'ملغاة';

  @override
  String get myTicketsStatusRefunded => 'مستردة';

  @override
  String get myTicketsStatusTransferred => 'تم إرسالها كهدية';

  @override
  String get myTicketsStatusSwitchedOut => 'تمت ترقيتها';

  @override
  String get myTicketsStatusUnknown => 'غير معروف';

  @override
  String get myTicketsAgendaLabel => 'الأجندة';

  @override
  String get myTicketsFailedToLoadDetails => 'فشل تحميل تفاصيل التذكرة';

  @override
  String get ticketsHubMyTickets => 'تذاكري';

  @override
  String get ticketsHubTransaction => 'معاملات التذاكر';

  @override
  String get ticketsHubCancelRefund => 'إلغاء واسترداد التذاكر';

  @override
  String get errorUploadSizeExceeded =>
      'حجم الصورة كبير جداً. يرجى اختيار ملف أصغر.';

  @override
  String get errorCartLimitReached => 'تم بلوغ حد السلة';

  @override
  String get errorParticipationNotEnteredToday =>
      'يرجى تسجيل حضورك في الفعالية أولاً، ثم انضم إلى الأنشطة.';

  @override
  String get errorScoreNotEnteredToday =>
      'يجب عليك تسجيل حضورك في الفعالية أولاً قبل تعديل نقاطك.';

  @override
  String get errorEventNotActive =>
      'لا يوجد يوم فعالية نشط حالياً للمسح مقابله.';

  @override
  String get errorCartLimitReachedBody =>
      'لقد وصلت إلى الحد الأقصى لهذه التذكرة. أتمم الطلب الآن أو احذف تذكرة لإضافة أخرى.';

  @override
  String get cartLimitCheckOut => 'إتمام الدفع';

  @override
  String get cartLimitManageTickets => 'إدارة التذاكر';

  @override
  String get errorTicketNoLongerAvailable => 'هذه التذكرة غير متاحة حالياً';

  @override
  String get cartUnavailableTicketTitle => 'تذكرة غير متاحة';

  @override
  String get errorCouldNotOpen => 'تعذّر الفتح. يرجى المحاولة مجدداً.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get notificationsEmpty => 'أنت على اطلاع بكل شيء!';

  @override
  String get notificationsEmptySubtitle => 'لا توجد إشعارات جديدة الآن.';

  @override
  String get notificationsToday => 'اليوم';

  @override
  String get notificationsEarlier => 'سابقاً';

  @override
  String get orderDiscountsTitle => 'الخصومات والاسترداد';

  @override
  String get notifJustNow => 'الآن';

  @override
  String get notifYesterday => 'أمس';

  @override
  String get notifViewOrder => 'عرض تفاصيل الطلب';

  @override
  String get notifViewTicket => 'عرض تذكرتي';

  @override
  String get venueDetailsTitle => 'تفاصيل المكان';

  @override
  String get venueDetailsDescription => 'وصف المكان';

  @override
  String get venueDetailsRules => 'قواعد المكان';

  @override
  String get venueFacilities => 'المرافق';

  @override
  String get eventRulesTitle => 'قواعد ولوائح الفعالية';

  @override
  String get ticketsTabByType => 'حسب النوع';

  @override
  String get ticketsTabByDay => 'حسب اليوم';

  @override
  String get cartRedemptionCodeDiscountLabel => 'استرداد';

  @override
  String get cartOwnedTicketLabel => 'تذكرة مملوكة';

  @override
  String get cartRedemptionApplied => 'تم تطبيق الكود!';

  @override
  String get cartRedemptionRemoveButton => 'إزالة';

  @override
  String get cartRedemptionRemoveCode => 'إزالة الكود';

  @override
  String cartUpgradeFromLabel(String ticket, String type) {
    return 'رفع فئة من $ticket ($type)';
  }

  @override
  String cartRedeemedSectionLabel(int count) {
    return '$count مُسترد';
  }

  @override
  String get dismiss => 'إغلاق';

  @override
  String cartRedemptionCodeBadge(String percent) {
    return 'خصم $percent% بالكود';
  }

  @override
  String get cartRedemptionTicketNotInCart => 'التذكرة غير موجودة في السلة';

  @override
  String cartRedemptionTicketNotInCartBody(String title) {
    return 'هذا الكود مخصص لـ \"$title\". أضفها إلى سلتك أولاً ثم طبّق الكود.';
  }

  @override
  String get cartRedemptionGoToTickets => 'تصفح التذاكر';

  @override
  String get cartRedemptionAddToApply =>
      'أضف التذكرة أدناه وسيتم تطبيق الكود تلقائيًا.';

  @override
  String get cartRedemptionValidationError =>
      'يجب أن يكون الكود من 7-8 أحرف أو أرقام';

  @override
  String get cartRedemptionInactive => 'هذا الكود لم يعد نشطًا';

  @override
  String get cartRedemptionExpired => 'انتهت صلاحية هذا الكود';

  @override
  String get cartRedemptionAlreadyUsed => 'تم استخدام هذا الكود مسبقًا';

  @override
  String get cartRedemptionNotStarted => 'هذا الكود لم يبدأ بعد';

  @override
  String get cartRedemptionUserAlreadyUsed => 'لقد استخدمت هذا الكود مسبقًا';

  @override
  String get cartRedemptionUserUsage =>
      'لقد وصل هذا الرمز إلى الحد الأقصى للاستخدام';

  @override
  String get cartRedemptionAlreadyApplied =>
      'هذا الكود مُطبَّق بالفعل على تذكرة في سلتك';

  @override
  String get cartRedemptionAlreadyOwned => 'أنت تمتلك هذه التذكرة بالفعل';

  @override
  String get cartRedemptionEventDayPassed =>
      'لقد مر يوم الفعالية الخاص بهذه التذكرة بالفعل';

  @override
  String get cartRedemptionInvalidCode => 'كود استرداد غير صالح';

  @override
  String get cartRedemptionCannotReplace => 'لا يمكن تطبيق هذا الكود على سلتك';

  @override
  String get cartRedemptionCannotReplaceTitle => 'لا يمكن تطبيق الكود';

  @override
  String get cartRedemptionCannotReplaceReasonTitle =>
      'لا يمكن استبدال هذه التذكرة';

  @override
  String get cartRedemptionCannotReplaceReasonBody =>
      'أنت تمتلك بالفعل تذكرة من نفس الفئة أو أعلى لهذا اليوم. لا يمكن استخدام أكواد الاسترداد لتخفيض أو استبدال تذكرة تمتلكها بالفعل، لذلك لم يتم تطبيق هذا الكود.';

  @override
  String get cartRedemptionCannotReplaceGotIt => 'حسنًا';

  @override
  String get cartRedemptionConfirmAddTitle => 'إضافة التذكرة وتطبيق الكود';

  @override
  String cartRedemptionConfirmAddBody(String ticket) {
    return 'سيقوم هذا الكود بإضافة \"$ticket\" إلى سلتك وتطبيق الخصم عليها.';
  }

  @override
  String get cartRedemptionConfirmReplaceCartTitle =>
      'استبدال التذكرة وتطبيق الكود';

  @override
  String cartRedemptionConfirmReplaceCartBody(String current, String ticket) {
    return 'سيقوم هذا الكود باستبدال \"$current\" في سلتك بـ \"$ticket\" وتطبيق الخصم.';
  }

  @override
  String get cartRedemptionSwitchTitle => 'تغيير التذكرة وتأكيد الاسترداد';

  @override
  String cartRedemptionSwitchHigherBody(String target, String current) {
    return '$target فئة أعلى\nلديك بالفعل في سلتك تذكرة $current ذات فئة أقل. سيتم تطبيق كود الاسترداد على التذكرة الجديدة';
  }

  @override
  String cartRedemptionSwitchLowerBody(String target, String current) {
    return '$target فئة أقل\nلديك بالفعل في سلتك تذكرة $current ذات فئة أعلى. سيتم تطبيق كود الاسترداد على التذكرة الجديدة';
  }

  @override
  String get cartRedemptionSwitchConfirmButton => 'نعم، أضف وطبق';

  @override
  String get cartRedemptionSwitchCancelButton => 'إلغاء';

  @override
  String get cartRedemptionConfirmReplaceOwnedTitle => 'تأكيد رفع الفئة';

  @override
  String cartRedemptionConfirmReplaceOwnedBody(String current, String ticket) {
    return 'سيقوم هذا الكود باستبدال تذكرتك المملوكة \"$current\" بـ \"$ticket\" وتطبيق الخصم.';
  }

  @override
  String get cartRedemptionConfirmButton => 'تأكيد وتطبيق';

  @override
  String get cartCompleteProfileTitle => 'أكمل ملفك الشخصي';

  @override
  String get cartCompleteProfileBody =>
      'أضف اسمك الأول واسم العائلة إلى ملفك الشخصي قبل إتمام الشراء.';

  @override
  String get cartCompleteProfileButton => 'تعديل الملف الشخصي';

  @override
  String get errorNotAuthorized => 'لا تملك صلاحية الوصول إلى هذه الصفحة';

  @override
  String get qrFabSheetTitle => 'اختر إجراءً';

  @override
  String get qrFabMyCodeTitle => 'رمزي الخاص';

  @override
  String get qrFabMyCodeSubtitle => 'إظهار رمزك الشخصي';

  @override
  String get qrFabScanTitle => 'مسح التذكرة';

  @override
  String get qrFabScanSubtitle => 'تسجيل دخول الحضور عند البوابة';

  @override
  String get ticketScanTitle => 'تسجيل الدخول · مسح مباشر';

  @override
  String get ticketScanHint => 'وجّه الكاميرا نحو كود QR الخاص بالحاضر';

  @override
  String get ticketScanLiveStatus => 'جارٍ المسح';

  @override
  String get scanResultSuccessTitle => 'تم تسجيل الدخول';

  @override
  String get scanResultSuccessMessage => 'تم التحقق من التذكرة بنجاح';

  @override
  String get scanResultFailureTitle => 'فشل المسح';

  @override
  String get scanResultNextButton => 'مسح التالي';

  @override
  String get scanReasonNoUser => 'كود QR هذا ليس مرتبطًا بأي حساب';

  @override
  String get scanReasonNoTicket => 'لم يُعثر على تذكرة لهذا الحاضر';

  @override
  String get scanReasonWrongEvent => 'هذه التذكرة غير صالحة لهذه الفعالية';

  @override
  String get scanReasonWrongDay => 'هذه التذكرة غير صالحة لهذا اليوم';

  @override
  String get scanReasonOutsideWindow => 'المسح لم يُفتح بعد لهذا اليوم';

  @override
  String get scanReasonAlreadyUsed => 'تم تسجيل دخول هذه التذكرة مسبقًا';

  @override
  String get scanReasonTicketInvalidated => 'هذه التذكرة تخص يومًا آخر';

  @override
  String get scanReasonDuplicateScan => 'تم مسح هذه التذكرة للتو';

  @override
  String get scanReasonUnknown => 'لم يتمكن من التحقق من هذه التذكرة';

  @override
  String get scanReasonRequestError =>
      'تعذّر الوصول للخادم. يُرجى المحاولة مرة أخرى.';

  @override
  String scanPreviousScanAt(String time) {
    return 'تم مسحه مسبقًا في $time';
  }

  @override
  String get ticketScanNoActiveDay =>
      'لا يوجد يوم فعالية نشط حاليًا للمسح مقابله.';

  @override
  String get scanTitleNotFound => 'التذكرة غير موجودة';

  @override
  String get scanTitleWrongEvent => 'فعالية غير صحيحة';

  @override
  String get scanTitleWrongDay => 'يوم غير صحيح';

  @override
  String get scanTitleOutsideWindow => 'المسح غير متاح الآن';

  @override
  String get scanTitleAlreadyUsed => 'مستخدمة مسبقًا';

  @override
  String get scanTitleInvalidated => 'تذكرة غير صالحة';

  @override
  String get scanTitleDuplicate => 'مسح مكرر';

  @override
  String get scanTitleUnknown => 'فشل المسح';

  @override
  String get scanAccessGranted => 'تم منح الدخول';

  @override
  String get scanCardTicketLabel => 'رقم التذكرة';

  @override
  String get scanCardHolderLabel => 'الحامل';

  @override
  String get scanCardPurchasedLabel => 'تاريخ الشراء';

  @override
  String get scanCardFirstEntryLabel => 'دخول أول · لا يوجد مسح سابق';

  @override
  String get scanCardReasonLabel => 'السبب';

  @override
  String get scanCardPossibleReasonsLabel => 'الأسباب المحتملة';

  @override
  String get scanPossibleReasonNotIssued => 'لم تُصدر لهذه الفعالية';

  @override
  String get scanPossibleReasonDamaged =>
      'رمز الاستجابة السريعة تالف أو غير قابل للقراءة';

  @override
  String get scanPossibleReasonCounterfeit => 'يُشتبه بأن التذكرة مزوّرة';

  @override
  String get staffHomeModeLabel => 'وضع الموظف';

  @override
  String get staffHomeJobsLabel => 'اختر ما تريد القيام به';

  @override
  String get staffHomeNoJobsAssigned =>
      'لا توجد صلاحيات معينة لحسابك حتى الآن. تواصل مع الإدارة إذا كان هذا غير صحيح.';

  @override
  String get staffRoleTicketScan => 'موظف فحص الدخول';

  @override
  String get staffRoleFeatureScan => 'موظف فحص الميزات';

  @override
  String get staffFeatureScanTitle => 'فحص الميزات';

  @override
  String get staffFeatureScanSubtitle => 'امسح ميزات التذاكر عند جناحك';

  @override
  String get featureScanTitle => 'فحص الميزة · مسح مباشر';

  @override
  String get featureScanHint => 'وجّه الكاميرا نحو رمز QR الخاص بالحاضر';

  @override
  String get featureScanNoFeatures =>
      'لا توجد ميزات تذاكر قابلة للمسح معدة لهذا الحدث حتى الآن.';

  @override
  String get featureScanLoadError => 'تعذر تحميل ميزات التذاكر. حاول مرة أخرى.';

  @override
  String get featureScanSuccessTitle => 'تم منح الميزة';

  @override
  String get featureScanAccessGranted => 'تم التحقق من المسح بنجاح';

  @override
  String get featureScanTitleUnknown => 'فشل المسح';

  @override
  String get featureScanReasonUnknown => 'تعذر التحقق من صحة المسح';

  @override
  String get featureScanTitleNotEntered => 'لم يدخل بعد';

  @override
  String get featureScanReasonNotEntered =>
      'هذا الحاضر لم يسجّل دخوله للحدث بعد';

  @override
  String get featureScanTitleNotEntitled => 'غير مؤهل';

  @override
  String get featureScanReasonNotEntitled =>
      'تذكرة هذا الحاضر لا تشمل هذه الميزة';

  @override
  String get featureScanTitleAlreadyFullyUsed => 'تم الاستخدام بالكامل';

  @override
  String get featureScanReasonAlreadyFullyUsed =>
      'تم استرداد هذه الميزة بالكامل مسبقًا';

  @override
  String get featureScanTitleWrongDay => 'يوم غير صحيح';

  @override
  String get featureScanReasonWrongDay =>
      'هذه الميزة غير صالحة لهذا اليوم من الفعالية';

  @override
  String get featureScanTitleDuplicateScan => 'تم المسح مسبقًا';

  @override
  String get featureScanReasonDuplicateScan =>
      'قام هذا الحاضر بمسح هذه الميزة مسبقًا';

  @override
  String get featureScanCardFeatureLabel => 'الميزة';

  @override
  String get featureScanCardRemainingLabel => 'المتبقي';

  @override
  String get forceUpdateTitle => 'التحديث مطلوب';

  @override
  String get forceUpdateMessage =>
      'يلزم تحديث التطبيق للمتابعة. يرجى التحديث لمواصلة استخدام تطبيق FWZ.';

  @override
  String get forceUpdateButton => 'تحديث الآن';

  @override
  String get softUpdateTitle => 'يتوفر تحديث';

  @override
  String get softUpdateMessage =>
      'يتوفر إصدار جديد من FWZ يتضمن تحسينات وإصلاحات.';

  @override
  String get softUpdateButtonUpdate => 'تحديث الآن';

  @override
  String get softUpdateButtonLater => 'لاحقاً';

  @override
  String get giftTicketButton => 'إهداء هذه التذكرة';

  @override
  String get giftMethodTitle => 'إهداء هذه التذكرة';

  @override
  String get giftMethodQuestion => 'كيف تريد إرسالها؟';

  @override
  String get giftMethodSubtitle => 'اختر إحدى الطريقتين لتحديد المستلم.';

  @override
  String get giftMethodQrTitle => 'مسح رمز QR الخاص بالمستلم';

  @override
  String get giftMethodQrSubtitle =>
      'استخدم رمز QR الشخصي الخاص به على FWZ للعثور عليه فورًا.';

  @override
  String get giftMethodQrBadge => 'موصى به';

  @override
  String get giftMethodUsernameTitle => 'إدخال اسم المستخدم';

  @override
  String get giftMethodUsernameSubtitle =>
      'اكتب اسم مستخدم المستلم على FWZ. سيصله إشعار بذلك.';

  @override
  String get giftOrDivider => 'أو';

  @override
  String get giftWarningTitle => 'بمجرد الإهداء، ستفقد الوصول إليها';

  @override
  String get giftWarningBody => 'ستنتقل التذكرة إلى حساب المستلم.';

  @override
  String get giftYoureGiftingLabel => 'أنت تُهدي';

  @override
  String get giftUsernameLabel => 'اسم مستخدم المستلم';

  @override
  String get giftUsernameHint => 'أدخل اسم مستخدم المستلم';

  @override
  String get giftUsernameCaseInsensitive =>
      'أسماء المستخدمين غير حساسة لحالة الأحرف.';

  @override
  String get giftContinueButton => 'متابعة';

  @override
  String get giftScanTitle => 'مسح للإهداء';

  @override
  String get giftScanInstruction => 'ضع رمز QR داخل الإطار';

  @override
  String get giftScanLooking => 'جارٍ البحث عن رمز QR…';

  @override
  String get giftScanFound => 'تم العثور على رمز QR — جارٍ المعالجة…';

  @override
  String get giftScanSwitchToUsername =>
      'التبديل إلى اسم المستخدم بدلاً من ذلك';

  @override
  String get giftConfirmTitle => 'تأكيد الإهداء';

  @override
  String get giftFromLabel => 'من';

  @override
  String get giftToLabel => 'إلى';

  @override
  String get giftTheTicketLabel => 'التذكرة';

  @override
  String get giftToUsernamePending => 'لم يتم التحقق بعد — سيتأكد بعد الإرسال';

  @override
  String giftConfirmUsernameMethodLabel(String username) {
    return 'الإرسال إلى @$username';
  }

  @override
  String get giftConfirmQrMethodLabel => 'تم تحديد المستلم عبر رمز QR';

  @override
  String get giftConfirmPermanentTitle => 'هذا النقل نهائي';

  @override
  String get giftConfirmPermanentBody =>
      'ستفقد الوصول إلى هذه التذكرة فورًا، ولا يمكن التراجع عن ذلك.';

  @override
  String get giftSendButton => 'إرسال الهدية';

  @override
  String get giftSuccessTitle => 'تم إرسال الهدية!';

  @override
  String giftSuccessMessage(String name) {
    return 'تم إرسال تذكرتك إلى $name.';
  }

  @override
  String get giftViewMyTickets => 'العودة إلى تذاكري';

  @override
  String get giftManageSectionLabel => 'إدارة هذه التذكرة';

  @override
  String get giftRowSubtitle => 'أرسلها إلى مستخدم آخر — سيستلمها فورًا';

  @override
  String get errorTicketAlreadyTransferred => 'تم نقل هذه التذكرة بالفعل.';

  @override
  String get errorRecipientNotFound =>
      'لم يتم العثور على مستخدم بهذا الاسم أو رمز QR.';

  @override
  String get giftScanAgainButton => 'مسح مرة أخرى';

  @override
  String get giftRecipientNotFoundTitle => 'لم يتم العثور على المستلم';

  @override
  String get giftVerifyingRecipient => 'جارٍ التحقق من المستلم…';

  @override
  String get switchTicketButton => 'تغيير / رفع الفئة التذكرة';

  @override
  String get switchRowSubtitle => 'التغيير إلى تذكرة أخرى متاحة';

  @override
  String get myTicketsUpgradedBadge => 'تم رفع الفئة';

  @override
  String get myTicketsSwitchedBadge => 'تم التغيير';

  @override
  String get switchPageTitle => 'تغيير / رفع فئة التذكرة';

  @override
  String get switchCurrentlyHoldingLabel => 'التذكرة الحالية';

  @override
  String get switchAvailableTicketsLabel => 'التذاكر المتاحة';

  @override
  String get switchAvailableTicketsSubtitle => 'نفس السعر أو أعلى فقط';

  @override
  String get switchPillSamePrice => 'نفس السعر';

  @override
  String get switchPillUpgrade => 'رفع الفئة';

  @override
  String switchPillPlusAmount(String currency, String amount) {
    return '+ $currency $amount';
  }

  @override
  String get switchIneligibleLowerPrice => 'غير متاح — سعر أقل';

  @override
  String get switchNoChargeLabel => '≈ بدون رسوم إضافية';

  @override
  String switchPayDiffLabel(String currency, String amount) {
    return 'ادفع فرق $currency $amount';
  }

  @override
  String get switchContinueButton => 'متابعة';

  @override
  String get switchEmptyTitle => 'لا توجد تذاكر أخرى متاحة';

  @override
  String get switchEmptySubtitle =>
      'لا توجد تذاكر مؤهلة للتغيير إليها لهذا اليوم حالياً.';

  @override
  String get confirmSwitchTitle => 'تأكيد التغيير';

  @override
  String get confirmSwitchReviewLabel => 'راجع التغيير';

  @override
  String get confirmSwitchFromLabel => 'من';

  @override
  String get confirmSwitchToLabel => 'إلى';

  @override
  String get confirmSwitchWillBeInvalid => 'ستصبح غير صالحة';

  @override
  String get confirmSwitchNewTicketBadge => 'تذكرة جديدة';

  @override
  String get confirmSwitchPaymentSummaryTitle => 'ملخص الدفع';

  @override
  String get confirmSwitchOriginalPrice => 'سعر التذكرة الأصلية';

  @override
  String get confirmSwitchNewPrice => 'سعر التذكرة الجديدة';

  @override
  String get confirmSwitchOwnedTicketPriceLabel => 'سعر التذكرة المملوكة';

  @override
  String get confirmSwitchRedeemCodeLabel => 'كود الاسترداد';

  @override
  String get confirmSwitchDifferenceToPay => 'الفرق المطلوب دفعه';

  @override
  String get confirmSwitchOnlyPayDifference => 'تدفع الفرق فقط';

  @override
  String get confirmSwitchWhatsNextTitle => 'ماذا يحدث بعد ذلك';

  @override
  String get confirmSwitchWhatsNextOld => 'ستصبح تذكرتك القديمة غير صالحة';

  @override
  String get confirmSwitchWhatsNextNew => 'ستصدر تذكرتك الجديدة فوراً';

  @override
  String get confirmSwitchWhatsNextPaymentFail =>
      'إذا فشل الدفع، سيتم إلغاء التغيير';

  @override
  String get confirmSwitchNoPaymentTitle => 'لا حاجة للدفع';

  @override
  String get confirmSwitchNoPaymentBody => 'نفس السعر — التغيير يتم فوراً';

  @override
  String confirmSwitchButtonPay(String currency, String amount) {
    return 'تأكيد ودفع $currency $amount';
  }

  @override
  String get confirmSwitchButtonFree => 'تأكيد التغيير';

  @override
  String get switchResultSuccessTitle => 'تم تغيير التذكرة!';

  @override
  String get switchResultSuccessSubtitle => 'تذكرتك الجديدة جاهزة.';

  @override
  String get switchResultFailTitle => 'فشل التغيير';

  @override
  String get switchResultFailSubtitle =>
      'تعذّر إتمام تغيير تذكرتك.\nلم يتم خصم أي مبلغ إذا كان الدفع مطلوباً.';

  @override
  String get switchResultViewTicket => 'عرض تذاكري';

  @override
  String get switchResultTryAgain => 'حاول مجدداً';

  @override
  String get switchResultVerifying => 'جارٍ تأكيد التغيير…';

  @override
  String get errorTicketSwitchConflict =>
      'تم تغيير هذه التذكرة بالفعل أو لم تعد مؤهلة.';

  @override
  String get errorTicketSwitchTargetUnavailable =>
      'هذه التذكرة غير متاحة بعد الآن.';

  @override
  String get prizesLeftToSpend => 'المتبقي للإنفاق';

  @override
  String get prizesPtsUnit => 'نقطة';

  @override
  String prizesAccountBalance(String points) {
    return 'رصيد الحساب · $points نقطة';
  }

  @override
  String get prizesDeductedAtDesk => 'تسلم فقط عند المكتب';

  @override
  String get prizesPickTitle => 'اختر جوائزك';

  @override
  String prizesAvailableSubtitle(int count) {
    return '$count جائزة متاحة';
  }

  @override
  String prizesNeedPoints(String points) {
    return 'يتطلب $points نقطة';
  }

  @override
  String get prizesAddButton => 'إضافة';

  @override
  String prizesEligibleFor(String tiers) {
    return 'متاح لـ: $tiers';
  }

  @override
  String prizesMaxPerUser(int count) {
    return 'الحد الأقصى $count لكل مستخدم';
  }

  @override
  String get prizesEmptyTitle => 'لا توجد جوائز بعد';

  @override
  String get prizesEmptyBody =>
      'تظهر الجوائز هنا بمجرد أن يضيفها المنظم. واصل جمع النقاط في هذه الأثناء.';

  @override
  String get prizesLoadError => 'تعذّر تحميل الجوائز. حاول مرة أخرى.';

  @override
  String get prizesRetry => 'إعادة المحاولة';

  @override
  String get prizesRequiredLabel => 'المطلوب';

  @override
  String get prizesYourBalanceLabel => 'رصيدك';

  @override
  String get prizesRemoveFromSelection => 'إزالة من الاختيار';

  @override
  String get homeTickerPlatform => 'منصة FWZ';

  @override
  String homeTickerHosting(String event) {
    return 'يستضيف الآن: $event';
  }

  @override
  String get homeTicketTiers => 'فئات التذاكر';

  @override
  String get homeTiersHeadline => 'اختر عتادك.';

  @override
  String get homeBuyTickets => 'اشترِ التذاكر';

  @override
  String get homeTierCurrency => 'ج.م';

  @override
  String get priceFree => 'مجانًا';

  @override
  String get homeTierPerDay => 'لليوم';

  @override
  String get homeTierPer2Days => 'ليومين';

  @override
  String get homeTierPopular => 'الأكثر طلباً';

  @override
  String get homeFeaturedGames => 'أبرز الألعاب';

  @override
  String homeLevelBadge(int level) {
    return 'مستوى $level';
  }

  @override
  String get homeRafflesTitle => 'سحوبات';

  @override
  String homeRaffleEntries(String count) {
    return '$count مشاركة';
  }

  @override
  String homeRaffleEnter(String xp) {
    return 'شارك · $xp XP';
  }

  @override
  String homeRaffleTimeLeft(String time) {
    return 'متبقي $time';
  }

  @override
  String get homeRaffleBadgeHot => 'مميز';

  @override
  String get homeRaffleBadgeNew => 'جديد';

  @override
  String get homeRaffleBadgeVip => 'VIP';

  @override
  String get homeTournamentsTitle => 'البطولات';

  @override
  String get homeTournamentsRegistration => 'يبدأ التسجيل في سبتمبر 2026';

  @override
  String get homeHighlightsBadge => 'أبرز اللقطات';

  @override
  String get homeHighlightsTitle => 'خمس نسخ\nمن الذكريات';

  @override
  String get homeHighlightsMainArena => 'المسرح الرئيسي';

  @override
  String get homeSponsorsMadeBy => 'برعاية';

  @override
  String get homeLeaderboardYou => '(أنت)';

  @override
  String get homeBannerPrizesWorth => 'جوائز بقيمة';

  @override
  String get homeGetTicketNow => 'احجز تذكرتك الآن';

  @override
  String get homeTimerDays => 'يوم';

  @override
  String get homeTimerHrs => 'ساعة';

  @override
  String get homeTimerMin => 'دقيقة';

  @override
  String get homeTimerSec => 'ثانية';

  @override
  String get homeFooterNote => 'ESS هو أول حدث على FWZ — والمزيد قادم قريباً.';

  @override
  String get homeFooterCopyright => '© 2026 FWZ. جميع الحقوق محفوظة.';

  @override
  String get homeActivationViewAll => 'عرض الكل';

  @override
  String get activationsPageTitle => 'الأنشطة';

  @override
  String get activationsDetailTitle => 'النشاط';

  @override
  String get activationsSectionFeatured => 'مميزة';

  @override
  String get activationsSectionAll => 'كل الأنشطة';

  @override
  String get activationsFilterAllGames => 'كل الألعاب';

  @override
  String get activationsFilterFeatured => 'مميزة';

  @override
  String get activationsFilterShortestWait => 'أقصر انتظار';

  @override
  String get activationsFilterMostPlayed => 'الأكثر لعبا';

  @override
  String get activationsSortByTitle => 'الترتيب حسب';

  @override
  String get activationsSortWinPoints => 'نقاط الفوز';

  @override
  String get activationsSortWaitQueue => 'دور الانتظار القصير';

  @override
  String get activationsSortHighToLow => 'من الأعلى للأقل';

  @override
  String get activationsSortLowToHigh => 'من الأقل للأعلى';

  @override
  String get activationsSearchHint => 'ابحث عن الأنشطة...';

  @override
  String get activationsFeaturedBadge => 'مميزة';

  @override
  String get activationsBonusBadge => 'مكافأة';

  @override
  String get activationsInactiveBadge => 'غير نشط';

  @override
  String get activationsJoinButton => 'انضم';

  @override
  String get activationsJoinComingSoon => 'الانضمام سيكون متاحاً قريباً.';

  @override
  String get activationsLeaveButton => 'مغادرة';

  @override
  String activationsInQueuePosition(String number) {
    return 'أنت في الدور  — رقم $number';
  }

  @override
  String get activationsJoinFailed =>
      'تعذّر الانضمام إلى الدور. حاول مرة أخرى.';

  @override
  String get activationsLeaveFailed => 'تعذّرت مغادرة الدور. حاول مرة أخرى.';

  @override
  String get activationsActionErrorTitle => 'تعذّر تنفيذ الإجراء';

  @override
  String get activationsMaxQueuesTitle =>
      'تم الوصول إلى الحد الأقصى لعدد الادوار';

  @override
  String activationsMaxQueuesMessage(String max) {
    return 'يمكنك الانضمام إلى $max طوابير في نفس الوقت كحد أقصى. غادر أحدها للانضمام إلى دور آخر.';
  }

  @override
  String get activationsQueueCalled => 'حان دورك — توجّه إلى المنصة!';

  @override
  String get activationsQueueWaitingArea =>
      'أنت التالي — توجّه إلى منطقة الانتظار';

  @override
  String get activationsQueuePlaying => 'أنت تلعب الآن';

  @override
  String get activationsResultWin => 'لقد فزت! 🏆';

  @override
  String get activationsResultLose => 'حظّا أوفر في المرة القادمة';

  @override
  String get activationsResultDraw => 'النتيجة تعادل';

  @override
  String get activationsCooldownActive =>
      'يجب الانتظار قبل الانضمام إلى هذا النشاط مرة أخرى.';

  @override
  String activationsCooldownCountdown(String time) {
    return 'يمكنك الانضمام مجدداً خلال $time';
  }

  @override
  String get activationsCannotLeavePlaying => 'لا يمكنك المغادرة أثناء اللعب.';

  @override
  String get activationsStatusInQueue => 'في الدور';

  @override
  String get activationsStatusPlaying => 'تلعب الآن';

  @override
  String activationsCapacity(String count) {
    return '$count في الانتظار';
  }

  @override
  String get activationsEmptyTitle => 'لا توجد أنشطة بعد';

  @override
  String get activationsEmptyBody =>
      'تُفتح الأنشطة خلال الفعالية — تابعنا قريباً.';

  @override
  String get activationsErrorTitle => 'تعذر تحميل الأنشطة';

  @override
  String get activationsRetry => 'إعادة المحاولة';

  @override
  String get activationsDetailPlatformLabel => 'المنصة';

  @override
  String get activationsDetailScoreLabel => 'النقاط';

  @override
  String get activationsScoreWin => 'فوز';

  @override
  String get activationsScoreLose => 'خسارة';

  @override
  String get activationsScoreDraw => 'تعادل';

  @override
  String activationsMaxScoreNote(String max) {
    return 'بحد أقصى $max نقطة لكل لاعب';
  }

  @override
  String activationsWaitingCapacity(String count) {
    return '$count في الانتظار';
  }

  @override
  String activationsPlayingCapacity(String count) {
    return 'سعة لعب $count';
  }

  @override
  String get activationsJoinRequirementsTitle => 'شروط الانضمام';

  @override
  String get activationsReqTicketEligible => 'يتطلب فئة تذكرة مؤهلة';

  @override
  String get activationsReqCooldown => 'يخضع لفترة انتظار بين الجولات';

  @override
  String get activationsReqQueueLimit => 'محدود بسعة دور الانتظار بالجناح';

  @override
  String get activationsInfoNote =>
      'سيتم إشعارك عند حلول دورك. يرجى الحضور في الوقت المحدد وإلا قد تفقد دورك في دورك.';

  @override
  String get onboardingExploreEvents => 'استكشف الفعاليات';

  @override
  String get ticketFeatureScanned => 'تم المسح';

  @override
  String get ticketFeatureScan => 'مسح';

  @override
  String get ticketFeatureViewCode => 'عرض الكود';

  @override
  String get ticketFeatureComingSoon => 'قريباً';

  @override
  String get ticketFeatureCodeSheetTitle => 'الكود الخاص بك';

  @override
  String ticketFeatureCodeSheetTitleFor(String name) {
    return 'كود $name';
  }

  @override
  String get ticketFeatureCodeCopyButton => 'نسخ الكود';

  @override
  String get ticketFeatureCodeCopied => 'تم نسخ الكود';

  @override
  String get ticketFeatureRevealError => 'تعذر عرض الكود. حاول مرة أخرى.';

  @override
  String get ticketFeatureViewMore => 'عرض المزيد';

  @override
  String get ticketFeatureHideCode => 'إخفاء';

  @override
  String get ticketFeatureCodeLabel => 'الكود';

  @override
  String get ticketFeatureCodeHint => 'استخدم هذا الكود لاسترداد مكافأتك.';

  @override
  String get qrSheetViewTicketFeature => 'عرض ميزة التذكرة';

  @override
  String get staffRoleActivationAdmin => 'مسؤول الأنشطة';

  @override
  String get staffOperateTitle => 'إدارة الدور';

  @override
  String get staffOperateSubtitle => 'استدعِ اللاعبين وسجّل النتائج';

  @override
  String get operateTabWaiting => 'منطقة الانتظار';

  @override
  String get operateTabPlaying => 'منطقة اللعب';

  @override
  String get operateStatusActive => 'نشط';

  @override
  String get operateCallNextButton => 'استدعِ اللاعب التالي';

  @override
  String operateWaitingCount(int count) {
    return '$count في الانتظار';
  }

  @override
  String operatePlayingCount(int count) {
    return '$count يلعبون';
  }

  @override
  String operateQueueNumber(String number) {
    return '#Q$number';
  }

  @override
  String get operatePlayButton => 'ابدأ';

  @override
  String get operateCancelButton => 'إلغاء';

  @override
  String get operateReportButton => 'إبلاغ';

  @override
  String get operateWinButton => 'فوز';

  @override
  String get operateLoseButton => 'خسارة';

  @override
  String get operateDrawButton => 'تعادل';

  @override
  String get operateDeleteButton => 'حذف';

  @override
  String get operateComingSoonMessage => 'هذا الإجراء متاح قريبا';

  @override
  String get operateEmptyWaiting =>
      'لا يوجد أحد في الانتظار — اضغط استدعِ اللاعب التالي لإحضار شخص';

  @override
  String get operateEmptyPlaying => 'لا يوجد أحد يلعب حالياً';

  @override
  String get operateNoAssignedActivations => 'لم يتم تعيين أي أنشطة لحسابك بعد';

  @override
  String get operateSelectActivation => 'اختر نشاطًا';

  @override
  String get operateCallNextFailed =>
      'تعذّر استدعاء اللاعب التالي. حاول مرة أخرى.';

  @override
  String get operatePlayFailed => 'تعذّر بدء اللعبة. حاول مرة أخرى.';

  @override
  String get operateResultFailed => 'تعذّر تسجيل النتيجة. حاول مرة أخرى.';

  @override
  String get operateLoadAssignedFailed => 'تعذّر تحميل الأنشطة المعيّنة لك.';

  @override
  String get operateWaitingAreaFullTitle => 'منطقة الانتظار ممتلئة';

  @override
  String operateWaitingAreaFullMessage(int occupancy, int capacity) {
    return '$occupancy/$capacity أماكن مشغولة — انقل لاعبًا إلى اللعب قبل استدعاء التالي.';
  }

  @override
  String get operateQueueEmptyTitle => 'لا يوجد لاعبون في الدور';

  @override
  String get operateQueueEmptyMessage =>
      'لا يوجد حاليًا أحد بانتظار الاستدعاء.';

  @override
  String get operateSheetCloseButton => 'إغلاق';

  @override
  String get operateReportSheetTitle => 'الإبلاغ عن مشارك';

  @override
  String get operateReportReasonNoShow => 'لم يحضر';

  @override
  String get operateReportReasonRuleViolation => 'مخالفة للقواعد';

  @override
  String get operateReportReasonTechnicalIssue => 'مشكلة تقنية';

  @override
  String get operateReportReasonDisruptiveBehavior => 'سلوك مزعج';

  @override
  String get operateReportReasonOther => 'أخرى';

  @override
  String get operateReportDetailsLabel => 'تفاصيل إضافية';

  @override
  String get operateReportDetailsHint => 'أضف تفاصيل عن الحادثة...';

  @override
  String get operateReportSubmitButton => 'إرسال البلاغ';

  @override
  String get operateRemoveConfirmTitle => 'حذف اللاعب من الدور؟';

  @override
  String get operateRemoveConfirmMessage =>
      'هل أنت متأكد من رغبتك في حذف هذا اللاعب؟';

  @override
  String get operateRemoveConfirmYes => 'نعم';

  @override
  String get operateRemoveConfirmNo => 'لا';

  @override
  String get operateWinConfirmTitle => 'تسجيل فوز؟';

  @override
  String get operateLoseConfirmTitle => 'تسجيل خسارة؟';

  @override
  String get operateDrawConfirmTitle => 'تسجيل تعادل؟';

  @override
  String get operateCancelConfirmTitle => 'إلغاء دور اللاعب؟';

  @override
  String operateResultConfirmMessage(String player) {
    return 'هل أنت متأكد من تسجيل هذه النتيجة لـ $player؟';
  }

  @override
  String operateCancelConfirmMessage(String player) {
    return 'هل أنت متأكد من إلغاء دور $player؟';
  }

  @override
  String get operateCancelFailed => 'تعذّر إلغاء هذا اللاعب. حاول مرة أخرى.';

  @override
  String get operateReportFailed => 'تعذّر إرسال البلاغ. حاول مرة أخرى.';

  @override
  String get operateRemoveFailed => 'تعذّر حذف هذا اللاعب. حاول مرة أخرى.';

  @override
  String get operateStaleParticipationMessage =>
      'تغيّرت حالة هذا اللاعب بالفعل — تم تحديث القائمة.';

  @override
  String get operateLoadRosterFailed =>
      'تعذّر تحميل الدور الحالي. حاول مرة أخرى.';

  @override
  String get staffRedemptionReviewTitle => 'استلام الجوائز';

  @override
  String get staffRedemptionReviewSubtitle => 'امسح وأكّد طلبات استلام الجوائز';

  @override
  String get redemptionReviewScanTitle => 'استلام';

  @override
  String get redemptionReviewHint => 'وجّه الكاميرا نحو رمز QR الخاص بالحاضر';

  @override
  String get redemptionReviewNoActiveEvent =>
      'لا يوجد حدث نشط حاليًا لمراجعة طلبات الاستلام مقابله الآن.';

  @override
  String get redemptionReviewNoPendingTitle => 'لا يوجد طلب معلّق';

  @override
  String get redemptionReviewNoPendingMessage =>
      'لا يملك هذا الحاضر طلب استلام مؤكّدًا لتنفيذه بعد.';

  @override
  String get redemptionReviewIneligibleTitle => 'غير مؤهّل';

  @override
  String get redemptionConfirmSheetTitle => 'تأكيد الاستلام';

  @override
  String redemptionConfirmBalanceLabel(Object balance) {
    return '$balance نقطة متاحة';
  }

  @override
  String redemptionConfirmQtyLine(Object quantity, Object points) {
    return 'الكمية $quantity · $points نقطة';
  }

  @override
  String get redemptionConfirmAvailableBadge => 'متاح';

  @override
  String get redemptionConfirmUnavailableBadge => 'غير متاح';

  @override
  String get redemptionConfirmTotalLabel => 'إجمالي النقاط';

  @override
  String redemptionConfirmTotalValue(Object points) {
    return '$points نقطة';
  }

  @override
  String get redemptionConfirmRedeemButton => 'استلام';

  @override
  String get redemptionConfirmCancelButton => 'إلغاء';

  @override
  String get redemptionConfirmCloseButton => 'إغلاق';

  @override
  String get redemptionConfirmNoItemsMessage =>
      'لا توجد عناصر لاستلامها لهذا الحاضر بعد.';

  @override
  String get redemptionConfirmInsufficientPoints =>
      'النقاط غير كافية لإتمام هذا الطلب.';

  @override
  String get redemptionConfirmSuccessTitle => 'تم تأكيد الاستلام';

  @override
  String get redemptionConfirmSuccessMessage => 'تم استلام الجوائز بنجاح.';

  @override
  String get redemptionSuccessRedeemedBadge => 'تم الاستلام';

  @override
  String get redemptionConfirmErrorNoLongerOpen =>
      'هذا الطلب لم يعد مفتوحًا. ربما تم استلامه أو إلغاؤه أو انتهاء صلاحيته.';

  @override
  String get redemptionConfirmErrorGenericTitle => 'الطلب لم يعد مفتوحًا';

  @override
  String get redemptionConfirmErrorCancelledTitle => 'تم إلغاء الطلب';

  @override
  String get redemptionConfirmErrorCancelledMessage =>
      'تم إلغاء هذا الطلب ولا يمكن استلامه بعد الآن.';

  @override
  String get redemptionConfirmErrorFulfilledTitle => 'تم الاستلام بالفعل';

  @override
  String get redemptionConfirmErrorFulfilledMessage =>
      'تم استلام هذا الطلب بالفعل — ربما من مكتب آخر.';

  @override
  String get redemptionConfirmErrorExpiredTitle => 'انتهت صلاحية الطلب';

  @override
  String get redemptionConfirmErrorExpiredMessage =>
      'انتهت صلاحية هذا الطلب ولا يمكن استلامه بعد الآن.';

  @override
  String get redemptionConfirmDialogTitle => 'تأكيد طلب الاستلام';

  @override
  String redemptionConfirmDialogMessage(Object name) {
    return 'هل أنت متأكد من أنك تريد تأكيد طلب الاستلام لـ $name';
  }

  @override
  String get myQueuesTitle => 'دوري';

  @override
  String get myQueuesGuestTitle => 'الطوابير';

  @override
  String get myQueuesGuestMessage =>
      'سجّل الدخول أو أنشئ حساباً لتبدأ الانضمام إلى طوابير الأنشطة، وتتابع مكانك في الطابور، وتصلك إشعارات عندما يحين دورك.';

  @override
  String get myQueuesSectionActive => 'نشط';

  @override
  String get myQueuesSectionInQueue => 'في الدور لـ';

  @override
  String get myQueuesSectionCompleted => 'مكتملة';

  @override
  String get myQueuesStatusQueued => 'في الانتظار';

  @override
  String get myQueuesStatusCompleted => 'مكتمل';

  @override
  String get myQueuesStatusCalled => 'تم الاستدعاء';

  @override
  String get myQueuesStatusReported => 'تم الإبلاغ';

  @override
  String get myQueuesStatusCancelled => 'ملغاة';

  @override
  String get myQueuesStatusLeft => 'غادر';

  @override
  String get myQueuesStatusRemoved => 'تمت إزالته';

  @override
  String myQueuesQueueNumber(String number) {
    return '#Q$number';
  }

  @override
  String get myQueuesEmptyTitle => 'لا يوجد دور بعد';

  @override
  String get myQueuesEmptyBody =>
      'انضم إلى نشاط لترى ترتيبك في الدور ونتائجك هنا.';

  @override
  String get emptyActionBrowseActivations => 'تصفّح الأنشطة';

  @override
  String get myQueuesLoadFailed => 'تعذّر تحميل دورك. حاول مرة أخرى.';

  @override
  String get myQueuesResultsNote =>
      'يقوم مشرف اللعبة بالإبلاغ عن النتيجة عند انتهاء المباراة — ستظهر هنا تلقائيًا.';

  @override
  String get activationsToggleAllActivations => 'كل الأنشطة';

  @override
  String get leaderboardInfoBanner =>
      'جميع المستخدمين المؤهلين مرتبون حسب إجمالي النقاط. يتم تحديث الترتيب تلقائيًا.';

  @override
  String get leaderboardEmptyTitle => 'لا توجد نقاط بعد — كن الأول!';

  @override
  String get prizesPageTitle => 'الجوائز';

  @override
  String get prizesSearchHint => 'ابحث عن جائزة...';

  @override
  String get prizesAvailablePoints => 'النقاط المتاحة';

  @override
  String get prizesPointsResetNotice =>
      'سيتم تصفير جميع النقاط بعد انتهاء يوم الفعالية';

  @override
  String get prizesNotEnoughPoints => 'النقاط غير كافية';

  @override
  String get prizesRedemptionBlocked =>
      'استبدال الجوائز غير متاح لحسابك حاليًا.';

  @override
  String get prizesAvailableSection => 'الجوائز المتاحة';

  @override
  String get prizesSearchEmpty => 'لا توجد جوائز تطابق بحثك.';

  @override
  String get prizesGenericError => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get prizesSoldOutPill => 'نفدت الكمية';

  @override
  String get prizesUpgradeToUnlock => 'حدث تذكرتك للفتح';

  @override
  String get prizesUpgradeButton => 'رفع فئة';

  @override
  String get prizesUpgradeTicketTitle => 'حدث تذكرتك للاستبدال';

  @override
  String get prizesUpgradeTicketBody =>
      'تذكرتك الحالية غير مؤهلة لهذه الجائزة.';

  @override
  String prizesRedeemedPill(int redeemed, int max) {
    return '$redeemed/$max مستبدل';
  }

  @override
  String prizesAddedCount(int count) {
    return 'تمت إضافة $count';
  }

  @override
  String prizesLimitPerAttendee(int count) {
    return 'الحد $count لكل مشارك';
  }

  @override
  String prizesPointsWithUnit(int points) {
    return '$points نقطة';
  }

  @override
  String get prizesRequestTitle => 'طلب الجوائز';

  @override
  String prizesItemsCount(int count) {
    return '$count عنصر';
  }

  @override
  String get prizesTotalLabel => 'الإجمالي';

  @override
  String get prizesConfirmRequest => 'تأكيد الطلب';

  @override
  String get prizesContinueShopping => 'متابعة التصفح';

  @override
  String get prizesRequestEmpty => 'لم تضف أي جوائز بعد.';

  @override
  String get prizesRequestDoneTitle => 'تم تقديم طلبك بنجاح';

  @override
  String get prizesRequestDoneBody =>
      'توجّه إلى مكتب الإدارة في أقرب وقت ممكن\nهذا ليس حجزًا\nالكميات محدودة';

  @override
  String get prizesCountdownMinutes => 'دقيقة';

  @override
  String get prizesCountdownSeconds => 'ثانية';

  @override
  String get prizesCancelRequest => 'إلغاء الطلب';

  @override
  String get prizesConfirmYes => 'نعم';

  @override
  String get prizesConfirmNo => 'لا';

  @override
  String get prizesConfirmRemovalTitle => 'تأكيد الحذف';

  @override
  String prizesConfirmRemovalBody(String title) {
    return 'سيتم حذف $title من طلبك. لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get prizesCancelRequestTitle => 'إلغاء الطلب';

  @override
  String get prizesCancelRequestBody =>
      'سيتم إلغاء طلبك بالكامل وإعادة الجوائز. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get prizesSelectionInvalidTitle => 'عدل إختيار الجوائز';

  @override
  String get prizesSelectionInvalidIntro =>
      'لم نتمكّن من حفظ إختيارك للسبب التالي:';

  @override
  String prizesSelectionInvalidMaxPerUser(
    Object claimed,
    Object max,
    String title,
  ) {
    return 'لقد استلمت بالفعل الحد الأقصى ($claimed/$max) لـ \"$title\".';
  }

  @override
  String prizesSelectionInvalidGeneric(String title) {
    return '\"$title\" لم يعد متاحًا ضمن تحديدك.';
  }

  @override
  String prizesSelectionInvalidInsufficientStock(int remaining, String title) {
    return 'تبقّى $remaining فقط من \"$title\".';
  }

  @override
  String get prizesSelectionInvalidCloseButton => 'إغلاق';

  @override
  String get operatePlayingAreaFullTitle => 'منطقة اللعب ممتلئة';

  @override
  String operatePlayingAreaFullMessage(int occupancy, int capacity) {
    return '$occupancy/$capacity أماكن مشغولة — أنهِ مباراة قبل نقل لاعب آخر إلى اللعب.';
  }

  @override
  String operateSlotAvailable(int occupied, int capacity) {
    return '$occupied/$capacity مكان متاح';
  }

  @override
  String get homeLeaderboardUpdatedJustNow => 'تم التحديث الآن';

  @override
  String homeLeaderboardUpdatedAgo(String time) {
    return 'تم التحديث قبل $time';
  }

  @override
  String rafflePrizesCount(int count) {
    return '$count جوائز';
  }

  @override
  String raffleTimeD(int count) {
    return '$count ي';
  }

  @override
  String raffleTimeH(int count) {
    return '$count س';
  }

  @override
  String raffleTimeM(int count) {
    return '$count د';
  }

  @override
  String raffleOpensIn(String time) {
    return 'يفتح خلال $time';
  }

  @override
  String get raffleClosed => 'مغلق';

  @override
  String get raffleAttendance => 'بالحضور';

  @override
  String get raffleDetailsCta => 'عرض التفاصيل';

  @override
  String get rafflesViewAll => 'عرض الكل';

  @override
  String get rafflesEmpty => 'لا توجد سحوبات بعد';

  @override
  String get rafflesEmptyBody => 'تظهر السحوبات هنا فور انطلاقها.';

  @override
  String get raffleHowToWinTitle => 'كيف تفوز';

  @override
  String get rafflePrizesTitle => 'الجوائز';

  @override
  String get raffleRequiredTiers => 'يتطلب';

  @override
  String raffleQuantity(int count) {
    return '×$count';
  }

  @override
  String get raffleEntryUnavailable => 'الاشتراك من التطبيق غير متاح حاليًا';

  @override
  String get raffleEnterCta => 'اشترك';

  @override
  String get raffleAppliedCta => 'تم الاشتراك';

  @override
  String get raffleApplyCta => 'اشترك';

  @override
  String get rafflesPageTitle => 'السحوبات';

  @override
  String get rafflesTabAll => 'كل السحوبات';

  @override
  String get rafflesTabMine => 'سحوباتي';

  @override
  String get rafflesEmptyMine => 'لم تنضم إلى أي سحب بعد';

  @override
  String get rafflesEmptyMineBody => 'اشترك في سحب لتتابعه هنا.';

  @override
  String get rafflesBrowseAction => 'تصفّح السحوبات';

  @override
  String get raffleOpenToAll => 'متاح لكل التذاكر';

  @override
  String get raffleActivePill => 'متاح';

  @override
  String get raffleLockedPill => 'مغلق';

  @override
  String get raffleDrawnPill => 'تم السحب';

  @override
  String get raffleWonPill => 'فزت';

  @override
  String get raffleLostPill => 'لم يتم اختيارك';

  @override
  String get raffleScanCta => 'مسح السحب';

  @override
  String get raffleScanTitle => 'مسح السحب';

  @override
  String get raffleScanHint => 'وجّه الكاميرا إلى رمز QR الخاص بالسحب';

  @override
  String get raffleScanSubtitle => 'المسح يسجّلك في السحب مباشرة.';

  @override
  String get raffleHowItWorks => 'طريقة المشاركة';

  @override
  String rafflePrizesAvailable(int count) {
    return '$count متاحة';
  }

  @override
  String get raffleInactiveBadge => 'غير نشط';

  @override
  String raffleEndsIn(String time) {
    return 'ينتهي خلال $time';
  }

  @override
  String get raffleNotStarted => 'لم يبدأ';

  @override
  String get raffleScanShort => 'مسح';

  @override
  String get raffleEnded => 'انتهى';

  @override
  String get raffleAppliedSheetTitle => 'لقد اشتركت';

  @override
  String raffleAppliedSheetSubtitle(String title) {
    return 'لقد اشتركت بنجاح في $title';
  }

  @override
  String get raffleAppliedSheetBody =>
      'سيتم الإعلان عن الفائزين عبر إشعار\nتابع هاتفك!';

  @override
  String get raffleAppliedSheetViewButton => 'عرض تفاصيل السحب';

  @override
  String get raffleAlreadyAppliedSheetTitle => 'تم التقديم بالفعل';

  @override
  String get raffleAlreadyAppliedSheetBody =>
      'لقد قدمت بالفعل لهذا السحب اليوم. سيتم الإعلان عن الفائزين عبر إشعار!';

  @override
  String get staffRaffleDrawTitle => 'سحب';

  @override
  String get staffRaffleDrawSubtitle => 'اسحب وتحقق من فائزي السحب';

  @override
  String get staffRoleRaffleScan => 'مسح السحب';

  @override
  String get staffRoleScoreAdmin => 'مشرف النقاط';

  @override
  String get staffScoreAdminTitle => 'مشرف النقاط';

  @override
  String get staffScoreAdminSubtitle => 'امسح الحضور لتعديل نقاطهم';

  @override
  String get scoreAdminScanTitle => 'مشرف النقاط';

  @override
  String get scoreAdminScanHint =>
      'امسح رمز QR الخاص بالحاضر لعرض وتعديل نقاطه';

  @override
  String get scoreAdminUserNameLabel => 'اسم المستخدم';

  @override
  String get scoreAdminTicketTypeLabel => 'نوع التذكرة';

  @override
  String get scoreAdminScoreLabel => 'النقاط';

  @override
  String get scoreAdminAddButton => 'إضافة';

  @override
  String get scoreAdminDeductButton => 'خصم';

  @override
  String get scoreAdminAddingTitle => 'إضافة نقاط؟';

  @override
  String scoreAdminAddingBody(int amount, String name) {
    return 'هل أنت متأكد أنك تريد إضافة $amount نقطة إلى $name';
  }

  @override
  String get scoreAdminDeductingTitle => 'خصم نقاط؟';

  @override
  String scoreAdminDeductingBody(int amount, String name) {
    return 'هل أنت متأكد أنك تريد خصم $amount نقطة من $name';
  }

  @override
  String get scoreAdminScanFailed =>
      'تعذر تحميل نقاط هذا الحاضر. يرجى المحاولة مرة أخرى.';

  @override
  String get scoreAdminUsersTitle => 'مشرف النقاط';

  @override
  String get scoreAdminUsersScanCta => 'مسح';

  @override
  String get scoreAdminUsersSearchHint =>
      'بحث باسم المستخدم أو البريد الإلكتروني أو الهاتف أو الاسم...';

  @override
  String get scoreAdminUsersColumnUsername => 'اسم المستخدم';

  @override
  String get scoreAdminUsersColumnName => 'الاسم';

  @override
  String get scoreAdminUsersEmpty => 'لا يوجد مستخدمون.';

  @override
  String get scoreAdminUsersSearchEmpty => 'لا يوجد مستخدمون يطابقون بحثك.';

  @override
  String get scoreAdminUsersLoadFailed =>
      'تعذر تحميل المستخدمين. يرجى المحاولة مرة أخرى.';

  @override
  String get scoreAdminNoActiveEvent =>
      'لا يوجد حدث نشط حاليًا لتعديل النقاط له.';

  @override
  String get raffleDrawTitle => 'سحب';

  @override
  String get raffleDrawFabLabel => 'اسحب شخصًا محظوظًا';

  @override
  String get raffleDrawTabPool => 'المجموعة';

  @override
  String get raffleDrawTabCards => 'البطاقات';

  @override
  String get raffleDrawSelectRaffle => 'اختر سحبا';

  @override
  String get raffleDrawLoadRafflesFailed => 'تعذّر تحميل السحوبات.';

  @override
  String get raffleDrawNoRaffles => 'لا توجد سحوبات متاحة.';

  @override
  String get raffleDrawLoadPoolFailed => 'تعذّر تحميل المجموعة.';

  @override
  String get raffleDrawEmptyPool => 'لا يوجد أحد في المجموعة بعد.';

  @override
  String raffleDrawPoolSize(int count) {
    return '$count في المجموعة';
  }

  @override
  String get raffleDrawLoadCardsFailed => 'تعذّر تحميل بطاقات السحب.';

  @override
  String get raffleDrawEmptyCards => 'لم يتم سحب فائزين بعد.';

  @override
  String get raffleDrawResolveFailed => 'تعذّر تأكيد هذا الإدخال. حاول مجددًا.';

  @override
  String get raffleDrawDrawFailed => 'تعذّر إتمام السحب. حاول مجددًا.';

  @override
  String get raffleDrawRandomOption => 'سحب عشوائي';

  @override
  String get raffleDrawManualOption => 'سحب يدوي';

  @override
  String get raffleDrawRandomSheetTitle => 'سحب عشوائي';

  @override
  String get raffleDrawManualSheetTitle => 'سحب يدوي';

  @override
  String get raffleDrawPrizeLabel => 'الجائزة';

  @override
  String get raffleDrawNoPrizes => 'لا يوجد جوائز في هذا السحب.';

  @override
  String get raffleDrawCountLabel => 'عدد الفائزين';

  @override
  String get raffleDrawDrawButton => 'اسحب';

  @override
  String get raffleDrawSelectMember => 'اختر عضوًا من المجموعة';

  @override
  String raffleDrawResultTitle(int count) {
    return 'تم سحب $count فائزين';
  }

  @override
  String raffleDrawResultPartial(int requested, int drawn) {
    return 'طلبت $requested، وتم سحب $drawn فقط.';
  }

  @override
  String get raffleDrawStatusDrawn => 'مسحوب';

  @override
  String get raffleDrawVerified => 'تم التحقق';

  @override
  String get raffleDrawUnverified => 'لم يتم التحقق';

  @override
  String get raffleDrawNotWinnable => 'غير قابل للفوز';

  @override
  String get raffleDrawResolveWon => 'فاز';

  @override
  String get raffleDrawResolveLost => 'خسر';

  @override
  String get raffleDrawScanTitle => 'التحقق من الفائز';

  @override
  String get raffleDrawScanHint => 'امسح رمز QR الخاص بتذكرة الفائز';

  @override
  String get raffleDrawScanVerifiedGeneric => 'تم التحقق من التذكرة.';

  @override
  String get raffleDrawScanVerifiedTitle => 'تم التحقق من المشارك';

  @override
  String get raffleDrawScanHolderLabel => 'الحامل';

  @override
  String get raffleDrawSearchHint => 'ابحث بالاسم';

  @override
  String get raffleDrawRafflesSearchHint => 'ابحث عن سحب...';

  @override
  String get raffleDrawRafflesSearchEmpty => 'لا توجد سحوبات تطابق بحثك.';

  @override
  String raffleDrawDrawingFor(String name) {
    return 'السحب لـ $name';
  }

  @override
  String get raffleDrawReportButton => 'إبلاغ';

  @override
  String get raffleDrawReportUnavailable => 'الإبلاغ غير متاح للسحوبات بعد.';

  @override
  String get raffleDrawConfirmWinTitle => 'هل أنت متأكد أن هذا هو الفائز؟';

  @override
  String get raffleDrawConfirmLoseTitle => 'هل أنت متأكد أن هذا الشخص خسر؟';

  @override
  String get raffleDrawConfirmReportTitle => 'هل تريد الإبلاغ عن هذا المشارك؟';

  @override
  String get raffleDrawNoteLabel => 'ملاحظة';

  @override
  String get raffleDrawNoteHint => 'أضف ملاحظة';

  @override
  String get raffleDrawSubmitButton => 'إرسال';

  @override
  String get raffleDrawConfirmNoButton => 'لا';

  @override
  String get raffleDrawToggleRafflesList => 'قائمة الروافل';

  @override
  String get raffleDrawToggleWinnersList => 'قائمة الفائزين';

  @override
  String raffleDrawQtyLabel(int count) {
    return 'الكمية : $count';
  }

  @override
  String get raffleDrawScanInvalidTitle => 'رمز QR غير صالح';

  @override
  String get raffleDrawScanInvalidSubtitle => 'هذا الرمز غير معروف';

  @override
  String get raffleDrawScanNoEntryTitle => 'اسم المستخدم غير صالح';

  @override
  String get raffleDrawScanNoEntrySubtitle =>
      'اسم المستخدم غير صالح أو لم ينضم بعد';

  @override
  String get raffleDrawScanAlreadyWonTitle => 'فاز بهذا السحب بالفعل';

  @override
  String get raffleDrawScanAlreadyWonSubtitle =>
      'فاز هذا الطلب بالفعل بجائزة في هذا السحب. لا يمكن للمشاركة ذاتها الفوز مرتين — اختر فائزًا آخر.';

  @override
  String get raffleDrawScanNextButton => 'المسح التالي';

  @override
  String get raffleDrawStatusReported => 'تم الإبلاغ';

  @override
  String get raffleWinTitle => 'لقد فزت!';

  @override
  String get raffleWinSubtitle => 'تهانينا';

  @override
  String get raffleWinHowItWorks => 'كيف تعمل';

  @override
  String get raffleWinHowItWorksBody =>
      '1. امسح رمز QR الخاص بالسحب للمشاركة.\n2. يتم اختيار الفائز عشوائيًا.\n3. استلم جائزتك من الكشك خلال 30 دقيقة.';

  @override
  String get raffleWinClaimMessage =>
      'لقد فزت! توجه إلى الكشك للاستلام.\nأظهر رمز QR الخاص بك لمسؤول السحب.';

  @override
  String get raffleWinClaimTitle => 'لقد فزت! توجه إلى الكشك للاستلام.';

  @override
  String get raffleWinClaimSubtitle => 'أظهر رمز QR الخاص بك لمسؤول السحب.';

  @override
  String get raffleWinNeedHelp => 'تحتاج مساعدة؟';

  @override
  String get raffleWinContactSupport => 'تواصل مع الدعم';

  @override
  String get errorRafflePrizeExhausted =>
      'لم يعد هناك وحدات متبقية من هذه الجائزة';

  @override
  String get raffleDrawPrizeExhaustedTitle => 'لا توجد جوائز متبقية';

  @override
  String get errorRafflePoolEmpty => 'لا يوجد أحد متاح للسحب حالياً';

  @override
  String get errorRaffleQrInvalid => 'هذا الرمز ليس خاصاً بجناح سحب.';

  @override
  String get errorRaffleNotApplicable =>
      'هذا السحب يختار من جميع الحضور — لا يوجد شيء للانضمام إليه.';

  @override
  String get errorRaffleNotEnteredToday =>
      'يرجى تسجيل حضورك في الفعالية أولاً، ثم انضم إلى السحوبات.';

  @override
  String get errorQuestNotVisible => 'هذه المهمة لم تعد متاحة.';

  @override
  String get errorInvalidQrCode => 'رمز QR غير صالح. يرجى المحاولة مرة أخرى.';

  @override
  String get errorQuestQrMismatch => 'رمز QR هذا خاص بمهمة أخرى.';

  @override
  String get raffleDrawPoolEmptyTitle => 'لا يوجد أحد لسحبه';

  @override
  String get raffleDrawActionErrorTitle => 'فشل الإجراء';

  @override
  String get raffleDrawOkButton => 'الغاء';

  @override
  String get rafflesLoadError => 'تعذر تحميل السحوبات. يرجى المحاولة مرة أخرى.';

  @override
  String get questsPageTitle => 'المهام';

  @override
  String get questsPageSubtitle => 'اكسب نقاطًا أثناء إتمام مهامك';

  @override
  String get questsSearchHint => 'ابحث عن مهمة...';

  @override
  String get questsTabAll => 'كل المهام';

  @override
  String get questsTabFinished => 'المهام المكتملة';

  @override
  String get questsScanButton => 'مسح';

  @override
  String questsClaimButton(int score) {
    return 'احصل على $score';
  }

  @override
  String get questsClaimedButton => 'تم الاستلام';

  @override
  String get questsEmpty => 'لا توجد مهام بعد';

  @override
  String get questsEmptyBody =>
      'تظهر المهام هنا خلال الفعالية. تابعنا قريباً لتبدأ في جمع النقاط.';

  @override
  String get questsEmptyFinished => 'لا توجد مهام مكتملة بعد';

  @override
  String get questsEmptyFinishedBody => 'أكمل مهمة لتراها هنا.';

  @override
  String get questsLoadError => 'تعذّر تحميل المهام. حاول مرة أخرى.';

  @override
  String get questsSearchEmpty => 'لا توجد مهام تطابق بحثك.';

  @override
  String get questsClaimFailed => 'تعذّر استلام هذه المهمة. حاول مرة أخرى.';

  @override
  String get questScanTitle => 'مسح';

  @override
  String get questScanHint => 'ضع رمز QR داخل الإطار';

  @override
  String get questScanSuccessTitle => 'تم المسح بنجاح';

  @override
  String questScanSuccessBody(int score) {
    return '$score نقطة جاهزة الآن للاستلام';
  }

  @override
  String get questClaimPausedTitle => 'تم إيقاف الاستلام مؤقتاً';

  @override
  String get questClaimPausedBody => 'الاستلام موقوف حالياً';

  @override
  String get questScanAlreadyCompletedTitle => 'تم الإكمال مسبقًا';

  @override
  String get questScanAlreadyCompletedBody =>
      'لقد أكملت هذه المهمة مسبقًا اليوم. عد في اليوم التالي للمزيد!';

  @override
  String get homeOpenQuests => 'فتح المهام';

  @override
  String get receiptOrderNo => 'رقم الطلب';

  @override
  String get receiptOrderDate => 'تاريخ الطلب:';

  @override
  String get receiptPaymentMethod => 'طريقة الدفع:';

  @override
  String get receiptTransactionDetails => 'تفاصيل المعاملة';

  @override
  String receiptTicketsCount(int count) {
    return 'التذاكر ($count)';
  }

  @override
  String get receiptPaymentBreakdown => 'تفاصيل الدفع';

  @override
  String receiptSubtotalTickets(int count) {
    return 'المجموع ($count تذاكر)';
  }

  @override
  String get receiptServiceFee => 'رسوم الخدمة';

  @override
  String get receiptProcessingFee => 'رسوم المعالجة';

  @override
  String get receiptRedeemed => 'مسترد';

  @override
  String receiptSavedAmount(String amount) {
    return 'تم توفير $amount';
  }

  @override
  String receiptAccumulativeDiscountLabel(
    String percent,
    String currency,
    String amount,
  ) {
    return 'تراكمي $percent% −$currency $amount';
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
  String get orderStatusSuccess => 'نجاح';

  @override
  String get orderStatusPending => 'قيد الانتظار';

  @override
  String get orderStatusFailed => 'فشل';

  @override
  String get orderStatusCancelled => 'ملغي';

  @override
  String get orderStatusExpired => 'منتهي الصلاحية';

  @override
  String get devicesRevokeSessionFailed => 'تعذّر إزالة الجهاز. حاول مرة أخرى.';

  @override
  String get devicesRevokeAllFailed =>
      'تعذّر تسجيل الخروج من جميع الأجهزة. حاول مرة أخرى.';

  @override
  String get devicesLastActiveLabel => 'آخر نشاط:';

  @override
  String get devicesActiveLabel => 'نشط';

  @override
  String get devicesRevokeButton => 'إزالة';

  @override
  String get devicesIpAddressLabel => 'عنوان IP';

  @override
  String get devicesLastActivityLabel => 'آخر نشاط';

  @override
  String get devicesSessionStartedLabel => 'بدأت الجلسة';

  @override
  String get devicesActiveSessionsLabel => 'الجلسات النشطة';

  @override
  String get notifViewActivation => 'عرض النشاط';

  @override
  String get notifViewRaffle => 'عرض السحب';

  @override
  String get codePushReadyTitle => 'التحديث جاهز';

  @override
  String get codePushReadyBodyRestart =>
      'حمّلنا تحسينات جديدة لتطبيق FWZ. أعد تشغيل التطبيق لتبدأ في استخدامها.';

  @override
  String get codePushReadyBodyReopen =>
      'حمّلنا تحسينات جديدة لتطبيق FWZ. أغلق التطبيق تماماً ثم افتحه مرة أخرى لتبدأ في استخدامها.';

  @override
  String get codePushRequiredTitle => 'إعادة التشغيل مطلوبة';

  @override
  String get codePushRequiredBodyRestart =>
      'إصلاح مهم أصبح جاهزاً. أعد تشغيل FWZ لمتابعة استخدام التطبيق.';

  @override
  String get codePushRequiredBodyReopen =>
      'إصلاح مهم أصبح جاهزاً. أغلق FWZ تماماً ثم افتحه مرة أخرى لمتابعة استخدام التطبيق.';

  @override
  String get codePushRestartNow => 'أعد التشغيل الآن';

  @override
  String get codePushLater => 'لاحقاً';

  @override
  String get codePushGotIt => 'حسناً';

  @override
  String get authGateTitle => 'سجّل الدخول للمتابعة';

  @override
  String get authGateMessage =>
      'أنشئ حساباً مجانياً أو سجّل الدخول لشراء التذاكر والمشاركة في الأنشطة والفوز بالجوائز.';

  @override
  String get authGateLogin => 'تسجيل الدخول';

  @override
  String get authGateSignup => 'إنشاء حساب';

  @override
  String get authGateNotNow => 'ليس الآن';

  @override
  String get guestUnlockTitle => 'افتح التجربة الكاملة';

  @override
  String get guestUnlockMessage =>
      'سجّل الدخول للمشاركة في الأنشطة وإكمال المهام والتقدّم في لوحة الصدارة والدخول في السحوبات.';

  @override
  String get eventsHomeLogin => 'دخول';

  @override
  String get eventsHomeMenu => 'القائمة';

  @override
  String get eventsHomeLanguage => 'اللغة';

  @override
  String get eventsHomeDisplayMode => 'وضع العرض';

  @override
  String get eventsHomeThemeDark => 'داكن';

  @override
  String get eventsHomeThemeLight => 'فاتح';

  @override
  String get eventsHomeLogout => 'تسجيل الخروج';

  @override
  String get eventsHomeAllEvents => 'كل الفعاليات';

  @override
  String get eventsHomeTagLive => 'مباشر الآن';

  @override
  String get eventsHomeTagOnSale => 'التذاكر متاحة';

  @override
  String get eventsHomeTagComingSoon => 'قريباً';

  @override
  String get eventsHomeTagEnded => 'انتهت';

  @override
  String get eventsHomeCtaEnter => 'ادخل الفعالية';

  @override
  String get eventsHomeCtaView => 'عرض الفعالية';

  @override
  String get eventsHomeGetTickets => 'احجز تذكرتك';

  @override
  String get eventsHomeUnitDays => 'أيام';

  @override
  String get eventsHomeUnitHours => 'ساعات';

  @override
  String get eventsHomeUnitMinutes => 'دقائق';

  @override
  String get eventsHomeUnitSeconds => 'ثوانٍ';

  @override
  String get eventsHomeUpcomingTitle => 'الفعاليات القادمة';

  @override
  String get eventsHomeSeeAll => 'عرض الكل';

  @override
  String get eventsHomeShowLess => 'عرض أقل';

  @override
  String get eventsHomeNoUpcoming =>
      'لا توجد فعاليات قادمة حالياً. تابعنا قريباً.';

  @override
  String get eventsHomeStubDate => 'الموعد';

  @override
  String get eventsHomeStubSoon => 'قريباً';

  @override
  String get eventsHomeVenueTba => 'المكان يُعلن لاحقاً';

  @override
  String get eventsHomeOurEventsTitle => 'فعالياتنا';

  @override
  String get eventsHomeFollowUs => 'تابعنا';

  @override
  String get eventsHomeErrorTitle => 'تعذّر تحميل الفعاليات';

  @override
  String get eventsHomeErrorMessage => 'تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get eventsHomeRetry => 'حاول مرة أخرى';

  @override
  String get eventsHomeEmptyTitle => 'لا توجد فعاليات بعد';

  @override
  String get eventsHomeEmptyMessage =>
      'ستظهر الفعاليات الجديدة هنا فور الإعلان عنها.';

  @override
  String get qrGuestTitle => 'رمز QR الخاص بك في انتظارك';

  @override
  String get qrGuestMessage =>
      'سجّل الدخول أو أنشئ حسابًا لعرض رمز QR الخاص بك.';

  @override
  String get guestLoginRegisterCta => 'تسجيل الدخول / إنشاء حساب';

  @override
  String get moreSectionSettings => 'الإعدادات';

  @override
  String get moreSectionGeneral => 'عام';

  @override
  String get moreFwzPlatform => 'منصة\nFWZ';

  @override
  String get moreBackToFwz => 'العودة إلى FWZ';

  @override
  String get profileGuestWelcome => 'مرحباً، ضيف';

  @override
  String get profileGuestSubtitle => 'سجّل الدخول لفتح ترتيبك ورمز QR';

  @override
  String get eventsHomeEntering => 'جارٍ الدخول إلى';

  @override
  String get eventsHomeEnteringLoading => 'جارٍ التحميل…';

  @override
  String eventsHomeEnteringPass(String tier) {
    return 'جارٍ تحميل تذكرة $tier…';
  }

  @override
  String get errorSystemOverloaded =>
      'الخادم مشغول حاليًا. يرجى المحاولة مرة أخرى بعد قليل.';

  @override
  String get serverBusyTitle => 'الخادم مشغول';

  @override
  String get serverBusyRetryShortly => 'يرجى المحاولة مرة أخرى بعد قليل.';

  @override
  String errorSystemOverloadedWithTime(String seconds) {
    return 'الخادم مشغول حاليًا. يرجى المحاولة مرة أخرى بعد $seconds ثانية.';
  }

  @override
  String serverBusyRetryIn(String seconds) {
    return 'يرجى المحاولة مرة أخرى بعد $seconds ثانية.';
  }

  @override
  String get homeLoginRegister => 'تسجيل الدخول / إنشاء حساب';

  @override
  String get staffSelectEventTitle => 'اختر الفعالية';

  @override
  String get staffSelectEventSubtitle =>
      'اختر الفعالية التي تديرها اليوم — يمكنك التبديل في أي وقت من الرئيسية.';

  @override
  String get staffSelectEventFilterAll => 'الكل';

  @override
  String get staffSelectEventFilterLive => 'مباشر';

  @override
  String get staffSelectEventGroupLive => 'مباشر الآن';

  @override
  String get staffSelectEventGroupUpcoming => 'قادمة';

  @override
  String get staffSelectEventStatusLive => 'مباشر الآن';

  @override
  String get staffSelectEventStatusUpcoming => 'قادمة';

  @override
  String get staffSelectEventAssignedNote =>
      'تظهر هنا فقط الفعاليات المعيّن عليها ضمن فريق العمل.';

  @override
  String get staffSelectEventEmpty => 'لا توجد فعاليات مباشرة أو قادمة حاليًا.';

  @override
  String get staffSelectEventEmptyLive => 'لا توجد فعاليات مباشرة حاليًا.';

  @override
  String get staffSelectEventLoadError =>
      'تعذّر تحميل الفعاليات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get staffSelectEventRetry => 'إعادة المحاولة';

  @override
  String get staffCurrentEventLabel => 'تدير الآن';

  @override
  String get staffSwitchEvent => 'تبديل';

  @override
  String get ticketScanCheckpointNotSet => 'حدّد نقطة الدخول';

  @override
  String get ticketScanCheckpointSheetTitle => 'نقطة الدخول';

  @override
  String get ticketScanCheckpointSheetSubtitle =>
      'البوابة التي يمسح منها هذا الجهاز. تُرسَل مع كل عملية دخول.';

  @override
  String get ticketScanCheckpointHint => 'مثال: البوابة A - جنوب';

  @override
  String get ticketScanCheckpointSave => 'حفظ';

  @override
  String get ticketScanCheckpointClear => 'مسح نقطة الدخول';

  @override
  String get qrScannerLooking => 'جارٍ البحث عن رمز QR…';

  @override
  String get qrScannerChecking => 'جارٍ التحقق من الرمز…';

  @override
  String get commonTryAgain => 'حاول مرة أخرى';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonGoToHome => 'العودة إلى الرئيسية';

  @override
  String get commonGuest => 'ضيف';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonClear => 'مسح';

  @override
  String get commonReset => 'إعادة تعيين';

  @override
  String get myTicketsBadgeGift => 'هدية';

  @override
  String get notifViewMore => 'عرض المزيد';

  @override
  String get notifViewLess => 'عرض أقل';

  @override
  String notifMinutesAgo(Object count) {
    return 'منذ $count د';
  }

  @override
  String notifHoursAgo(Object count) {
    return 'منذ $count س';
  }

  @override
  String notifDaysAgo(Object count) {
    return 'منذ $count ي';
  }

  @override
  String get paymentVerifyFailedTitle => 'تعذّر التحقق من الدفع';

  @override
  String get paymentVerifyFailedBody =>
      'ربما تمت معالجة الدفع. اضغط على إعادة المحاولة للتحقق من الحالة.';

  @override
  String get paymentStillProcessing =>
      'لا يزال الدفع قيد المعالجة. يرجى الضغط على إعادة المحاولة بعد قليل.';

  @override
  String get paymentVerifyRetryError =>
      'تعذّر التحقق من الدفع. يرجى الضغط على إعادة المحاولة.';

  @override
  String get paymentStartError => 'تعذّر بدء الدفع. يرجى المحاولة مرة أخرى.';

  @override
  String get paymentNotCompletedError =>
      'تعذّر إتمام الدفع. يرجى المحاولة مرة أخرى.';

  @override
  String get avatarCropTitle => 'قص الصورة';

  @override
  String get avatarCropUsePhoto => 'استخدام الصورة';

  @override
  String get profileUpdateError =>
      'تعذّر تحديث الملف الشخصي. يرجى المحاولة مرة أخرى.';

  @override
  String get pickerNoItems => 'لا توجد عناصر متاحة.';

  @override
  String pickerNoResults(Object query) {
    return 'لا توجد نتائج لـ \"$query\"';
  }

  @override
  String get searchCityHint => 'ابحث عن مدينة...';

  @override
  String get loadingCities => 'جارٍ تحميل المدن...';

  @override
  String get contactVerifyAndUpdate => 'تحقق وحدّث';

  @override
  String get contactSecurityNoticeTitle => 'تنبيه أمني';

  @override
  String get contactSecurityOtp => 'يلزم التحقق برمز OTP لجميع التغييرات';

  @override
  String get contactSecurityLogged => 'يتم تسجيل جميع التحديثات لأسباب أمنية';

  @override
  String get contactSecurityExpiry => 'تنتهي صلاحية رمز التحقق خلال 5 دقائق';

  @override
  String get contactSecurityUnique =>
      'يجب أن يكون البريد الإلكتروني خاصاً بحسابك فقط';

  @override
  String get ordersLoadErrorTitle => 'تعذّر تحميل الطلبات';

  @override
  String get ordersLoadError => 'تعذّر تحميل الطلبات. يرجى المحاولة مرة أخرى.';

  @override
  String get orderLoadErrorTitle => 'تعذّر تحميل الطلب';

  @override
  String get orderDetailsLoadError =>
      'تعذّر تحميل تفاصيل الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get ordersEmptyTitle => 'لا توجد طلبات بعد';

  @override
  String get ordersEmptyBody => 'سيظهر سجل طلباتك هنا.';

  @override
  String get ordersGroupToday => 'اليوم';

  @override
  String get ordersGroupThisWeek => 'هذا الأسبوع';

  @override
  String get ordersGroupThisMonth => 'هذا الشهر';

  @override
  String get ordersGroupEarlier => 'سابقاً';

  @override
  String get ticketsDefaultEventTitle => 'فعالية الرياضات الإلكترونية 2026';

  @override
  String get ticketsDefaultEventDescription =>
      'احصل على تذاكرك لتجربة رياضات إلكترونية لا مثيل لها.';

  @override
  String get ticketsDateTba => 'الموعد يُعلن لاحقاً';

  @override
  String get ticketsSearchHint => 'ابحث عن التذاكر...';

  @override
  String get ticketsPickDate => 'اختر تاريخاً';

  @override
  String get ticketsConfirmRange => 'تأكيد الفترة';

  @override
  String get ticketsFilterTitle => 'تصفية التذاكر';

  @override
  String get ticketsFilterDay => 'اليوم';

  @override
  String get ticketsShowingFor => 'عرض التذاكر لـ ';

  @override
  String get ticketsShowOneResult => 'عرض نتيجة واحدة';

  @override
  String ticketsShowResults(Object count) {
    return 'عرض $count نتائج';
  }

  @override
  String get ticketsDayToday => 'اليوم';

  @override
  String get ticketsDayTomorrow => 'غداً';

  @override
  String get ticketsDayThisWeekend => 'عطلة نهاية هذا الأسبوع';

  @override
  String get ticketsDayCustom => 'تاريخ مخصص';

  @override
  String get ticketsIncludedLabel => 'يشمل:';

  @override
  String get ticketsSeeMore => 'عرض المزيد';

  @override
  String get activationLoadError =>
      'تعذّر تحميل هذا النشاط. يرجى المحاولة مرة أخرى.';

  @override
  String get activationsLoadError =>
      'تعذّر تحميل الأنشطة. يرجى المحاولة مرة أخرى.';

  @override
  String get bannersLoadError => 'تعذّر تحميل البانرات.';

  @override
  String get eventLoadError =>
      'تعذّر تحميل بيانات الفعالية. يرجى المحاولة مرة أخرى.';

  @override
  String get ticketsLoadError => 'تعذّر تحميل التذاكر. يرجى المحاولة مرة أخرى.';

  @override
  String get prizesConfirmRequestError =>
      'تعذّر تأكيد طلبك. يرجى المحاولة مرة أخرى.';

  @override
  String get prizesUpdateRequestError =>
      'تعذّر تحديث طلبك. يرجى المحاولة مرة أخرى.';

  @override
  String get prizesCancelRequestError =>
      'تعذّر إلغاء طلبك. يرجى المحاولة مرة أخرى.';

  @override
  String get prizesSaveSelectionError =>
      'تعذّر حفظ اختيارك. يرجى المحاولة مرة أخرى.';

  @override
  String get queueChannelName => 'حالة الطابور';

  @override
  String get queueChannelDescription => 'حالة طابور النشاط المباشرة';

  @override
  String get ticketsRangeFrom => 'من';

  @override
  String get ticketsRangeTo => 'إلى';

  @override
  String get shakeWellCardTitle => 'العب';

  @override
  String get shakeWellCardText =>
      'انطلق بعلبة عملاقة من قمة الجبل. لعبة ثلاثية الأبعاد على هاتفك.';

  @override
  String get shakeWellCardPlay => 'العب الآن';

  @override
  String shakeWellCardBest(String score) {
    return 'أفضل نتيجة: $score';
  }

  @override
  String get shakeWellPause => 'إيقاف مؤقت';

  @override
  String get shakeWellExit => 'العودة إلى FWZ';

  @override
  String get shakeWellSoundOn => 'تشغيل الصوت';

  @override
  String get shakeWellSoundOff => 'إيقاف الصوت';

  @override
  String get shakeWellPlay => 'العب';

  @override
  String get shakeWellModes => 'الأطوار';

  @override
  String get shakeWellHowTo => 'التعليمات';

  @override
  String get shakeWellPrevCan => 'العلبة السابقة';

  @override
  String get shakeWellNextCan => 'العلبة التالية';

  @override
  String get shakeWellFailed => 'تعذّر التحميل. أعد المحاولة';

  @override
  String get shakeWellNo3d => 'هاتفك لا يدعم العرض ثلاثي الأبعاد';

  @override
  String get shakeWellDragHint => 'اسحب للتدوير';

  @override
  String shakeWellCount(String i, String n) {
    return '$i من $n';
  }

  @override
  String shakeWellCanLabel(String can) {
    return '$can. اسحب لتدويرها أو اضغط على علبة أخرى لاختيارها';
  }

  @override
  String get shakeWellSeeTitle => 'سبع علب على مضمار ثلجي عند الغروب';

  @override
  String get shakeWellSeeRun => 'الجولة كما تُرى من خلف المتسابق';

  @override
  String get shakeWellPaused => 'متوقفة';

  @override
  String get shakeWellPausedText => 'العلبة تحتفظ بضغطها.';

  @override
  String get shakeWellResume => 'متابعة';

  @override
  String get shakeWellRestart => 'إعادة';

  @override
  String get shakeWellMenu => 'القائمة';

  @override
  String get shakeWellClose => 'إغلاق';

  @override
  String get shakeWellResult => 'النتيجة';

  @override
  String get shakeWellFinish => 'وصلت!';

  @override
  String get shakeWellCrushed => 'انسحقت!';

  @override
  String get shakeWellNewBest => 'رقم جديد';

  @override
  String get shakeWellGoAgain => 'مرة أخرى';

  @override
  String get shakeWellLineMedal => 'رجّتها الطريق، لكنها وصلت سليمة.';

  @override
  String get shakeWellLineSlow => 'كان الوقت أسرع منك هذه المرة.';

  @override
  String get shakeWellLineNoTime => 'لا يُحسب الوقت قبل خط النهاية.';

  @override
  String get shakeWellLineCrushed => 'ثلاثة انبعاجات. إلى إعادة التدوير.';

  @override
  String get shakeWellGold => 'ميدالية ذهبية';

  @override
  String get shakeWellSilver => 'ميدالية فضية';

  @override
  String get shakeWellBronze => 'ميدالية برونزية';

  @override
  String get shakeWellDistance => 'المسافة';

  @override
  String get shakeWellCans => 'العلب';

  @override
  String get shakeWellRolls => 'اللفّات';

  @override
  String get shakeWellBestPop => 'أقوى فتحة';

  @override
  String get shakeWellNone => 'لا يوجد';

  @override
  String get shakeWellBest => 'الأفضل';

  @override
  String get shakeWellNoRun => 'لم تلعب بعد';

  @override
  String get shakeWellSeconds => 'ث';

  @override
  String get shakeWellMetres => 'م';

  @override
  String get shakeWellKmh => 'كم/س';

  @override
  String get shakeWellDentsLabel => 'الانبعاجات، ثلاثة تنهي الجولة';

  @override
  String get shakeWellGaugeLabel => 'الضغط ومضاعف النقاط';

  @override
  String get shakeWellPop => 'افتح';

  @override
  String get shakeWellPopTab => 'افتح العلبة';

  @override
  String get shakeWellJump => 'اقفز';

  @override
  String get shakeWellJumpLabel => 'اقفز، واستمر بالضغط للتحليق';

  @override
  String get shakeWellGlide => 'حلّق';

  @override
  String get shakeWellSteer => 'التوجيه';

  @override
  String get shakeWellSteerText => 'حرّك إبهامك الأيسر.';

  @override
  String get shakeWellHop => 'القفز';

  @override
  String get shakeWellHopText => 'اضغط في أي مكان على النصف الأيمن.';

  @override
  String get shakeWellGlideText => 'استمر بالضغط في الهواء فتنفتح الأجنحة.';

  @override
  String get shakeWellRoll => 'لفّة';

  @override
  String get shakeWellRollText => 'اسحب بسرعة إلى الجانب في الهواء.';

  @override
  String get shakeWellHow1 =>
      'الحركات والهبوط النظيف يرجّان العلبة. ضغط أكثر يعني نقاطًا أكثر.';

  @override
  String get shakeWellHow2 =>
      'افتح العلبة ليتحول الضغط إلى سرعة تحطّم الحواجز والصناديق.';

  @override
  String get shakeWellHow3 => 'الصخور لا تتحطم. ثلاثة انبعاجات وتنسحق العلبة.';

  @override
  String get shakeWellHintSteer => 'حرّك إبهامك الأيسر للتوجيه';

  @override
  String get shakeWellHintHop => 'اضغط على اليمين للقفز';

  @override
  String get shakeWellHintRoll => 'اسحب بسرعة إلى الجانب للّف';

  @override
  String get shakeWellHintGlide => 'اضغط مطوّلًا على اليمين للتحليق';

  @override
  String get shakeWellGo => 'انطلق';

  @override
  String get shakeWellFlat => 'الضغط لا يكفي';

  @override
  String get shakeWellRedline => 'فتحة قصوى';

  @override
  String get shakeWellBurst => 'انفجرت. افتحها أبكر';

  @override
  String get shakeWellGap => 'استمر بالضغط للتحليق';

  @override
  String get shakeWellLid => 'هبطت على الغطاء';

  @override
  String get shakeWellSoft => 'افتح العلبة لتحطيمها';

  @override
  String get shakeWellRock => 'الصخر أقوى';

  @override
  String get shakeWellClean => 'هبوط نظيف';

  @override
  String get shakeWellAgain => 'لفّة أخرى';

  @override
  String get shakeWellGate => 'بوابة';

  @override
  String get shakeWellSmash => 'تحطيم';

  @override
  String get shakeWellNear => 'كادت تلمس!';

  @override
  String get shakeWellCanOriginal => 'مشروب الطاقة';

  @override
  String get shakeWellCanOriginalTaste => 'الأصلي';

  @override
  String get shakeWellCanOriginalLine => 'الذي يعرفه الجميع.';

  @override
  String get shakeWellCanZero => 'زيرو';

  @override
  String get shakeWellCanZeroTaste => 'صفر سكر وسعرات قليلة';

  @override
  String get shakeWellCanZeroLine => 'لا شيء فيها سوى السرعة.';

  @override
  String get shakeWellCanSugarfree => 'من غير سكر';

  @override
  String get shakeWellCanSugarfreeTaste => 'خالية من السكر';

  @override
  String get shakeWellCanSugarfreeLine => 'لا سكر ولا أعذار.';

  @override
  String get shakeWellCanWinter => 'إصدار الشتاء';

  @override
  String get shakeWellCanWinterTaste => 'بطعم البوميلو';

  @override
  String get shakeWellCanWinterLine => 'ألذّ مع الثلج.';

  @override
  String get shakeWellCanSeablue => 'عبوة الأزرق البحري';

  @override
  String get shakeWellCanSeablueTaste => 'كرز وتوت بري';

  @override
  String get shakeWellCanSeablueLine => 'لا بحر في الأفق.';

  @override
  String get shakeWellCanWhite => 'العبوة البيضاء';

  @override
  String get shakeWellCanWhiteTaste => 'جوز الهند والتوت الأزرق';

  @override
  String get shakeWellCanWhiteLine => 'يصعب إيجادها في العاصفة الثلجية.';

  @override
  String get shakeWellCanPurple => 'العبوة البنفسجية';

  @override
  String get shakeWellCanPurpleTaste => 'توت الأساي';

  @override
  String get shakeWellCanPurpleLine => 'تبدو سريعة وهي واقفة.';

  @override
  String get shakeWellModeDescent => 'النزول';

  @override
  String get shakeWellModeDescentText =>
      'بلا خط نهاية. السرعة تزداد، وثلاثة انبعاجات تنهي الجولة.';

  @override
  String get shakeWellModeDaily => 'تحدي اليوم';

  @override
  String get shakeWellModeDailyText =>
      'جاذبية أقل ومضمار جديد كل يوم، وهو نفسه للجميع.';

  @override
  String get shakeWellModeTrial => 'سباق الوقت';

  @override
  String get shakeWellModeTrialText =>
      '1,500 م ضد الوقت. الذهب تحت 46 ث، والفضة تحت 49 ث، والبرونز تحت 53 ث.';
}
