// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navCompany => 'Company';

  @override
  String get navVi => 'Ask Vi';

  @override
  String get navBooks => 'Books';

  @override
  String get navMore => 'More';

  @override
  String comingSoon(String title) {
    return '$title is next on the build list';
  }

  @override
  String get welcomeTitle => 'Your company, handled.';

  @override
  String get welcomeBody =>
      'Licences, VAT, payroll and books for your UAE business, with Vi to answer anything.';

  @override
  String get getStarted => 'Get started';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get back => 'Back';

  @override
  String get signIn => 'Sign in';

  @override
  String get checkEmail => 'Check your email';

  @override
  String codeSentTo(String email) {
    return 'We sent a 6-digit code to $email.';
  }

  @override
  String get emailYouCode => 'We will email you a code. No password needed.';

  @override
  String get workEmail => 'Work email';

  @override
  String get sixDigitCode => '6-digit code';

  @override
  String get verify => 'Verify';

  @override
  String get sendCode => 'Send code';

  @override
  String get errEmail => 'Enter your work email';

  @override
  String get errCodeFormat => 'Enter the 6-digit code.';

  @override
  String get errTooMany =>
      'Too many tries. Wait a minute and ask for a new code.';

  @override
  String get errSend =>
      'We could not send the code. Check your connection and try again.';

  @override
  String get errWrongCode =>
      'That code is not right or has expired. Ask for a new one.';

  @override
  String get errVerify => 'We could not verify the code. Try again.';

  @override
  String get errGeneric => 'That did not work. Check and try again.';

  @override
  String get homeTitle => 'What do you need today?';

  @override
  String get askViHint => 'Ask Vi about your company';

  @override
  String get needsAttention => 'Needs your attention';

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Try again';

  @override
  String get refresh => 'Refresh';

  @override
  String get signOut => 'Sign out';

  @override
  String get talkToAdvisor => 'Talk to an advisor';

  @override
  String get searchOrAsk => 'Search or ask Vi';

  @override
  String get chooseCompany => 'Choose a company';

  @override
  String get yourCompanies => 'Your companies';

  @override
  String get licenceExpires => 'Trade licence expiry';

  @override
  String get nothingDue => 'Nothing due soon';

  @override
  String get nothingDueBody => 'No licence expires in the next 90 days.';

  @override
  String get noCompanyTitle => 'No company yet';

  @override
  String get noCompanyBody => 'Add your company to see its licence and dates.';

  @override
  String get offlineTitle => 'You are offline';

  @override
  String get offlineBody => 'Check your connection and try again.';

  @override
  String get serverTitle => 'AskVi is not answering';

  @override
  String get serverBody => 'Try again in a minute. Your data is safe.';

  @override
  String get busyTitle => 'Please wait a moment';

  @override
  String get forbiddenTitle => 'This could not be opened';

  @override
  String get forbiddenBody => 'Your account cannot open this.';

  @override
  String get signedOutTitle => 'Sign in again';

  @override
  String get signedOutBody => 'Your session has ended.';

  @override
  String get fieldName => 'Company';

  @override
  String get fieldPlace => 'Jurisdiction';

  @override
  String get fieldExpiry => 'Licence expiry';

  @override
  String get fieldStatus => 'Time left';

  @override
  String get notRecorded => 'Not recorded';

  @override
  String get expired => 'Expired';

  @override
  String get navOverview => 'Overview';

  @override
  String get navSearch => 'Search';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navCompliance => 'Compliance';

  @override
  String get navDocuments => 'Documents';

  @override
  String get navPeople => 'People';

  @override
  String get navRequests => 'Requests';

  @override
  String get navInvoices => 'Invoices';

  @override
  String get navBills => 'Bills';

  @override
  String get navExpenses => 'Expenses';

  @override
  String get navBank => 'Bank';

  @override
  String get navReports => 'Reports';

  @override
  String get navVat => 'VAT';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navPayroll => 'Payroll';

  @override
  String get navGratuity => 'Gratuity';

  @override
  String get navSupport => 'Support';

  @override
  String get navHelp => 'Help and advisor';

  @override
  String get navTeam => 'Team';

  @override
  String get navSettings => 'Settings';

  @override
  String get navBilling => 'Plan and billing';

  @override
  String daysLeft(int count) {
    return '$count days left';
  }

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get twoStepTitle => 'Two-step code';

  @override
  String get twoStepBody =>
      'Open your authenticator app and enter the 6-digit code for AskVi.';

  @override
  String get errTwoStep =>
      'That code is not right. Check your authenticator and try the newest one.';

  @override
  String get errGoogle =>
      'Google sign-in did not finish. Try again, or use your email.';

  @override
  String get errApple =>
      'Apple sign-in did not finish. Try again, or use your email.';

  @override
  String get lockedTitle => 'AskVi is locked';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockReason => 'Unlock AskVi';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockBody =>
      'Ask for your fingerprint, face or passcode when you open AskVi.';

  @override
  String get appLockUnavailable =>
      'Set a screen lock on this device to use this.';

  @override
  String get addCompany => 'Add a company';

  @override
  String get addCompanyBody =>
      'Start from your trade licence, or type the details yourself. Nothing is added until you confirm.';

  @override
  String get scanCamera => 'Take a photo of the licence';

  @override
  String get scanCameraBody => 'Flat, well lit, whole page';

  @override
  String get scanFile => 'Choose a file';

  @override
  String get scanFileBody => 'PDF or picture, up to 9 MB';

  @override
  String get typeItIn => 'Type it in';

  @override
  String get typeItInBody => 'Enter the details yourself.';

  @override
  String get scanPrivacy =>
      'To read a licence, the file is sent to our AI provider. The file is kept with your company documents.';

  @override
  String get scanReading =>
      'Reading your licence. This can take up to a minute.';

  @override
  String get scanUnreadable =>
      'We could not read this file clearly. Try a sharper photo or the PDF, or type it in.';

  @override
  String get scanNotLicence =>
      'This does not look like a UAE trade licence. Choose another file, or type it in.';

  @override
  String get scanUnsupported =>
      'Choose a PDF or a picture (JPEG, PNG, WebP, HEIC).';

  @override
  String get scanTooLarge =>
      'This file is larger than 9 MB. Choose a smaller one.';

  @override
  String get scanUnavailable =>
      'Reading documents is not available right now. You can type the details in.';

  @override
  String get scanNotStored =>
      'The file itself could not be saved. Upload it later on askvi.ae.';

  @override
  String get checkDetails => 'Check what was read and correct anything wrong.';

  @override
  String get fieldLegalName => 'Legal name';

  @override
  String get fieldLegalForm => 'Legal form';

  @override
  String get fieldLicenceNumber => 'Licence number';

  @override
  String get fieldRegistrationNumber => 'Registration number';

  @override
  String get fieldIssueDate => 'Issue date';

  @override
  String get activities => 'Activities';

  @override
  String get confirmAdd => 'Confirm and add company';

  @override
  String get startAgain => 'Start again';

  @override
  String get errCompanyName => 'Enter the company\'s legal name';

  @override
  String get clear => 'Clear';

  @override
  String get cannotOpen => 'This file could not be opened on this device.';

  @override
  String get needsAction => 'Needs action';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get seeAll => 'See all';

  @override
  String get allClear => 'Nothing needs your attention';

  @override
  String get allClearBody =>
      'Recorded dates will appear here before they are due.';

  @override
  String get partialData =>
      'Some companies could not be checked. This list may be incomplete.';

  @override
  String get details => 'Details';

  @override
  String get deadlines => 'Deadlines';

  @override
  String get fieldEstablishmentNumber => 'Establishment card number';

  @override
  String get fieldEstablishmentExpiry => 'Establishment card expiry';

  @override
  String get upload => 'Upload';

  @override
  String get uploadDocument => 'Upload a document';

  @override
  String get documentType => 'Kind of document';

  @override
  String get noDocuments => 'No documents yet';

  @override
  String get noDocumentsBody =>
      'Upload your licence and other company papers to keep them here.';

  @override
  String get open => 'Open';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteTitle => 'Delete this document?';

  @override
  String deleteBody(String name) {
    return '$name will be removed for everyone with access to this company.';
  }

  @override
  String get uploaded => 'Document uploaded';

  @override
  String get moreOnWeb =>
      'Only the newest 50 are shown. See the rest on askvi.ae.';

  @override
  String get noPeople => 'No people recorded';

  @override
  String get noPeopleBody =>
      'Owners, managers and employees appear here. Add them on askvi.ae.';

  @override
  String get newRequest => 'New request';

  @override
  String get noRequests => 'No requests yet';

  @override
  String get noRequestsBody =>
      'Start a request and an advisor will pick it up.';

  @override
  String get requestKind => 'What do you need help with?';

  @override
  String get describeNeed => 'Describe what you need';

  @override
  String get sendRequest => 'Send request';

  @override
  String get youAsked => 'You asked';

  @override
  String get neededFromYou => 'Needed from you';

  @override
  String get updates => 'Updates';

  @override
  String get files => 'Files';

  @override
  String get yourAnswer => 'Your answer';

  @override
  String get sendAnswer => 'Send answer';

  @override
  String get chooseDocument => 'Choose one of your documents';

  @override
  String get answered => 'Answer sent';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get noNotificationsBody =>
      'Updates about your requests and dates appear here.';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get unread => 'New';

  @override
  String get companyDetails => 'Company contact details';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get address => 'Address';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get teamContacts => 'Team contacts';

  @override
  String get whoHasAccess => 'Who has access';

  @override
  String get manageOnWeb =>
      'Changing someone’s role and staff access are on askvi.ae.';

  @override
  String get ownerOnly => 'Only the company owner can see this.';

  @override
  String get kindLicence => 'Trade licence expiry';

  @override
  String get kindEstablishment => 'Establishment card expiry';

  @override
  String get kindPassport => 'Passport expiry';

  @override
  String get kindVisa => 'Residence visa expiry';

  @override
  String get kindEid => 'Emirates ID expiry';

  @override
  String get kindCt => 'Corporate tax filing';

  @override
  String get kindVat => 'VAT return';

  @override
  String get kindOther => 'Recorded date';

  @override
  String get docTradeLicence => 'Trade licence';

  @override
  String get docIncorporation => 'Certificate of incorporation';

  @override
  String get docMoa => 'Memorandum and articles';

  @override
  String get docResolution => 'Board resolution';

  @override
  String get docPoa => 'Power of attorney';

  @override
  String get docShareCert => 'Share certificate';

  @override
  String get docEstablishment => 'Establishment card';

  @override
  String get docVat => 'VAT certificate';

  @override
  String get docCt => 'Corporate tax certificate';

  @override
  String get docLease => 'Lease or Ejari';

  @override
  String get docPassport => 'Passport';

  @override
  String get docEid => 'Emirates ID';

  @override
  String get docVisa => 'Residence visa';

  @override
  String get docOther => 'Other document';

  @override
  String get reqAmendment => 'Licence amendment';

  @override
  String get reqRenewal => 'Licence renewal';

  @override
  String get reqShareholder => 'Shareholder change';

  @override
  String get reqManager => 'Manager or director change';

  @override
  String get reqActivity => 'Activity addition';

  @override
  String get reqLiquidation => 'Liquidation';

  @override
  String get reqTax => 'Tax and compliance support';

  @override
  String get reqDocument => 'Document support';

  @override
  String get reqOther => 'Other professional service';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusSubmitted => 'Submitted';

  @override
  String get statusAssigned => 'Assigned';

  @override
  String get statusWaiting => 'Waiting for you';

  @override
  String get statusProgress => 'In progress';

  @override
  String get statusReview => 'Ready for review';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get roleShareholder => 'Shareholder';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleDirector => 'Director';

  @override
  String get roleEmployee => 'Employee';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleUbo => 'Beneficial owner';

  @override
  String get viNewChat => 'New chat';

  @override
  String get viHistory => 'Past chats';

  @override
  String get viNoChats => 'No past chats yet.';

  @override
  String get viScopeTitle => 'Ask about';

  @override
  String get viAllCompanies => 'All companies';

  @override
  String get viGeneral => 'General question';

  @override
  String get viCompanyNote => 'Vi reads this company\'s records.';

  @override
  String get viAllNote => 'Dates and records across your companies.';

  @override
  String get viGeneralNote => 'No company records are used.';

  @override
  String get viGreeting => 'What can I help with?';

  @override
  String get viThinking => 'Vi is thinking';

  @override
  String get viNotSent => 'Vi did not answer.';

  @override
  String get viAttachFile => 'Attach a file';

  @override
  String get viAttachPhoto => 'Take a photo';

  @override
  String get viRemoveFile => 'Remove file';

  @override
  String get viSend => 'Send';

  @override
  String get viSuggestDue => 'What is due next?';

  @override
  String get viSuggestExpiry => 'When does the licence expire?';

  @override
  String get viSuggestDocs => 'Which documents do we have?';

  @override
  String get viSuggestVisa => 'Which visa expires next?';

  @override
  String get viSuggestMonth => 'What is due this month?';

  @override
  String get viSuggestRenew => 'How do I renew a trade licence?';

  @override
  String get viSuggestVat => 'When must a company register for VAT?';

  @override
  String get viOpenLinkTitle => 'Open this link?';

  @override
  String get viOpenLink => 'Open link';

  @override
  String get viConfirmTitle => 'Confirm a change';

  @override
  String viConfirmLead(String company) {
    return 'Vi prepared this change for $company. Nothing has been saved yet.';
  }

  @override
  String viConfirmPayroll(String month) {
    return 'Create a draft payroll run for $month';
  }

  @override
  String get viConfirmNote =>
      'This only starts a draft. Calculating, approving and paying stay in Payroll, with their own checks.';

  @override
  String get viConfirmButton => 'Create the draft';

  @override
  String get viConfirmDone => 'Done.';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusPartPaid => 'Part paid';

  @override
  String get statusUnpaid => 'Unpaid';

  @override
  String get statusSaved => 'Saved';

  @override
  String get newInvoice => 'New invoice';

  @override
  String get noInvoices => 'No invoices yet';

  @override
  String get noInvoicesBody =>
      'Invoices you create here or on the website appear in this list.';

  @override
  String get invoiceTitle => 'Invoice';

  @override
  String get notIssued => 'Not issued';

  @override
  String get dueOn => 'Due';

  @override
  String get lineDescription => 'Description';

  @override
  String get lineQuantity => 'Qty';

  @override
  String get linePrice => 'Price';

  @override
  String get vatLabel => 'VAT';

  @override
  String get netAmount => 'Before VAT';

  @override
  String get totalAmount => 'Total';

  @override
  String get stillOwed => 'Still owed';

  @override
  String get issueInvoice => 'Issue invoice';

  @override
  String get issueConfirmTitle => 'Issue this invoice?';

  @override
  String get issueConfirmBody =>
      'It gets its number and goes into your books. After that it cannot be edited; corrections are made on the website.';

  @override
  String get savedNotIssued => 'Saved only. It is not in your books yet.';

  @override
  String get invoiceIncomplete =>
      'Enter the customer, and a description, quantity and price on every line.';

  @override
  String get customerName => 'Customer name';

  @override
  String get paymentDue => 'Payment due';

  @override
  String get dueOnReceipt => 'On receipt';

  @override
  String get addLine => 'Add a line';

  @override
  String get removeLine => 'Remove line';

  @override
  String get invoiceNotes => 'Notes on the invoice (optional)';

  @override
  String get saveInvoice => 'Save invoice';

  @override
  String get vatStandard => '5% VAT';

  @override
  String get vatZero => 'Zero rated';

  @override
  String get vatExempt => 'Exempt';

  @override
  String get cashAndBank => 'Cash and bank';

  @override
  String get owedToYou => 'Owed to you';

  @override
  String get youOwe => 'You owe';

  @override
  String get profitThisYear => 'Profit this year';

  @override
  String get noBills => 'No bills yet';

  @override
  String get noExpenses => 'No expenses yet';

  @override
  String get noAccounts => 'No bank or cash account yet';

  @override
  String get statementTitle => 'Account';

  @override
  String get balanceLabel => 'Balance';

  @override
  String get noEntries => 'Nothing recorded yet';

  @override
  String get notYetDue => 'Not yet due';

  @override
  String get late30 => '1 to 30 days late';

  @override
  String get late60 => '31 to 60 days late';

  @override
  String get late90 => '61 to 90 days late';

  @override
  String get lateOlder => 'Over 90 days late';

  @override
  String get profitAndLoss => 'Profit and loss';

  @override
  String get nothingPosted => 'Nothing is in the books for this period yet.';

  @override
  String get incomeLabel => 'Income';

  @override
  String get expensesLabel => 'Expenses';

  @override
  String get profitLabel => 'Profit';

  @override
  String get marginLabel => 'Margin';

  @override
  String get balanceSheet => 'Balance sheet';

  @override
  String get assetsLabel => 'Assets';

  @override
  String get liabilitiesLabel => 'Liabilities';

  @override
  String get equityLabel => 'Equity';

  @override
  String get sheetNotBalanced =>
      'The balance sheet does not balance. Check it on the website.';

  @override
  String get vatOnSales => 'VAT on sales';

  @override
  String get vatToRecover => 'VAT to recover';

  @override
  String get vatPayable => 'VAT to pay';

  @override
  String get vatSupplies => 'Amounts before VAT';

  @override
  String get totalSupplies => 'Sales';

  @override
  String get totalPurchases => 'Purchases';

  @override
  String get vatFileOnWebsite =>
      'This is a summary. Check the full return on the website before filing with the tax authority.';

  @override
  String get addCustomer => 'Add customer';

  @override
  String get noCustomers => 'No customers yet';

  @override
  String get emailOptional => 'Email (optional)';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get trnOptional => 'Tax number, TRN (optional)';

  @override
  String dueInDays(int days) {
    return 'In $days days';
  }

  @override
  String get addressLabel => 'Address';

  @override
  String get nameAndAddress => 'Enter the customer\'s name and address.';

  @override
  String get runDraft => 'Draft';

  @override
  String get runCalculated => 'To approve';

  @override
  String get runApproved => 'Approved';

  @override
  String get runCorrection => 'Needs correction';

  @override
  String get chooseMonth => 'Choose the month';

  @override
  String get employeesTitle => 'Employees';

  @override
  String activeCount(int count) {
    return '$count active';
  }

  @override
  String employeeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count employees',
      one: '1 employee',
    );
    return '$_temp0';
  }

  @override
  String get startPayroll => 'Start payroll';

  @override
  String get noRuns => 'No payroll yet';

  @override
  String get wagesDueOn => 'Wages due';

  @override
  String get regularPay => 'Salary and allowances';

  @override
  String get additions => 'Overtime, bonus and extras';

  @override
  String get deductionsLabel => 'Deductions';

  @override
  String get netPay => 'Net pay';

  @override
  String get notIncluded => 'Not included';

  @override
  String get calculatePayroll => 'Calculate';

  @override
  String get beforeCalculate =>
      'Enter overtime, bonuses and deductions first. Calculating fixes the figures.';

  @override
  String get approvePayroll => 'Approve payroll';

  @override
  String approveTitle(String month) {
    return 'Approve $month?';
  }

  @override
  String approveBody(String amount) {
    return 'Net pay $amount. The payroll is locked and recorded in your books. No money is paid by this.';
  }

  @override
  String get notInBooks => 'Approved, but not yet in Books.';

  @override
  String get noEmployees => 'No employees yet';

  @override
  String get inactive => 'Inactive';

  @override
  String get joinedOn => 'Joined';

  @override
  String get basicPay => 'Basic salary';

  @override
  String get housingPay => 'Housing';

  @override
  String get transportPay => 'Transport';

  @override
  String get otherPay => 'Other';

  @override
  String get gratuityToday => 'Owed if all left today';

  @override
  String get calculateOne => 'Calculate for one person';

  @override
  String get notCalculated => 'Not calculated';

  @override
  String get gratuityRules =>
      'General UAE federal private-sector rules. They are not yet confirmed by a UAE labour-law adviser.';

  @override
  String get lastDay => 'Last working day';

  @override
  String get unpaidDays => 'Unpaid leave days';

  @override
  String get calculate => 'Calculate';

  @override
  String get gratuityDue => 'Gratuity';

  @override
  String get gratuityCapped =>
      'The limit of two years of basic salary applied.';

  @override
  String get gratuityIncomplete =>
      'Enter the joining date, a later last day, the basic salary and the unpaid days.';

  @override
  String get newTicket => 'New ticket';

  @override
  String get noTickets => 'No tickets yet';

  @override
  String get noTicketsBody =>
      'Ask the AskVi team for help and follow the replies here.';

  @override
  String get ticketTitle => 'Ticket';

  @override
  String get ticketSubject => 'Subject';

  @override
  String get ticketTopic => 'Topic';

  @override
  String get ticketPriority => 'Priority';

  @override
  String get noParticularCompany => 'Not about one company';

  @override
  String get ticketBody => 'What do you need help with?';

  @override
  String get sendTicket => 'Send ticket';

  @override
  String get ticketIncomplete => 'Write a subject and describe what you need.';

  @override
  String get attachFile => 'Attach a file';

  @override
  String get fileNotAttached =>
      'Your message was sent, but the file was not attached.';

  @override
  String get yourReply => 'Your reply';

  @override
  String get sendReply => 'Send reply';

  @override
  String get closeTicket => 'Close ticket';

  @override
  String get reopenTicket => 'Reopen ticket';

  @override
  String get rateTitle => 'How did we do?';

  @override
  String get rateScale => '1 is poor, 5 is very good.';

  @override
  String get sendRating => 'Send rating';

  @override
  String get you => 'You';

  @override
  String get askviTeam => 'AskVi team';

  @override
  String get yourTeam => 'Your team';

  @override
  String ticketMerged(String number) {
    return 'This ticket was joined with $number.';
  }

  @override
  String get topicBilling => 'Billing and plans';

  @override
  String get topicBooks => 'Books and invoices';

  @override
  String get topicCompany => 'Company and licence';

  @override
  String get topicTechnical => 'Something is not working';

  @override
  String get topicOther => 'Something else';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get ticketOpen => 'Open';

  @override
  String get ticketInProgress => 'In progress';

  @override
  String get ticketWaiting => 'Waiting for you';

  @override
  String get ticketResolved => 'Resolved';

  @override
  String get ticketClosed => 'Closed';

  @override
  String get helpAskVi => 'Ask Vi';

  @override
  String get helpAskViBody => 'Quick answers about your company';

  @override
  String get helpAdvisorBody => 'Ask for a person to do the work';

  @override
  String get helpTicketBody => 'Report a problem to the AskVi team';

  @override
  String get contactUs => 'Contact us';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get noPaidPlan => 'No paid plan';

  @override
  String get planActive => 'Active';

  @override
  String get planTrial => 'Trial';

  @override
  String get planEnding => 'Ends this period';

  @override
  String get planPaymentFailed => 'Payment failed';

  @override
  String get planEnded => 'Ended';

  @override
  String get planNotPaid => 'Payment not completed';

  @override
  String get billedYearly => 'Yearly';

  @override
  String get billedMonthly => 'Monthly';

  @override
  String get paidUntil => 'Paid until';

  @override
  String get updateCard =>
      'Your last payment failed. Update your card to keep the plan.';

  @override
  String get billingOnWebsite => 'Open billing on the website';

  @override
  String get addPerson => 'Add person';

  @override
  String get editPerson => 'Edit person';

  @override
  String get personName => 'Full name';

  @override
  String get kindPerson => 'Person';

  @override
  String get kindCompanyOwner => 'Company';

  @override
  String get rolesLabel => 'Roles';

  @override
  String get ownershipLabel => 'Ownership % (optional)';

  @override
  String get jobTitleLabel => 'Job title (optional)';

  @override
  String get nameAndRole => 'Enter the name and choose at least one role.';

  @override
  String get ownershipRange =>
      'Enter ownership from 0 to 100, or leave it blank.';

  @override
  String get rolePartner => 'Partner';

  @override
  String get roleInvestor => 'Investor';

  @override
  String get roleSignatory => 'Signatory';

  @override
  String get roleAccountant => 'Accountant';

  @override
  String get roleCompliance => 'Compliance manager';

  @override
  String get invitePerson => 'Invite someone';

  @override
  String get emailLabel => 'Email';

  @override
  String get accessLabel => 'Access';

  @override
  String get notePartner =>
      'Company records, documents, people, tax and requests, and can invite others. No accounting.';

  @override
  String get noteManager =>
      'Sees the company, people and licences, and handles requests.';

  @override
  String get noteAccountant => 'Accounting only: view, create and edit.';

  @override
  String get noteCompliance =>
      'Licences, documents, reminders, tax, people and requests.';

  @override
  String get sendInvite => 'Send invitation';

  @override
  String get enterEmail => 'Enter a valid email address.';

  @override
  String get inviteSent => 'Invitation sent.';

  @override
  String get inviteEmailFailed =>
      'Invitation saved, but the email could not be sent.';

  @override
  String get cancelInvite => 'Cancel invitation';

  @override
  String get cancelInviteTitle => 'Cancel this invitation?';

  @override
  String cancelInviteBody(String who) {
    return 'The link sent to $who will stop working.';
  }

  @override
  String get removeAccess => 'Remove access';

  @override
  String get removeAccessTitle => 'Remove access?';

  @override
  String removeAccessBody(String who, String company) {
    return '$who will no longer be able to open $company.';
  }

  @override
  String get keepIt => 'Keep';

  @override
  String get viTeam => 'AskVi team';

  @override
  String get searchHint => 'Search pages and companies, or ask Vi';

  @override
  String searchAsk(String text) {
    return 'Ask Vi: $text';
  }

  @override
  String get searchCompanies => 'Companies';

  @override
  String get searchPages => 'Pages';

  @override
  String get viSpeak => 'Speak your question';

  @override
  String get viStopSpeaking => 'Stop recording';

  @override
  String get viListening => 'Listening… tap stop when you are done.';

  @override
  String get viHearing => 'Writing down what you said…';

  @override
  String get viNoMicrophone =>
      'Allow the microphone in your device settings to speak to Vi.';

  @override
  String get viNotHeard => 'I could not hear that. Please try again.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String deleteCompanies(String names) {
    return 'Erased for good, with their documents, books, payroll and requests: $names';
  }

  @override
  String get deleteOnlyMe =>
      'Your account and chats are erased. You own no company on your own.';

  @override
  String deleteLeaving(String names) {
    return 'You lose access, but these stay: $names';
  }

  @override
  String get deleteWarning =>
      'This cannot be undone. UAE businesses usually have to keep accounting records for several years, so download what you need first.';

  @override
  String get emailMeCode => 'Email me a code';

  @override
  String get emailCodeLabel => 'Code from your email';

  @override
  String get enterEmailCode => 'Enter the 6-digit code from the email.';

  @override
  String get deleteForGood => 'Delete everything';

  @override
  String get keepAccount => 'Keep my account';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get deleteStaff =>
      'A staff account is removed by another administrator.';

  @override
  String get deleteUnavailable => 'Account deletion is not available just now.';

  @override
  String subscribeMonthly(String price) {
    return 'Subscribe monthly, $price';
  }

  @override
  String subscribeYearly(String price) {
    return 'Subscribe yearly, $price';
  }

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get manageSubscription => 'Manage subscription';

  @override
  String get autoRenewNote =>
      'AskVi Books AI renews each month or year until you cancel. Payment is taken by Apple. Cancel at least a day before renewal in your Apple account\'s Subscriptions.';

  @override
  String get appleKeepsCharging =>
      'Your plan is billed by Apple and goes on charging until you cancel it: Settings, your name, Subscriptions.';

  @override
  String get cancelPlanFirst =>
      'First cancel your paid plan on the website, under Billing. Deleting the account would not stop the card payments.';

  @override
  String get recordPayment => 'Record payment';

  @override
  String get chooseAccount => 'Choose the bank or cash account.';

  @override
  String get amountLabel => 'Amount';

  @override
  String get dateLabel => 'Date';

  @override
  String get paidInto => 'Paid into';

  @override
  String get paidFrom => 'Paid from';

  @override
  String get paymentOnlyRecords =>
      'This records the payment in your books. No money is moved.';

  @override
  String get noOpenPeriod =>
      'No accounting period is open. Open Books on the website.';

  @override
  String get savePdfLabel => 'Save PDF';

  @override
  String get pdfSaved => 'PDF saved.';

  @override
  String get emailDocument => 'Email';

  @override
  String get messageOptional => 'Message (optional)';

  @override
  String get sendEmail => 'Send email';

  @override
  String get creditNote => 'Credit note';

  @override
  String get issueCreditNote => 'Issue credit note';

  @override
  String get nothingToCredit => 'Choose at least one item to credit.';

  @override
  String get creditConfirmTitle => 'Issue this credit note?';

  @override
  String get addBill => 'Add bill';

  @override
  String get addExpense => 'Add expense';

  @override
  String get recordInBooks => 'Record in books';

  @override
  String get recordInBooksTitle => 'Record in the books?';

  @override
  String get spendIncomplete =>
      'Enter the supplier, a description and an amount.';

  @override
  String get referenceRule =>
      'Their invoice or receipt number: 2 to 30 letters, numbers or hyphens.';

  @override
  String get receiptNotKept => 'Saved, but the file could not be kept with it.';

  @override
  String get savedRecordNext => 'Saved. Tap it to record it in the books.';

  @override
  String get photographReceipt => 'Take a photo';

  @override
  String get chooseReceipt => 'Choose a file';

  @override
  String get readingReceipt => 'Reading it…';

  @override
  String get supplierName => 'Supplier';

  @override
  String get supplierReference => 'Their invoice or receipt number';

  @override
  String get categoryLabel => 'Category';

  @override
  String get vatOutOfScope => 'Out of scope';

  @override
  String get amountIncludesVat => 'Amount includes VAT';

  @override
  String get navEstimates => 'Estimates';

  @override
  String get newEstimate => 'New estimate';

  @override
  String get noEstimates => 'No estimates yet';

  @override
  String get estimateSent => 'Sent';

  @override
  String get estimateAccepted => 'Accepted';

  @override
  String get estimateDeclined => 'Declined';

  @override
  String get estimateExpired => 'Expired';

  @override
  String get estimateInvoiced => 'Invoiced';

  @override
  String get addCustomerFirst => 'Add a customer first, under Customers.';

  @override
  String get markSent => 'Mark as sent';

  @override
  String get markAccepted => 'Mark as accepted';

  @override
  String get markDeclined => 'Mark as declined';

  @override
  String get makeInvoice => 'Make an invoice';

  @override
  String get openEstimateOnWebsite =>
      'This one has a discount. Open it on the website.';

  @override
  String get navProducts => 'Products';

  @override
  String get addProduct => 'Add product or service';

  @override
  String get noProducts => 'No products or services yet';

  @override
  String get productName => 'Name';

  @override
  String get productCode => 'Code (SKU)';

  @override
  String get productType => 'Type';

  @override
  String get productService => 'Service';

  @override
  String get productGoods => 'Product';

  @override
  String get productIncomplete =>
      'Enter a name, a code, a description and a price.';

  @override
  String get navJournals => 'Journals';

  @override
  String get newJournal => 'New journal';

  @override
  String get paymentLabel => 'Payment';

  @override
  String get reversalLabel => 'Reversal';

  @override
  String get journalMemo => 'What is it for?';

  @override
  String get accountLabel => 'Account';

  @override
  String get sideLabel => 'Side';

  @override
  String get debitLabel => 'Debit';

  @override
  String get creditLabel => 'Credit';

  @override
  String get journalIncomplete =>
      'Say what it is for, and give each line an account and an amount.';

  @override
  String get journalUnbalanced => 'Debits and credits must be equal.';

  @override
  String get postJournal => 'Post journal';

  @override
  String get postJournalTitle => 'Post this journal?';

  @override
  String paymentTooMuch(String amount) {
    return 'Enter an amount up to $amount.';
  }

  @override
  String emailSentTo(String email) {
    return 'Sent to $email.';
  }

  @override
  String creditConfirmBody(String amount) {
    return '$amount is taken off this invoice. A posted credit note cannot be edited.';
  }

  @override
  String recordInBooksBody(String supplier, String amount) {
    return '$supplier, $amount. Once recorded it cannot be edited.';
  }

  @override
  String checkWhatWasRead(String name) {
    return 'Check what was read from $name before saving.';
  }

  @override
  String postJournalBody(String amount) {
    return '$amount on each side. A posted journal cannot be edited.';
  }

  @override
  String inDays(int days) {
    return 'In $days days';
  }

  @override
  String get addEmployee => 'Add employee';

  @override
  String get editEmployee => 'Edit employee';

  @override
  String get employeeSaved => 'Employee saved.';

  @override
  String get enterJoiningDate => 'Choose the joining date';

  @override
  String get fullName => 'Full name';

  @override
  String get employeeNumber => 'Employee number';

  @override
  String get jobTitle => 'Job title';

  @override
  String get department => 'Department';

  @override
  String get nationality => 'Nationality';

  @override
  String get statusLabel => 'Status';

  @override
  String get activeLabel => 'Active';

  @override
  String get onNotice => 'On notice';

  @override
  String get jurisdictionLabel => 'Jurisdiction';

  @override
  String get mainland => 'Mainland (MOHRE)';

  @override
  String get freeZoneFederal => 'Free zone (federal labour law)';

  @override
  String get difcNo => 'DIFC: not supported';

  @override
  String get adgmNo => 'ADGM: not supported';

  @override
  String get contractType => 'Contract type';

  @override
  String get fullTime => 'Full-time';

  @override
  String get partTimeNo => 'Part-time: not supported';

  @override
  String get temporaryNo => 'Temporary: not supported';

  @override
  String get hoursPerDay => 'Working hours per day';

  @override
  String get leaveBalance => 'Leave balance (days)';

  @override
  String get overtimeEligible => 'Eligible for overtime';

  @override
  String get gratuityEligible => 'Eligible for gratuity';

  @override
  String get pensionApplies => 'Pension (GPSSA) applies';

  @override
  String get altScheme => 'Alternative end-of-service scheme';

  @override
  String get monthlySalary => 'Monthly salary';

  @override
  String get salaryStarts => 'This salary starts on';

  @override
  String get salaryDateHint =>
      'Change the date to add a new salary. Keep it to correct the current one.';

  @override
  String get howPaid => 'How this employee is paid';

  @override
  String get payMethod => 'Payment method';

  @override
  String get payWpsBank => 'WPS: bank account';

  @override
  String get payWpsExchange => 'WPS: exchange house';

  @override
  String get paySalaryCard => 'WPS: salary card';

  @override
  String get payOutside => 'Outside WPS (cheque or cash)';

  @override
  String get wpsPersonId => 'WPS person ID (14 digits)';

  @override
  String get storedReplace => 'Stored. Enter a new one only to replace it.';

  @override
  String get cardNumber => 'Salary card number (16 digits)';

  @override
  String get ibanLabel => 'IBAN';

  @override
  String get routingCode => 'Agent routing code (9 digits)';

  @override
  String get cannotBeIncluded =>
      'This person cannot be included in this month.';

  @override
  String get includeInRun => 'Include in this payroll';

  @override
  String get dayOvertime => 'Day overtime (hours)';

  @override
  String get nightOvertime => 'Night overtime (hours)';

  @override
  String get bonusLabel => 'Bonus';

  @override
  String get extraPayments => 'Other payments';

  @override
  String get addExtra => 'Add a payment';

  @override
  String get addDeduction => 'Add a deduction';

  @override
  String get deductAdvance => 'Salary advance recovery';

  @override
  String get deductLoan => 'Loan recovery';

  @override
  String get deductCourt => 'Court-ordered';

  @override
  String get deductOther => 'Other, with written consent';

  @override
  String get authorisationRef => 'Authorisation reference';

  @override
  String get authorisationOnFile => 'Written authorisation is on file';

  @override
  String get numbersOnly => 'Enter hours, days and amounts as numbers.';

  @override
  String get tapToEnter =>
      'Tap a person to enter overtime, bonus, unpaid leave or deductions.';

  @override
  String get paymentsTitle => 'Payments and bank file';

  @override
  String get noMoneyMoves =>
      'AskVi does not pay salaries or connect to banks. This only records what you paid.';

  @override
  String get recordedPaid => 'Recorded as paid';

  @override
  String get checkedPaid => 'Checked';

  @override
  String get stillToPay => 'Still to pay';

  @override
  String get wpsFile => 'WPS bank file';

  @override
  String get wpsTestOnly =>
      'This file is a sample layout, not for submission. Ask your bank or exchange house for its exact format.';

  @override
  String get downloadWps => 'Save the sample file';

  @override
  String get fileSaved => 'File saved.';

  @override
  String get paymentRecords => 'Payment records';

  @override
  String get waitingCheck => 'Waiting to be checked';

  @override
  String get rejectedLabel => 'Rejected';

  @override
  String get verifyLabel => 'Mark as checked';

  @override
  String get rejectLabel => 'Reject';

  @override
  String get rejectReason => 'Reason for rejecting';

  @override
  String get verifyTitle => 'Check this payment?';

  @override
  String verifyBody(String reference, String amount) {
    return 'You confirm you have seen evidence for $reference, $amount. It is then posted to Books.';
  }

  @override
  String get someoneElseChecks =>
      'You recorded this one, so someone else must check it.';

  @override
  String get leaveOut => 'Leave out';

  @override
  String get bankOrExchange => 'Bank or exchange house';

  @override
  String get paymentReference => 'Payment reference';

  @override
  String get amountPaid => 'Amount paid';

  @override
  String amountDiffers(String expected) {
    return 'The amount differs from $expected. I confirm it is right.';
  }

  @override
  String get paymentDeclaration =>
      'I declare that these salaries were paid as entered';

  @override
  String get paymentIncomplete =>
      'Choose who was paid, and enter the bank, reference and amount.';

  @override
  String get declareFirst => 'Tick the declaration first.';

  @override
  String get confirmDifferenceFirst => 'Confirm the different amount first.';

  @override
  String get payrollSettingsOnWebsite =>
      'Payroll settings, payroll team and corrections are on the website.';

  @override
  String get paymentFailed => 'Not paid: failed';

  @override
  String get editLabel => 'Edit';

  @override
  String get removeLabel => 'Remove';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get editInvoice => 'Edit invoice';

  @override
  String get editBill => 'Edit bill';

  @override
  String get editExpense => 'Edit expense';

  @override
  String get editCustomer => 'Edit customer';

  @override
  String get editProduct => 'Edit product';

  @override
  String removeNamedTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String removeRecordBody(String name) {
    return '$name is removed from your lists. What is already in the books stays as it is.';
  }

  @override
  String get editOnWebsite =>
      'This one has details the app cannot change. Edit it on the website.';

  @override
  String get payslipsTitle => 'Payslips';

  @override
  String get payslipDraft =>
      'Draft: this payroll is not approved and may change.';

  @override
  String get earningsLabel => 'Earnings';

  @override
  String get totalEarnings => 'Total earnings';

  @override
  String get totalDeductions => 'Total deductions';

  @override
  String get handHome => 'good to see you';

  @override
  String get handVi => 'ask anything';

  @override
  String get handWelcome => 'welcome to AskVi';

  @override
  String get introDatesHand => 'never miss a date';

  @override
  String get introDatesTitle => 'See what is due before it is';

  @override
  String get introDatesBody =>
      'Licences, visas, VAT and corporate tax dates for your UAE company, soonest first.';

  @override
  String get introBooksHand => 'numbers that add up';

  @override
  String get introBooksTitle => 'Books and payroll in your pocket';

  @override
  String get introBooksBody =>
      'Raise invoices, record bills, check VAT and prepare payroll. AskVi does not move your money.';

  @override
  String get introViHand => 'just ask';

  @override
  String get introViTitle => 'Vi answers from your records';

  @override
  String get introViBody =>
      'Ask about a date, a document or an amount, and ask for a person when you need one.';

  @override
  String get nextLabel => 'Next';

  @override
  String get skipLabel => 'Skip';

  @override
  String get continueLabel => 'Continue';

  @override
  String get turnOn => 'Turn on';

  @override
  String get notNow => 'Not now';

  @override
  String get goHome => 'Go to Home';

  @override
  String get setupNotifyTitle => 'Allow notifications';

  @override
  String get setupNotifyBody =>
      'We remind you before a licence, visa or VAT date, and when your advisor replies.';

  @override
  String get setupCameraTitle => 'Camera and microphone';

  @override
  String get setupCameraBody =>
      'Photograph a licence or a receipt, and speak to Vi instead of typing.';

  @override
  String get allowLabel => 'Allow';

  @override
  String get signOutAsk => 'Sign out?';

  @override
  String get signOutBody =>
      'You will need a new code from your email to come back.';

  @override
  String get setupLockTitle => 'Turn on app lock';

  @override
  String get setupBackTitle => 'Welcome back';

  @override
  String get setupBackBody =>
      'Your companies are here. Go home to pick up where you left off.';

  @override
  String get setupDoneTitle => 'You are ready to go';

  @override
  String get setupDoneBody =>
      'Add your first company from your trade licence. It takes about two minutes.';

  @override
  String get navLanguage => 'Language';

  @override
  String get navAbout => 'About';

  @override
  String get sameAsDevice => 'Same as this device';

  @override
  String versionLabel(String number) {
    return 'Version $number';
  }

  @override
  String get soonestFirst => 'Soonest first';

  @override
  String get daysUntil => 'days until';

  @override
  String get today => 'Today';

  @override
  String get recNumber => 'Number';

  @override
  String get recDate => 'Date';

  @override
  String get recTotal => 'Total';

  @override
  String get recCategory => 'Category';

  @override
  String get recDue => 'Due';

  @override
  String get handBooks => 'your numbers';

  @override
  String get handPayroll => 'pay day';

  @override
  String get handGratuity => 'end of service';

  @override
  String get monthlyPay => 'Monthly pay';

  @override
  String get grossPay => 'Gross pay';

  @override
  String get latestRun => 'Latest payroll';

  @override
  String get handCompany => 'your company';

  @override
  String get handCompliance => 'stay ahead';

  @override
  String get recRoles => 'Roles';

  @override
  String get recOwnership => 'Ownership';

  @override
  String get compSub => 'Recorded dates, soonest first';

  @override
  String get groupHelp => 'Help';

  @override
  String get groupCompany => 'Your company';

  @override
  String get groupYou => 'You';

  @override
  String newCount(int count) {
    return '$count new';
  }

  @override
  String get handPlan => 'your plan';

  @override
  String get handHelp => 'we are here';

  @override
  String get supportSub => 'We usually answer within a working day.';

  @override
  String get teamSub => 'People who can sign in to this company.';

  @override
  String get viComposerHint => 'Ask about your company';

  @override
  String get groupSecurity => 'Security';

  @override
  String get groupAccount => 'Account';

  @override
  String get handWelcomeBack => 'welcome back';

  @override
  String get handNearlyThere => 'nearly there';

  @override
  String get paymentsShort => 'Payments';

  @override
  String get groupApp => 'App';

  @override
  String get handSetupNotify => 'never miss a date';

  @override
  String get handSetupCamera => 'point and send';

  @override
  String get handSetupLock => 'keep it private';

  @override
  String get handSetupDone => 'all set';

  @override
  String get handTwoMinutes => 'two minutes';

  @override
  String get navProfile => 'Profile';

  @override
  String get moreProfile => 'Your name and mobile';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get noticeSettingsSub =>
      'Choose what rings your phone. Everything still shows in the app.';

  @override
  String get noticeDates => 'Dates coming up';

  @override
  String get noticeDatesNote => 'Licences, visas, VAT and corporate tax';

  @override
  String get noticeRequests => 'Requests';

  @override
  String get noticeRequestsNote =>
      'When your advisor needs something or finishes';

  @override
  String get noticeTickets => 'Support tickets';

  @override
  String get noticeTicketsNote => 'Replies and status changes';

  @override
  String get updateNeededTitle => 'Update needed';

  @override
  String get updateNeededBody =>
      'This version of AskVi is too old. Install the newest one to carry on.';

  @override
  String get maintenanceTitle => 'Under maintenance';

  @override
  String get maintenanceBody =>
      'AskVi is being worked on. Please try again shortly.';

  @override
  String get openAReport => 'Open a report';

  @override
  String get profitAndLossNote => 'Income and costs this year';

  @override
  String get balanceSheetNote => 'What you own and owe';

  @override
  String get receivablesNote => 'Who owes you, by age';

  @override
  String get payablesNote => 'What you owe, by age';

  @override
  String get owesLabel => 'Owes';

  @override
  String get moreSupport => 'Tickets with the AskVi team';

  @override
  String get moreHelp => 'Ask Vi or a person';

  @override
  String get moreTeam => 'Who can sign in';

  @override
  String get moreBilling => 'Your plan and invoices';

  @override
  String get moreSettings => 'App lock and your account';

  @override
  String get moreLanguage => 'English or Arabic';

  @override
  String get moreAbout => 'Version, terms and privacy';

  @override
  String get tapToAnswer => 'Tap to answer';

  @override
  String get waitingLabel => 'Waiting';

  @override
  String get todayLabel => 'Today';

  @override
  String get yesterdayLabel => 'Yesterday';

  @override
  String get earlierLabel => 'Earlier';

  @override
  String get ticketsOpen => 'Open';

  @override
  String get ticketsClosed => 'Closed';

  @override
  String get openSourceLicences => 'Open source licences';

  @override
  String get sendNewCode => 'Send a new code';

  @override
  String get newCodeSent => 'A new code is on its way.';

  @override
  String get codeTenMinutes => 'It works for 10 minutes.';

  @override
  String get setupLockBody =>
      'Ask for your face, fingerprint or screen lock each time AskVi opens, so your books stay yours.';

  @override
  String get cameraRowLabel => 'Camera';

  @override
  String get cameraRowSub => 'Licences and receipts';

  @override
  String get micRowLabel => 'Microphone';

  @override
  String get micRowSub => 'Talk to Vi';

  @override
  String get allowNotificationsLabel => 'Allow notifications';

  @override
  String get createAccount => 'Create account';

  @override
  String get createYourAccount => 'Create your account';

  @override
  String get createAccountLede =>
      'Use your work email. We will send a code to check it.';

  @override
  String get alreadyHaveSignIn => 'Already have an account? Sign in instead.';

  @override
  String get errName => 'Enter your full name';

  @override
  String get errMobile => 'Enter a mobile number with the country code';

  @override
  String get recType => 'Type';

  @override
  String get recPrice => 'Price';

  @override
  String get recPhone => 'Phone';

  @override
  String get recTrn => 'TRN';

  @override
  String get recSource => 'Source';

  @override
  String get handReports => 'how you are doing';

  @override
  String get handVat => 'tax, made simple';

  @override
  String get handBank => 'where your money is';

  @override
  String get recBalance => 'Balance';

  @override
  String get recAccount => 'Account';

  @override
  String get subjectLabel => 'Subject';

  @override
  String emailSubject(String number, String company) {
    return 'Invoice $number from $company';
  }

  @override
  String get attachedLabel => 'Attached';

  @override
  String get pdfFile => 'PDF';

  @override
  String get viewLabel => 'View';

  @override
  String get downloadLabel => 'Download';

  @override
  String get shareLabel => 'Share';

  @override
  String get renameLabel => 'Rename';

  @override
  String get renameTitle => 'Rename file';

  @override
  String get fileName => 'File name';

  @override
  String get personLabel => 'Person';

  @override
  String get serviceLabel => 'Service';

  @override
  String serviceLength(int years, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '1 year',
    );
    String _temp1 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get done => 'Done';

  @override
  String get notStarted => 'Not started';

  @override
  String fileSize(double mb) {
    return '$mb MB';
  }

  @override
  String get thisWeek => 'This week';

  @override
  String get earlier => 'Earlier';

  @override
  String get yourAdvisor => 'Your advisor';

  @override
  String get callUs => 'Call us';

  @override
  String get askViTitle => 'Ask Vi';

  @override
  String get aboutAskVi => 'About AskVi';

  @override
  String get trnLabel => 'TRN';

  @override
  String get nextReturn => 'Next return';

  @override
  String get pastReturns => 'Past returns';

  @override
  String get filedOn => 'Filed';

  @override
  String get filedLabel => 'Filed';

  @override
  String periodRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String get creditReason => 'Reason (optional)';

  @override
  String payslipCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payslips',
      one: '1 payslip',
    );
    return '$_temp0';
  }

  @override
  String totalOf(String amount) {
    return 'Total $amount';
  }

  @override
  String netOf(String amount) {
    return 'Net $amount';
  }

  @override
  String get setAsideLabel => 'Set aside';

  @override
  String get notSetYet => 'Not set';

  @override
  String get recordSetAside => 'Record what you set aside';

  @override
  String get setAsideNote =>
      'The amount you have put aside for gratuity. You type it in; AskVi does not move money.';

  @override
  String get reasonLabel => 'Reason';

  @override
  String get reasonResigned => 'Resigned';

  @override
  String get reasonContractEnded => 'Contract ended';

  @override
  String get reasonCompanyEnded => 'Ended by the company';

  @override
  String get reasonSameAmount =>
      'The amount is worked out the same way for each reason. If someone is dismissed for serious misconduct it can change: ask your advisor.';

  @override
  String get amountBeforeVat => 'Amount before VAT';

  @override
  String get creditTotal => 'Credit total';

  @override
  String get creditTooMuch => 'The amount is more than the invoice.';

  @override
  String get expiryOptional => 'Expiry date (optional)';

  @override
  String get expiresOn => 'expires';

  @override
  String get messageOnWhatsApp => 'Message on WhatsApp';

  @override
  String get paymentMethodTitle => 'Payment method';

  @override
  String cardEnding(String brand, String last4) {
    return '$brand ending $last4';
  }

  @override
  String cardExpires(String month, String year) {
    return 'Expires $month/$year';
  }

  @override
  String get invoicesFromAskVi => 'Invoices from AskVi';

  @override
  String get payThisMonthOnly =>
      'Changes here apply to this month only. The employee record stays as it is.';

  @override
  String get navRefer => 'Refer and earn';

  @override
  String get moreRefer => 'Earn when people you refer pay for AskVi';

  @override
  String get handRefer => 'share AskVi';

  @override
  String get referJoinSub =>
      'Share AskVi with other business owners. It is free to join.';

  @override
  String get referPhoneOptional => 'Mobile number (optional)';

  @override
  String get referAgree => 'I agree to the referral programme terms';

  @override
  String get referReadTerms => 'Read the terms';

  @override
  String get referJoin => 'Join and get my link';

  @override
  String get referMustAgree => 'Tick the box to agree to the terms.';

  @override
  String get referJoined =>
      'You have joined. Share your link to start earning.';

  @override
  String get referYourLink => 'Your link';

  @override
  String get referYourCode => 'Your code';

  @override
  String get copyLabel => 'Copy';

  @override
  String get copiedLabel => 'Copied';

  @override
  String get referVisits => 'Link visits';

  @override
  String get referSignedUp => 'Signed up';

  @override
  String get referPaying => 'Paying';

  @override
  String get referRewards => 'Your rewards';

  @override
  String referRewardsLine(String pending, String approved, String paid) {
    return 'Pending $pending · Approved $approved · Paid $paid';
  }

  @override
  String get referPeople => 'People you referred';

  @override
  String get referNoPeople => 'No one yet. Share your link to get started.';

  @override
  String get referStatusSignedUp => 'Signed up';

  @override
  String get referStatusPaid => 'Paying customer';

  @override
  String get referStatusRejected => 'Not eligible';

  @override
  String get referHow => 'How';

  @override
  String get referSignedUpOn => 'Signed up on';

  @override
  String get referFirstPaid => 'First payment';

  @override
  String get referTheyPaid => 'They paid';

  @override
  String get referYourReward => 'Your reward';

  @override
  String get referViaLink => 'Link';

  @override
  String get referViaCode => 'Code';

  @override
  String get referViaInvite => 'Email invite';

  @override
  String get referViaManual => 'Added by AskVi';

  @override
  String get referOnWeb => 'Web';

  @override
  String get referOnAndroid => 'Android app';

  @override
  String get referOnIos => 'iPhone app';

  @override
  String get rewardPending => 'Pending';

  @override
  String get rewardApproved => 'Approved';

  @override
  String get rewardPaid => 'Paid';

  @override
  String get rewardMixed => 'Part paid';

  @override
  String get referRule => 'How you earn';

  @override
  String get referPaused =>
      'Your link is paused, so new sign-ups are not counted. Contact AskVi if you need help.';

  @override
  String referInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count email invites sent',
      one: '1 email invite sent',
    );
    return '$_temp0';
  }

  @override
  String get haveCodeTitle => 'Have a referral code?';

  @override
  String get haveCodeBody =>
      'If someone told you about AskVi, enter their code. Codes can be added in the first 30 days after signing up.';

  @override
  String get referCodeLabel => 'Referral code';

  @override
  String get applyCode => 'Apply';

  @override
  String get referCodeEmpty => 'Enter the code you were given.';

  @override
  String referredBy(String name) {
    return 'You were referred by $name.';
  }

  @override
  String get referAutoLinked =>
      'Your account is linked to the person who shared AskVi with you.';

  @override
  String get totalInDirham => 'Total in AED';

  @override
  String get discountLabel => 'Discount';

  @override
  String get discountPercent => 'Percentage';

  @override
  String get discountAmount => 'Amount';

  @override
  String amountsOnSave(String currency) {
    return 'The amounts in $currency are worked out when you save, as on the website.';
  }

  @override
  String get payrollSettings => 'Payroll settings';

  @override
  String get payrollTeam => 'Payroll team';

  @override
  String get roleFinance => 'Finance reviewer';

  @override
  String get roleAdmin => 'Payroll admin';

  @override
  String get youLabel => 'You';

  @override
  String get invitedTeammate => 'Invited teammate';

  @override
  String get notOnTeam => 'Not on the payroll team';

  @override
  String get teamRules =>
      'Payroll admin prepares runs. Owner approves runs. Payroll admin or owner records payments. Finance reviewer verifies or rejects payments. Nobody can verify a payment they recorded. An invited teammate can be a payroll admin or finance reviewer, not the owner.';

  @override
  String get companyPayrollDetails => 'Company payroll details';

  @override
  String get salaryBank => 'Salary bank or WPS agent';

  @override
  String get employerWpsId => 'Employer WPS ID (13 digits)';

  @override
  String get employerRouting => 'Employer routing code (9 digits)';

  @override
  String get calculationPolicy => 'Calculation policy';

  @override
  String get policyNote =>
      'These policies need contractual and legal validation before use. Changing them affects payrolls you calculate from now on, never an approved one.';

  @override
  String get dayPayDays => 'Days used for a day\'s pay';

  @override
  String get dayPayHelp =>
      'Overtime per hour and unpaid leave per day are worked out by dividing by this.';

  @override
  String get deductionWarning => 'Deduction warning (% of wages)';

  @override
  String get deductionWarningHelp =>
      'A warning only; deductions are never blocked.';

  @override
  String get dayOtRate => 'Daytime overtime rate';

  @override
  String get nightOtRate => 'Night-time overtime rate';

  @override
  String get onlyOwnerAdminSettings =>
      'Only the payroll owner or payroll admin can change settings.';

  @override
  String get settingsSaved => 'Settings saved.';

  @override
  String get teamSaved => 'Payroll team updated.';

  @override
  String get payrollRole => 'Payroll role';

  @override
  String get removeFromTeam => 'Remove from team';

  @override
  String get payrollSettingsBody =>
      'Employer WPS ID, calculation policy and who is on the payroll team';

  @override
  String get markCorrection => 'Mark correction required';

  @override
  String get markedCorrection => 'Marked as needing correction.';

  @override
  String get whatToCorrect => 'What needs to be corrected?';

  @override
  String get correctionRequested => 'Correction requested';

  @override
  String get createRevision => 'Create controlled revision';

  @override
  String get reviseTitle => 'Create a revision?';

  @override
  String get reviseBody =>
      'The approved version is kept as superseded and a new draft is made from it. This only works while no payment is recorded against it.';

  @override
  String get revisionCreated =>
      'Controlled revision created. The earlier version is kept as superseded.';

  @override
  String get revisionNote =>
      'A revision is allowed only when no payment is recorded against this payroll, or every one has been rejected.';

  @override
  String get attachProof => 'Attach payment confirmation';

  @override
  String get proofOptional =>
      'Optional. A PDF, PNG or JPG from your bank, up to 5 MB.';

  @override
  String get proofTypes => 'Attach a PDF, PNG or JPG as proof.';

  @override
  String get proofTooLarge => 'The proof file is larger than 5 MB.';

  @override
  String get viewProof => 'View proof';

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
    return 'Free month · $days days left';
  }

  @override
  String freeMonthNote(String date) {
    return 'AskVi Business is free until $date, no card needed. After that the company moves to Free unless you choose a plan.';
  }

  @override
  String get usageThisMonth => 'Used this month';

  @override
  String get usageInvoices => 'Invoices';

  @override
  String get usageAiRequests => 'AI requests';

  @override
  String get usageAiActions => 'AI actions';

  @override
  String usageOf(int used, int limit) {
    return '$used of $limit';
  }

  @override
  String usageUnlimited(int used) {
    return '$used used · unlimited';
  }

  @override
  String get usageNotIncluded => 'Not in this plan';

  @override
  String get celebrateTitle => 'Congratulations! Business is yours, free';

  @override
  String celebrateBody(String company, String date) {
    return '$company has AskVi Business (AED 199 a month) free until $date. No card needed. Explore everything:';
  }

  @override
  String get celebrateBadge => 'Free for 30 days';

  @override
  String get celebrateF1 => 'Unlimited invoices, VAT and reports';

  @override
  String get celebrateF2 => 'Payroll and WPS for 5 employees';

  @override
  String get celebrateF3 => 'Sarah, Akash and Raya: 500 AI requests a month';

  @override
  String get celebrateF4 => 'AI bank reconciliation for 3 accounts';

  @override
  String get celebrateF5 => '5 users and 10 GB of documents';

  @override
  String get startExploring => 'Start exploring';

  @override
  String get ncEyebrow => 'Welcome to AskVi';

  @override
  String get ncTitle => 'Let’s set up your company';

  @override
  String get ncLede =>
      'You have not added a company yet. Add your company details to explore every feature: Books, VAT, payroll and your AI team.';

  @override
  String get ncOffer =>
      'AskVi Business free for 30 days (AED 199 a month) starts when you add your company. No card needed.';

  @override
  String get ncAddCompany => 'Add my company';

  @override
  String get ncNewCompany => 'Start a new UAE company';

  @override
  String get ncNothingYet =>
      'Nothing here yet. Everything fills in once your company is added.';

  @override
  String get ncCompanies => 'Companies';

  @override
  String get ncInvoices => 'Invoices';

  @override
  String get ncEmployees => 'Employees';

  @override
  String get ncStep1 => 'Add your company';

  @override
  String get ncStep1Body =>
      'Scan your trade licence and Vi reads the details, or type them in. About five minutes.';

  @override
  String get ncStep2 => 'Explore Books and payroll';

  @override
  String get ncStep2Body => 'Send invoices, track VAT, run payroll and WPS.';

  @override
  String get ncStep3 => 'Meet your AI team';

  @override
  String get ncStep3Body =>
      'Sarah keeps you compliant, Akash does the accounting and Raya runs payroll.';

  @override
  String get ncStartNow => 'Start now';

  @override
  String get ncAskFirst => 'Ask Vi a question first';

  @override
  String get deleteDraft => 'Delete draft';

  @override
  String get deleteDraftConfirm =>
      'Delete this draft invoice? It was never issued, so your books do not change. You cannot undo this.';

  @override
  String get draftDeleted => 'Draft deleted. Your books did not change.';

  @override
  String get editDetails => 'Edit details';

  @override
  String get deleteCompany => 'Delete company';

  @override
  String get deleteCompanyIntro =>
      'Added this company by mistake? You can delete it while nothing has been added to it yet.';

  @override
  String deleteCompanyBlocked(String reasons) {
    return 'This company cannot be deleted here because it has $reasons. You can still edit its details. Contact AskVi support if it should be removed.';
  }

  @override
  String deleteCompanyConfirm(String company) {
    return 'This removes $company from AskVi. Type the company name to confirm.';
  }

  @override
  String get companyDeleted => 'Company deleted.';

  @override
  String get companySaved => 'Saved.';

  @override
  String get inboxTitle => 'Inbox brief';

  @override
  String get inboxHand => 'Vi reads your email';

  @override
  String get inboxLede =>
      'Every morning at 8:00 Dubai time, Vi reads your new email and tells you what needs you. Read only: Vi never sends, deletes or moves email.';

  @override
  String get inboxUpgrade => 'Part of AskVi Business and Premium';

  @override
  String get inboxConnect => 'Connect mailbox';

  @override
  String get inboxConnecting => 'Checking the mailbox…';

  @override
  String get inboxEmail => 'Email address';

  @override
  String get inboxService => 'Email service';

  @override
  String get inboxPassword => 'Password or app password';

  @override
  String get inboxServer => 'IMAP server';

  @override
  String get inboxPort => 'Port';

  @override
  String get inboxLogin => 'Login name (only if different)';

  @override
  String get inboxConsent =>
      'I allow Vi to read new email in this mailbox every morning, read only, to write my brief. Vi never sends, deletes or moves email. Only the brief is kept. I can disconnect at any time.';

  @override
  String get inboxConnected =>
      'Mailbox connected. Your first brief comes tomorrow at 8:00, or tap Check now.';

  @override
  String get inboxCheckNow => 'Check now';

  @override
  String get inboxChecking => 'Vi is reading your email…';

  @override
  String get inboxDisconnect => 'Disconnect';

  @override
  String inboxDisconnectConfirm(String email) {
    return 'Stop Vi reading $email and delete the saved password?';
  }

  @override
  String get inboxFirstSoon =>
      'Your first brief is on its way. Vi makes it every morning before 8:00.';

  @override
  String get inboxNothing => 'Nothing that needs you.';

  @override
  String get inboxNeedsAttention => 'Needs attention';

  @override
  String get inboxConnectedBadge => 'Connected';

  @override
  String inboxEmailsRead(int count) {
    return '$count new emails read';
  }

  @override
  String get inboxDraftReply => 'Draft reply with Vi';

  @override
  String get inboxAddBill => 'Add bill to Books';

  @override
  String get inboxAddDeadline => 'Add a deadline';

  @override
  String get inboxUrgent => 'Urgent';

  @override
  String get inboxToday => 'Today';

  @override
  String get inboxSafety =>
      'Read only. Vi keeps this short brief, not your emails, and nothing is sent or added to Books until you tap a button.';

  @override
  String get catCustomer => 'Customers';

  @override
  String get catMoney => 'Bills and payments';

  @override
  String get catGovernment => 'Government and compliance';

  @override
  String get catStaff => 'Staff and payroll';

  @override
  String get catOther => 'Other';

  @override
  String get viApprove => 'Approve';

  @override
  String get viAttachUploadFile => 'Upload file';

  @override
  String get viAttachTakePhoto => 'Take photo';

  @override
  String get viAttachUploadPhoto => 'Upload photo';

  @override
  String get viAttachFromDocs => 'From your AskVi documents';

  @override
  String get viDocsTitle => 'Your AskVi documents';

  @override
  String get viDocsSearch => 'Search documents';

  @override
  String get viDocsAll => 'All';

  @override
  String get viDocsLicence => 'Licence';

  @override
  String get viDocsIds => 'Passports & IDs';

  @override
  String get viDocsContracts => 'Contracts';

  @override
  String get viDocsTax => 'Tax';

  @override
  String get viDocsOther => 'Other';

  @override
  String get viDocsNone => 'No documents match.';

  @override
  String viDocsAttach(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Attach $count documents',
      one: 'Attach 1 document',
      zero: 'Attach',
    );
    return '$_temp0';
  }

  @override
  String get viDocsAttaching => 'Attaching…';

  @override
  String get viAttachMenu => 'Add files or photos';

  @override
  String get viReport => 'Report this answer';

  @override
  String get viReportWrong => 'Wrong or misleading';

  @override
  String get viReportOffensive => 'Offensive or harmful';

  @override
  String get viReportOther => 'Something else';

  @override
  String get viReportNote => 'What was wrong? (optional)';

  @override
  String get viReportSend => 'Send report';

  @override
  String get viReportThanks =>
      'Thanks, the AskVi team will look at this answer.';
}
