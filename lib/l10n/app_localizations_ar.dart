// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navCompany => 'الشركة';

  @override
  String get navVi => 'اسأل Vi';

  @override
  String get navBooks => 'الدفاتر';

  @override
  String get navMore => 'المزيد';

  @override
  String comingSoon(String title) {
    return '$title قيد الإعداد';
  }

  @override
  String get welcomeTitle => 'أنت تدير عملك.';

  @override
  String get welcomeBody =>
      'الرخص وضريبة القيمة المضافة والرواتب والدفاتر لنشاطك في الإمارات، مع Vi للإجابة عن أسئلتك.';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get haveAccount => 'لدي حساب بالفعل';

  @override
  String get back => 'رجوع';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get checkEmail => 'تحقق من بريدك';

  @override
  String codeSentTo(String email) {
    return 'أرسلنا رمزًا من 6 أرقام إلى $email.';
  }

  @override
  String get emailYouCode => 'سنرسل رمزًا إلى بريدك. لا حاجة إلى كلمة مرور.';

  @override
  String get workEmail => 'البريد الإلكتروني للعمل';

  @override
  String get sixDigitCode => 'رمز من 6 أرقام';

  @override
  String get verify => 'تحقق';

  @override
  String get sendCode => 'أرسل الرمز';

  @override
  String get errEmail => 'أدخل بريدك الإلكتروني للعمل';

  @override
  String get errCodeFormat => 'أدخل الرمز المكون من 6 أرقام.';

  @override
  String get errTooMany => 'محاولات كثيرة. انتظر دقيقة ثم اطلب رمزًا جديدًا.';

  @override
  String get errSend => 'تعذر إرسال الرمز. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get errWrongCode =>
      'الرمز غير صحيح أو انتهت صلاحيته. اطلب رمزًا جديدًا.';

  @override
  String get errVerify => 'تعذر التحقق من الرمز. حاول مرة أخرى.';

  @override
  String get errGeneric => 'لم ينجح ذلك. تحقق وحاول مرة أخرى.';

  @override
  String get homeTitle => 'ماذا تحتاج اليوم؟';

  @override
  String get askViHint => 'اسأل Vi عن شركتك';

  @override
  String get needsAttention => 'يحتاج إلى انتباهك';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get refresh => 'تحديث';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get talkToAdvisor => 'تواصل مع مختص';

  @override
  String get searchOrAsk => 'ابحث أو اسأل Vi';

  @override
  String get chooseCompany => 'اختر شركة';

  @override
  String get yourCompanies => 'شركاتك';

  @override
  String get licenceExpires => 'انتهاء الرخصة التجارية';

  @override
  String get nothingDue => 'لا شيء مستحق قريباً';

  @override
  String get nothingDueBody => 'لا توجد رخصة تنتهي خلال 90 يوماً.';

  @override
  String get noCompanyTitle => 'لا توجد شركة بعد';

  @override
  String get noCompanyBody => 'أضف شركتك لعرض رخصتها ومواعيدها.';

  @override
  String get offlineTitle => 'أنت غير متصل بالإنترنت';

  @override
  String get offlineBody => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get goneTitle => 'غير موجود';

  @override
  String get goneBody =>
      'هذا العنصر غير موجود هنا. قد يكون تابعاً لشركة أخرى أو تم حذفه.';

  @override
  String get serverTitle => 'تعذّر الوصول إلى AskVi';

  @override
  String get serverBody => 'حاول مرة أخرى بعد دقيقة. بياناتك آمنة.';

  @override
  String get busyTitle => 'انتظر لحظة من فضلك';

  @override
  String get forbiddenTitle => 'تعذّر فتح هذا';

  @override
  String get forbiddenBody => 'لا يمكن لحسابك فتح هذا.';

  @override
  String get signedOutTitle => 'سجّل الدخول مرة أخرى';

  @override
  String get signedOutBody => 'انتهت جلستك.';

  @override
  String get fieldName => 'الشركة';

  @override
  String get fieldPlace => 'جهة الترخيص';

  @override
  String get fieldExpiry => 'انتهاء الرخصة';

  @override
  String get fieldStatus => 'المدة المتبقية';

  @override
  String get notRecorded => 'غير مسجّل';

  @override
  String get expired => 'منتهية';

  @override
  String get navOverview => 'نظرة عامة';

  @override
  String get navSearch => 'البحث';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get navCompliance => 'الامتثال';

  @override
  String get navDocuments => 'المستندات';

  @override
  String get navPeople => 'الأشخاص';

  @override
  String get navRequests => 'الطلبات';

  @override
  String get navInvoices => 'الفواتير';

  @override
  String get navBills => 'فواتير الموردين';

  @override
  String get navExpenses => 'المصروفات';

  @override
  String get navBank => 'البنك';

  @override
  String get navReports => 'التقارير';

  @override
  String get navVat => 'ضريبة القيمة المضافة';

  @override
  String get navCustomers => 'العملاء';

  @override
  String get navPayroll => 'الرواتب';

  @override
  String get navGratuity => 'مكافأة نهاية الخدمة';

  @override
  String get navSupport => 'الدعم';

  @override
  String get navHelp => 'المساعدة والمختصون';

  @override
  String get navTeam => 'الفريق';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get navBilling => 'الباقة والفوترة';

  @override
  String daysLeft(int count) {
    return 'متبقي $count يوم';
  }

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get continueWithApple => 'المتابعة باستخدام Apple';

  @override
  String get twoStepTitle => 'رمز التحقق بخطوتين';

  @override
  String get twoStepBody =>
      'افتح تطبيق المصادقة وأدخل الرمز المكوّن من 6 أرقام الخاص بـ AskVi.';

  @override
  String get errTwoStep =>
      'الرمز غير صحيح. تحقق من تطبيق المصادقة وجرّب أحدث رمز.';

  @override
  String get errGoogle =>
      'لم يكتمل تسجيل الدخول عبر Google. حاول مرة أخرى أو استخدم بريدك.';

  @override
  String get errApple =>
      'لم يكتمل تسجيل الدخول عبر Apple. حاول مرة أخرى أو استخدم بريدك.';

  @override
  String get lockedTitle => 'AskVi مقفل';

  @override
  String get unlock => 'فتح القفل';

  @override
  String get unlockReason => 'افتح قفل AskVi';

  @override
  String get appLock => 'قفل التطبيق';

  @override
  String get appLockBody => 'اطلب البصمة أو الوجه أو رمز المرور عند فتح AskVi.';

  @override
  String get appLockUnavailable =>
      'فعّل قفل الشاشة على هذا الجهاز لاستخدام هذه الميزة.';

  @override
  String get addCompany => 'إضافة شركة';

  @override
  String get addCompanyBody =>
      'ابدأ من رخصتك التجارية أو أدخل البيانات بنفسك. لا تُضاف أي شركة قبل تأكيدك.';

  @override
  String get scanCamera => 'صوّر الرخصة';

  @override
  String get scanCameraBody => 'مستوية وبإضاءة جيدة والصفحة كاملة';

  @override
  String get scanFile => 'اختر ملفاً';

  @override
  String get scanFileBody => 'PDF أو صورة حتى 9 ميجابايت';

  @override
  String get typeItIn => 'أدخل البيانات يدوياً';

  @override
  String get typeItInBody => 'أدخل البيانات بنفسك.';

  @override
  String get scanPrivacy =>
      'لقراءة الرخصة يُرسل الملف إلى مزوّد الذكاء الاصطناعي لدينا، ويُحفظ ضمن مستندات شركتك.';

  @override
  String get scanReading => 'جارٍ قراءة رخصتك. قد يستغرق ذلك حتى دقيقة.';

  @override
  String get scanUnreadable =>
      'تعذّرت قراءة الملف بوضوح. جرّب صورة أوضح أو ملف PDF، أو أدخل البيانات يدوياً.';

  @override
  String get scanNotLicence =>
      'لا يبدو هذا رخصة تجارية إماراتية. اختر ملفاً آخر أو أدخل البيانات يدوياً.';

  @override
  String get scanUnsupported =>
      'اختر ملف PDF أو صورة (JPEG أو PNG أو WebP أو HEIC).';

  @override
  String get scanTooLarge => 'حجم الملف أكبر من 9 ميجابايت. اختر ملفاً أصغر.';

  @override
  String get scanUnavailable =>
      'قراءة المستندات غير متاحة الآن. يمكنك إدخال البيانات يدوياً.';

  @override
  String get scanNotStored =>
      'تعذّر حفظ الملف. يمكنك رفعه لاحقاً من المستندات.';

  @override
  String get checkDetails => 'راجع ما تمت قراءته وصحّح أي خطأ.';

  @override
  String get fieldLegalName => 'الاسم القانوني';

  @override
  String get fieldLegalForm => 'الشكل القانوني';

  @override
  String get fieldLicenceNumber => 'رقم الرخصة';

  @override
  String get fieldRegistrationNumber => 'رقم التسجيل';

  @override
  String get fieldIssueDate => 'تاريخ الإصدار';

  @override
  String get activities => 'الأنشطة';

  @override
  String get confirmAdd => 'تأكيد وإضافة الشركة';

  @override
  String get startAgain => 'البدء من جديد';

  @override
  String get errCompanyName => 'أدخل الاسم القانوني للشركة';

  @override
  String get clear => 'مسح';

  @override
  String get cannotOpen => 'تعذّر فتح هذا الملف على هذا الجهاز.';

  @override
  String get needsAction => 'يتطلب إجراء';

  @override
  String get upcoming => 'قادمة';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get allClear => 'لا شيء يحتاج إلى انتباهك';

  @override
  String get allClearBody => 'ستظهر التواريخ المسجلة هنا قبل موعدها.';

  @override
  String get partialData => 'تعذّر فحص بعض الشركات. قد تكون القائمة ناقصة.';

  @override
  String get details => 'التفاصيل';

  @override
  String get deadlines => 'المواعيد';

  @override
  String get fieldEstablishmentNumber => 'رقم بطاقة المنشأة';

  @override
  String get fieldEstablishmentExpiry => 'انتهاء بطاقة المنشأة';

  @override
  String get upload => 'رفع';

  @override
  String get uploadDocument => 'رفع مستند';

  @override
  String get documentType => 'نوع المستند';

  @override
  String get noDocuments => 'لا توجد مستندات بعد';

  @override
  String get noDocumentsBody => 'ارفع رخصتك وأوراق الشركة الأخرى لحفظها هنا.';

  @override
  String get open => 'فتح';

  @override
  String get delete => 'حذف';

  @override
  String get cancel => 'إلغاء';

  @override
  String get deleteTitle => 'حذف هذا المستند؟';

  @override
  String deleteBody(String name) {
    return 'سيُحذف $name لدى كل من يملك صلاحية على هذه الشركة.';
  }

  @override
  String get uploaded => 'تم رفع المستند';

  @override
  String get moreOnWeb => 'تظهر أحدث 50 فقط. الباقي على askvi.ae.';

  @override
  String get noPeople => 'لا يوجد أشخاص مسجلون';

  @override
  String get noPeopleBody =>
      'يظهر هنا الملاك والمديرون والموظفون. أضفهم عبر «إضافة شخص».';

  @override
  String get newRequest => 'طلب جديد';

  @override
  String get noRequests => 'لا توجد طلبات بعد';

  @override
  String get noRequestsBody =>
      'ابدأ طلباً للحصول على مساعدة مهنية. لا يُشارك شيء مع أي مزوّد قبل تفويضك.';

  @override
  String get requestKind => 'بماذا تحتاج المساعدة؟';

  @override
  String get describeNeed => 'صف ما تحتاجه';

  @override
  String get sendRequest => 'إرسال الطلب';

  @override
  String get youAsked => 'طلبك';

  @override
  String get neededFromYou => 'المطلوب منك';

  @override
  String get updates => 'المستجدات';

  @override
  String get files => 'الملفات';

  @override
  String get yourAnswer => 'إجابتك';

  @override
  String get sendAnswer => 'إرسال الإجابة';

  @override
  String get chooseDocument => 'اختر من مستنداتك';

  @override
  String get answered => 'تم إرسال الإجابة';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get noNotificationsBody => 'تظهر هنا مستجدات طلباتك ومواعيدك.';

  @override
  String get markAllRead => 'تعليم الكل كمقروء';

  @override
  String get unread => 'جديد';

  @override
  String get companyDetails => 'بيانات التواصل للشركة';

  @override
  String get mobileNumber => 'رقم الجوال';

  @override
  String get address => 'العنوان';

  @override
  String get save => 'حفظ';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get teamContacts => 'جهات اتصال الفريق';

  @override
  String get whoHasAccess => 'من لديه صلاحية';

  @override
  String get manageOnWeb => 'تغيير دور شخص ما وصلاحيات الموظفين على askvi.ae.';

  @override
  String get ownerOnly => 'لا يراه إلا مالك الشركة.';

  @override
  String get kindLicence => 'انتهاء الرخصة التجارية';

  @override
  String get kindEstablishment => 'انتهاء بطاقة المنشأة';

  @override
  String get kindPassport => 'انتهاء جواز السفر';

  @override
  String get kindVisa => 'انتهاء تأشيرة الإقامة';

  @override
  String get kindEid => 'انتهاء الهوية الإماراتية';

  @override
  String get kindCt => 'إقرار ضريبة الشركات';

  @override
  String get kindVat => 'إقرار ضريبة القيمة المضافة';

  @override
  String get kindOther => 'تاريخ مسجل';

  @override
  String get docTradeLicence => 'الرخصة التجارية';

  @override
  String get docIncorporation => 'شهادة التأسيس';

  @override
  String get docMoa => 'عقد التأسيس والنظام الأساسي';

  @override
  String get docResolution => 'قرار مجلس الإدارة';

  @override
  String get docPoa => 'توكيل رسمي';

  @override
  String get docShareCert => 'شهادة أسهم';

  @override
  String get docEstablishment => 'بطاقة المنشأة';

  @override
  String get docVat => 'شهادة ضريبة القيمة المضافة';

  @override
  String get docCt => 'شهادة ضريبة الشركات';

  @override
  String get docLease => 'عقد الإيجار أو إيجاري';

  @override
  String get docPassport => 'جواز السفر';

  @override
  String get docEid => 'الهوية الإماراتية';

  @override
  String get docVisa => 'تأشيرة الإقامة';

  @override
  String get docOther => 'مستند آخر';

  @override
  String get reqAmendment => 'تعديل الرخصة';

  @override
  String get reqRenewal => 'تجديد الرخصة';

  @override
  String get reqShareholder => 'تغيير المساهمين';

  @override
  String get reqManager => 'تغيير المدير';

  @override
  String get reqActivity => 'إضافة نشاط';

  @override
  String get reqLiquidation => 'تصفية';

  @override
  String get reqTax => 'دعم الضرائب والامتثال';

  @override
  String get reqDocument => 'دعم المستندات';

  @override
  String get reqOther => 'خدمة مهنية أخرى';

  @override
  String get statusDraft => 'مسودة';

  @override
  String get statusSubmitted => 'تم الإرسال';

  @override
  String get statusAssigned => 'تم التعيين';

  @override
  String get statusWaiting => 'بانتظارك';

  @override
  String get statusProgress => 'قيد التنفيذ';

  @override
  String get statusReview => 'جاهز للمراجعة';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get roleShareholder => 'مساهم';

  @override
  String get roleManager => 'مدير';

  @override
  String get roleDirector => 'عضو مجلس إدارة';

  @override
  String get roleEmployee => 'موظف';

  @override
  String get roleOwner => 'مالك';

  @override
  String get roleUbo => 'المالك المستفيد';

  @override
  String get viNewChat => 'محادثة جديدة';

  @override
  String get viHistory => 'المحادثات السابقة';

  @override
  String get viNoChats => 'لا توجد محادثات سابقة بعد.';

  @override
  String get viScopeTitle => 'اسأل عن';

  @override
  String get viAllCompanies => 'كل الشركات';

  @override
  String get viGeneral => 'سؤال عام';

  @override
  String get viCompanyNote => 'يقرأ Vi سجلات هذه الشركة.';

  @override
  String get viAllNote => 'المواعيد والسجلات في كل شركاتك.';

  @override
  String get viGeneralNote => 'لا تُستخدم سجلات أي شركة.';

  @override
  String get viGreeting => 'كيف يمكنني المساعدة؟';

  @override
  String get viThinking => 'Vi يفكّر';

  @override
  String get viNotSent => 'لم يرد Vi.';

  @override
  String get viAttachFile => 'إرفاق ملف';

  @override
  String get viAttachPhoto => 'التقاط صورة';

  @override
  String get viRemoveFile => 'إزالة الملف';

  @override
  String get viSend => 'إرسال';

  @override
  String get viSuggestDue => 'ما الموعد القادم؟';

  @override
  String get viSuggestExpiry => 'متى تنتهي الرخصة؟';

  @override
  String get viSuggestDocs => 'ما المستندات المتوفرة لدينا؟';

  @override
  String get viSuggestVisa => 'أي تأشيرة تنتهي أولاً؟';

  @override
  String get viSuggestMonth => 'ما المستحق هذا الشهر؟';

  @override
  String get viSuggestRenew => 'كيف أجدد الرخصة التجارية؟';

  @override
  String get viSuggestVat =>
      'متى يجب على الشركة التسجيل في ضريبة القيمة المضافة؟';

  @override
  String get viOpenLinkTitle => 'فتح هذا الرابط؟';

  @override
  String get viOpenLink => 'فتح الرابط';

  @override
  String get viConfirmTitle => 'تأكيد التغيير';

  @override
  String viConfirmLead(String company) {
    return 'أعدّ Vi هذا التغيير لشركة $company. لم يُحفظ شيء بعد.';
  }

  @override
  String viConfirmPayroll(String month) {
    return 'إنشاء مسودة مسير رواتب لشهر $month';
  }

  @override
  String get viConfirmNote =>
      'هذا يبدأ مسودة فقط. الاحتساب والاعتماد والدفع تبقى في الرواتب بضوابطها.';

  @override
  String get viConfirmButton => 'إنشاء المسودة';

  @override
  String get viConfirmDone => 'تم.';

  @override
  String get statusPaid => 'مدفوعة';

  @override
  String get statusOverdue => 'متأخرة';

  @override
  String get statusPartPaid => 'مدفوعة جزئياً';

  @override
  String get statusUnpaid => 'غير مدفوعة';

  @override
  String get statusSaved => 'محفوظة';

  @override
  String get newInvoice => 'فاتورة جديدة';

  @override
  String get noInvoices => 'لا توجد فواتير بعد';

  @override
  String get noInvoicesBody =>
      'تظهر هنا الفواتير التي تنشئها في التطبيق أو الموقع.';

  @override
  String get invoiceTitle => 'الفاتورة';

  @override
  String get notIssued => 'لم تصدر';

  @override
  String get dueOn => 'مستحق';

  @override
  String get lineDescription => 'الوصف';

  @override
  String get lineQuantity => 'الكمية';

  @override
  String get linePrice => 'السعر';

  @override
  String get vatLabel => 'ضريبة القيمة المضافة';

  @override
  String get netAmount => 'قبل الضريبة';

  @override
  String get totalAmount => 'الإجمالي';

  @override
  String get stillOwed => 'المتبقي';

  @override
  String get issueInvoice => 'إصدار الفاتورة';

  @override
  String get issueConfirmTitle => 'إصدار هذه الفاتورة؟';

  @override
  String get issueConfirmBody =>
      'تأخذ رقمها وتدخل في دفاترك. بعد ذلك لا يمكن تعديلها، والتصحيح يتم من الموقع.';

  @override
  String get savedNotIssued => 'محفوظة فقط. لم تدخل دفاترك بعد.';

  @override
  String get invoiceIncomplete =>
      'أدخل العميل، والوصف والكمية والسعر في كل سطر.';

  @override
  String get customerName => 'اسم العميل';

  @override
  String get paymentDue => 'موعد الدفع';

  @override
  String get dueOnReceipt => 'عند الاستلام';

  @override
  String get addLine => 'إضافة سطر';

  @override
  String get removeLine => 'حذف السطر';

  @override
  String get invoiceNotes => 'ملاحظات على الفاتورة (اختياري)';

  @override
  String get saveInvoice => 'حفظ الفاتورة';

  @override
  String get vatStandard => 'ضريبة 5%';

  @override
  String get vatZero => 'نسبة صفرية';

  @override
  String get vatExempt => 'معفاة';

  @override
  String get cashAndBank => 'النقد والبنك';

  @override
  String get owedToYou => 'مستحق لك';

  @override
  String get youOwe => 'مستحق عليك';

  @override
  String get profitThisYear => 'ربح هذا العام';

  @override
  String get noBills => 'لا توجد فواتير موردين بعد';

  @override
  String get noExpenses => 'لا توجد مصروفات بعد';

  @override
  String get noAccounts => 'لا يوجد حساب بنكي أو نقدي بعد';

  @override
  String get statementTitle => 'الحساب';

  @override
  String get balanceLabel => 'الرصيد';

  @override
  String get noEntries => 'لا توجد حركات بعد';

  @override
  String get notYetDue => 'لم يحن موعدها';

  @override
  String get late30 => 'متأخرة 1 إلى 30 يوماً';

  @override
  String get late60 => 'متأخرة 31 إلى 60 يوماً';

  @override
  String get late90 => 'متأخرة 61 إلى 90 يوماً';

  @override
  String get lateOlder => 'متأخرة أكثر من 90 يوماً';

  @override
  String get profitAndLoss => 'الأرباح والخسائر';

  @override
  String get nothingPosted => 'لا توجد قيود في الدفاتر لهذه الفترة بعد.';

  @override
  String get incomeLabel => 'الإيرادات';

  @override
  String get expensesLabel => 'المصروفات';

  @override
  String get profitLabel => 'الربح';

  @override
  String get marginLabel => 'الهامش';

  @override
  String get balanceSheet => 'الميزانية العمومية';

  @override
  String get assetsLabel => 'الأصول';

  @override
  String get liabilitiesLabel => 'الالتزامات';

  @override
  String get equityLabel => 'حقوق الملكية';

  @override
  String get sheetNotBalanced => 'الميزانية العمومية غير متوازنة.';

  @override
  String get vatOnSales => 'ضريبة المبيعات';

  @override
  String get vatToRecover => 'الضريبة القابلة للاسترداد';

  @override
  String get vatPayable => 'الضريبة المستحقة';

  @override
  String get vatSupplies => 'المبالغ قبل الضريبة';

  @override
  String get totalSupplies => 'المبيعات';

  @override
  String get totalPurchases => 'المشتريات';

  @override
  String get vatFileOnWebsite =>
      'هذا ملخص. راجع الإقرار الكامل في الموقع قبل تقديمه للهيئة.';

  @override
  String get addCustomer => 'إضافة عميل';

  @override
  String get noCustomers => 'لا يوجد عملاء بعد';

  @override
  String get emailOptional => 'البريد الإلكتروني (اختياري)';

  @override
  String get phoneOptional => 'الهاتف (اختياري)';

  @override
  String get trnOptional => 'رقم التسجيل الضريبي (اختياري)';

  @override
  String dueInDays(int days) {
    return 'خلال $days يوماً';
  }

  @override
  String get addressLabel => 'العنوان';

  @override
  String get nameAndAddress => 'أدخل اسم العميل وعنوانه.';

  @override
  String get runDraft => 'مسودة';

  @override
  String get runCalculated => 'بانتظار الاعتماد';

  @override
  String get runApproved => 'معتمدة';

  @override
  String get runCorrection => 'تحتاج تصحيحاً';

  @override
  String get chooseMonth => 'اختر الشهر';

  @override
  String get employeesTitle => 'الموظفون';

  @override
  String activeCount(int count) {
    return 'النشطون: $count';
  }

  @override
  String employeeCount(int count) {
    return 'الموظفون: $count';
  }

  @override
  String get startPayroll => 'بدء مسير الرواتب';

  @override
  String get noRuns => 'لا يوجد مسير رواتب بعد';

  @override
  String get wagesDueOn => 'استحقاق الأجور';

  @override
  String get regularPay => 'الراتب والبدلات';

  @override
  String get additions => 'الإضافي والمكافآت';

  @override
  String get deductionsLabel => 'الخصومات';

  @override
  String get netPay => 'صافي الراتب';

  @override
  String get notIncluded => 'غير مشمول';

  @override
  String get calculatePayroll => 'احتساب';

  @override
  String get beforeCalculate =>
      'أدخل العمل الإضافي والمكافآت والخصومات أولاً. الحساب يثبّت الأرقام.';

  @override
  String get approvePayroll => 'اعتماد الرواتب';

  @override
  String approveTitle(String month) {
    return 'اعتماد $month؟';
  }

  @override
  String approveBody(String amount) {
    return 'صافي الرواتب $amount. يُقفل المسير ويُسجل في دفاترك. لا يتم دفع أي مبلغ بهذا.';
  }

  @override
  String get notInBooks => 'تم الاعتماد، لكنه لم يدخل الدفاتر بعد.';

  @override
  String get noEmployees => 'لا يوجد موظفون بعد';

  @override
  String get inactive => 'غير نشط';

  @override
  String get joinedOn => 'تاريخ الالتحاق';

  @override
  String get basicPay => 'الراتب الأساسي';

  @override
  String get housingPay => 'السكن';

  @override
  String get transportPay => 'المواصلات';

  @override
  String get otherPay => 'أخرى';

  @override
  String get gratuityToday => 'المستحق لو غادر الجميع اليوم';

  @override
  String get calculateOne => 'احتساب لشخص واحد';

  @override
  String get notCalculated => 'غير محتسب';

  @override
  String get gratuityRules =>
      'قواعد القانون الاتحادي العامة للقطاع الخاص. لم يؤكدها بعد مستشار قانون العمل.';

  @override
  String get lastDay => 'آخر يوم عمل';

  @override
  String get unpaidDays => 'أيام الإجازة بدون راتب';

  @override
  String get calculate => 'احتساب';

  @override
  String get gratuityDue => 'مكافأة نهاية الخدمة';

  @override
  String get gratuityCapped => 'طُبق الحد الأقصى وهو راتب سنتين أساسي.';

  @override
  String get gratuityIncomplete =>
      'أدخل تاريخ الالتحاق، وآخر يوم بعده، والراتب الأساسي وأيام الإجازة.';

  @override
  String get newTicket => 'تذكرة جديدة';

  @override
  String get noTickets => 'لا توجد تذاكر بعد';

  @override
  String get noTicketsBody => 'اطلب المساعدة من فريق AskVi وتابع الردود هنا.';

  @override
  String get ticketTitle => 'التذكرة';

  @override
  String get ticketSubject => 'الموضوع';

  @override
  String get ticketTopic => 'القسم';

  @override
  String get ticketPriority => 'الأولوية';

  @override
  String get noParticularCompany => 'لا تخص شركة معينة';

  @override
  String get ticketBody => 'بماذا تحتاج المساعدة؟';

  @override
  String get sendTicket => 'إرسال التذكرة';

  @override
  String get ticketIncomplete => 'اكتب الموضوع وصف ما تحتاجه.';

  @override
  String get attachFile => 'إرفاق ملف';

  @override
  String get fileNotAttached => 'أُرسلت رسالتك، لكن لم يُرفق الملف.';

  @override
  String get yourReply => 'ردك';

  @override
  String get sendReply => 'إرسال الرد';

  @override
  String get closeTicket => 'إغلاق التذكرة';

  @override
  String get reopenTicket => 'إعادة فتح التذكرة';

  @override
  String get rateTitle => 'كيف كانت خدمتنا؟';

  @override
  String get rateScale => '1 ضعيف، و5 جيد جداً.';

  @override
  String get sendRating => 'إرسال التقييم';

  @override
  String get you => 'أنت';

  @override
  String get askviTeam => 'فريق AskVi';

  @override
  String get yourTeam => 'فريقك';

  @override
  String ticketMerged(String number) {
    return 'دُمجت هذه التذكرة مع $number.';
  }

  @override
  String get topicBilling => 'الفواتير والخطط';

  @override
  String get topicBooks => 'الدفاتر والفواتير';

  @override
  String get topicCompany => 'الشركة والرخصة';

  @override
  String get topicTechnical => 'شيء لا يعمل';

  @override
  String get topicOther => 'أمر آخر';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String get priorityNormal => 'عادية';

  @override
  String get priorityHigh => 'عالية';

  @override
  String get priorityUrgent => 'عاجلة';

  @override
  String get ticketOpen => 'مفتوحة';

  @override
  String get ticketInProgress => 'قيد المعالجة';

  @override
  String get ticketWaiting => 'بانتظار ردك';

  @override
  String get ticketResolved => 'تم الحل';

  @override
  String get ticketClosed => 'مغلقة';

  @override
  String get helpAskVi => 'اسأل Vi';

  @override
  String get helpAskViBody => 'إجابات سريعة عن شركتك';

  @override
  String get helpAdvisorBody => 'اطلب مساعدة مهنية';

  @override
  String get helpTicketBody => 'أبلغ فريق AskVi بمشكلة';

  @override
  String get contactUs => 'اتصل بنا';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsOfUse => 'شروط الاستخدام';

  @override
  String get noPaidPlan => 'لا توجد خطة مدفوعة';

  @override
  String get planActive => 'فعّالة';

  @override
  String get planTrial => 'تجريبية';

  @override
  String get planEnding => 'تنتهي بنهاية الفترة';

  @override
  String get planPaymentFailed => 'فشل الدفع';

  @override
  String get planEnded => 'انتهت';

  @override
  String get planNotPaid => 'لم يكتمل الدفع';

  @override
  String get billedYearly => 'سنوية';

  @override
  String get billedMonthly => 'شهرية';

  @override
  String get paidUntil => 'مدفوعة حتى';

  @override
  String get updateCard => 'فشلت آخر دفعة. حدّث بطاقتك للاحتفاظ بالخطة.';

  @override
  String get billingOnWebsite => 'افتح الفواتير في الموقع';

  @override
  String get addPerson => 'إضافة شخص';

  @override
  String get editPerson => 'تعديل الشخص';

  @override
  String get personName => 'الاسم الكامل';

  @override
  String get kindPerson => 'فرد';

  @override
  String get kindCompanyOwner => 'شركة';

  @override
  String get rolesLabel => 'الأدوار';

  @override
  String get ownershipLabel => 'نسبة الملكية % (اختياري)';

  @override
  String get jobTitleLabel => 'المسمى الوظيفي (اختياري)';

  @override
  String get nameAndRole => 'أدخل الاسم واختر دورًا واحدًا على الأقل.';

  @override
  String get ownershipRange => 'أدخل نسبة ملكية من 0 إلى 100 أو اتركها فارغة.';

  @override
  String get rolePartner => 'شريك';

  @override
  String get roleInvestor => 'مستثمر';

  @override
  String get roleSignatory => 'مفوض بالتوقيع';

  @override
  String get roleAccountant => 'محاسب';

  @override
  String get roleCompliance => 'مدير الامتثال';

  @override
  String get invitePerson => 'دعوة شخص';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get accessLabel => 'الصلاحية';

  @override
  String get notePartner =>
      'سجلات الشركة والمستندات والأشخاص والضرائب والطلبات، ويمكنه دعوة آخرين. دون المحاسبة.';

  @override
  String get noteManager =>
      'يطّلع على الشركة والأشخاص والتراخيص ويتولى الطلبات.';

  @override
  String get noteAccountant => 'المحاسبة فقط: اطلاع وإنشاء وتعديل.';

  @override
  String get noteCompliance =>
      'التراخيص والمستندات والتذكيرات والضرائب والأشخاص والطلبات.';

  @override
  String get sendInvite => 'إرسال الدعوة';

  @override
  String get enterEmail => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get inviteSent => 'تم إرسال الدعوة.';

  @override
  String get inviteEmailFailed => 'حُفظت الدعوة لكن تعذر إرسال البريد.';

  @override
  String get cancelInvite => 'إلغاء الدعوة';

  @override
  String get cancelInviteTitle => 'إلغاء هذه الدعوة؟';

  @override
  String cancelInviteBody(String who) {
    return 'سيتوقف الرابط المرسل إلى $who عن العمل.';
  }

  @override
  String get removeAccess => 'إزالة الصلاحية';

  @override
  String get removeAccessTitle => 'إزالة الصلاحية؟';

  @override
  String removeAccessBody(String who, String company) {
    return 'لن يتمكن $who بعد الآن من فتح $company.';
  }

  @override
  String get keepIt => 'إبقاء';

  @override
  String get viTeam => 'فريق AskVi';

  @override
  String get searchHint => 'ابحث في الصفحات والشركات أو اسأل Vi';

  @override
  String searchAsk(String text) {
    return 'اسأل Vi: $text';
  }

  @override
  String get searchCompanies => 'الشركات';

  @override
  String get searchPages => 'الصفحات';

  @override
  String get viSpeak => 'اطرح سؤالك صوتيًا';

  @override
  String get viStopSpeaking => 'إيقاف التسجيل';

  @override
  String get viListening => 'أستمع… اضغط إيقاف عند الانتهاء.';

  @override
  String get viHearing => 'أحوّل كلامك إلى نص…';

  @override
  String get viNoMicrophone =>
      'اسمح باستخدام الميكروفون من إعدادات جهازك للتحدث إلى Vi.';

  @override
  String get viNotHeard => 'لم أسمع ذلك. حاول مرة أخرى.';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String deleteCompanies(String names) {
    return 'سيُحذف نهائيًا مع المستندات والدفاتر والرواتب والطلبات: $names';
  }

  @override
  String get deleteOnlyMe => 'سيُحذف حسابك ومحادثاتك. لا تملك أي شركة بمفردك.';

  @override
  String deleteLeaving(String names) {
    return 'ستفقد صلاحية الوصول لكن تبقى: $names';
  }

  @override
  String get deleteWarning =>
      'لا يمكن التراجع عن ذلك. عادةً ما يتعين على الشركات في الإمارات الاحتفاظ بالسجلات المحاسبية لعدة سنوات، لذا نزّل ما تحتاجه أولًا.';

  @override
  String get emailMeCode => 'أرسل لي رمزًا بالبريد';

  @override
  String get emailCodeLabel => 'الرمز المرسل إلى بريدك';

  @override
  String get enterEmailCode => 'أدخل الرمز المكوّن من 6 أرقام من البريد.';

  @override
  String get deleteForGood => 'حذف كل شيء';

  @override
  String get keepAccount => 'الإبقاء على حسابي';

  @override
  String get accountDeleted => 'تم حذف حسابك.';

  @override
  String get deleteStaff => 'يُزيل مسؤول آخر حساب الموظف.';

  @override
  String get deleteUnavailable => 'حذف الحساب غير متاح حاليًا.';

  @override
  String subscribeMonthly(String price) {
    return 'اشترك شهرياً، $price';
  }

  @override
  String subscribeYearly(String price) {
    return 'اشترك سنوياً، $price';
  }

  @override
  String get restorePurchases => 'استعادة المشتريات';

  @override
  String get manageSubscription => 'إدارة الاشتراك';

  @override
  String get autoRenewNote =>
      'يتجدد AskVi Books AI كل شهر أو سنة حتى تلغيه. الدفع يتم عبر Apple. ألغِ قبل التجديد بيوم على الأقل من الاشتراكات في حساب Apple.';

  @override
  String get appleKeepsCharging =>
      'خطتك مدفوعة عبر Apple وسيستمر الخصم حتى تلغيها: الإعدادات، اسمك، الاشتراكات.';

  @override
  String get cancelPlanFirst =>
      'خطتك المدفوعة ما زالت تتجدد بالبطاقة. حذف الحساب لا يوقف الدفع بالبطاقة، لذا ألغِ الخطة أولاً. تبقى سارية حتى نهاية الفترة المدفوعة.';

  @override
  String get recordPayment => 'تسجيل دفعة';

  @override
  String get chooseAccount => 'اختر حساب البنك أو النقد.';

  @override
  String get amountLabel => 'المبلغ';

  @override
  String get dateLabel => 'التاريخ';

  @override
  String get paidInto => 'أودع في';

  @override
  String get paidFrom => 'دُفع من';

  @override
  String get paymentOnlyRecords =>
      'هذا يسجل الدفعة في دفاترك فقط، ولا يحوّل أي أموال.';

  @override
  String get noOpenPeriod =>
      'لا توجد فترة محاسبية مفتوحة. افتح الدفاتر من إعدادات الدفاتر، ثم حاول مرة أخرى.';

  @override
  String get savePdfLabel => 'حفظ PDF';

  @override
  String get pdfSaved => 'تم حفظ ملف PDF.';

  @override
  String get emailDocument => 'إرسال بالبريد';

  @override
  String get messageOptional => 'رسالة (اختياري)';

  @override
  String get sendEmail => 'إرسال';

  @override
  String get creditNote => 'إشعار دائن';

  @override
  String get issueCreditNote => 'إصدار الإشعار الدائن';

  @override
  String get nothingToCredit => 'اختر بندًا واحدًا على الأقل.';

  @override
  String get creditConfirmTitle => 'إصدار هذا الإشعار الدائن؟';

  @override
  String get addBill => 'إضافة فاتورة مورد';

  @override
  String get addExpense => 'إضافة مصروف';

  @override
  String get recordInBooks => 'تسجيل في الدفاتر';

  @override
  String get recordInBooksTitle => 'التسجيل في الدفاتر؟';

  @override
  String get spendIncomplete => 'أدخل المورد والوصف والمبلغ.';

  @override
  String get referenceRule =>
      'رقم فاتورة المورد أو الإيصال: من 2 إلى 30 حرفًا أو رقمًا أو شرطة.';

  @override
  String get receiptNotKept => 'تم الحفظ، لكن تعذر إرفاق الملف.';

  @override
  String get savedRecordNext => 'تم الحفظ. اضغط عليه لتسجيله في الدفاتر.';

  @override
  String get photographReceipt => 'التقاط صورة';

  @override
  String get chooseReceipt => 'اختيار ملف';

  @override
  String get choosePhoto => 'اختيار صورة';

  @override
  String get receiptNotRead =>
      'تعذرت قراءة هذا الملف. جرّب صورة أوضح أو املأ النموذج بنفسك. سيبقى ملفك مرفقاً.';

  @override
  String receiptForeign(String currency) {
    return 'هذا الإيصال بعملة $currency. أدخل المبلغ بالدرهم.';
  }

  @override
  String get readingReceipt => 'جارٍ القراءة…';

  @override
  String get supplierName => 'المورد';

  @override
  String get supplierReference => 'رقم الفاتورة أو الإيصال';

  @override
  String get categoryLabel => 'الفئة';

  @override
  String get vatOutOfScope => 'خارج النطاق';

  @override
  String get amountIncludesVat => 'المبلغ يشمل الضريبة';

  @override
  String get navEstimates => 'عروض الأسعار';

  @override
  String get newEstimate => 'عرض سعر جديد';

  @override
  String get noEstimates => 'لا توجد عروض أسعار بعد';

  @override
  String get estimateSent => 'مُرسل';

  @override
  String get estimateAccepted => 'مقبول';

  @override
  String get estimateDeclined => 'مرفوض';

  @override
  String get estimateExpired => 'منتهي';

  @override
  String get estimateInvoiced => 'أصبح فاتورة';

  @override
  String get addCustomerFirst => 'أضف عميلًا أولًا من صفحة العملاء.';

  @override
  String get markSent => 'تعليم كمُرسل';

  @override
  String get markAccepted => 'تعليم كمقبول';

  @override
  String get markDeclined => 'تعليم كمرفوض';

  @override
  String get makeInvoice => 'تحويل إلى فاتورة';

  @override
  String get openEstimateOnWebsite => 'هذا العرض فيه خصم. افتحه في الموقع.';

  @override
  String get navProducts => 'المنتجات';

  @override
  String get addProduct => 'إضافة منتج أو خدمة';

  @override
  String get noProducts => 'لا توجد منتجات أو خدمات بعد';

  @override
  String get productName => 'الاسم';

  @override
  String get productCode => 'الرمز';

  @override
  String get productType => 'النوع';

  @override
  String get productService => 'خدمة';

  @override
  String get productGoods => 'منتج';

  @override
  String get productIncomplete => 'أدخل الاسم والسعر.';

  @override
  String get optionalLabel => 'اختياري';

  @override
  String get navJournals => 'قيود اليومية';

  @override
  String get newJournal => 'قيد جديد';

  @override
  String get paymentLabel => 'دفعة';

  @override
  String get reversalLabel => 'عكس قيد';

  @override
  String get journalMemo => 'البيان';

  @override
  String get accountLabel => 'الحساب';

  @override
  String get sideLabel => 'الجانب';

  @override
  String get debitLabel => 'مدين';

  @override
  String get creditLabel => 'دائن';

  @override
  String get journalIncomplete => 'اكتب البيان، وحدد حسابًا ومبلغًا لكل سطر.';

  @override
  String get journalUnbalanced => 'يجب أن يتساوى المدين والدائن.';

  @override
  String get postJournal => 'ترحيل القيد';

  @override
  String get postJournalTitle => 'ترحيل هذا القيد؟';

  @override
  String paymentTooMuch(String amount) {
    return 'أدخل مبلغًا لا يتجاوز $amount.';
  }

  @override
  String emailSentTo(String email) {
    return 'أُرسل إلى $email.';
  }

  @override
  String creditConfirmBody(String amount) {
    return 'سيُخصم $amount من هذه الفاتورة. لا يمكن تعديل الإشعار بعد ترحيله.';
  }

  @override
  String recordInBooksBody(String supplier, String amount) {
    return '$supplier، $amount. لا يمكن تعديله بعد التسجيل.';
  }

  @override
  String checkWhatWasRead(String name) {
    return 'راجع ما قُرئ من $name قبل الحفظ.';
  }

  @override
  String postJournalBody(String amount) {
    return '$amount في كل جانب. لا يمكن تعديل القيد بعد ترحيله.';
  }

  @override
  String inDays(int days) {
    return 'خلال $days يومًا';
  }

  @override
  String get addEmployee => 'إضافة موظف';

  @override
  String get editEmployee => 'تعديل الموظف';

  @override
  String get employeeSaved => 'تم حفظ الموظف.';

  @override
  String get enterJoiningDate => 'اختر تاريخ الالتحاق';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get employeeNumber => 'رقم الموظف';

  @override
  String get jobTitle => 'المسمى الوظيفي';

  @override
  String get department => 'القسم';

  @override
  String get nationality => 'الجنسية';

  @override
  String get statusLabel => 'الحالة';

  @override
  String get activeLabel => 'على رأس العمل';

  @override
  String get onNotice => 'في فترة الإشعار';

  @override
  String get jurisdictionLabel => 'الاختصاص';

  @override
  String get mainland => 'البر الرئيسي (وزارة الموارد البشرية)';

  @override
  String get freeZoneFederal => 'منطقة حرة (قانون العمل الاتحادي)';

  @override
  String get difcNo => 'مركز دبي المالي: غير مدعوم';

  @override
  String get adgmNo => 'سوق أبوظبي العالمي: غير مدعوم';

  @override
  String get contractType => 'نوع العقد';

  @override
  String get fullTime => 'دوام كامل';

  @override
  String get partTimeNo => 'دوام جزئي: غير مدعوم';

  @override
  String get temporaryNo => 'مؤقت: غير مدعوم';

  @override
  String get hoursPerDay => 'ساعات العمل في اليوم';

  @override
  String get leaveBalance => 'رصيد الإجازات (أيام)';

  @override
  String get overtimeEligible => 'يستحق العمل الإضافي';

  @override
  String get gratuityEligible => 'يستحق مكافأة نهاية الخدمة';

  @override
  String get pensionApplies => 'يخضع للمعاش التقاعدي';

  @override
  String get altScheme => 'نظام بديل لنهاية الخدمة';

  @override
  String get monthlySalary => 'الراتب الشهري';

  @override
  String get salaryStarts => 'يبدأ هذا الراتب في';

  @override
  String get salaryDateHint =>
      'غيّر التاريخ لإضافة راتب جديد، وأبقه لتصحيح الراتب الحالي.';

  @override
  String get howPaid => 'طريقة دفع راتب الموظف';

  @override
  String get payMethod => 'طريقة الدفع';

  @override
  String get payWpsBank => 'حماية الأجور: حساب بنكي';

  @override
  String get payWpsExchange => 'حماية الأجور: شركة صرافة';

  @override
  String get paySalaryCard => 'حماية الأجور: بطاقة راتب';

  @override
  String get payOutside => 'خارج حماية الأجور (شيك أو نقداً)';

  @override
  String get wpsPersonId => 'رقم الشخص في حماية الأجور (14 رقماً)';

  @override
  String get storedReplace => 'محفوظ. أدخل رقماً جديداً لاستبداله فقط.';

  @override
  String get cardNumber => 'رقم بطاقة الراتب (16 رقماً)';

  @override
  String get ibanLabel => 'رقم الآيبان';

  @override
  String get routingCode => 'رمز التوجيه (9 أرقام)';

  @override
  String get cannotBeIncluded => 'لا يمكن إدراج هذا الموظف في هذا الشهر.';

  @override
  String get includeInRun => 'إدراجه في هذه الرواتب';

  @override
  String get dayOvertime => 'العمل الإضافي النهاري (ساعات)';

  @override
  String get nightOvertime => 'العمل الإضافي الليلي (ساعات)';

  @override
  String get bonusLabel => 'المكافأة';

  @override
  String get extraPayments => 'مدفوعات أخرى';

  @override
  String get addExtra => 'إضافة دفعة';

  @override
  String get addDeduction => 'إضافة خصم';

  @override
  String get deductAdvance => 'استرداد سلفة راتب';

  @override
  String get deductLoan => 'استرداد قرض';

  @override
  String get deductCourt => 'بأمر من المحكمة';

  @override
  String get deductOther => 'أخرى بموافقة خطية';

  @override
  String get authorisationRef => 'مرجع التفويض';

  @override
  String get authorisationOnFile => 'التفويض الخطي محفوظ في الملف';

  @override
  String get numbersOnly => 'أدخل الساعات والأيام والمبالغ بالأرقام.';

  @override
  String get tapToEnter =>
      'اضغط على الموظف لإدخال العمل الإضافي أو المكافأة أو الإجازة غير المدفوعة أو الخصومات.';

  @override
  String get paymentsTitle => 'المدفوعات وملف البنك';

  @override
  String get noMoneyMoves =>
      'لا تدفع AskVi الرواتب ولا تتصل بالبنوك. هذا يسجل ما دفعته فقط.';

  @override
  String get recordedPaid => 'مسجل كمدفوع';

  @override
  String get checkedPaid => 'تم التحقق';

  @override
  String get stillToPay => 'المتبقي للدفع';

  @override
  String get wpsFile => 'ملف حماية الأجور';

  @override
  String get wpsTestOnly =>
      'هذا الملف نموذج تجريبي وليس للتقديم. اطلب من البنك أو الصرافة الصيغة المعتمدة لديهم.';

  @override
  String get downloadWps => 'حفظ الملف التجريبي';

  @override
  String get fileSaved => 'تم حفظ الملف.';

  @override
  String get paymentRecords => 'سجلات الدفع';

  @override
  String get waitingCheck => 'بانتظار التحقق';

  @override
  String get rejectedLabel => 'مرفوض';

  @override
  String get verifyLabel => 'تأكيد التحقق';

  @override
  String get rejectLabel => 'رفض';

  @override
  String get rejectReason => 'سبب الرفض';

  @override
  String get verifyTitle => 'تأكيد هذه الدفعة؟';

  @override
  String verifyBody(String reference, String amount) {
    return 'تؤكد أنك اطلعت على ما يثبت $reference بمبلغ $amount. ثم تُرحّل إلى الحسابات.';
  }

  @override
  String get someoneElseChecks =>
      'أنت من سجل هذه الدفعة، لذا يجب أن يتحقق منها شخص آخر.';

  @override
  String get leaveOut => 'استبعاد';

  @override
  String get bankOrExchange => 'البنك أو شركة الصرافة';

  @override
  String get paymentReference => 'مرجع الدفع';

  @override
  String get amountPaid => 'المبلغ المدفوع';

  @override
  String amountDiffers(String expected) {
    return 'المبلغ يختلف عن $expected. أؤكد أنه صحيح.';
  }

  @override
  String get paymentDeclaration => 'أقر بأن هذه الرواتب دُفعت كما هو مدخل';

  @override
  String get paymentIncomplete =>
      'اختر من دُفع له، وأدخل البنك والمرجع والمبلغ.';

  @override
  String get declareFirst => 'ضع علامة على الإقرار أولاً.';

  @override
  String get confirmDifferenceFirst => 'أكد اختلاف المبلغ أولاً.';

  @override
  String get payrollSettingsOnWebsite =>
      'إعدادات الرواتب وفريقها والتصحيحات على الموقع.';

  @override
  String get paymentFailed => 'فشل الدفع';

  @override
  String get editLabel => 'تعديل';

  @override
  String get removeLabel => 'إزالة';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get editInvoice => 'تعديل الفاتورة';

  @override
  String get editBill => 'تعديل فاتورة المورد';

  @override
  String get editExpense => 'تعديل المصروف';

  @override
  String get editCustomer => 'تعديل العميل';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String removeNamedTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String removeRecordBody(String name) {
    return 'تتم إزالة $name من قوائمك. ويبقى ما سُجل في الدفاتر كما هو.';
  }

  @override
  String get editOnWebsite =>
      'يحتوي هذا السجل على تفاصيل لا يمكن للتطبيق تغييرها. عدّله على الموقع.';

  @override
  String get payslipsTitle => 'قسائم الرواتب';

  @override
  String get payslipDraft =>
      'مسودة: لم تتم الموافقة على هذه الرواتب وقد تتغير.';

  @override
  String get earningsLabel => 'المستحقات';

  @override
  String get totalEarnings => 'إجمالي المستحقات';

  @override
  String get totalDeductions => 'إجمالي الخصومات';

  @override
  String get handHome => 'سعداء برؤيتك';

  @override
  String get handVi => 'اسأل أي شيء';

  @override
  String get handWelcome => 'مرحباً';

  @override
  String get introDatesHand => 'لا تفوّت موعداً';

  @override
  String get introDatesTitle => 'اعرف المستحق قبل موعده';

  @override
  String get introDatesBody =>
      'مواعيد الرخص والإقامات وضريبة القيمة المضافة وضريبة الشركات لشركتك في الإمارات، الأقرب أولاً.';

  @override
  String get introBooksHand => 'أرقام مضبوطة';

  @override
  String get introBooksTitle => 'الحسابات والرواتب في جيبك';

  @override
  String get introBooksBody =>
      'أصدر الفواتير وسجّل المصروفات وراجع الضريبة وجهّز الرواتب. AskVi لا يحوّل أموالك.';

  @override
  String get introViHand => 'فقط اسأل';

  @override
  String get introViTitle => 'يجيبك Vi من سجلاتك';

  @override
  String get introViBody =>
      'اسأل عن موعد أو مستند أو مبلغ، واطلب موظفاً عندما تحتاج.';

  @override
  String get nextLabel => 'التالي';

  @override
  String get skipLabel => 'تخطي';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get turnOn => 'تشغيل';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get goHome => 'إلى الرئيسية';

  @override
  String get setupNotifyTitle => 'السماح بالإشعارات';

  @override
  String get setupNotifyBody =>
      'نذكّرك قبل موعد الرخصة أو الإقامة أو ضريبة القيمة المضافة، وعندما يرد المختص.';

  @override
  String get setupCameraTitle => 'الكاميرا والميكروفون';

  @override
  String get setupCameraBody =>
      'صوّر رخصة أو إيصالًا، وتحدّث إلى Vi بدلًا من الكتابة.';

  @override
  String get allowLabel => 'السماح';

  @override
  String get signOutAsk => 'تسجيل الخروج؟';

  @override
  String get signOutBody => 'ستحتاج إلى رمز جديد من بريدك الإلكتروني للعودة.';

  @override
  String get setupLockTitle => 'تشغيل قفل التطبيق';

  @override
  String get setupBackTitle => 'مرحبًا بعودتك';

  @override
  String get setupBackBody =>
      'شركاتك هنا. انتقل إلى الرئيسية لمتابعة ما بدأته.';

  @override
  String get setupDoneTitle => 'أنت جاهز للبدء';

  @override
  String get setupDoneBody =>
      'أضف شركتك الأولى من رخصتها التجارية. يستغرق ذلك نحو دقيقتين.';

  @override
  String get navLanguage => 'اللغة';

  @override
  String get navAbout => 'حول التطبيق';

  @override
  String get sameAsDevice => 'مثل لغة الجهاز';

  @override
  String versionLabel(String number) {
    return 'الإصدار $number';
  }

  @override
  String get soonestFirst => 'الأقرب أولاً';

  @override
  String get daysUntil => 'يوماً حتى';

  @override
  String get today => 'اليوم';

  @override
  String get recNumber => 'الرقم';

  @override
  String get recDate => 'التاريخ';

  @override
  String get recTotal => 'الإجمالي';

  @override
  String get recCategory => 'الفئة';

  @override
  String get recDue => 'الاستحقاق';

  @override
  String get handBooks => 'أرقامك';

  @override
  String get handPayroll => 'يوم الراتب';

  @override
  String get handGratuity => 'نهاية الخدمة';

  @override
  String get monthlyPay => 'الراتب الشهري';

  @override
  String get grossPay => 'إجمالي الراتب';

  @override
  String get latestRun => 'آخر رواتب';

  @override
  String get handCompany => 'شركتك';

  @override
  String get handCompliance => 'كن مستعداً';

  @override
  String get recRoles => 'الأدوار';

  @override
  String get recOwnership => 'الملكية';

  @override
  String get compSub => 'التواريخ المسجلة، الأقرب أولاً';

  @override
  String get groupHelp => 'المساعدة';

  @override
  String get groupCompany => 'شركتك';

  @override
  String get groupYou => 'أنت';

  @override
  String newCount(int count) {
    return '$count جديد';
  }

  @override
  String get handPlan => 'باقتك';

  @override
  String get handHelp => 'نحن هنا';

  @override
  String get supportSub => 'نرد عادةً خلال يوم عمل.';

  @override
  String get teamSub => 'الأشخاص الذين يمكنهم الدخول إلى هذه الشركة.';

  @override
  String get viComposerHint => 'اسأل عن شركتك';

  @override
  String get groupSecurity => 'الأمان';

  @override
  String get groupAccount => 'الحساب';

  @override
  String get handWelcomeBack => 'أهلاً بعودتك';

  @override
  String get handNearlyThere => 'اقتربنا';

  @override
  String get paymentsShort => 'المدفوعات';

  @override
  String get groupApp => 'التطبيق';

  @override
  String get handSetupNotify => 'لا يفوتك موعد';

  @override
  String get handSetupCamera => 'صوّر وأرسل';

  @override
  String get handSetupLock => 'خصوصيتك أولاً';

  @override
  String get handSetupDone => 'كل شيء جاهز';

  @override
  String get handTwoMinutes => 'دقيقتان فقط';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get moreProfile => 'اسمك ورقم هاتفك';

  @override
  String get profileSaved => 'تم حفظ الملف الشخصي';

  @override
  String get noticeSettingsSub =>
      'اختر ما يرنّ على هاتفك. يظل كل شيء ظاهرًا في التطبيق.';

  @override
  String get noticeDates => 'المواعيد القادمة';

  @override
  String get noticeDatesNote =>
      'الرخص والتأشيرات وضريبة القيمة المضافة وضريبة الشركات';

  @override
  String get noticeRequests => 'الطلبات';

  @override
  String get noticeRequestsNote => 'عندما يحتاج المختص شيئاً أو ينتهي من العمل';

  @override
  String get noticeTickets => 'تذاكر الدعم';

  @override
  String get noticeTicketsNote => 'الردود وتغيّر الحالة';

  @override
  String get updateNeededTitle => 'حدّث AskVi';

  @override
  String get updateNeededBody =>
      'يتوفر إصدار جديد من AskVi. حدّث الآن للمتابعة.';

  @override
  String get maintenanceTitle => 'تحت الصيانة';

  @override
  String get maintenanceBody => 'نعمل على AskVi الآن. حاول مرة أخرى بعد قليل.';

  @override
  String get openAReport => 'فتح تقرير';

  @override
  String get profitAndLossNote => 'الإيرادات والتكاليف هذا العام';

  @override
  String get balanceSheetNote => 'ما تملكه وما عليك';

  @override
  String get receivablesNote => 'المبالغ المستحقة لك حسب العمر';

  @override
  String get payablesNote => 'المبالغ المستحقة عليك حسب العمر';

  @override
  String get owesLabel => 'مستحق';

  @override
  String get moreSupport => 'تذاكر الدعم مع فريق AskVi';

  @override
  String get moreHelp => 'اسأل Vi أو أحد المختصين';

  @override
  String get moreTeam => 'من يمكنه تسجيل الدخول';

  @override
  String get moreBilling => 'خطتك وفواتيرك';

  @override
  String get moreSettings => 'قفل التطبيق وحسابك';

  @override
  String get moreLanguage => 'الإنجليزية أو العربية';

  @override
  String get moreAbout => 'الإصدار والشروط والخصوصية';

  @override
  String get tapToAnswer => 'اضغط للإجابة';

  @override
  String get waitingLabel => 'بانتظارك';

  @override
  String get todayLabel => 'اليوم';

  @override
  String get yesterdayLabel => 'أمس';

  @override
  String get earlierLabel => 'سابقًا';

  @override
  String get ticketsOpen => 'المفتوحة';

  @override
  String get ticketsClosed => 'المغلقة';

  @override
  String get openSourceLicences => 'تراخيص المصادر المفتوحة';

  @override
  String get sendNewCode => 'أرسل رمزًا جديدًا';

  @override
  String get newCodeSent => 'رمز جديد في الطريق إليك.';

  @override
  String get codeTenMinutes => 'يظل صالحًا لمدة 10 دقائق.';

  @override
  String get setupLockBody =>
      'اطلب بصمة الوجه أو الإصبع أو قفل الشاشة كلما فتحت AskVi لتبقى دفاترك لك وحدك.';

  @override
  String get cameraRowLabel => 'الكاميرا';

  @override
  String get cameraRowSub => 'الرخص والإيصالات';

  @override
  String get micRowLabel => 'الميكروفون';

  @override
  String get micRowSub => 'تحدّث إلى Vi';

  @override
  String get allowNotificationsLabel => 'السماح بالإشعارات';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get createYourAccount => 'أنشئ حسابك';

  @override
  String get createAccountLede =>
      'استخدم بريدك الإلكتروني للعمل. سنرسل إليك رمزًا للتحقق منه.';

  @override
  String get alreadyHaveSignIn => 'لديك حساب بالفعل؟ سجّل الدخول بدلًا من ذلك.';

  @override
  String get errName => 'أدخل اسمك الكامل';

  @override
  String get errMobile => 'أدخل رقم جوال مع رمز الدولة';

  @override
  String get recType => 'النوع';

  @override
  String get recPrice => 'السعر';

  @override
  String get recPhone => 'الهاتف';

  @override
  String get recTrn => 'الرقم الضريبي';

  @override
  String get recSource => 'المصدر';

  @override
  String get handReports => 'كيف تسير أعمالك';

  @override
  String get handVat => 'الضريبة ببساطة';

  @override
  String get handBank => 'أين أموالك';

  @override
  String get recBalance => 'الرصيد';

  @override
  String get recAccount => 'الحساب';

  @override
  String get subjectLabel => 'الموضوع';

  @override
  String emailSubject(String number, String company) {
    return 'فاتورة $number من $company';
  }

  @override
  String get attachedLabel => 'مرفق';

  @override
  String get pdfFile => 'PDF';

  @override
  String get viewLabel => 'عرض';

  @override
  String get downloadLabel => 'تنزيل';

  @override
  String get shareLabel => 'مشاركة';

  @override
  String get renameLabel => 'إعادة تسمية';

  @override
  String get renameTitle => 'إعادة تسمية الملف';

  @override
  String get fileName => 'اسم الملف';

  @override
  String get personLabel => 'الشخص';

  @override
  String get serviceLabel => 'مدة الخدمة';

  @override
  String serviceLength(int years, int months) {
    return '$years سنة و$months شهر';
  }

  @override
  String get done => 'تم';

  @override
  String get notStarted => 'لم يبدأ';

  @override
  String fileSize(double mb) {
    return '$mb م.ب';
  }

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get earlier => 'سابقاً';

  @override
  String get yourAdvisor => 'المختص';

  @override
  String get callUs => 'اتصل بنا';

  @override
  String get askViTitle => 'اسأل Vi';

  @override
  String get aboutAskVi => 'عن AskVi';

  @override
  String get trnLabel => 'الرقم الضريبي';

  @override
  String get nextReturn => 'الإقرار القادم';

  @override
  String get pastReturns => 'الإقرارات السابقة';

  @override
  String get filedOn => 'قُدّم';

  @override
  String get filedLabel => 'مقدَّم';

  @override
  String periodRange(String from, String to) {
    return '$from إلى $to';
  }

  @override
  String get creditReason => 'السبب (اختياري)';

  @override
  String payslipCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قسائم راتب',
      one: 'قسيمة راتب واحدة',
    );
    return '$_temp0';
  }

  @override
  String totalOf(String amount) {
    return 'الإجمالي $amount';
  }

  @override
  String netOf(String amount) {
    return 'الصافي $amount';
  }

  @override
  String get setAsideLabel => 'المبلغ المخصّص';

  @override
  String get notSetYet => 'غير محدد';

  @override
  String get recordSetAside => 'سجّل المبلغ المخصّص';

  @override
  String get setAsideNote =>
      'المبلغ الذي خصصته لمكافأة نهاية الخدمة. تُدخله بنفسك، ولا ينقل AskVi أي أموال.';

  @override
  String get reasonLabel => 'السبب';

  @override
  String get reasonResigned => 'استقال';

  @override
  String get reasonContractEnded => 'انتهى العقد';

  @override
  String get reasonCompanyEnded => 'أنهت الشركة العقد';

  @override
  String get reasonSameAmount =>
      'يُحسب المبلغ بالطريقة نفسها لكل سبب. قد يتغير عند الفصل بسبب مخالفة جسيمة، فاسأل مستشارك.';

  @override
  String get amountBeforeVat => 'المبلغ قبل الضريبة';

  @override
  String get creditTotal => 'إجمالي الإشعار الدائن';

  @override
  String get creditTooMuch => 'المبلغ أكبر من قيمة الفاتورة.';

  @override
  String get expiryOptional => 'تاريخ الانتهاء (اختياري)';

  @override
  String get expiresOn => 'ينتهي';

  @override
  String get messageOnWhatsApp => 'راسلنا على واتساب';

  @override
  String get paymentMethodTitle => 'طريقة الدفع';

  @override
  String cardEnding(String brand, String last4) {
    return '$brand تنتهي بـ $last4';
  }

  @override
  String cardExpires(String month, String year) {
    return 'تنتهي $month/$year';
  }

  @override
  String get invoicesFromAskVi => 'فواتير AskVi';

  @override
  String get payThisMonthOnly =>
      'التغييرات هنا لهذا الشهر فقط، وسجل الموظف يبقى كما هو.';

  @override
  String get navRefer => 'ادعُ واربح';

  @override
  String get moreRefer => 'اربح عندما يدفع من تدعوهم مقابل AskVi';

  @override
  String get handRefer => 'شارك AskVi';

  @override
  String get referJoinSub =>
      'شارك AskVi مع أصحاب الأعمال الآخرين. الانضمام مجاني.';

  @override
  String get referPhoneOptional => 'رقم الجوال (اختياري)';

  @override
  String get referAgree => 'أوافق على شروط برنامج الإحالة';

  @override
  String get referReadTerms => 'اقرأ الشروط';

  @override
  String get referJoin => 'انضم واحصل على رابطي';

  @override
  String get referMustAgree => 'ضع علامة في المربع للموافقة على الشروط.';

  @override
  String get referJoined => 'انضممت. شارك رابطك لتبدأ الربح.';

  @override
  String get referYourLink => 'رابطك';

  @override
  String get referYourCode => 'رمزك';

  @override
  String get copyLabel => 'نسخ';

  @override
  String get copiedLabel => 'تم النسخ';

  @override
  String get referVisits => 'زيارات الرابط';

  @override
  String get referSignedUp => 'سجّلوا';

  @override
  String get referPaying => 'يدفعون';

  @override
  String get referRewards => 'مكافآتك';

  @override
  String referRewardsLine(String pending, String approved, String paid) {
    return 'قيد الانتظار $pending · معتمدة $approved · مدفوعة $paid';
  }

  @override
  String get referPeople => 'الأشخاص الذين دعوتهم';

  @override
  String get referNoPeople => 'لا أحد بعد. شارك رابطك لتبدأ.';

  @override
  String get referStatusSignedUp => 'سجّل';

  @override
  String get referStatusPaid => 'عميل يدفع';

  @override
  String get referStatusRejected => 'غير مؤهل';

  @override
  String get referHow => 'الطريقة';

  @override
  String get referSignedUpOn => 'تاريخ التسجيل';

  @override
  String get referFirstPaid => 'أول دفعة';

  @override
  String get referTheyPaid => 'دفعوا';

  @override
  String get referYourReward => 'مكافأتك';

  @override
  String get referViaLink => 'رابط';

  @override
  String get referViaCode => 'رمز';

  @override
  String get referViaInvite => 'دعوة بالبريد';

  @override
  String get referViaManual => 'أضافه AskVi';

  @override
  String get referOnWeb => 'الموقع';

  @override
  String get referOnAndroid => 'تطبيق أندرويد';

  @override
  String get referOnIos => 'تطبيق آيفون';

  @override
  String get rewardPending => 'قيد الانتظار';

  @override
  String get rewardApproved => 'معتمدة';

  @override
  String get rewardPaid => 'مدفوعة';

  @override
  String get rewardMixed => 'مدفوعة جزئيًا';

  @override
  String get referRule => 'كيف تربح';

  @override
  String get referPaused =>
      'رابطك متوقف مؤقتًا، لذلك لا تُحتسب التسجيلات الجديدة. تواصل مع AskVi إذا احتجت إلى مساعدة.';

  @override
  String referInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُرسلت $count دعوات بالبريد',
      one: 'أُرسلت دعوة واحدة بالبريد',
    );
    return '$_temp0';
  }

  @override
  String get haveCodeTitle => 'لديك رمز إحالة؟';

  @override
  String get haveCodeBody =>
      'إذا عرّفك أحد على AskVi، أدخل رمزه. يمكن إضافة الرمز خلال أول 30 يومًا من التسجيل.';

  @override
  String get referCodeLabel => 'رمز الإحالة';

  @override
  String get applyCode => 'تطبيق';

  @override
  String get referCodeEmpty => 'أدخل الرمز الذي حصلت عليه.';

  @override
  String referredBy(String name) {
    return 'دعاك $name.';
  }

  @override
  String get referAutoLinked => 'تم ربط حسابك بالشخص الذي شارك AskVi معك.';

  @override
  String get totalInDirham => 'الإجمالي بالدرهم';

  @override
  String get discountLabel => 'الخصم';

  @override
  String get discountPercent => 'نسبة مئوية';

  @override
  String get discountAmount => 'مبلغ';

  @override
  String amountsOnSave(String currency) {
    return 'تُحسب المبالغ بعملة $currency عند الحفظ، كما في الموقع.';
  }

  @override
  String get payrollSettings => 'إعدادات الرواتب';

  @override
  String get payrollTeam => 'فريق الرواتب';

  @override
  String get roleFinance => 'مراجع مالي';

  @override
  String get roleAdmin => 'مسؤول الرواتب';

  @override
  String get youLabel => 'أنت';

  @override
  String get invitedTeammate => 'زميل مدعو';

  @override
  String get notOnTeam => 'ليس في فريق الرواتب';

  @override
  String get teamRules =>
      'مسؤول الرواتب يُعدّ المسيّرات، والمالك يعتمدها. مسؤول الرواتب أو المالك يسجّل الدفعات، والمراجع المالي يؤكدها أو يرفضها. لا يمكن لأحد تأكيد دفعة سجّلها بنفسه. يمكن للزميل المدعو أن يكون مسؤول رواتب أو مراجعًا ماليًا، لا مالكًا.';

  @override
  String get companyPayrollDetails => 'بيانات رواتب الشركة';

  @override
  String get salaryBank => 'بنك الرواتب أو وكيل نظام حماية الأجور';

  @override
  String get employerWpsId => 'رقم صاحب العمل في نظام حماية الأجور (13 رقمًا)';

  @override
  String get employerRouting => 'رمز التوجيه لصاحب العمل (9 أرقام)';

  @override
  String get calculationPolicy => 'سياسة الحساب';

  @override
  String get policyNote =>
      'تحتاج هذه السياسات إلى مراجعة تعاقدية وقانونية قبل استخدامها. تغييرها يؤثر على الرواتب التي تحسبها من الآن، ولا يؤثر أبدًا على مسيّر معتمد.';

  @override
  String get dayPayDays => 'عدد الأيام لحساب أجر اليوم';

  @override
  String get dayPayHelp =>
      'يُحسب العمل الإضافي بالساعة والإجازة بدون أجر باليوم بالقسمة على هذا الرقم.';

  @override
  String get deductionWarning => 'تنبيه الخصومات (٪ من الأجور)';

  @override
  String get deductionWarningHelp => 'تنبيه فقط، ولا تُمنع الخصومات أبدًا.';

  @override
  String get dayOtRate => 'معدل العمل الإضافي النهاري';

  @override
  String get nightOtRate => 'معدل العمل الإضافي الليلي';

  @override
  String get onlyOwnerAdminSettings =>
      'يمكن لمالك الرواتب أو مسؤول الرواتب فقط تغيير الإعدادات.';

  @override
  String get settingsSaved => 'تم حفظ الإعدادات.';

  @override
  String get teamSaved => 'تم تحديث فريق الرواتب.';

  @override
  String get payrollRole => 'دور الرواتب';

  @override
  String get removeFromTeam => 'إزالة من الفريق';

  @override
  String get payrollSettingsBody =>
      'رقم صاحب العمل وسياسة الحساب وفريق الرواتب';

  @override
  String get markCorrection => 'وضع علامة: مطلوب تصحيح';

  @override
  String get markedCorrection => 'تم وضع علامة: مطلوب تصحيح.';

  @override
  String get whatToCorrect => 'ما الذي يجب تصحيحه؟';

  @override
  String get correctionRequested => 'التصحيح المطلوب';

  @override
  String get createRevision => 'إنشاء مراجعة مضبوطة';

  @override
  String get reviseTitle => 'إنشاء مراجعة؟';

  @override
  String get reviseBody =>
      'تبقى النسخة المعتمدة كنسخة مستبدلة وتُنشأ مسودة جديدة منها. يعمل هذا فقط ما دامت لا توجد دفعة مسجّلة عليها.';

  @override
  String get revisionCreated =>
      'تم إنشاء المراجعة. النسخة السابقة محفوظة كنسخة مستبدلة.';

  @override
  String get revisionNote =>
      'المراجعة مسموحة فقط عندما لا توجد دفعة مسجّلة على هذا المسيّر، أو عند رفض جميع الدفعات.';

  @override
  String get attachProof => 'إرفاق إثبات الدفع';

  @override
  String get proofOptional =>
      'اختياري. ملف PDF أو PNG أو JPG من بنكك، حتى 5 ميغابايت.';

  @override
  String get proofTypes => 'أرفق ملف PDF أو PNG أو JPG كإثبات.';

  @override
  String get proofTooLarge => 'ملف الإثبات أكبر من 5 ميغابايت.';

  @override
  String get viewProof => 'عرض الإثبات';

  @override
  String get planFreeName => 'Free';

  @override
  String get planStarterName => 'Starter';

  @override
  String get planBusinessName => 'Business';

  @override
  String get planPremiumName => 'Business Plus';

  @override
  String freeMonthBadge(int days) {
    return 'الشهر المجاني · متبقٍ $days يوم';
  }

  @override
  String freeMonthNote(String date) {
    return 'باقة AskVi Business مجانية حتى $date دون الحاجة إلى بطاقة. بعد ذلك تنتقل الشركة إلى الباقة المجانية ما لم تختر باقة.';
  }

  @override
  String get usageThisMonth => 'الاستخدام هذا الشهر';

  @override
  String get usageInvoices => 'الفواتير';

  @override
  String get usageAiRequests => 'طلبات الذكاء الاصطناعي';

  @override
  String get usageAiActions => 'إجراءات الذكاء الاصطناعي';

  @override
  String usageOf(int used, int limit) {
    return '$used من $limit';
  }

  @override
  String usageUnlimited(int used) {
    return '$used مستخدم · غير محدود';
  }

  @override
  String get usageNotIncluded => 'غير مشمول في هذه الباقة';

  @override
  String usageAllUsed(int limit) {
    return 'تم استخدام $limit بالكامل';
  }

  @override
  String usageStaff(int used) {
    return 'تم استخدام $used · بلا حد';
  }

  @override
  String get usageStaffNote => 'حساب موظف: لا تنطبق عليك حدود الباقة.';

  @override
  String usageResets(String date) {
    return 'وصلت إلى الحد. يتجدد في $date. قم بالترقية للحصول على المزيد.';
  }

  @override
  String usageResetsTop(String date) {
    return 'وصلت إلى الحد. يتجدد في $date.';
  }

  @override
  String planWasCancelled(String plan) {
    return 'تم إلغاء باقة $plan الخاصة بك.';
  }

  @override
  String planWasEnded(String plan, String date) {
    return 'انتهت باقة $plan الخاصة بك في $date.';
  }

  @override
  String get aiOnlyUsedUp =>
      'انتهى رصيد الذكاء الاصطناعي فقط. لا يزال بإمكانك القيام بكل ما تشمله باقتك بنفسك يدويًا.';

  @override
  String get aiActionsUsedUp =>
      'انتهت إجراءات الذكاء الاصطناعي فقط. لا يزال بإمكانك طرح الأسئلة على Vi والقيام بكل ما تشمله باقتك بنفسك يدويًا.';

  @override
  String aiResets(String date) {
    return 'يتجدد الذكاء الاصطناعي في $date. قم بالترقية للحصول على المزيد.';
  }

  @override
  String aiResetsTop(String date) {
    return 'يتجدد الذكاء الاصطناعي في $date.';
  }

  @override
  String get firmPlanTitle => 'باقة شركتك المحاسبية';

  @override
  String get firmPlanYourFirm => 'شركتك المحاسبية';

  @override
  String get firmPlanPaused => 'متوقفة مؤقتًا';

  @override
  String firmPlanNote(String firm) {
    return 'تتولى $firm باقتك في AskVi. تواصل معهم إذا احتجت إلى المزيد.';
  }

  @override
  String get upgradePlan => 'ترقية الباقة';

  @override
  String get upgradeTitle => 'ترقية باقتك';

  @override
  String get upgradeBody =>
      'لا يمكن تغيير الباقة من التطبيق. يرجى الترقية من موقع AskVi:';

  @override
  String get upgradeStep1 => 'افتح askvi.ae في المتصفح.';

  @override
  String get upgradeStep2 => 'سجّل الدخول بالحساب نفسه الذي تستخدمه هنا.';

  @override
  String get upgradeStep3 => 'افتح صفحة الفوترة (Billing) واختر باقتك.';

  @override
  String get upgradeAfter => 'بعدها تعمل باقتك الجديدة في التطبيق أيضًا.';

  @override
  String get celebrateTitle => 'تهانينا! باقة Business لك مجانًا';

  @override
  String celebrateBody(String company, String date) {
    return 'لدى $company باقة AskVi Business (199 درهمًا شهريًا) مجانًا حتى $date. لا حاجة إلى بطاقة. استكشف كل شيء:';
  }

  @override
  String get celebrateBadge => 'مجانًا لمدة 30 يومًا';

  @override
  String get celebrateF1 => 'فواتير غير محدودة وضريبة القيمة المضافة والتقارير';

  @override
  String get celebrateF2 => 'الرواتب ونظام حماية الأجور لـ 5 موظفين';

  @override
  String get celebrateF3 => 'سارة وأكاش ورايا: 500 طلب ذكاء اصطناعي شهريًا';

  @override
  String get celebrateF4 => 'مطابقة بنكية بالذكاء الاصطناعي لـ 3 حسابات';

  @override
  String get celebrateF5 => '5 مستخدمين و10 غيغابايت للمستندات';

  @override
  String get startExploring => 'ابدأ الاستكشاف';

  @override
  String get ncEyebrow => 'مرحبًا بك في AskVi';

  @override
  String get ncTitle => 'لنُعدّ شركتك';

  @override
  String get ncLede =>
      'لم تُضِف شركة بعد. أضف بيانات شركتك لاستكشاف كل الميزات: الحسابات وضريبة القيمة المضافة والرواتب وفريق الذكاء الاصطناعي.';

  @override
  String get ncOffer =>
      'تبدأ باقة AskVi Business المجانية لمدة 30 يومًا (199 درهمًا شهريًا) عند إضافة شركتك. لا حاجة إلى بطاقة.';

  @override
  String get ncAddCompany => 'أضف شركتي';

  @override
  String get ncNewCompany => 'ابدأ شركة جديدة في الإمارات';

  @override
  String get ncNothingYet => 'لا شيء هنا بعد. سيمتلئ كل شيء بعد إضافة شركتك.';

  @override
  String get ncCompanies => 'الشركات';

  @override
  String get ncInvoices => 'الفواتير';

  @override
  String get ncEmployees => 'الموظفون';

  @override
  String get ncStep1 => 'أضف شركتك';

  @override
  String get ncStep1Body =>
      'امسح رخصتك التجارية ليقرأ Vi البيانات، أو أدخلها بنفسك. نحو خمس دقائق.';

  @override
  String get ncStep2 => 'استكشف الحسابات والرواتب';

  @override
  String get ncStep2Body =>
      'أرسل الفواتير وتابع ضريبة القيمة المضافة وشغّل الرواتب ونظام حماية الأجور.';

  @override
  String get ncStep3 => 'تعرّف إلى فريق الذكاء الاصطناعي';

  @override
  String get ncStep3Body =>
      'سارة تحافظ على امتثالك، وأكاش يتولى المحاسبة، ورايا تدير الرواتب.';

  @override
  String get ncStartNow => 'ابدأ الآن';

  @override
  String get ncAskFirst => 'اسأل Vi أولًا';

  @override
  String get deleteDraft => 'حذف المسودة';

  @override
  String get deleteDraftConfirm =>
      'حذف مسودة الفاتورة هذه؟ لم تُصدر أبدًا، لذا لن تتغير حساباتك. لا يمكن التراجع عن ذلك.';

  @override
  String get draftDeleted => 'حُذفت المسودة. لم تتغير حساباتك.';

  @override
  String get editDetails => 'تعديل البيانات';

  @override
  String get deleteCompany => 'حذف الشركة';

  @override
  String get deleteCompanyIntro =>
      'أضفت هذه الشركة بالخطأ؟ يمكنك حذفها ما دام لم يُضف إليها شيء بعد.';

  @override
  String deleteCompanyBlocked(String reasons) {
    return 'لا يمكن حذف هذه الشركة هنا لأن لديها $reasons. لا يزال بإمكانك تعديل بياناتها. تواصل مع دعم AskVi إذا لزم حذفها.';
  }

  @override
  String deleteCompanyConfirm(String company) {
    return 'سيؤدي هذا إلى إزالة $company من AskVi. اكتب اسم الشركة للتأكيد.';
  }

  @override
  String get companyDeleted => 'حُذفت الشركة.';

  @override
  String get companySaved => 'تم الحفظ.';

  @override
  String get inboxTitle => 'ملخص البريد';

  @override
  String get inboxHand => 'Vi يقرأ بريدك';

  @override
  String get inboxLede =>
      'كل صباح عند الساعة 8:00 بتوقيت دبي، يقرأ Vi بريدك الجديد ويخبرك بما يحتاج إليك. للقراءة فقط: لا يرسل Vi البريد ولا يحذفه ولا ينقله.';

  @override
  String get inboxUpgrade => 'جزء من باقتي AskVi Business وBusiness Plus';

  @override
  String get inboxConnect => 'ربط صندوق البريد';

  @override
  String get inboxConnecting => 'جارٍ فحص صندوق البريد…';

  @override
  String get inboxEmail => 'البريد الإلكتروني';

  @override
  String get inboxService => 'خدمة البريد';

  @override
  String get inboxPassword => 'كلمة المرور أو كلمة مرور التطبيق';

  @override
  String get inboxServer => 'خادم IMAP';

  @override
  String get inboxPort => 'المنفذ';

  @override
  String get inboxLogin => 'اسم الدخول (إن كان مختلفًا)';

  @override
  String get inboxConsent =>
      'أسمح لـ Vi بقراءة البريد الجديد في هذا الصندوق كل صباح، للقراءة فقط، لكتابة ملخصي. لا يرسل Vi البريد ولا يحذفه ولا ينقله. يُحفظ الملخص فقط. يمكنني فصل الربط في أي وقت.';

  @override
  String get inboxConnected =>
      'تم ربط صندوق البريد. يصلك أول ملخص غدًا عند 8:00، أو اضغط تحقق الآن.';

  @override
  String get inboxCheckNow => 'تحقق الآن';

  @override
  String get inboxChecking => 'Vi يقرأ بريدك…';

  @override
  String get inboxDisconnect => 'فصل';

  @override
  String inboxDisconnectConfirm(String email) {
    return 'إيقاف قراءة Vi لـ $email وحذف كلمة المرور المحفوظة؟';
  }

  @override
  String get inboxFirstSoon =>
      'أول ملخص في الطريق. يُعدّه Vi كل صباح قبل الساعة 8:00.';

  @override
  String get inboxNothing => 'لا شيء يحتاج إليك.';

  @override
  String get inboxNeedsAttention => 'يحتاج إلى انتباه';

  @override
  String get inboxConnectedBadge => 'متصل';

  @override
  String inboxEmailsRead(int count) {
    return 'تمت قراءة $count رسالة جديدة';
  }

  @override
  String get inboxDraftReply => 'صياغة رد مع Vi';

  @override
  String get inboxAddBill => 'إضافة الفاتورة إلى الحسابات';

  @override
  String get inboxAddDeadline => 'إضافة موعد نهائي';

  @override
  String get inboxUrgent => 'عاجل';

  @override
  String get inboxToday => 'اليوم';

  @override
  String get inboxSafety =>
      'للقراءة فقط. يحتفظ Vi بهذا الملخص القصير لا ببريدك، ولا يُرسل شيء أو يُضاف إلى الحسابات حتى تضغط زرًا.';

  @override
  String get catCustomer => 'العملاء';

  @override
  String get catMoney => 'الفواتير والمدفوعات';

  @override
  String get catGovernment => 'الجهات الحكومية والامتثال';

  @override
  String get catStaff => 'الموظفون والرواتب';

  @override
  String get catOther => 'أخرى';

  @override
  String get viApprove => 'موافقة';

  @override
  String get viAttachUploadFile => 'رفع ملف';

  @override
  String get viAttachTakePhoto => 'التقاط صورة';

  @override
  String get viAttachUploadPhoto => 'رفع صورة';

  @override
  String get viAttachFromDocs => 'من مستندات AskVi';

  @override
  String get viDocsTitle => 'مستندات AskVi';

  @override
  String get viDocsSearch => 'ابحث في المستندات';

  @override
  String get viDocsAll => 'الكل';

  @override
  String get viDocsLicence => 'الرخصة';

  @override
  String get viDocsIds => 'جوازات وهويات';

  @override
  String get viDocsContracts => 'عقود';

  @override
  String get viDocsTax => 'الضرائب';

  @override
  String get viDocsOther => 'أخرى';

  @override
  String get viDocsNone => 'لا توجد مستندات مطابقة.';

  @override
  String viDocsAttach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إرفاق $count مستندات',
      one: 'إرفاق مستند واحد',
      zero: 'إرفاق',
    );
    return '$_temp0';
  }

  @override
  String get viDocsAttaching => 'جارٍ الإرفاق…';

  @override
  String get viAttachMenu => 'إضافة ملفات أو صور';

  @override
  String get viReport => 'الإبلاغ عن هذه الإجابة';

  @override
  String get viReportWrong => 'خاطئة أو مضللة';

  @override
  String get viReportOffensive => 'مسيئة أو ضارة';

  @override
  String get viReportOther => 'سبب آخر';

  @override
  String get viReportNote => 'ما المشكلة؟ (اختياري)';

  @override
  String get viReportSend => 'إرسال البلاغ';

  @override
  String get viReportThanks => 'شكرًا، سيراجع فريق AskVi هذه الإجابة.';

  @override
  String get navCreditNotes => 'إشعارات دائنة';

  @override
  String get navPaymentsIn => 'المدفوعات المستلمة';

  @override
  String get navPaymentsOut => 'المدفوعات المسددة';

  @override
  String get navSuppliers => 'الموردون';

  @override
  String get navVendorCredits => 'أرصدة الموردين الدائنة';

  @override
  String get navChart => 'دليل الحسابات';

  @override
  String get navLedger => 'دفتر الأستاذ العام';

  @override
  String get navReconcile => 'مطابقة';

  @override
  String get navPayrollReports => 'تقارير الرواتب';

  @override
  String get navReminders => 'التذكيرات';

  @override
  String get navBooksSettings => 'إعدادات الدفاتر';

  @override
  String get navSecurity => 'أمان تسجيل الدخول';

  @override
  String get navApiKeys => 'مفاتيح API';

  @override
  String get payDraftTitle => 'المسودة الشهرية';

  @override
  String get payDraftBody =>
      'في هذا اليوم من كل شهر يُعدّ AskVi مسودة الرواتب ويرسل بريدًا إلى المالك ومسؤول الرواتب. لا يُعتمد أو يُدفع أي شيء تلقائيًا.';

  @override
  String get payDraftDay => 'يوم الشهر (من 1 إلى 28)';

  @override
  String get payDraftOffHelp => 'اتركه فارغًا لإيقافه.';

  @override
  String get payDraftSave => 'حفظ يوم المسودة';

  @override
  String get payPaidBy => 'طريقة الدفع';

  @override
  String get payGrossMonthly => 'الإجمالي الشهري';

  @override
  String get payViewOnly =>
      'يمكن لمالك الرواتب أو مسؤول الرواتب فقط تعديل الموظفين.';

  @override
  String get payEmployeeTitle => 'الموظف';

  @override
  String get payMissingWps => 'تفاصيل نظام حماية الأجور ناقصة';

  @override
  String get payMissingWpsNote => 'لا يمكن إدراجهم في ملف حماية الأجور';

  @override
  String get payBlocked => 'لا يمكن الدفع لهم في المرحلة الأولى';

  @override
  String get payBlockedNote => 'غير مدعوم بعد';

  @override
  String get payRepRun => 'الرواتب';

  @override
  String get payRepCompare => 'المقارنة مع (الفرق)';

  @override
  String get payRepNone => 'لا شيء';

  @override
  String payRepDraftRun(String month, int version) {
    return '$month · الإصدار $version (مسودة)';
  }

  @override
  String payRepRunLabel(String month, int version) {
    return '$month · الإصدار $version';
  }

  @override
  String get payRepDraftWarn =>
      'هذه الرواتب غير معتمدة. التقارير مُعلَّمة كمسودة وقد تتغير.';

  @override
  String get payRepSummary => 'ملخص الرواتب الشهري';

  @override
  String get payRepEmployeesPaid => 'الموظفون المدفوع لهم';

  @override
  String get payRepBasic => 'الرواتب الأساسية';

  @override
  String get payRepAllowances => 'البدلات الثابتة';

  @override
  String get payRepGrossRegular => 'إجمالي الراتب الثابت';

  @override
  String get payRepOvertime => 'العمل الإضافي';

  @override
  String get payRepBonus => 'المكافآت';

  @override
  String get payRepExtras => 'مدفوعات إضافية';

  @override
  String get payRepUnpaidLeave => 'خصومات الإجازة غير المدفوعة';

  @override
  String get payRepAuthorised => 'الخصومات المصرّح بها';

  @override
  String get payRepTotalDeductions => 'إجمالي الخصومات';

  @override
  String get payRepNet => 'صافي الرواتب';

  @override
  String get payRepDue => 'تاريخ استحقاق الأجور';

  @override
  String get payRepVariance => 'فرق الرواتب';

  @override
  String payRepVs(String now, String before) {
    return '$now مقابل $before';
  }

  @override
  String get payRepChange => 'التغيّر';

  @override
  String get payRepNewPerson => 'جديد';

  @override
  String get payRepTotal => 'الإجمالي';

  @override
  String get payRepNoChange => 'لا تغيير';

  @override
  String get payDrvJoined => 'انضم';

  @override
  String get payDrvNotInCurrent => 'غير موجود في الحالية';

  @override
  String get payDrvSalary => 'تغيّر الراتب';

  @override
  String get payDrvOvertime => 'العمل الإضافي';

  @override
  String get payDrvUnpaidLeave => 'إجازة غير مدفوعة';

  @override
  String get payDrvBonus => 'مكافأة';

  @override
  String get payRepFiles => 'التقارير';

  @override
  String get payRepFilesNote =>
      'يُسجَّل كل تصدير في سجل التدقيق. يُنزَّل ملف حماية الأجور نفسه من صفحة الدفعات.';

  @override
  String get payRepCsv => 'CSV';

  @override
  String get payRepApproveFirst => 'اعتمد أولًا';

  @override
  String get payRepNotYet => 'ليس بعد';

  @override
  String get payRepNoRuns => 'لا توجد دورات رواتب بعد';

  @override
  String get payRepNoRunsBody => 'تظهر قسائم الرواتب والتقارير بعد تشغيل شهر.';

  @override
  String get payRepAllPayslips => 'كل قسائم الرواتب';

  @override
  String get payExpSummary => 'ملخص الرواتب الشهري';

  @override
  String get payExpSummarySub => 'الإجماليات حسب البند للإدارة';

  @override
  String get payExpSalary => 'تفصيل رواتب الموظفين';

  @override
  String get payExpSalarySub =>
      'الأساسي والبدلات والإضافي والمكافأة والخصومات والصافي';

  @override
  String get payExpBank => 'ملخص تعليمات التحويل البنكي';

  @override
  String get payExpBankSub =>
      'من يُدفع له، رقم الآيبان، رمز التوجيه والمبلغ. يحتوي على تفاصيل بنكية.';

  @override
  String get payExpWps => 'تقرير التحقق من ملف حماية الأجور';

  @override
  String get payExpWpsSub => 'فحص المعرّف والآيبان والتوجيه والإجماليات';

  @override
  String get payExpStatus => 'تقرير حالة الدفع';

  @override
  String get payExpStatusSub => 'حالة كل موظف: مُبلَّغ، مُتحقَّق، غير مدفوع';

  @override
  String get payExpUnpaid => 'الموظفون غير المدفوع لهم أو المدفوع لهم جزئيًا';

  @override
  String get payExpUnpaidSub => 'في جميع الرواتب المعتمدة';

  @override
  String get payExpVariance => 'تقرير فروق الرواتب';

  @override
  String get payExpVarianceSub => 'يحتاج إلى دورة رواتب ثانية';

  @override
  String get payExpGratuity => 'التزام مكافأة نهاية الخدمة';

  @override
  String get payExpGratuitySub => 'تقدير حتى اليوم، النظام الاتحادي';

  @override
  String get payExpJournal => 'قيود الرواتب';

  @override
  String get payExpJournalSub => 'كل سطر قيد';

  @override
  String get payExpAudit => 'سجل التدقيق';

  @override
  String get payExpAuditSub => 'كل إجراء، الأحدث أولًا';

  @override
  String get viDeleteChat => 'حذف المحادثة';

  @override
  String get viDeleteChatBody =>
      'سيتم حذف هذه المحادثة ورسائلها من التطبيق والموقع. لا يمكن التراجع عن ذلك.';

  @override
  String get viChatDeleted => 'تم حذف المحادثة.';

  @override
  String viWorkedSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أنجز $count خطوات',
      one: 'أنجز خطوة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get salesAddDiscount => 'إضافة خصم';

  @override
  String get salesWholeQuantity =>
      'يجب أن تكون الكميات أعدادًا صحيحة، كما في الموقع.';

  @override
  String get salesPreparingPdf => 'جارٍ تجهيز ملف PDF. يستغرق ذلك بضع ثوانٍ.';

  @override
  String salesQuoteSubject(String number, String company) {
    return 'عرض سعر $number · $company';
  }

  @override
  String get salesQuoteEmailNote =>
      'هذا عرض سعر فقط. ليس فاتورة ولا يسجل إيرادات أو ذممًا مدينة أو ضريبة.';

  @override
  String get salesNoCreditNotes => 'لا توجد إشعارات دائنة بعد';

  @override
  String get salesNoCreditNotesBody =>
      'لإصدار إشعار، افتح فاتورة صادرة واختر إشعار دائن.';

  @override
  String get salesIssued => 'صادر';

  @override
  String salesAgainstInvoice(String number) {
    return 'مقابل $number';
  }

  @override
  String get salesOpenInvoice => 'فتح الفاتورة';

  @override
  String get salesNoPaymentsIn => 'لم تُستلم أي دفعات بعد';

  @override
  String get salesNoPaymentsInBody => 'سجّل دفعة على فاتورة صادرة.';

  @override
  String get salesNoPaymentsOut => 'لم تُدفع أي دفعات بعد';

  @override
  String get salesNoPaymentsOutBody => 'سجّل دفعة على فاتورة مورد.';

  @override
  String get salesCustomersOwe => 'ما زال العملاء مدينين بـ';

  @override
  String get salesYouStillOwe => 'ما زلت مدينًا بـ';

  @override
  String get salesAppliedTo => 'مطبقة على';

  @override
  String get salesMethod => 'الطريقة';

  @override
  String get salesAddSupplier => 'إضافة مورد';

  @override
  String get salesEditSupplier => 'تعديل المورد';

  @override
  String get salesNoSuppliers => 'لا يوجد موردون بعد';

  @override
  String get salesUsualCategory => 'فئة المصروف المعتادة';

  @override
  String get salesNoSupplierCredits => 'لا توجد أرصدة دائنة من الموردين بعد';

  @override
  String get salesNoSupplierCreditsBody =>
      'سجّل فاتورة مورد أولًا، ثم سجّل رصيد المورد الدائن مقابلها.';

  @override
  String get salesNewSupplierCredit => 'رصيد دائن جديد من مورد';

  @override
  String get salesSupplierCreditIntro =>
      'أرصدة يمنحك إياها الموردون. يخفض الرصيد فاتورة المورد المسجلة وتكلفتها والضريبة التي استرددتها.';

  @override
  String get salesBillLabel => 'فاتورة المورد';

  @override
  String get salesExpenseAccount => 'حساب المصروف';

  @override
  String get salesSupplierCreditDone => 'تم تسجيل رصيد المورد الدائن.';

  @override
  String get salesSupplierCreditConfirm => 'تسجيل هذا الرصيد الدائن من المورد؟';

  @override
  String salesSupplierCreditConfirmBody(String amount) {
    return 'يُخصم $amount من هذه الفاتورة. لا يمكن تعديل رصيد مسجل.';
  }

  @override
  String get salesNoOpenBills => 'لا توجد فواتير موردين برصيد يمكن تخفيضه.';

  @override
  String get salesSeveralReceipts => 'عدة إيصالات';

  @override
  String get salesBulkIntro =>
      'أضف الإيصالات واحدًا تلو الآخر. يُقرأ كل إيصال ثم يُحفظ كمصروف مسودة لتراجعه قبل تسجيله في الدفاتر.';

  @override
  String get salesAddReceipt => 'إضافة إيصال';

  @override
  String salesSaveDrafts(int count) {
    return 'حفظ $count كمسودات';
  }

  @override
  String get salesReceiptIncomplete =>
      'تعذرت قراءة المورد أو رقم الإيصال أو المبلغ. أضف هذا الإيصال وحده.';

  @override
  String salesBulkSaved(int count) {
    return 'تم حفظ $count. راجع كل واحد ثم سجّله في الدفاتر.';
  }

  @override
  String get salesNotSaved => 'لم يُحفظ';

  @override
  String get compRenewed => 'لقد جددت بالفعل';

  @override
  String get compPausedNote =>
      'أخبرتنا أن هذا تم تجديده. التذكيرات متوقفة حتى يتحقق فريقنا. ارفع المستند الجديد ليتم تحديث التاريخ.';

  @override
  String get compRenewedTitle => 'هل جددت بالفعل؟';

  @override
  String get compRenewedBody =>
      'تتوقف التذكيرات لهذا التاريخ حتى يتحقق فريقنا. ارفع المستند الجديد ليتم تحديث التاريخ.';

  @override
  String get compAskHelp => 'اطلب عرض سعر من مزوّدك';

  @override
  String get remTitle => 'تذكيرات قبل انتهاء أي شيء.';

  @override
  String get remSub => 'تواريخ الشركات التي تملكها أو تتابعها.';

  @override
  String get remNoneTitle => 'لا توجد تذكيرات بعد';

  @override
  String get remNoneBody =>
      'تظهر التذكيرات لمالكي الشركات وللأشخاص الذين يختارونهم.';

  @override
  String get remOpenDates => 'التواريخ المفتوحة';

  @override
  String get remNoDates => 'لا توجد تواريخ مفتوحة مسجلة.';

  @override
  String get remEmailKinds => 'التذكيرات التي تصلني بالبريد';

  @override
  String get remSaveChoices => 'حفظ الاختيارات';

  @override
  String get remKindsNote => 'يُطبق ما دامت رسائل التذكير مفعلة في الإعدادات.';

  @override
  String remTeamTitle(String company) {
    return 'أرسل أيضاً إلى هؤلاء الأشخاص بشأن $company';
  }

  @override
  String get remSavePeople => 'حفظ الأشخاص';

  @override
  String get remTeamNote =>
      'يجب على كل شخص أيضاً تفعيل رسائل التذكير في إعداداته.';

  @override
  String get pplEmployees => 'الموظفون';

  @override
  String get pplWindowAll => 'الكل';

  @override
  String pplWindowDays(int days) {
    return '$days يوماً';
  }

  @override
  String get pplNoEmployees => 'لا يوجد موظفون بعد';

  @override
  String get pplNoEmployeesBody =>
      'تظهر تواريخ انتهاء التأشيرة والهوية الإماراتية وبطاقة العمل هنا بعد إضافة الموظفين.';

  @override
  String get pplNoExpiries => 'لا توجد تواريخ انتهاء في هذه الفترة';

  @override
  String get pplNoExpiriesBody =>
      'تظهر تواريخ انتهاء التأشيرة والهوية الإماراتية وبطاقة العمل هنا بعد تسجيلها.';

  @override
  String get pplPassport => 'جواز السفر';

  @override
  String get pplVisa => 'تأشيرة الإقامة';

  @override
  String get pplEid => 'الهوية الإماراتية';

  @override
  String get pplNotApplicable => 'لا ينطبق';

  @override
  String get pplNotProvided => 'غير مقدم';

  @override
  String get pplOnFile => 'محفوظ';

  @override
  String pplExpires(String date) {
    return 'ينتهي في $date';
  }

  @override
  String get pplNoConfirmedExpiry => 'لا يوجد تاريخ انتهاء مؤكد';

  @override
  String get pplIdentity => 'الهوية';

  @override
  String get pplNationality => 'الجنسية';

  @override
  String get pplDob => 'تاريخ الميلاد';

  @override
  String get pplRoleTitle => 'الدور في الشركة';

  @override
  String get pplEmployment => 'التوظيف';

  @override
  String get pplNotEmployee => 'ليس موظفاً';

  @override
  String get pplNoRoles => 'لا توجد أدوار مسجلة';

  @override
  String get pplCorporate => 'كيان اعتباري';

  @override
  String get pplInactive => 'غير نشط';

  @override
  String get pplEnded => 'منتهٍ';

  @override
  String get pplPassportExpiry => 'انتهاء جواز السفر';

  @override
  String get pplVisaExpiry => 'انتهاء تأشيرة الإقامة';

  @override
  String get pplEidExpiry => 'انتهاء الهوية الإماراتية';

  @override
  String get homeOwedToYou => 'المستحق لك';

  @override
  String get homeYouOwe => 'المستحق عليك';

  @override
  String get homeCash => 'النقد';

  @override
  String get homeProfitYear => 'الربح هذا العام';

  @override
  String homeMoneyNote(String company) {
    return '$company، الدفاتر المرحّلة';
  }

  @override
  String get homeMoneyEmpty => 'يظهر عند وجود قيود في الدفاتر';

  @override
  String get homeMoneyTitle => 'المال';

  @override
  String get coRenewSoon => 'جدد قريباً';

  @override
  String get coLicenceRenewsIn => 'يتجدد الترخيص خلال';

  @override
  String get coLicenceExpired => 'انتهى الترخيص';

  @override
  String coDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوماً',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String coDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count يوماً',
      one: 'قبل يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get coToday => 'اليوم';

  @override
  String get coOpenRequests => 'الطلبات المفتوحة';

  @override
  String get coLicenceStatus => 'حالة الترخيص';

  @override
  String get docThisCompany => 'هذه الشركة';

  @override
  String get docAllCompanies => 'كل الشركات';

  @override
  String get bsetProfile => 'ملف النشاط التجاري';

  @override
  String get bsetProfileNote =>
      'تأتي البيانات القانونية من سجل شركتك. لتغييرها، حدّث ملف الشركة.';

  @override
  String get bsetLegalName => 'الاسم القانوني';

  @override
  String get bsetLicenceNo => 'رقم الترخيص التجاري';

  @override
  String get bsetJurisdiction => 'الجهة / الشكل القانوني';

  @override
  String get bsetIncorporated => 'تاريخ التأسيس';

  @override
  String get bsetCurrency => 'العملة';

  @override
  String get bsetCurrencyValue => 'AED · الدرهم الإماراتي';

  @override
  String get bsetContact => 'بيانات الاتصال المطبوعة على الفواتير';

  @override
  String get bsetPhone => 'الهاتف';

  @override
  String get bsetDefaults => 'الإعدادات الافتراضية للفواتير الجديدة';

  @override
  String get bsetDefaultsNote =>
      'تُستخدم عند بدء فاتورة جديدة. يمكنك تغييرها في كل فاتورة.';

  @override
  String get bsetTerms => 'شروط الدفع';

  @override
  String get bsetEmirate => 'الإمارة';

  @override
  String get bsetNoEmirate => 'غير محدد';

  @override
  String get bsetNotes => 'ملاحظات';

  @override
  String get bsetNumbering => 'الترقيم';

  @override
  String get bsetNextNumber => 'رقم الفاتورة التالية';

  @override
  String get bsetNumberNote =>
      'يُعطى الرقم النهائي عند حفظ الفاتورة في الدفاتر.';

  @override
  String get bsetVat => 'ضريبة القيمة المضافة';

  @override
  String get bsetVatRegistered => 'مسجل في ضريبة القيمة المضافة';

  @override
  String get bsetTrn => 'رقم التسجيل الضريبي';

  @override
  String get bsetRegisteredSince => 'مسجل منذ';

  @override
  String get bsetReturnPeriod => 'فترة الإقرار';

  @override
  String get bsetSalesRate => 'نسبة المبيعات الافتراضية';

  @override
  String get bsetStandardRate => 'قياسية 5%';

  @override
  String get bsetCt => 'ضريبة الشركات';

  @override
  String get bsetCtRegistered => 'مسجل في ضريبة الشركات';

  @override
  String get bsetCtTrn => 'رقم ضريبة الشركات';

  @override
  String get bsetNotOnFile => 'غير مسجل';

  @override
  String get bsetAccounting => 'المحاسبة';

  @override
  String get bsetYearStarts => 'بداية السنة المالية';

  @override
  String get bsetYearValue => '1 يناير · مقفل';

  @override
  String get bsetYearNote => 'تغييره يحتاج دعم AskVi';

  @override
  String get bsetBaseCurrency => 'العملة الأساسية';

  @override
  String get bsetBaseCurrencyNote => 'لا يمكن تغييرها بعد وجود قيود';

  @override
  String get bsetAppearance => 'المظهر';

  @override
  String get bsetAppearanceNote =>
      'صمم الفاتورة الضريبية. لا تتغير المبالغ المرحّلة وضريبة القيمة المضافة والقيود.';

  @override
  String get bsetTemplate => 'القالب';

  @override
  String get bsetColour => 'اللون';

  @override
  String get bsetLogo => 'شعار الشركة';

  @override
  String get bsetNoLogo => 'لا يوجد شعار بعد. تظهر الفواتير باسم شركتك.';

  @override
  String get bsetSaveDesign => 'حفظ كافتراضي للشركة';

  @override
  String get bsetOwnerOnly => 'يمكن لمالك الشركة فقط تغيير هذا.';

  @override
  String get bsetFields => 'النشاط وحقول الفاتورة';

  @override
  String get bsetFieldsNote =>
      'اختر نشاطك لإضافة التفاصيل التي يتوقعها عملاؤك مثل أرقام الشاسيه أو بوليصة الشحن أو أسماء المشاريع. لا تغير هذه المبالغ أو الضريبة.';

  @override
  String get bsetIndustry => 'النشاط';

  @override
  String get bsetNoIndustry => 'بدون حزمة نشاط';

  @override
  String bsetSuggested(String name) {
    return '$name (مقترح)';
  }

  @override
  String get bsetOnInvoice => 'على الفاتورة';

  @override
  String get bsetOnLine => 'على كل بند';

  @override
  String get bsetAddField => 'إضافة حقل';

  @override
  String get bsetFieldLabel => 'اسم الحقل';

  @override
  String get bsetFieldWhere => 'المكان';

  @override
  String get bsetSaveFields => 'حفظ الحقول';

  @override
  String get bsetTooManyFields => 'هذا أقصى عدد مسموح من الحقول هناك.';

  @override
  String get secIntro =>
      'متوقف إلا إذا فعّلته. عند تفعيله يطلب AskVi رمزاً من 6 أرقام من تطبيق المصادقة بعد تسجيل الدخول بالبريد أو Google لحماية شركاتك ومستنداتك وبياناتك المحاسبية.';

  @override
  String get secTitle => 'التحقق بخطوتين';

  @override
  String get secOn => 'مفعل · تطبيق المصادقة متصل';

  @override
  String get secOff => 'متوقف · غير مُعد';

  @override
  String get secSetUp => 'إعداد تطبيق المصادقة';

  @override
  String get secAddBackup => 'إضافة تطبيق مصادقة احتياطي';

  @override
  String get secEnrollHelp =>
      'في تطبيق المصادقة، أضف حساباً بمفتاح الإعداد هذا، أو افتحه مباشرة في تطبيق المصادقة على هذا الهاتف.';

  @override
  String get secOpenApp => 'فتح في تطبيق المصادقة';

  @override
  String get secKeyLabel => 'مفتاح الإعداد · احتفظ به سراً';

  @override
  String get secThenCode =>
      'ثم أدخل رمزاً أدناه للإنهاء. لا يصبح الإعداد فعالاً حتى يتم التحقق من الرمز.';

  @override
  String get secCode => 'رمز المصادقة';

  @override
  String get secEnable => 'تفعيل التحقق بخطوتين';

  @override
  String get secEnabled =>
      'التحقق بخطوتين مفعل. يمكنك إضافة تطبيق مصادقة احتياطي أدناه.';

  @override
  String get secPrimary => 'أساسي · متصل';

  @override
  String get secBackup => 'احتياطي · متصل';

  @override
  String get secRemove => 'إزالة تطبيق المصادقة';

  @override
  String get secRemoveHelp =>
      'أدخل رمزاً جديداً لتأكيد الإزالة. إزالة آخر تطبيق مصادقة يوقف التحقق بخطوتين.';

  @override
  String get secConfirmRemove => 'تأكيد الإزالة';

  @override
  String get secRemoved => 'تمت إزالة تطبيق المصادقة.';

  @override
  String get secDiscard => 'تجاهل الإعداد غير المكتمل';

  @override
  String get secCodeSix => 'أدخل الرمز المكون من 6 أرقام من تطبيق المصادقة.';

  @override
  String get secFooter =>
      'احتفظ بتطبيق مصادقة احتياطي قبل تغيير هاتفك. فقدت الوصول؟ جرب تطبيق مصادقة آخر مسجلاً؛ لا يمكن إزالة هذه الحماية بتسجيل الدخول بالبريد وحده.';

  @override
  String secAuthenticatorN(int n) {
    return 'تطبيق المصادقة $n';
  }

  @override
  String get secCopyKey => 'نسخ مفتاح الإعداد';

  @override
  String get secCopied => 'تم النسخ';

  @override
  String get akeyIntro =>
      'اسمح لنظام آخر بإرسال العملاء والفواتير والمصروفات والموظفين إلى AskVi.';

  @override
  String get akeyOwnersOnly => 'يمكن لمالكي الشركات فقط إنشاء المفاتيح';

  @override
  String get akeyOwnersOnlyBody =>
      'اطلب من مالك شركتك إنشاء مفتاح، أو أضف شركتك أولاً.';

  @override
  String get akeyMake => 'إنشاء مفتاح';

  @override
  String get akeyMakeHelp =>
      'يعمل المفتاح لشركة واحدة فقط. كل ما يرسله يُحفظ كأنك أدخلته بنفسك، لذا احتفظ به سراً. يمكنك إزالة المفتاح في أي وقت.';

  @override
  String get akeyCompany => 'الشركة';

  @override
  String get akeyName => 'اسم المفتاح (النظام الذي سيستخدمه)';

  @override
  String get akeyNameHint => 'مثال: متجر Shopify';

  @override
  String get akeyMakeButton => 'إنشاء مفتاح API';

  @override
  String akeyNew(String company) {
    return 'مفتاحك الجديد لـ $company. انسخه الآن: لن يظهر مرة أخرى.';
  }

  @override
  String get akeyCopy => 'نسخ المفتاح';

  @override
  String get akeyYours => 'مفاتيحك';

  @override
  String get akeyNone => 'لا توجد مفاتيح بعد.';

  @override
  String akeyLive(int count) {
    return '$count فعال';
  }

  @override
  String akeyMeta(String made, String used) {
    return 'أُنشئ $made · آخر استخدام $used';
  }

  @override
  String get akeyNever => 'أبداً';

  @override
  String get akeyRemove => 'إزالة';

  @override
  String get akeyRemoveTitle => 'إزالة هذا المفتاح؟';

  @override
  String akeyRemoveBody(String name) {
    return 'يتوقف $name عن العمل فوراً.';
  }

  @override
  String get akeyHowTo => 'طريقة الاستخدام';

  @override
  String akeyHowToBody(String base) {
    return 'أرسل JSON إلى $base مع الترويسة Authorization: Bearer askvi_… المبالغ بالدرهم قبل الضريبة. أضف ترويسة Idempotency-Key لكي تُحفظ الفاتورة أو المصروف المعاد إرسالهما مرة واحدة فقط.';
  }

  @override
  String get akeyNameNeeded => 'أعطِ المفتاح اسماً، مثل النظام الذي سيستخدمه.';

  @override
  String get rptPnlNote => 'الإيرادات ناقص المصروفات';

  @override
  String get rptBsNote => 'الأصول والالتزامات وحقوق الملكية';

  @override
  String get rptCashFlow => 'التدفق النقدي';

  @override
  String get rptCfNote => 'النقد الداخل والخارج';

  @override
  String get rptTrialBalance => 'ميزان المراجعة';

  @override
  String get rptTbNote => 'المدين والدائن لكل حساب';

  @override
  String get rptReceivables => 'الذمم المدينة';

  @override
  String get rptPayables => 'الذمم الدائنة';

  @override
  String get rptLedgerNote => 'حركة الحساب مع الرصيد الجاري';

  @override
  String get rptChartNote => 'الفئات وراء كل رقم';

  @override
  String get rptPeriod => 'الفترة';

  @override
  String get rptPeriodYtd => 'منذ بداية السنة';

  @override
  String get rptPeriodMonth => 'هذا الشهر';

  @override
  String get rptPeriodLastMonth => 'الشهر الماضي';

  @override
  String get rptPeriodLastQuarter => 'الربع الماضي';

  @override
  String get rptPeriodLastYear => 'السنة الماضية';

  @override
  String get rptPeriodCustom => 'اختر التواريخ';

  @override
  String rptAsAt(String date) {
    return 'كما في $date';
  }

  @override
  String get rptUnknown => 'هذا التقرير غير متاح.';

  @override
  String get rptFootnote => 'من القيود المرحّلة فقط. ليس إقرارًا ضريبيًا.';

  @override
  String get rptTbNotBalanced =>
      'ميزان المراجعة غير متوازن. لا تُعرض المجاميع على أنها مدققة.';

  @override
  String get rptTotalIncome => 'إجمالي الإيرادات';

  @override
  String get rptOperatingExpenses => 'المصروفات التشغيلية';

  @override
  String get rptTotalOperatingExpenses => 'إجمالي المصروفات التشغيلية';

  @override
  String get rptNetProfit => 'صافي الربح';

  @override
  String get rptRevenue => 'الإيرادات';

  @override
  String get rptNetMargin => 'هامش الربح الصافي';

  @override
  String get rptTotalAssets => 'إجمالي الأصول';

  @override
  String get rptTotalLiabilities => 'إجمالي الالتزامات';

  @override
  String get rptTotalEquity => 'إجمالي حقوق الملكية';

  @override
  String get rptNetWorth => 'صافي القيمة';

  @override
  String get rptTotalLiabEquity => 'إجمالي الالتزامات وحقوق الملكية';

  @override
  String rptPriorYearsEarnings(String year) {
    return 'أرباح السنوات السابقة (قبل $year)';
  }

  @override
  String rptCurrentYearEarnings(String year) {
    return 'أرباح السنة الحالية ($year حتى اليوم)';
  }

  @override
  String get rptTotals => 'المجاميع';

  @override
  String get rptTotalDebit => 'إجمالي المدين';

  @override
  String get rptTotalCredit => 'إجمالي الدائن';

  @override
  String get rptCashIn => 'النقد الداخل';

  @override
  String get rptCashOut => 'النقد الخارج';

  @override
  String get rptNetChange => 'صافي التغير';

  @override
  String get rptCashAtStart => 'النقد في بداية الفترة';

  @override
  String get rptOperating => 'الأنشطة التشغيلية';

  @override
  String get rptInvesting => 'الأنشطة الاستثمارية';

  @override
  String get rptFinancing => 'الأنشطة التمويلية';

  @override
  String get rptCashReceived => 'النقد المستلم';

  @override
  String get rptCashPaid => 'النقد المدفوع';

  @override
  String get rptOperatingNet => 'صافي النقد من الأنشطة التشغيلية';

  @override
  String get rptInvestingNet => 'صافي النقد من الأنشطة الاستثمارية';

  @override
  String get rptFinancingNet => 'صافي النقد من الأنشطة التمويلية';

  @override
  String get rptNetChangeInCash => 'صافي التغير في النقد';

  @override
  String get rptCashAtEnd => 'النقد في نهاية الفترة';

  @override
  String get rptTotalReceivable => 'إجمالي المستحق لك';

  @override
  String get rptTotalPayable => 'إجمالي المستحق عليك';

  @override
  String get rptPastDue => 'متأخر السداد';

  @override
  String get rptPaidAheadCustomers =>
      'مدفوعات مقدمة من العملاء (لم تُربط بفاتورة بعد)';

  @override
  String get rptPaidAheadSuppliers =>
      'مدفوعات مقدمة للموردين (لم تُربط بفاتورة مورد بعد)';

  @override
  String get rptNetOwedCustomers => 'صافي المستحق على العملاء (الميزانية)';

  @override
  String get rptNetOwedSuppliers => 'صافي المستحق للموردين (الميزانية)';

  @override
  String rptOverdueInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فاتورة متأخرة',
      many: '$count فاتورة متأخرة',
      few: '$count فواتير متأخرة',
      two: 'فاتورتان متأخرتان',
      one: 'فاتورة واحدة متأخرة',
      zero: 'لا فواتير متأخرة',
    );
    return '$_temp0';
  }

  @override
  String rptOverdueBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فواتير موردين متأخرة',
      one: 'فاتورة مورد واحدة متأخرة',
      zero: 'لا فواتير موردين متأخرة',
    );
    return '$_temp0';
  }

  @override
  String get rptVatThisQuarter => 'ضريبة القيمة المضافة حتى الآن هذا الربع';

  @override
  String get lgrChooseAccount => 'اختر حسابًا';

  @override
  String get lgrOpening => 'الرصيد الافتتاحي';

  @override
  String get lgrClosing => 'الرصيد الختامي';

  @override
  String lgrEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قيود',
      one: 'قيد واحد',
      zero: 'لا قيود',
    );
    return '$_temp0';
  }

  @override
  String get lgrNoEntries => 'لم يُرحّل شيء إلى هذا الحساب في هذه الفترة.';

  @override
  String get lgrReversal => 'عكس قيد';

  @override
  String get lgrSrcInvoice => 'فاتورة';

  @override
  String get lgrSrcBill => 'فاتورة مورد';

  @override
  String get lgrSrcExpense => 'مصروف';

  @override
  String get lgrSrcPayment => 'دفعة';

  @override
  String get lgrSrcCreditNote => 'إشعار دائن';

  @override
  String get lgrSrcJournal => 'قيد يومية';

  @override
  String get lgrAddAccount => 'إضافة حساب';

  @override
  String get lgrAddNote => 'يُعطى رمز الحساب تلقائيًا. يبدأ بدون قيود.';

  @override
  String get lgrRenameNote =>
      'يظهر الاسم الجديد لهذا الحساب. تبقى المبالغ المرحّلة كما هي.';

  @override
  String get lgrAccountName => 'اسم الحساب';

  @override
  String get lgrAccountType => 'نوع الحساب';

  @override
  String get lgrNameNeeded =>
      'أدخل اسم الحساب، مثل حساب الإمارات دبي الوطني الجاري أو صندوق المكتب.';

  @override
  String lgrAccountSaved(String name) {
    return 'تم حفظ $name.';
  }

  @override
  String lgrAccountUpdated(String code) {
    return 'تم تحديث $code.';
  }

  @override
  String get lgrSwitchOff => 'إيقاف';

  @override
  String get lgrSwitchOn => 'تشغيل';

  @override
  String get lgrSwitchedOff => 'موقوف';

  @override
  String lgrSwitchOffTitle(String name) {
    return 'إيقاف $name؟';
  }

  @override
  String get lgrSwitchOffBody =>
      'لن يُعرض للقيود الجديدة. تبقى المبالغ المرحّلة في الدفاتر.';

  @override
  String get lgrEarningsThisYear => 'أرباح هذه السنة';

  @override
  String get lgrBooksBalance => 'الدفاتر متوازنة';

  @override
  String get lgrOutOfBalance => 'غير متوازنة';

  @override
  String get lgrSearch => 'ابحث في الحسابات';

  @override
  String get bnkAddAccount => 'إضافة حساب بنكي';

  @override
  String get bnkAddNote => 'يُعطى رمز الحساب تلقائيًا. يبدأ بدون قيود.';

  @override
  String get bnkNameHint => 'مثال: الحساب الجاري الرئيسي';

  @override
  String get bnkCannotRename =>
      'لا يمكن إعادة تسمية هذا الحساب الآن. حاول لاحقًا.';

  @override
  String get bnkBookBalances =>
      'حسابات النقد من دليل حساباتك. هذه أرصدة الدفاتر وليست أرصدة البنك.';

  @override
  String get bnkNoFeeds =>
      'الربط المباشر مع البنك غير متصل. استورد كشف حساب لإجراء التسوية.';

  @override
  String get bnkReconcileButton => 'تسوية';

  @override
  String get bnkIntro =>
      'طابق دفاترك مع كشف الحساب. استورد ملف CSV من بنكك. المطابقة لا تغيّر الدفاتر أبدًا.';

  @override
  String get bnkImportCsv => 'استيراد كشف حساب (CSV)';

  @override
  String get bnkImportTitle => 'استيراد كشف الحساب';

  @override
  String get bnkNoLines => 'لم يتم العثور على أسطر في هذا الملف.';

  @override
  String bnkLinesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم العثور على $count أسطر',
      one: 'تم العثور على سطر واحد',
    );
    return '$_temp0';
  }

  @override
  String bnkImportLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استيراد $count أسطر',
      one: 'استيراد سطر واحد',
    );
    return '$_temp0';
  }

  @override
  String get bnkImportNote => 'استيراد الملف نفسه مرتين لا يضيف شيئًا.';

  @override
  String bnkAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count أسطر.',
      one: 'تمت إضافة سطر واحد.',
    );
    return '$_temp0';
  }

  @override
  String bnkAddedSkipped(int added, int skipped) {
    return 'تمت إضافة $added، وتم تخطي $skipped مستورد سابقًا.';
  }

  @override
  String get bnkNoStatement => 'لم يتم استيراد كشف لهذا الحساب';

  @override
  String get bnkNoStatementBody =>
      'نزّل ملف CSV من بنكك يحتوي عمود التاريخ والوصف وإما عمود المبلغ أو عمودي المدين والدائن، ثم استورده.';

  @override
  String get bnkNotReconciled => 'غير مسوّى';

  @override
  String bnkReconciledTo(String date) {
    return 'تمت التسوية حتى $date';
  }

  @override
  String get bnkBooksBalance => 'رصيد الدفاتر';

  @override
  String get bnkToMatch => 'أسطر للمطابقة';

  @override
  String bnkStatementLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أسطر في الكشف',
      one: 'سطر واحد في الكشف',
    );
    return '$_temp0';
  }

  @override
  String bnkMatched(String name) {
    return 'مطابق: $name';
  }

  @override
  String get bnkIgnored => 'متجاهل';

  @override
  String bnkSuggested(String name) {
    return 'مقترح: $name';
  }

  @override
  String get bnkNoMatch => 'لا توجد مطابقة';

  @override
  String get bnkNoMatchNote =>
      'السطر بدون مطابقة غير موجود في الدفاتر بعد. سجّل الدفعة أو المصروف ثم عد، أو تجاهل السطر إن كان يجب استبعاده.';

  @override
  String bnkMatchTo(String name) {
    return 'مطابقة مع $name';
  }

  @override
  String get bnkRecordFirst => 'سجّله أولًا ثم طابقه هنا';

  @override
  String get bnkRecordPayment => 'تسجيل دفعة مستلمة';

  @override
  String get bnkIgnore => 'تجاهل';

  @override
  String get bnkIgnoreNote => 'استبعد هذا السطر، مثل رسوم ستسجلها لاحقًا';

  @override
  String get bnkUndo => 'تراجع';

  @override
  String get bnkFinish => 'إنهاء';

  @override
  String get bnkStatementEnd => 'تاريخ نهاية الكشف';

  @override
  String get bnkClosingBalance => 'الرصيد الختامي في الكشف (درهم)';

  @override
  String get bnkAmountInvalid => 'أدخل مبلغًا، مثل 12500.00';

  @override
  String get bnkBooksOnDate => 'رصيد الدفاتر في ذلك التاريخ:';

  @override
  String get bnkEnterBalance => 'أدخل الرصيد الختامي من الكشف لرؤية الفرق.';

  @override
  String get bnkDifference => 'الفرق:';

  @override
  String bnkBooksNotOnStatement(String amount) {
    return 'قيود في الدفاتر ليست في الكشف بعد: $amount';
  }

  @override
  String bnkLinesOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أسطر لم تُطابق أو تُتجاهل بعد.',
      one: 'سطر واحد لم يُطابق أو يُتجاهل بعد.',
    );
    return '$_temp0';
  }

  @override
  String get bnkNotAgree => 'رصيد الكشف لا يتفق مع الدفاتر بعد.';

  @override
  String get bnkFinishButton => 'إنهاء التسوية';

  @override
  String get bsetTermReceipt => 'مستحق عند الاستلام';

  @override
  String bsetTermNet(int days) {
    return 'صافي $days يوماً';
  }

  @override
  String get bsetAbuDhabi => 'أبوظبي';

  @override
  String get bsetDubai => 'دبي';

  @override
  String get bsetSharjah => 'الشارقة';

  @override
  String get bsetAjman => 'عجمان';

  @override
  String get bsetUaq => 'أم القيوين';

  @override
  String get bsetRak => 'رأس الخيمة';

  @override
  String get bsetFujairah => 'الفجيرة';

  @override
  String get pplType => 'النوع';

  @override
  String get payOvGrossRegular => 'الإجمالي العادي';

  @override
  String get payOvAdditional => 'مكاسب إضافية';

  @override
  String get payOvAdditionalNote => 'العمل الإضافي والمكافآت والإضافات';

  @override
  String get payOvDeductions => 'الخصومات';

  @override
  String get payOvDeductionsNote => 'إجازة غير مدفوعة + خصومات معتمدة';

  @override
  String get payOvCost => 'تكلفة الرواتب';

  @override
  String get payOvChartTitle => 'تكلفة الرواتب الشهرية';

  @override
  String get payOvChartEmpty => 'لا توجد تكلفة لعرضها بعد';

  @override
  String get payOvChartEmptyBody => 'شغّل مسير رواتب لرؤية التكلفة الشهرية.';

  @override
  String get payOvChartNote =>
      'تكلفة الرواتب من المسيرات المحفوظة: الأجور المستحقة (الأساسي + البدلات + العمل الإضافي والمكافآت والإضافات) ناقص الإجازة غير المدفوعة.';

  @override
  String get payOvKeyVerified => 'تم التحقق';

  @override
  String get payOvKeyApproved => 'معتمد / بانتظار الدفع';

  @override
  String get payOvKeyDraft => 'مسودة (غير معتمدة)';

  @override
  String get payOvChecks => 'فحوصات AskVi';

  @override
  String get payOvChecksEmpty => 'لا شيء للتنبيه بعد';

  @override
  String get payOvChecksEmptyBody => 'أضف موظفين وشغّل مسير رواتب.';

  @override
  String get payOvChecksNote =>
      'فحوصات قائمة على قواعد لبياناتك · دون أي خدمة ذكاء اصطناعي.';

  @override
  String get payOvStand => 'الوضع الحالي';

  @override
  String get payOvActive => 'الموظفون النشطون';

  @override
  String payOvInactive(int count) {
    return '$count غير نشط';
  }

  @override
  String get payOvBasic => 'إجمالي الرواتب الأساسية';

  @override
  String get payOvBasicNote => 'الأساسي الشهري الحالي';

  @override
  String get payOvMonthlyGross => 'إجمالي الرواتب الشهري';

  @override
  String get payOvTotalDeductions => 'إجمالي الخصومات';

  @override
  String get payOvNet => 'صافي الرواتب الإجمالي';

  @override
  String get payOvAwaitingApproval => 'بانتظار الاعتماد';

  @override
  String get payOvNothingPending => 'لا شيء معلق';

  @override
  String get payOvAwaitingPayment => 'بانتظار تأكيد الدفع';

  @override
  String payOvBatches(int count) {
    return '$count دفعة رواتب';
  }

  @override
  String get payOvReported => 'مُبلّغ عنه، بانتظار التحقق';

  @override
  String get payOvGratuity => 'التزام مكافأة نهاية الخدمة المقدر';

  @override
  String get payOvGratuityNote => 'النظام الاتحادي، حتى اليوم';

  @override
  String get payOvVerified => 'سجلات الدفع المتحقق منها';

  @override
  String get payOvActivity => 'النشاط الأخير';

  @override
  String get payOvActivityEmpty => 'لا يوجد نشاط بعد';

  @override
  String get payOvActivityEmptyBody => 'يظهر هنا ما يقوم به فريق الرواتب.';

  @override
  String get payOvAuditLog => 'سجل التدقيق';

  @override
  String get payOvHistory => 'سجل الرواتب';

  @override
  String get payOvHistorySub => 'كل نسخة وقيودها وسجل التدقيق';

  @override
  String payOvDueBanner(String month, int days) {
    return 'أجور $month مستحقة خلال $days أيام.';
  }

  @override
  String payOvDueTodayBanner(String month) {
    return 'أجور $month مستحقة اليوم.';
  }

  @override
  String payOvOverdueBanner(String month, int days) {
    return 'أجور $month متأخرة $days أيام.';
  }

  @override
  String get payOvFine =>
      'يحسب AskVi الرواتب ويجهّز الملفات. تُدفع الرواتب خارج AskVi عبر بنك صاحب العمل أو شركة الصرافة أو وكيل نظام حماية الأجور. «تم التحقق» تعني مراجعة داخلية لأدلة صاحب العمل، وليست تأكيدًا من بنك أو من وزارة الموارد البشرية والتوطين.';

  @override
  String get payStDraft => 'مسودة';

  @override
  String get payStCalculated => 'بانتظار الاعتماد';

  @override
  String get payStSuperseded => 'مستبدل';

  @override
  String get payStApproved => 'معتمد';

  @override
  String get payStExported => 'بانتظار تأكيد الدفع';

  @override
  String get payStPartly => 'مدفوع جزئيًا';

  @override
  String get payStReported => 'بانتظار التحقق';

  @override
  String get payStVerified => 'مدفوع ومسجل';

  @override
  String get payStRejected => 'تم رفض الدفعة';

  @override
  String get payStCorrection => 'يلزم تصحيح';

  @override
  String get payHLede =>
      'كل نسخة من الرواتب والقيود المحاسبية الناتجة عنها وسجل التدقيق الكامل.';

  @override
  String payHTabRuns(int count) {
    return 'مسيرات الرواتب ($count)';
  }

  @override
  String payHTabJournals(int count) {
    return 'القيود والدفتر ($count)';
  }

  @override
  String payHTabAudit(int count) {
    return 'سجل التدقيق ($count)';
  }

  @override
  String payHVersion(int n) {
    return 'النسخة $n';
  }

  @override
  String get payHRevision => 'مراجعة';

  @override
  String payHReplacedBy(int n) {
    return 'استُبدلت بالنسخة $n';
  }

  @override
  String get payHApproved => 'تاريخ الاعتماد';

  @override
  String get payHViewSnapshot => 'عرض النسخة المعتمدة';

  @override
  String get payHContinue => 'متابعة';

  @override
  String get payHNoRuns => 'لا توجد مسيرات رواتب بعد';

  @override
  String get payHNoRunsBody => 'يظهر هنا كل شهر تشغّله.';

  @override
  String get payHLockNote =>
      'الرواتب المعتمدة نسخ ثابتة لا تتغير. لتصحيح إحداها قبل الدفع، أنشئ مراجعة مضبوطة (تبقى الأصلية «مستبدلة»). بعد الدفع، سجّل تعديلًا في مسير الرواتب التالي.';

  @override
  String get payHJournals => 'قيود الرواتب';

  @override
  String get payHJournalsHelp =>
      'تُرحّل تلقائيًا إلى دفاتر AskVi: الاستحقاق عند الاعتماد، والدفعة بعد التحقق · مُعدّ = ما زال بالانتظار';

  @override
  String get payHNoJournals => 'لا توجد قيود بعد';

  @override
  String get payHNoJournalsBody =>
      'اعتماد مسير الرواتب يُعدّ قيد الاستحقاق الخاص به.';

  @override
  String get payHAccrual => 'استحقاق عند الاعتماد';

  @override
  String get payHPayment => 'دفعة';

  @override
  String get payHBalanced => 'متوازن';

  @override
  String get payHNotBalanced => 'غير متوازن';

  @override
  String get payHPosted => 'مُرحّل';

  @override
  String get payHPrepared => 'مُعدّ';

  @override
  String get payHReversed => 'مستبدل · معكوس في الدفاتر';

  @override
  String get payHWaitingPayment => 'بانتظار التحقق من الدفعة قبل الترحيل.';

  @override
  String get payHPost => 'ترحيل إلى الدفاتر';

  @override
  String get payHPostedToast => 'تم ترحيل القيد إلى دفاتر AskVi.';

  @override
  String get payHDebit => 'مدين';

  @override
  String get payHCredit => 'دائن';

  @override
  String get payHTotal => 'الإجمالي';

  @override
  String get payHLedger => 'دفتر الرواتب';

  @override
  String get payHLedgerHelp => 'أرصدة من قيود الرواتب المرحّلة إلى الدفاتر';

  @override
  String get payHLedgerEmpty => 'لم يُرحّل شيء بعد.';

  @override
  String get payHLedgerNote =>
      'لكل قيد مفتاح فريد (استحقاق لكل نسخة رواتب، ودفعة لكل سجل دفع)، لذا لا يمكن ترحيل الحدث نفسه مرتين. لا تشمل استحقاقات مكافأة نهاية الخدمة والتزامات المعاشات.';

  @override
  String payHDr(String amount) {
    return '$amount مدين';
  }

  @override
  String payHCr(String amount) {
    return '$amount دائن';
  }

  @override
  String get payHExportAudit => 'تصدير سجل التدقيق CSV';

  @override
  String get payHExportJournal => 'تصدير القيود CSV';

  @override
  String payWApprovedLine(String due, String when, String who) {
    return 'الأجور مستحقة $due · اعتُمدت $when بواسطة $who';
  }

  @override
  String get payWRecords => 'السجلات في الملف';

  @override
  String get payWValid => 'صالح';

  @override
  String get payWNotValid => 'غير صالح';

  @override
  String get payWFileTotal => 'إجمالي الملف';

  @override
  String payWFileTotalNote(String scr, String net) {
    return 'إجمالي SCR $scr · صافي الرواتب $net';
  }

  @override
  String get payWMarkedPaid => 'مُعلَّم كمدفوع';

  @override
  String payWOf(int a, int b) {
    return '$a من $b';
  }

  @override
  String get payWValidation => 'التحقق من ملف حماية الأجور';

  @override
  String payWEmployerLine(String id, String routing) {
    return 'صاحب العمل $id · رمز التوجيه $routing';
  }

  @override
  String get payWNotSet => 'غير محدد';

  @override
  String get payWAllPassed =>
      'نجحت كل الفحوصات: رقم صاحب العمل، رموز التوجيه، أرقام الأشخاص، أرقام التحقق في الآيبان الإماراتي، رواتب موجبة وإجماليات متطابقة.';

  @override
  String get payWFixBefore => 'أصلح الأخطاء أدناه قبل التنزيل.';

  @override
  String payWLastDownloaded(String when) {
    return 'آخر تنزيل $when';
  }

  @override
  String get payWNotDownloaded => 'لم يُنزَّل بعد';

  @override
  String get payWVerification => 'التحقق';

  @override
  String get payWPendingPayments => 'دفعات الموظفين المعلقة';

  @override
  String get payWReview => 'المراجعة المستندية الداخلية';

  @override
  String get payWComplete => 'مكتملة';

  @override
  String payWToReview(int count) {
    return '$count للمراجعة';
  }

  @override
  String payWDownloadTemplate(String name) {
    return 'تنزيل $name';
  }

  @override
  String get payWEditTemplates => 'تعديل القوالب';

  @override
  String get payWCreateTemplate => 'إنشاء قالب';

  @override
  String get payWTemplatesNote =>
      'تُرتّب قوالب ملف البنك الخاصة بك من الأرقام المعتمدة. لم يُتحقق من توافقها مع نظام حماية الأجور: أكّد التنسيق مع بنكك أو شركة الصرافة.';

  @override
  String get payWJournals => 'القيود المحاسبية';

  @override
  String get payWJournalsHelp =>
      'تُرحّل تلقائيًا إلى دفاتر AskVi: الاستحقاق عند اعتماد الرواتب، والدفعة بعد التحقق منها. «ترحيل إلى الدفاتر» يعيد المحاولة لما هو بالانتظار.';

  @override
  String get payWCanPostLater => 'يمكن ترحيله بعد التحقق من الدفعة';

  @override
  String get payWNoJournals => 'لا توجد قيود بعد.';

  @override
  String get payWAudit => 'سجل التدقيق';

  @override
  String get payWAuditHelp => 'كل إجراء على هذه الدفعة';

  @override
  String payWRecordedBy(String who, String when) {
    return 'سجّلها $who · $when';
  }

  @override
  String payWReviewedBy(String who, String when) {
    return 'راجعها $who · $when';
  }

  @override
  String payWNotes(String text) {
    return 'ملاحظات: $text';
  }

  @override
  String get payTTitle => 'قوالب ملف البنك';

  @override
  String get payTSub => 'تنسيقات الأعمدة الخاصة بك لبنكك أو شركة الصرافة';

  @override
  String get payTHelp =>
      'رتّب الرواتب المعتمدة في الأعمدة التي يطلبها بنكك أو شركة الصرافة. القالب الخاص بك ليس متوافقًا تلقائيًا مع نظام حماية الأجور: أكّده معهم قبل الاعتماد عليه.';

  @override
  String get payTAdd => 'إضافة قالب أو استبداله';

  @override
  String get payTName => 'اسم القالب';

  @override
  String get payTNameHint => 'استخدام اسم موجود يستبدل ذلك القالب.';

  @override
  String get payTSeparator => 'الفاصل';

  @override
  String get payTHeader => 'السطر الأول يعرض عناوين الأعمدة';

  @override
  String get payTWpsOnly => 'فقط الموظفون المدفوع لهم عبر نظام حماية الأجور';

  @override
  String payTColumn(int n) {
    return 'العمود $n';
  }

  @override
  String get payTNotUsed => 'غير مستخدم';

  @override
  String get payTHeading => 'العنوان (اختياري)';

  @override
  String get payTAddColumn => 'إضافة عمود';

  @override
  String get payTSave => 'حفظ القالب';

  @override
  String get payTSaved => 'تم حفظ القالب.';

  @override
  String payTDelete(String name) {
    return 'حذف $name';
  }

  @override
  String get payTDeleteBody =>
      'سيُحذف القالب. الملفات التي نُزّلت سابقًا لا تتغير.';

  @override
  String get payTEmpty => 'لا توجد قوالب بعد';

  @override
  String get teamActive => 'نشط';

  @override
  String get teamPending => 'معلّق';

  @override
  String get teamExpired => 'منتهي';

  @override
  String get teamPendingTitle => 'الدعوات المعلّقة';

  @override
  String get teamNoActive => 'لا يوجد أعضاء نشطون لهذه الشركة بعد.';

  @override
  String get teamEditRole => 'تعديل الدور';

  @override
  String get teamResend => 'إعادة الإرسال';

  @override
  String get teamResent => 'أُعيد إرسال الدعوة.';

  @override
  String get teamPermissions => 'الصلاحيات';

  @override
  String get teamSaveAccess => 'حفظ الصلاحيات';

  @override
  String get teamRoleStaff => 'موظف';

  @override
  String get teamNoteStaff =>
      'يبدأ دون أي وحدات. اختر صلاحيات الموظف اللازمة فقط.';

  @override
  String get teamYourInvites => 'دعوات لك';

  @override
  String teamInviteTo(String company) {
    return 'دعوة إلى $company';
  }

  @override
  String get teamAccept => 'قبول';

  @override
  String get teamDecline => 'رفض';

  @override
  String teamAcceptedToast(String company) {
    return 'تم قبول الدعوة. أصبحت $company ضمن شركاتك.';
  }

  @override
  String get teamDeclinedToast => 'تم رفض الدعوة.';

  @override
  String get teamDeclineTitle => 'رفض هذه الدعوة؟';

  @override
  String teamDeclineBody(String company) {
    return 'لن تنضم إلى $company. يمكن للمالك دعوتك مرة أخرى.';
  }

  @override
  String get teamAcceptClosed => 'قبول الدعوات غير متاح بعد.';

  @override
  String teamExpires(String date) {
    return 'تنتهي $date';
  }

  @override
  String get payOvWps => 'حماية الأجور والمدفوعات';

  @override
  String get salesCurrency => 'العملة';

  @override
  String get salesBooksAed => 'في الدفاتر (درهم)';

  @override
  String salesRateCaption(String currency, String rate, String date) {
    return '1 $currency = $rate درهم · مصرف الإمارات المركزي · $date';
  }

  @override
  String get salesRateLastTable => 'آخر جدول منشور';

  @override
  String get salesRateLoading => 'جارٍ تحميل السعر الحالي…';

  @override
  String get salesRateUnavailable => 'سعر الدرهم الحالي غير متاح بعد.';

  @override
  String get ledgerPartly => 'جزئياً';

  @override
  String get ledgerInBooksAed => 'في الدفاتر (درهم)';

  @override
  String ledgerAedInBooks(String amount) {
    return '$amount في الدفاتر';
  }

  @override
  String ledgerPartlyNote(String amount, String currency) {
    return '$amount من القيود ليس لها مبلغ بعملة $currency بعد';
  }

  @override
  String get bnkCurrency => 'العملة';

  @override
  String get bnkCurrencyNote =>
      'الحساب باليورو أو الدولار يعرض رصيده بتلك العملة، وبجانبه قيمته بالدرهم كما في الدفاتر.';

  @override
  String get rptCompare => 'مقارنة';

  @override
  String get rptCompareNone => 'بدون مقارنة';

  @override
  String get rptCompareYear => 'الفترة نفسها من العام الماضي';

  @override
  String get rptComparePeriod => 'الفترة السابقة';

  @override
  String rptVs(String amount) {
    return 'مقابل $amount';
  }

  @override
  String get rptExportCsv => 'CSV';

  @override
  String get rptExportExcel => 'Excel';

  @override
  String get rptFileSaved => 'تم حفظ الملف';

  @override
  String get impTitle => 'استيراد البيانات';

  @override
  String get impEntryNote => 'انتقل من QuickBooks أو Zoho Books أو نظام آخر';

  @override
  String impIntro(String company) {
    return 'انقل دليل الحسابات والعملاء والموردين والأرصدة الافتتاحية إلى $company. لا يتغير شيء في نظامك القديم، ويمكنك تكرار ذلك بأمان: يُعاد استخدام كل ما هو موجود هنا.';
  }

  @override
  String get impWhat =>
      'ما يتم استيراده: دليل الحسابات (تصبح الحسابات البنكية حسابات بنكية في AskVi)، والعملاء والموردون، والمنتجات والخدمات، والأرصدة الافتتاحية. تُستورد الفواتير غير المدفوعة واحدة تلو الأخرى بأرقامها الأصلية ليمكن تحصيلها أو دفعها في دفاتر AskVi. وتذهب دفعات العملاء وإشعارات الدائن غير المطبقة على فاتورة إلى ودائع العملاء.';

  @override
  String get impStepSource => '1 · من أي نظام تنتقل؟';

  @override
  String get impSourceQbo => 'QuickBooks Online';

  @override
  String get impSourceZoho => 'Zoho Books';

  @override
  String get impSourceOther => 'نظام آخر أو نموذج AskVi';

  @override
  String get impSourceFilesNote => 'صدّر ثلاثة تقارير وارفعها هنا';

  @override
  String get impSourceOtherNote => 'ملفات نموذجية يمكنك تعبئتها';

  @override
  String impConnectTitle(String system) {
    return 'اربط $system مباشرة';
  }

  @override
  String impNotSwitchedOn(String system) {
    return 'الربط المباشر مع $system غير مفعّل بعد. استورد من الملفات أدناه، وهذا يعمل الآن.';
  }

  @override
  String get impConnected => 'متصل (قراءة فقط)';

  @override
  String impConnectedTo(String name) {
    return 'متصل بـ $name (قراءة فقط)';
  }

  @override
  String impLoadFrom(String system) {
    return 'تحميل من $system';
  }

  @override
  String get impDisconnect => 'قطع الاتصال';

  @override
  String impConnectButton(String system) {
    return 'ربط $system';
  }

  @override
  String get impConnectNote =>
      'توافق على صلاحية قراءة فقط في موقعهم. لا يغيّر AskVi بياناتك هناك أبداً.';

  @override
  String get impConnectOk => 'تم الاتصال. يمكنك الآن تحميل بياناتك أدناه.';

  @override
  String get impConnectDenied =>
      'لم تتم الموافقة على الوصول، لذا لم يتم ربط أي شيء.';

  @override
  String get impConnectFailed => 'تعذّر إكمال الاتصال. يرجى المحاولة مرة أخرى.';

  @override
  String impHowTitle(String system) {
    return 'في $system';
  }

  @override
  String get impHowQbo1 =>
      'التقارير ← قائمة الحسابات ← تصدير إلى Excel (أو CSV).';

  @override
  String get impHowQbo2 =>
      'التقارير ← قائمة جهات اتصال العملاء وقائمة جهات اتصال الموردين ← تصدير.';

  @override
  String get impHowQbo3 =>
      'التقارير ← ميزان المراجعة، حدّد تاريخ الانتقال ← تصدير.';

  @override
  String get impHowZoho1 =>
      'المحاسب ← دليل الحسابات ← ⋯ ← تصدير دليل الحسابات.';

  @override
  String get impHowZoho2 =>
      'المبيعات ← العملاء، والمشتريات ← الموردون ← ⋯ ← تصدير (أو الإعدادات ← نسخ احتياطي للبيانات).';

  @override
  String get impHowZoho3 =>
      'التقارير ← المحاسب ← ميزان المراجعة، حدّد تاريخ الانتقال ← تصدير.';

  @override
  String get impHowOther1 =>
      'استخدم الملفات النموذجية أدناه دليلاً: ملف للحسابات، وملف للعملاء أو الموردين، وملف لميزان المراجعة.';

  @override
  String get impHowOther2 =>
      'أي نظام يمكنه تصدير قائمة إلى CSV أو Excel يصلح إذا كانت فيه الأعمدة نفسها.';

  @override
  String get impHowNote =>
      'تختلف أسماء القوائم قليلاً بين الإصدارات. ملفات Excel (.xlsx) وCSV كلاهما يعمل.';

  @override
  String get impStepFiles => '2 · ارفع ما لديك (كلها اختيارية)';

  @override
  String get impFileAccounts => 'دليل الحسابات';

  @override
  String get impFileAccountsHint => 'الأعمدة: اسم الحساب ونوع الحساب.';

  @override
  String get impFileTb => 'ميزان المراجعة';

  @override
  String get impFileTbHint =>
      'الأعمدة: الحساب، مدين، دائن (أو عمود رصيد واحد).';

  @override
  String get impFileCustomers => 'العملاء';

  @override
  String get impFileCustomersHint =>
      'الاسم، البريد، الهاتف، العنوان، الرقم الضريبي، شروط الدفع، العملة.';

  @override
  String get impFileVendors => 'الموردون';

  @override
  String get impFileVendorsHint => 'الأعمدة نفسها كما في العملاء.';

  @override
  String get impFileItems => 'المنتجات والخدمات';

  @override
  String get impFileItemsHint =>
      'اسم الصنف، الرمز، النوع، سعر البيع، تكلفة الشراء، الضريبة.';

  @override
  String get impFileInvoices => 'الفواتير المفتوحة (غير المدفوعة)';

  @override
  String get impFileInvoicesHint =>
      'رقم الفاتورة، العميل، التاريخ، تاريخ الاستحقاق، الرصيد. يصلح تقرير تفاصيل أعمار الذمم المدينة.';

  @override
  String get impFileBills => 'فواتير الموردين المفتوحة (غير المدفوعة)';

  @override
  String get impFileBillsHint =>
      'رقم الفاتورة، المورد، التاريخ، تاريخ الاستحقاق، الرصيد. يصلح تقرير تفاصيل أعمار الذمم الدائنة.';

  @override
  String get impFileCredits => 'أرصدة العملاء الدائنة (غير المطبقة)';

  @override
  String get impFileCreditsHint =>
      'العميل، التاريخ، الرقم، المبلغ غير المطبق. تُعبأ من تقرير تفاصيل أعمار الذمم المدينة إذا رفعته كفواتير مفتوحة.';

  @override
  String get impChooseFile => 'اختر ملفاً';

  @override
  String get impReplaceFile => 'اختر ملفاً آخر';

  @override
  String get impRemoveFile => 'إزالة';

  @override
  String get impSample => 'حفظ الملف النموذجي';

  @override
  String impRows(int count) {
    return '$count صف';
  }

  @override
  String impSkippedContacts(int count) {
    return 'سيتم تخطي $count من جهات الاتصال';
  }

  @override
  String impSkippedItems(int count) {
    return 'سيتم تخطي $count من المنتجات';
  }

  @override
  String get impStepAccounts => '3 · تحقق من تصنيف كل حساب';

  @override
  String impChooseTypes(int count) {
    return 'اختر نوعاً لـ $count من الحسابات المحددة أدناه. تحتاج دفاتر AskVi نوعاً لكل حساب.';
  }

  @override
  String get impUsesReceivable => 'يستخدم حساب الذمم المدينة المدمج';

  @override
  String get impUsesPayable => 'يستخدم حساب الذمم الدائنة المدمج';

  @override
  String get impBecomesBank => 'يصبح حساباً بنكياً في AskVi';

  @override
  String get impNotInChart => 'غير موجود في ملف الدليل';

  @override
  String get impChooseType => 'اختر نوعاً';

  @override
  String get impStepOpening => '4 · الأرصدة الافتتاحية';

  @override
  String get impBalancesAsAt => 'الأرصدة كما في';

  @override
  String impPeriodNote(String start, String end) {
    return 'يجب أن يقع التاريخ ضمن فترتك المفتوحة ($start إلى $end).';
  }

  @override
  String get impNoPeriod =>
      'لا توجد فترة محاسبية مفتوحة بعد، لذا لا يمكن ترحيل الأرصدة الافتتاحية.';

  @override
  String get impIncludePnl => 'تضمين أرصدة الإيرادات والمصروفات';

  @override
  String get impIncludePnlNote =>
      'اختر هذا إذا كنت تنتقل في منتصف السنة وتريد نقل ربح السنة حتى تاريخه؛ اتركه لبدء السنة من جديد ونقل نتيجة العام الماضي إلى حقوق الملكية.';

  @override
  String impCreditsNote(int count, int customers, String amount) {
    return 'أرصدة العملاء غير المطبقة على فاتورة ($count من $customers عميل، $amount) تذهب إلى ودائع العملاء، بقيد واحد لكل عميل.';
  }

  @override
  String impCreditsNeedInvoices(String amount) {
    return 'أرصدة العملاء ($amount) تُرحَّل فقط مع الفواتير المفتوحة. حمّل الفواتير المفتوحة أيضاً.';
  }

  @override
  String impDocsNote(
    int invoices,
    String invoiceTotal,
    int bills,
    String billTotal,
  ) {
    return 'تُرحَّل الفواتير المفتوحة ($invoices، $invoiceTotal) وفواتير الموردين ($bills، $billTotal) واحدة تلو الأخرى، لذا لا تُرحَّل بنود الذمم المدينة والدائنة في ميزان المراجعة مرة أخرى. أي فرق بينهما يذهب إلى حقوق الملكية الافتتاحية.';
  }

  @override
  String impTbTotals(String debit, String credit) {
    return 'ميزان المراجعة في ملفك: مدين $debit · دائن $credit';
  }

  @override
  String get impBalanced => 'متوازن';

  @override
  String impDifference(String amount) {
    return 'الفرق $amount';
  }

  @override
  String get impRun => 'استيراد إلى دفاتر AskVi';

  @override
  String get impRunning => 'جارٍ الاستيراد…';

  @override
  String get impFailed =>
      'توقف الاستيراد بشكل غير متوقع. لم يُفقد شيء: شغّله مرة أخرى وسيتخطى ما هو موجود.';

  @override
  String get impDone => 'اكتمل الاستيراد';

  @override
  String impResAccounts(int added, int reused, int failed) {
    return 'الحسابات: أُضيف $added، وكان $reused موجوداً، ولم يُضف $failed.';
  }

  @override
  String impResContacts(int saved, int failed) {
    return 'العملاء والموردون: حُفظ $saved، ولم يُحفظ $failed.';
  }

  @override
  String impResItems(int added, int reused, int failed) {
    return 'المنتجات والخدمات: أُضيف $added، وكان $reused موجوداً، ولم يُضف $failed.';
  }

  @override
  String impResDocs(int posted, String amount, int reused, int failed) {
    return 'الفواتير المفتوحة: رُحّل $posted ($amount)، وكان $reused موجوداً، ولم يُرحّل $failed.';
  }

  @override
  String impResCredits(int posted, String amount, int reused) {
    return 'أرصدة العملاء: رُحّل $posted عميل ($amount)، وكان $reused موجوداً.';
  }

  @override
  String impResOpeningPosted(int lines) {
    return 'الأرصدة الافتتاحية: رُحّلت ($lines بند).';
  }

  @override
  String get impResOpeningAlready =>
      'الأرصدة الافتتاحية: رُحّلت سابقاً، لذا لم تُرحّل مرة أخرى.';

  @override
  String impResOpeningFailed(String message) {
    return 'الأرصدة الافتتاحية: لم تُرحّل. $message';
  }

  @override
  String get impResOpeningSkipped => 'الأرصدة الافتتاحية: غير مضمنة.';

  @override
  String get impNotAdded => 'ما لم تتم إضافته';

  @override
  String get impStartOver => 'البدء من جديد';

  @override
  String get impHistTitle => 'السجل الكامل من QuickBooks';

  @override
  String get impHistNote =>
      'كل فاتورة ودفعة وفاتورة مورد ومصروف وتحويل وقيد من تاريخ بداية، مع الأرصدة في ذلك التاريخ. بعدها تستمر تقاريرك وفواتيرك غير المدفوعة وضريبة القيمة المضافة هنا. شغّله مرة أخرى في أي وقت قبل التوقف عن استخدام QuickBooks لجلب ما تغيّر.';

  @override
  String get impHistStart => 'تاريخ البداية';

  @override
  String get impHistCheck => 'تحقق مما سيتم استيراده';

  @override
  String impHistPreview(int count, String date, int accounts) {
    return '$count قيد منذ $date. ستتم إضافة $accounts حساب.';
  }

  @override
  String impHistFresh(int count) {
    return 'تحتوي الدفاتر على $count قيد. ابدأ دفتراً جديداً: تُؤرشف (تُحفظ ولا تظهر في التقارير) ويحل محلها سجل QuickBooks. يمكن لمالك الشركة فقط فعل ذلك.';
  }

  @override
  String get impHistRun => 'استيراد السجل الكامل';

  @override
  String get impHistReading => 'جارٍ قراءة QuickBooks…';

  @override
  String get impHistAccounts => 'جارٍ إعداد الحسابات…';

  @override
  String get impHistOpening => 'الأرصدة الافتتاحية…';

  @override
  String impHistMonth(String month, int n, int total) {
    return '$month ($n من $total)…';
  }

  @override
  String get impHistFx => 'حسابات اليورو والدولار والعملات الأخرى…';

  @override
  String impHistFxGap(String name, int count, String currency) {
    return '$name: $count قيد بلا مبلغ بعملة $currency (مبلغ الدرهم صحيح)';
  }

  @override
  String impHistFxFailed(String message) {
    return 'حسابات العملات: $message (أرصدة الدرهم صحيحة)';
  }

  @override
  String get impHistComparing => 'جارٍ المقارنة مع QuickBooks…';

  @override
  String get impHistDone => 'تم.';

  @override
  String impHistCounts(int posted, int replayed, int changed, int failed) {
    return 'أُضيف $posted، وكان $replayed موجوداً، و$changed للمراجعة، ولم يُستورد $failed.';
  }

  @override
  String impHistMatch(String date, int count) {
    return '$date: كل الحسابات ($count) تطابق QuickBooks';
  }

  @override
  String impHistDiffer(String date, int count, int total) {
    return '$date: $count من $total حساب تختلف عن QuickBooks';
  }

  @override
  String impHistDiffLine(String name, String qbo, String askvi) {
    return '$name: QuickBooks $qbo، AskVi $askvi';
  }

  @override
  String impHistProblems(int count) {
    return '$count قيد يحتاج مراجعة';
  }

  @override
  String get impHistKept =>
      'ما تم استيراده حتى الآن محفوظ؛ اضغط استيراد مرة أخرى للمتابعة.';

  @override
  String get impHistNoAnswer => 'لم يستجب QuickBooks. حاول مرة أخرى.';

  @override
  String get salesCannotEdit =>
      'يمكنك عرض هذه الفاتورة لكن دورك لا يسمح بتعديلها.';

  @override
  String get salesNoLinesToEdit =>
      'هذه الفاتورة بلا بنود لتعديلها. احذفها وأنشئ فاتورة جديدة.';

  @override
  String get salesDueCustom => 'اختر تاريخاً';

  @override
  String get salesDueDate => 'تاريخ الاستحقاق';

  @override
  String rptUnbalancedDiff(String amount) {
    return 'الفرق: $amount';
  }

  @override
  String get rptUnbalancedHelp =>
      'كل قيد يرحّل مديناً ودائناً متساويين، لذا يأتي الفرق عادة من أرصدة افتتاحية أُدخلت بشكل غير متوازن أو من قيد على حساب غير موجود في الدليل. افتح ميزان المراجعة لترى الحسابات التي تحمله، ثم افتح دفتر ذلك الحساب وصحّح القيد بقيد يومية.';

  @override
  String get vatBox => 'الخانة';

  @override
  String vatBoxStandardIn(String emirate) {
    return 'توريدات بالنسبة الأساسية، $emirate';
  }

  @override
  String get vatBoxStandardNoEmirate =>
      'توريدات بالنسبة الأساسية، الإمارة غير محددة';

  @override
  String get vatBoxTotalOutputs => 'إجمالي المخرجات';

  @override
  String get vatBoxExpenses => 'مصروفات بالنسبة الأساسية';

  @override
  String get vatBoxTotalInputs => 'إجمالي المدخلات';

  @override
  String get vatReturnTitle => 'إقرار ضريبة القيمة المضافة 201';

  @override
  String vatUnassignedNote(int count) {
    return '$count فاتورة بلا مكان توريد، لذا تظهر في صف «الإمارة غير محددة». يتطلب إقرار الهيئة كل بيع في إمارة: حدّد مكان التوريد في تلك الفواتير قبل التقديم.';
  }

  @override
  String vatWorkingPaper(int count) {
    return 'مبني على $count مستند مرحّل. تظهر إشعارات الدائن كتعديلات. خانات الاحتساب العكسي والاستيراد واسترداد السياح غير متتبعة، لذا أدخلها في بوابة الهيئة. هذه ورقة عمل وليست إقراراً مقدماً.';
  }

  @override
  String get vatReturnsOnRecord => 'إقرارات الضريبة المسجلة';

  @override
  String get vatMarkFiled => 'تحديد كمقدَّم';

  @override
  String vatMarkFiledTitle(String period) {
    return 'تحديد $period كمقدَّم؟';
  }

  @override
  String get vatMarkFiledBody =>
      'سجّل أن هذا الإقرار قُدّم إلى الهيئة الاتحادية للضرائب خارج AskVi.';

  @override
  String get vatMarkedFiled => 'سُجّل كمقدَّم خارج AskVi.';

  @override
  String salesFxBalance(String foreign, String aed) {
    return 'المتبقي: $foreign ($aed في الدفاتر)';
  }

  @override
  String salesFxRate(String currency) {
    return 'السعر (1 $currency بالدرهم)';
  }

  @override
  String get salesFxAedReceived => 'الدرهم المستلم في البنك';

  @override
  String get salesFxEnterBoth => 'أدخل المبلغ بعملة الفاتورة والدرهم المستلم.';

  @override
  String salesFxGain(String amount) {
    return 'ربح صرف $amount';
  }

  @override
  String salesFxLoss(String amount) {
    return 'خسارة صرف $amount';
  }

  @override
  String get salesFxMarksPaid => 'سيتم تحديد الفاتورة كمدفوعة.';

  @override
  String salesFxStaysOpen(String currency) {
    return 'تبقى الفاتورة بانتظار الدفع حتى يُسدَّد الرصيد بعملة $currency.';
  }

  @override
  String salesFxKeptInAccount(String currency) {
    return 'هذا الحساب بعملة $currency: يُسجَّل عليه المبلغ المستلم بعملة $currency أيضاً.';
  }

  @override
  String salesFxCreditRate(String currency) {
    return 'يُقيَّد بعملة $currency بسعر الفاتورة نفسه، فيُسدِّد مبلغ الدرهم نفسه الذي قُيّدت به الفاتورة.';
  }

  @override
  String get cancelPlanTitle => 'إلغاء خطتك المدفوعة؟';

  @override
  String get cancelPlanBody =>
      'تبقى الخطة سارية حتى نهاية الفترة المدفوعة ثم تتوقف. لن تُخصم أي دفعات أخرى من البطاقة. لا يتم شراء أو خصم أي شيء الآن.';

  @override
  String get cancelPlanAction => 'إلغاء الخطة المدفوعة';

  @override
  String get cancelPlanDone => 'تم إلغاء الخطة. لن تتجدد.';

  @override
  String get spendWholeQuantity =>
      'استخدم كميات صحيحة في الفاتورة أو المصروف (بدون 1.5). أدخل سعر الكمية كاملة بدلاً من ذلك.';

  @override
  String get spendFileTooLarge => 'حجم الملف أكبر من 8 ميغابايت.';

  @override
  String get spendFiles => 'الملفات';

  @override
  String get spendNoFiles => 'لا توجد ملفات محفوظة معه';

  @override
  String get spendAddFile => 'إضافة ملف';

  @override
  String spendRateKept(String rate) {
    return 'ضريبة القيمة المضافة بنسبة $rate٪ كما حُفظت عليه.';
  }

  @override
  String get spendPostedTitle => 'مسجّل في الدفاتر';

  @override
  String get spendPostedBody =>
      'يمكن تعديل المسودة فقط. لتصحيح هذا، اعكس قيده من القيود اليومية ثم سجّله مرة أخرى.';

  @override
  String get spendArchived => 'هذا مؤرشف. استعده لتعديله.';

  @override
  String get spendRestore => 'استعادة';

  @override
  String get periodOpenTitle => 'فتح الدفاتر؟';

  @override
  String get periodOpenBody =>
      'لا توجد فترة محاسبية مفتوحة لهذه الشركة بعد. فتح الدفاتر يُعدّ حساباتها وفترة مفتوحة، كما يحدث عند فتح الدفاتر في الموقع. لا يتم ترحيل أي شيء.';

  @override
  String get periodOpenAction => 'فتح الدفاتر';

  @override
  String get periodOpened => 'الدفاتر مفتوحة.';

  @override
  String get periodTitle => 'الفترة المحاسبية';

  @override
  String get periodOpenLabel => 'الفترة المفتوحة';

  @override
  String get periodNone => 'لا توجد فترة مفتوحة';

  @override
  String get periodOpenBadge => 'مفتوحة';

  @override
  String estEditTitle(String number) {
    return 'تعديل $number';
  }

  @override
  String get estExpiryRule => 'لا يمكن أن يسبق تاريخ الصلاحية تاريخ عرض السعر.';

  @override
  String get estDiscountTooBig => 'الخصم غير صالح أو أكبر من إجمالي عرض السعر.';

  @override
  String get estValidUntil => 'صالح حتى';

  @override
  String get estPaymentTerms => 'شروط الدفع';

  @override
  String get docSearch => 'البحث في أسماء الملفات';

  @override
  String docNoMatch(String query) {
    return 'لا يوجد اسم ملف يحتوي على «$query»';
  }

  @override
  String docShowing(int shown, int total) {
    return '$shown من $total';
  }

  @override
  String get docShowMore => 'عرض المزيد';

  @override
  String docSeeAll(num total) {
    return 'عرض الكل ($total)';
  }

  @override
  String get bsetImportTitle => 'الاستيراد';

  @override
  String get bsetImportData => 'استيراد البيانات';

  @override
  String get bsetImportBody => 'استورد السجل من QuickBooks أو من جدول بيانات';

  @override
  String get bsetLogoSaved => 'تم حفظ الشعار. تظهره كل الفواتير الآن.';

  @override
  String get bsetLogoRemoved =>
      'تمت إزالة الشعار. تظهر الفواتير الآن اسم شركتك.';

  @override
  String get bsetLogoGallery => 'اختيار صورة';

  @override
  String get bsetLogoFile => 'اختيار ملف';

  @override
  String get bsetLogoType => 'استخدم صورة PNG أو JPG.';

  @override
  String get bsetLogoTooBig => 'اجعل حجم الشعار أقل من 280 كيلوبايت.';

  @override
  String get bsetLogoReplace => 'استبدال';

  @override
  String get bsetLogoRule =>
      'PNG أو JPG حتى 280 كيلوبايت. يظهر على كل فواتيرك القديمة والجديدة. بدون شعار تظهر الفواتير باسم شركتك.';

  @override
  String get helpSearchHint => 'ابحث في المساعدة، مثلاً «إضافة موظف»';

  @override
  String get helpTopics => 'المواضيع';

  @override
  String get helpPopular => 'مقالات شائعة';

  @override
  String get helpResults => 'النتائج';

  @override
  String get helpNoResults => 'لم يتم العثور على نتائج';

  @override
  String get helpNoResultsBody =>
      'جرّب كلمات أخرى أو اسأل Vi. يجيب Vi من واقع دفاترك.';

  @override
  String get helpOfflineShowing => 'لا يوجد اتصال. نعرض ما تم تحميله سابقاً.';

  @override
  String helpArticleCount(int count) {
    return '$count مقالات';
  }

  @override
  String get helpStepsTitle => 'الخطوات';

  @override
  String get helpTipsTitle => 'نصائح';

  @override
  String get helpRelatedTitle => 'مقالات ذات صلة';

  @override
  String get helpOpenScreen => 'افتح هذه الشاشة';

  @override
  String get helpAskViAbout => 'اسأل Vi عن هذا';

  @override
  String get helpStillStuck => 'ما زلت عالقاً؟ افتح تذكرة دعم';

  @override
  String get helpArticleMissing => 'هذا المقال غير متاح';

  @override
  String get helpArticleMissingBody => 'ربما تغيّر اسمه. ارجع وابحث من جديد.';

  @override
  String get rcptTitle => 'إيصالات البيع';

  @override
  String get rcptNew => 'إيصال بيع جديد';

  @override
  String get rcptSearchHint => 'ابحث باسم العميل أو الرقم';

  @override
  String get rcptEmpty => 'لا توجد إيصالات بيع بعد';

  @override
  String get rcptEmptyBody => 'استخدم إيصال البيع عندما يدفع العميل وقت البيع.';

  @override
  String get rcptNoMatch => 'لا يوجد إيصال يطابق بحثك';

  @override
  String get rcptTotalSum => 'مجموع الإيصالات المعروضة';

  @override
  String get rcptViewTitle => 'إيصال بيع';

  @override
  String get rcptMethod => 'طريقة الدفع';

  @override
  String get rcptMethodCash => 'نقداً';

  @override
  String get rcptMethodCard => 'بطاقة';

  @override
  String get rcptMethodBank => 'تحويل بنكي';

  @override
  String get rcptMethodCheque => 'شيك';

  @override
  String get rcptSave => 'حفظ الإيصال';

  @override
  String get rcptSaveSend => 'حفظ وإرسال الإيصال';

  @override
  String get rcptSaved => 'تم حفظ الإيصال';

  @override
  String get rcptNoAccount =>
      'اختر الحساب البنكي أو النقدي الذي دخل إليه المبلغ.';

  @override
  String get rcptNoAccounts =>
      'لم يتم العثور على حساب بنكي أو نقدي. أضف حساباً من الموقع أولاً.';

  @override
  String get rcptCannotPost =>
      'يمكنك قراءة الإيصالات لكن صلاحيتك لا تسمح بإنشائها.';

  @override
  String rcptPaidOn(String method) {
    return 'مدفوع عبر $method';
  }

  @override
  String get rcptPreview => 'معاينة';

  @override
  String get rcptShare => 'مشاركة';

  @override
  String get rcptLineTotal => 'الإجمالي';

  @override
  String get lightSalesReceipts => 'إيصالات المبيعات';

  @override
  String get lightSubscription => 'الاشتراك';

  @override
  String get lightSubscriptionSub => 'خطتك واستخدامك وتاريخ التجديد';

  @override
  String lightRenewsOn(String date) {
    return 'تتجدد في $date';
  }

  @override
  String lightEndsOn(String date) {
    return 'تنتهي في $date';
  }

  @override
  String lightFreeMonthNote(String date) {
    return 'خطة AskVi للأعمال مشمولة حتى $date. بعد ذلك تنتقل الشركة إلى الخطة المجانية.';
  }

  @override
  String get lightFullReports => 'التقارير الكاملة على الموقع';

  @override
  String get lightFullReportsSub =>
      'الميزانية والتدفق النقدي والمقارنات والتنزيلات';

  @override
  String get lightSave => 'حفظ';

  @override
  String get lightSaveSend => 'حفظ وإرسال';

  @override
  String get lightSaveSendEstimate => 'حفظ وإرسال';

  @override
  String get lightPreview => 'معاينة';

  @override
  String get lightDownload => 'تنزيل';

  @override
  String get lightShare => 'مشاركة';

  @override
  String get lightNoPdfViewer =>
      'لا يوجد تطبيق على هذا الهاتف يفتح ملفات PDF. استخدم تنزيل أو مشاركة بدلاً من ذلك.';

  @override
  String get lightSavedNotIssued =>
      'تم الحفظ لكن تعذر إصداره بعد، لذلك لم يُرسل.';

  @override
  String get lightRolesOnWeb => 'يمكن ضبط الصلاحيات التفصيلية على الموقع.';

  @override
  String get lightSettingsProfile => 'ملفك الشخصي';

  @override
  String get invProduct => 'المنتج أو الخدمة';

  @override
  String get invProductHint => 'اختر عنصرًا محفوظًا أو اكتب أدناه';

  @override
  String get invProductSearch => 'ابحث في المنتجات والخدمات';

  @override
  String get invProductNone => 'لا يوجد منتج محفوظ مطابق.';

  @override
  String get invProductAdd => 'إضافة منتج جديد';

  @override
  String get invProductClear => 'إزالة الربط بالعنصر المحفوظ';

  @override
  String get invCustomerPick => 'اختر عميلًا محفوظًا';

  @override
  String get invCustomerSearch => 'ابحث في العملاء';

  @override
  String get invCustomerNone => 'لا يوجد عميل محفوظ مطابق.';

  @override
  String get invBillTo => 'تفاصيل الفوترة';

  @override
  String get invBillToNote =>
      'تُحفظ لدى العميل لتظهر في الفاتورة التالية أيضًا.';

  @override
  String get invEmail => 'البريد الإلكتروني';

  @override
  String get invPhone => 'الهاتف';

  @override
  String get invTrn => 'الرقم الضريبي (15 رقمًا)';

  @override
  String get invAddress => 'العنوان';

  @override
  String get invReference => 'أمر الشراء / المرجع';

  @override
  String get invTrnBad => 'الرقم الضريبي مكون من 15 رقمًا.';

  @override
  String get invEmailBad => 'تحقق من البريد الإلكتروني.';

  @override
  String get invDetails => 'تفاصيل إضافية';

  @override
  String get invLineDetails => 'تفاصيل البند';

  @override
  String invFilled(int count) {
    return '$count معبأ';
  }

  @override
  String invPackHint(String pack) {
    return 'يبدو أن نشاطك من نوع $pack. فعّل حقول فواتيره من الموقع (إعدادات الدفاتر).';
  }

  @override
  String get invFieldNone => 'بلا';

  @override
  String get invFieldDate => 'اختر تاريخًا';

  @override
  String invFieldBad(String field) {
    return 'تحقق من $field.';
  }

  @override
  String get legalTitle => 'الشؤون القانونية والاتفاقيات';

  @override
  String get legalAgreeTitle => 'يرجى المراجعة والموافقة';

  @override
  String get legalAgreeLede =>
      'ضع علامة في كل خانة للمتابعة. يمكنك قراءة كل مستند أولاً.';

  @override
  String get legalSupport => 'المساعدة والدعم';

  @override
  String get legalSecurity => 'الأمان';

  @override
  String get legalDpa => 'اتفاقية معالجة البيانات';

  @override
  String get legalServiceTerms => 'شروط الخدمات المهنية';

  @override
  String get legalHistory => 'ما وافقت عليه';

  @override
  String get legalNoHistory => 'لا يوجد شيء مسجل بعد.';

  @override
  String get aiConsentTitle => 'هل تشارك البيانات مع مزودي الذكاء الاصطناعي؟';

  @override
  String get aiConsentBody =>
      'للإجابة عبر Vi وتحويل الكلام إلى نص وقراءة المستندات، يرسل AskVi ما تكتبه أو تقوله أو ترفقه، مع سجلات الشركة اللازمة، إلى Anthropic وOpenAI. وقد تتم معالجتها خارج بلدك.';

  @override
  String get aiAllow => 'السماح';

  @override
  String get aiNotAllowed =>
      'لم يتم الإرسال. يحتاج Vi والصوت وقراءة المستندات إلى إذنك لمشاركة البيانات مع مزودي الذكاء الاصطناعي.';

  @override
  String get aiSharing => 'مشاركة البيانات مع الذكاء الاصطناعي';

  @override
  String get dictTitle => 'إملاء صوتي';

  @override
  String get dictByPhone =>
      'الإملاء الصوتي بواسطة هاتفك، وقد يُرسل الصوت إلى Apple أو Google.';

  @override
  String get dictListening => 'ابدأ بالكلام. تظهر كلماتك هنا أثناء حديثك.';

  @override
  String get dictLiveOff =>
      'الكلمات المباشرة غير متاحة الآن. تابع الكلام — ستظهر كلماتك عند الضغط على تم.';

  @override
  String get dictAllow => 'اسمح باستخدام الميكروفون للبدء…';

  @override
  String get dictHint =>
      'لا بأس بالتوقف. عند الضغط على تم نضيف علامات الترقيم والأرقام لتراجعها.';

  @override
  String dictSecondsLeft(int seconds) {
    return 'باقي $seconds ثانية — يتوقف الإملاء عند 5:00';
  }

  @override
  String get dictDone => 'تم';

  @override
  String get dictCancel => 'إلغاء';

  @override
  String get dictPolishing => 'نضيف الترقيم والأرقام والإملاء';

  @override
  String get dictFinishing => 'ننهي كلماتك…';

  @override
  String dictWaiting(int count) {
    return 'بانتظار مكان شاغر — أمامك $count';
  }

  @override
  String get dictServerNote =>
      'تتم المعالجة على خوادم AskVi نفسها. يُحذف التسجيل فور تحويله إلى نص.';

  @override
  String get dictUseWords => 'استخدم الكلمات الحالية';

  @override
  String get dictCheckEdit => 'راجع كلماتك وعدّلها';

  @override
  String get dictDoubleCheck => 'تأكد من هذه القيم قبل الإرسال';

  @override
  String get dictNothingSent => 'لا يُرسل شيء إلى Vi حتى تضغط إرسال.';

  @override
  String get dictDiscard => 'تجاهل';

  @override
  String get dictRecordMore => 'سجّل المزيد';

  @override
  String get dictAdd => 'أضف إلى الرسالة';

  @override
  String get dictTryAgain => 'حاول مرة أخرى';

  @override
  String get dictClose => 'إغلاق';

  @override
  String get dictTooShort => 'كان ذلك قصيرًا جدًا. استمر قليلًا وتحدّث.';

  @override
  String get dictNoMic =>
      'الوصول إلى الميكروفون متوقف. اسمح به من إعدادات جهازك أو اكتب.';

  @override
  String get dictUnavailable => 'الإملاء غير متاح الآن. يمكنك الكتابة.';

  @override
  String get dictNoSpeech =>
      'لم أسمع كلامًا. تحقق من الميكروفون وحاول مرة أخرى.';

  @override
  String get dictFailed => 'لم أستطع فهم التسجيل. حاول مرة أخرى أو اكتب.';

  @override
  String get dictLangAuto => 'تلقائي';

  @override
  String get dictLangEn => 'English';

  @override
  String get dictLangAr => 'العربية';

  @override
  String get dictOpen => 'إملاء صوتي';

  @override
  String dictRecordingNoLive(String language) {
    return 'جارٍ التسجيل. الكلمات المباشرة غير متاحة لـ $language؛ سيظهر نصك عند الضغط على إيقاف.';
  }

  @override
  String get dictKeepTalking => 'واصل الحديث. التوقف القصير لا بأس به.';

  @override
  String get dictStop => 'إيقاف';

  @override
  String get dictAdded => 'أُضيف بالصوت. يمكنك تعديله قبل الإرسال.';

  @override
  String get dictUsedLive =>
      'استخدمنا كلماتك المباشرة حتى لا يضيع شيء. يرجى مراجعة الصياغة.';

  @override
  String dictCheckBeforeSend(String items) {
    return 'راجع قبل الإرسال: $items';
  }

  @override
  String get setupProtectTitle => 'ابقَ محمياً';

  @override
  String get setupProtectBody =>
      'فعّل ما تريد. يمكنك تغييره لاحقاً من الإعدادات.';

  @override
  String get protectNotifyTitle => 'الإشعارات';

  @override
  String get protectNotifySub =>
      'تذكيرات الرخصة وضريبة القيمة المضافة والرواتب';

  @override
  String get protectLockTitle => 'قفل الوجه أو البصمة';

  @override
  String get protectLockSub => 'افتح AskVi بوجهك أو ببصمتك';

  @override
  String get handSetupProtect => 'شيئان سريعان';

  @override
  String get problemInvoices => 'فواتير متراكمة؟';

  @override
  String get problemReceipts => 'إيصالات ضائعة؟';

  @override
  String get problemPayroll => 'ملف الرواتب؟';

  @override
  String get problemLicence => 'رخصة توشك على الانتهاء؟';

  @override
  String get problemTax => 'ضريبة القيمة المضافة وضريبة الشركات؟';

  @override
  String get doneInvoice => 'تم إنشاء الفاتورة';

  @override
  String get doneExpense => 'تم تسجيل المصروف';

  @override
  String get donePayroll => 'ملف الرواتب جاهز';

  @override
  String get doneReminder => 'تم ضبط تذكير الانتهاء';

  @override
  String get doneVat => 'إقرار القيمة المضافة جاهز';

  @override
  String get doneCt => 'ضريبة الشركات جاهزة';

  @override
  String get codeVerified => 'تم التحقق';

  @override
  String get handMorning => 'صباح الخير';

  @override
  String get handAfternoon => 'مساء الخير';

  @override
  String get handEvening => 'مساء النور';

  @override
  String get welcomeTitleTeam => 'وفريقك الذكي يتولى الباقي.';

  @override
  String get welcomeTeam => 'الامتثال والمحاسبة والرواتب';

  @override
  String get newToAskVi => 'جديد على AskVi؟';

  @override
  String get handNeverMiss => 'لا يفوتك موعد';

  @override
  String get greetMorning => 'صباح الخير،';

  @override
  String get greetAfternoon => 'مساء الخير،';

  @override
  String get greetEvening => 'مساء الخير،';

  @override
  String get greetMorningAlone => 'صباح الخير.';

  @override
  String get greetAfternoonAlone => 'مساء الخير.';

  @override
  String get greetEveningAlone => 'مساء الخير.';

  @override
  String homeNeeds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أمرًا يحتاج إلى انتباهك.',
      few: '$count أمور تحتاج إلى انتباهك.',
      two: 'أمران يحتاجان إلى انتباهك.',
      one: 'أمر واحد يحتاج إلى انتباهك.',
    );
    return '$_temp0';
  }

  @override
  String get homeQuiet => 'لا شيء يحتاج إليك اليوم.';

  @override
  String get reviewLabel => 'مراجعة';

  @override
  String get quickInvoice => 'فاتورة';

  @override
  String get quickExpense => 'مصروف';

  @override
  String get quickScan => 'مسح';

  @override
  String payrollToApprove(String month) {
    return 'رواتب $month';
  }

  @override
  String payrollReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موظفًا · جاهزة للاعتماد',
      few: '$count موظفين · جاهزة للاعتماد',
      two: 'موظفان · جاهزة للاعتماد',
      one: 'موظف واحد · جاهزة للاعتماد',
    );
    return '$_temp0';
  }

  @override
  String overdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخر $days يومًا',
      few: 'متأخر $days أيام',
      two: 'متأخر يومين',
      one: 'متأخر يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String get totalToPay => 'المبلغ المستحق للدفع';

  @override
  String get nothingPaidYet => 'لا يُدفع شيء حتى تعتمد.';

  @override
  String get nextDate => 'الموعد التالي';

  @override
  String get seeDates => 'عرض كل المواعيد';

  @override
  String get scanHint => 'صوّر الإيصال وسيملأ Vi النموذج.';

  @override
  String get checkReading => 'قرأ AI Akash إيصالك. يرجى مراجعته.';

  @override
  String dueWithin(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'خلال $days يومًا',
      few: 'خلال $days أيام',
      two: 'خلال يومين',
      one: 'خلال يوم واحد',
      zero: 'مستحق اليوم',
    );
    return '$_temp0';
  }

  @override
  String get viStepWorking => 'يعمل';

  @override
  String get viStepWaiting => 'بالانتظار';

  @override
  String get viStepDone => 'تم';

  @override
  String get viStepFailed => 'لم يتم';

  @override
  String get viWriting => 'يكتب إجابتك';

  @override
  String viStepsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت $count خطوة',
      few: 'تمت $count خطوات',
      two: 'تمت خطوتان',
      one: 'تمت خطوة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get navMenu => 'القائمة';

  @override
  String get menuCompany => 'إعدادات الشركة';

  @override
  String get menuHelp => 'المساعدة والدعم';

  @override
  String get menuYouSub => 'الملف الشخصي والأمان واللغة وتسجيل الخروج';

  @override
  String get menuBooksSub => 'الفواتير والمصروفات والعملاء';

  @override
  String get menuPayrollSub =>
      'الموظفون وكشوف الرواتب ونظام حماية الأجور والمكافأة';

  @override
  String get menuComplianceSub => 'الرخص والتأشيرات والتذكيرات والطلبات';

  @override
  String get menuReportsSub => 'الأرباح والخسائر والميزانية ودفتر الأستاذ';

  @override
  String get menuDocumentsSub => 'ملفات الشركة والملفات المرفوعة والمشتركة';

  @override
  String get menuCompanySub => 'البيانات والأشخاص والفريق والباقة';

  @override
  String get menuHelpSub => 'المستشار والتذاكر والأدلة والشروط';

  @override
  String get addToBooks => 'إضافة إلى الدفاتر';

  @override
  String get addToPayroll => 'إضافة إلى الرواتب';

  @override
  String get addToCompliance => 'إضافة إلى الامتثال';

  @override
  String get groupSales => 'المبيعات';

  @override
  String get groupPurchases => 'المشتريات';

  @override
  String get groupContacts => 'جهات الاتصال والمنتجات';

  @override
  String get groupPay => 'الدفع';

  @override
  String get actInvoice => 'إنشاء فاتورة';

  @override
  String get actEstimate => 'إنشاء عرض سعر';

  @override
  String get actReceipt => 'إنشاء إيصال بيع';

  @override
  String get actReceivePayment => 'استلام دفعة';

  @override
  String get actExpense => 'تسجيل مصروف';

  @override
  String get actBill => 'إنشاء فاتورة مورد';

  @override
  String get actPaySupplier => 'تسجيل دفعة لمورد';

  @override
  String get actPayslip => 'إصدار كشف راتب';

  @override
  String get actSalaryPayment => 'تسجيل دفع راتب';

  @override
  String get actGratuity => 'حساب المكافأة';

  @override
  String get actLicence => 'تحديث الرخصة التجارية';

  @override
  String get actVisa => 'إضافة تأشيرة أو هوية';

  @override
  String get booksMore => 'البنك والضريبة والمدفوعات والمزيد';

  @override
  String get recentInvoices => 'أحدث الفواتير';

  @override
  String get previousPayrolls => 'الرواتب السابقة';

  @override
  String netPayFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صافي الرواتب لعدد $count موظفين',
      one: 'صافي الراتب لموظف واحد',
    );
    return '$_temp0';
  }

  @override
  String get saveDraft => 'حفظ كمسودة';

  @override
  String get draftSaved => 'تم حفظ المسودة. لم تُسجل في دفاترك بعد.';

  @override
  String get totalWithVat => 'الإجمالي شامل الضريبة';

  @override
  String get productsAndServices => 'المنتجات والخدمات';

  @override
  String get addIfNeeded => 'أضف عند الحاجة';

  @override
  String get notesShort => 'ملاحظات';

  @override
  String get scanReceiptTab => 'مسح الإيصال';

  @override
  String get enterManually => 'إدخال يدوي';

  @override
  String get viReadReceipt => 'قرأ Vi هذا الإيصال';

  @override
  String get replaceLabel => 'استبدال';

  @override
  String includesVat(String amount) {
    return 'يشمل ضريبة $amount';
  }

  @override
  String get splitLines => 'تقسيم إلى بنود';

  @override
  String get saveExpense => 'حفظ المصروف';

  @override
  String get saveBill => 'حفظ الفاتورة';

  @override
  String get listAll => 'الكل';

  @override
  String get listNoMatch => 'لم يتم العثور على شيء';

  @override
  String get listShowAll => 'عرض الكل';

  @override
  String get listOwesYou => 'مدين لك';

  @override
  String listCapped(int count) {
    return 'هذه أحدث $count. الأقدم موجودة على الموقع.';
  }

  @override
  String get listMoneyIn => 'الوارد';

  @override
  String get listMoneyOut => 'الصادر';

  @override
  String get saleAnother => 'إضافة منتج أو خدمة أخرى';

  @override
  String saleItemsCount(int count) {
    return 'المنتجات والخدمات ($count)';
  }

  @override
  String get saleOneTime => 'بند لمرة واحدة';

  @override
  String get saleOneTimeBody => 'على هذا المستند فقط، ولا يُحفظ في قائمتك';

  @override
  String saleUse(String text) {
    return 'استخدام \"$text\"';
  }

  @override
  String get saleCustomer => 'العميل';

  @override
  String get saleNewCustomer => 'إضافة عميل جديد';

  @override
  String get saleNewProduct => 'إضافة منتج أو خدمة جديدة';

  @override
  String get saleTypeName => 'ابحث أو اكتب اسمًا';

  @override
  String get saleInvoiceDetails => 'تفاصيل الفاتورة';

  @override
  String get saleEstimateDetails => 'تفاصيل عرض السعر';

  @override
  String get saleReceiptDetails => 'تفاصيل الإيصال';

  @override
  String saleDue(String date) {
    return 'الاستحقاق $date';
  }

  @override
  String saleValid(String date) {
    return 'صالح حتى $date';
  }

  @override
  String saleReceived(String date) {
    return 'تم الاستلام $date';
  }

  @override
  String saleDated(String date) {
    return 'بتاريخ $date';
  }

  @override
  String saleInto(String account) {
    return 'مدفوع إلى $account';
  }

  @override
  String get saleNeedCustomer => 'أضف عميلًا أولًا.';

  @override
  String get saleNeedItem => 'أضف منتجًا أو خدمة أولًا.';

  @override
  String get saleItemNeeds => 'أدخل الوصف والكمية والسعر.';

  @override
  String get saleAdd => 'إضافة';

  @override
  String get spendFor => 'لأي غرض كان؟';

  @override
  String get spendItem => 'بند';

  @override
  String get spendAddItem => 'إضافة بند';

  @override
  String get spendAnother => 'إضافة بند آخر';

  @override
  String spendItemsCount(int count) {
    return 'البنود ($count)';
  }

  @override
  String get spendNewSupplier => 'إضافة مورد جديد';

  @override
  String get spendNeedSupplier => 'أضف موردًا أولًا.';

  @override
  String get spendNeedItem => 'أضف بندًا أولًا.';

  @override
  String get spendBillDetails => 'تفاصيل فاتورة المورد';

  @override
  String get spendExpenseDetails => 'تفاصيل المصروف';

  @override
  String get spendAddNumber => 'أضف رقم الفاتورة أو الإيصال';

  @override
  String spendNumber(String number) {
    return 'رقم $number';
  }

  @override
  String spendFrom(String account) {
    return 'مدفوع من $account';
  }

  @override
  String get spendVatIn => 'شامل ضريبة 5%';

  @override
  String get spendVatAdded => 'تضاف ضريبة 5%';

  @override
  String get updateNow => 'تحديث AskVi';

  @override
  String get updateReadyTitle => 'يتوفر إصدار جديد';

  @override
  String get updateReadyBody =>
      'حدّث AskVi للحصول على أحدث الميزات والإصلاحات. لن يستغرق ذلك سوى لحظات.';

  @override
  String get updateLater => 'لاحقًا';

  @override
  String get myProviders => 'مقدمو الخدمات';

  @override
  String get myProvidersSub => 'يفتح على الموقع';

  @override
  String get provTitle => 'مزوّدو الخدمة';

  @override
  String get provTitleOne => 'مزوّد الخدمة';

  @override
  String get provAdd => 'إضافة مزوّد';

  @override
  String get provEdit => 'تعديل المزوّد';

  @override
  String get provSave => 'حفظ المزوّد';

  @override
  String get provRenewals => 'تجديد الرخصة والتأشيرات';

  @override
  String get provAccounting => 'المحاسبة';

  @override
  String get provVat => 'ضريبة القيمة المضافة';

  @override
  String get provCorporateTax => 'ضريبة الشركات';

  @override
  String get provAudit => 'التدقيق';

  @override
  String get provCompany => 'اسم الشركة';

  @override
  String get provMobile => 'رقم الجوال';

  @override
  String get provDoes => 'ماذا يقدّم لك؟';

  @override
  String get provFormHelp =>
      'الشركة التي تتعامل معها. يراسلها Vi لطلب عروض الأسعار عندما تطلب ذلك فقط.';

  @override
  String get provNeedName => 'أدخل اسم شركة المزوّد.';

  @override
  String get provNeedEmail => 'أدخل بريداً إلكترونياً صحيحاً.';

  @override
  String get provNeedArea => 'اختر ما يقدّمه لك هذا المزوّد.';

  @override
  String get provFirstTitle => 'أضف مزوّد الخدمة أولاً';

  @override
  String get provFirstBody =>
      'يصل طلبك إلى الشركة التي تجدّد رخصتك وتأشيراتك. أضفها مرة واحدة بالاسم والبريد الإلكتروني ورقم الجوال، ثم يطلب Vi منها عرض سعر.';

  @override
  String get provEmptyTitle => 'من يجدّد رخصتك وتأشيراتك؟';

  @override
  String get provEmptyBody =>
      'أضف مزوّدك مرة واحدة. يطلب Vi منه عرض سعر والمستندات المطلوبة، ويظهر الرد هنا.';

  @override
  String get provAskTitle => 'طلب عرض سعر';

  @override
  String get provAsk => 'إرسال إلى المزوّد';

  @override
  String get provAskWhat => 'ماذا تحتاج؟';

  @override
  String provAskBody(String name) {
    return 'يراسل Vi $name لمعرفة السعر والمستندات المطلوبة.';
  }

  @override
  String get provAskShares =>
      'تتضمن الرسالة اسم شركتك ورقم الرخصة والجهة والتاريخ واسمك وبريدك الإلكتروني. لا تُرسل أي مستندات. القرار بشأن العرض لك.';

  @override
  String get provVisa => 'تجديد التأشيرة';

  @override
  String get provCard => 'تجديد بطاقة المنشأة';

  @override
  String get provOwnerOnly => 'هذا متاح لمالك الشركة فقط.';

  @override
  String get provQuotes => 'عروض الأسعار من مزوّدك';

  @override
  String get provReady => 'عرض للمراجعة';

  @override
  String get provAccepted => 'مقبول';

  @override
  String get provDeclined => 'مرفوض';

  @override
  String get provNoAnswer => 'لا يوجد رد';

  @override
  String get provExpired => 'انتهت صلاحية العرض';

  @override
  String get provFailed => 'تعذّر إرسال البريد';

  @override
  String get provClosed => 'مغلق';

  @override
  String get provWaiting => 'بانتظار العرض';

  @override
  String get provAccept => 'قبول العرض';

  @override
  String get provDecline => 'رفض';

  @override
  String get provStop => 'إيقاف هذا الطلب';

  @override
  String get provValid => 'صالح حتى';

  @override
  String get provDocuments => 'المستندات المطلوبة';

  @override
  String get provNote => 'ملاحظتهم';

  @override
  String get provCallThem => 'يرجى الاتصال بهم. سيظهر العرض هنا إذا أجابوا.';

  @override
  String get tplGroupAll => 'الكل';

  @override
  String get tplGroupBoxes => 'مربعات وخطوط';

  @override
  String get tplGroupStatement => 'كشف';

  @override
  String get tplGroupSimple => 'بسيط';

  @override
  String get tplGroupColour => 'ملوّن';

  @override
  String get tplGroupTrade => 'حسب النشاط';

  @override
  String get tplBoxed => 'مربعات';

  @override
  String get tplGrid => 'شبكة كاملة';

  @override
  String get tplProject => 'مشروع';

  @override
  String get tplStatement => 'ملخص';

  @override
  String get tplCorporate => 'شركات';

  @override
  String get tplLines => 'خطوط واضحة';

  @override
  String get tplMinimal => 'بسيط جدًا';

  @override
  String get tplLetter => 'ترويسة رسمية';

  @override
  String get tplCompact => 'مضغوط';

  @override
  String get tplClassic => 'كلاسيكي';

  @override
  String get tplEditorial => 'ترويسة ملونة';

  @override
  String get tplSidebar => 'لوحة جانبية';

  @override
  String get tplBold => 'بارز';

  @override
  String get tplModern => 'عصري';

  @override
  String get tplLuxe => 'فاخر';

  @override
  String get tplServices => 'خدمات';

  @override
  String get tplRetail => 'متجر';

  @override
  String get tplFreight => 'تجارة وشحن';

  @override
  String tplSamplePage(String name) {
    return 'قالب $name على صفحة A4 ببيانات تجريبية';
  }

  @override
  String get tplOpenPage => 'فتح الصفحة التجريبية';

  @override
  String get invTitleLabel => 'عنوان المستند';

  @override
  String get invTitleTax => 'فاتورة ضريبية';

  @override
  String get invTitlePlain => 'فاتورة';

  @override
  String get invTitleNoTrn =>
      'تحتاج الفاتورة الضريبية إلى رقم التسجيل الضريبي، ولا يوجد رقم محفوظ لشركتك. أضفه في صفحة شركتك على askvi.ae، أو اختر «فاتورة». ويمكنك حفظها كما هي.';

  @override
  String firmClosedTitle(String firm) {
    return '$firm تتولى هذا نيابة عنك';
  }

  @override
  String firmClosedBody(String company) {
    return 'هذا القسم غير متاح لشركة $company. تواصل مع مكتبك إذا احتجت إليه.';
  }

  @override
  String get firmContact => 'تواصل مع مكتبك';

  @override
  String get firmRequest => 'إرسال طلب';
}
