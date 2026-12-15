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
  String get welcomeTitle => 'شركتك في أيدٍ أمينة.';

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
  String get talkToAdvisor => 'تحدّث إلى مستشار';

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
  String get navHelp => 'المساعدة والمستشار';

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
  String get scanNotStored => 'تعذّر حفظ الملف. يمكنك رفعه لاحقاً من askvi.ae.';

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
      'يظهر هنا الملاك والمديرون والموظفون. أضفهم على askvi.ae.';

  @override
  String get newRequest => 'طلب جديد';

  @override
  String get noRequests => 'لا توجد طلبات بعد';

  @override
  String get noRequestsBody => 'ابدأ طلباً وسيتولاه أحد المستشارين.';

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
  String get sheetNotBalanced => 'الميزانية غير متوازنة. تحقق منها في الموقع.';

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
  String get helpAdvisorBody => 'اطلب من مختص أن يقوم بالعمل';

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
      'ألغِ خطتك المدفوعة أولاً من الموقع، ضمن الفوترة. حذف الحساب لا يوقف الدفع بالبطاقة.';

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
      'لا توجد فترة محاسبية مفتوحة. افتح الدفاتر في الموقع.';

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
  String get productIncomplete => 'أدخل الاسم والرمز والوصف والسعر.';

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
      'نذكّرك قبل موعد الرخصة أو الإقامة أو ضريبة القيمة المضافة، وعندما يرد مستشارك.';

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
  String get noticeRequestsNote =>
      'عندما يحتاج مستشارك شيئًا أو ينتهي من العمل';

  @override
  String get noticeTickets => 'تذاكر الدعم';

  @override
  String get noticeTicketsNote => 'الردود وتغيّر الحالة';

  @override
  String get updateNeededTitle => 'يلزم التحديث';

  @override
  String get updateNeededBody =>
      'هذا الإصدار من AskVi قديم. ثبّت أحدث إصدار للمتابعة.';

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
  String get yourAdvisor => 'مستشارك';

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
  String get planPremiumName => 'Premium';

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
  String get inboxUpgrade => 'جزء من باقتي AskVi Business وPremium';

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
}
