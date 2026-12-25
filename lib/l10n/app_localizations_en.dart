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
  String get welcomeTitle => 'You run your business.';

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
  String get talkToAdvisor => 'Connect with a specialist';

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
  String get goneTitle => 'Not found';

  @override
  String get goneBody =>
      'This is not here. It may belong to another company, or it was deleted.';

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
  String get navHelp => 'Help and specialists';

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
      'The file itself could not be saved. Upload it later in Documents.';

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
      'Owners, managers and employees appear here. Add them with Add person.';

  @override
  String get newRequest => 'New request';

  @override
  String get noRequests => 'No requests yet';

  @override
  String get noRequestsBody =>
      'Start a request for professional assistance. Nothing is shared with a provider until you authorise it.';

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
  String get sheetNotBalanced => 'The balance sheet does not balance.';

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
  String get helpAdvisorBody => 'Request professional assistance';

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
      'Your paid plan is still renewing by card. Deleting the account would not stop the card payments, so cancel the plan first. It runs to the end of the period you paid for.';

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
      'No accounting period is open. Open the books in Books settings, then try again.';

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
  String get choosePhoto => 'Choose a photo';

  @override
  String get receiptNotRead =>
      'We could not read this one. Try a clearer photo, or fill in the form yourself. Your file stays attached.';

  @override
  String receiptForeign(String currency) {
    return 'This receipt is in $currency. Enter the amount in AED.';
  }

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
  String get productIncomplete => 'Enter a name and a price.';

  @override
  String get optionalLabel => 'optional';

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
      'We remind you before a licence, visa or VAT date, and when your specialist replies.';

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
      'When your specialist needs something or finishes';

  @override
  String get noticeTickets => 'Support tickets';

  @override
  String get noticeTicketsNote => 'Replies and status changes';

  @override
  String get updateNeededTitle => 'Update AskVi';

  @override
  String get updateNeededBody =>
      'A new version of AskVi is ready. Update now to carry on.';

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
  String get yourAdvisor => 'Your specialist';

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
  String get planPremiumName => 'Business Plus';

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
  String usageAllUsed(int limit) {
    return 'All $limit used';
  }

  @override
  String usageStaff(int used) {
    return '$used used · no limit';
  }

  @override
  String get usageStaffNote =>
      'Staff account: plan limits do not apply to you.';

  @override
  String usageResets(String date) {
    return 'Your limit is reached. It resets on $date. Upgrade for more.';
  }

  @override
  String usageResetsTop(String date) {
    return 'Your limit is reached. It resets on $date.';
  }

  @override
  String planWasCancelled(String plan) {
    return 'Your $plan plan was cancelled.';
  }

  @override
  String planWasEnded(String plan, String date) {
    return 'Your $plan plan ended on $date.';
  }

  @override
  String get aiOnlyUsedUp =>
      'Only your AI is used up. You can still do everything in your plan yourself, by hand.';

  @override
  String get aiActionsUsedUp =>
      'Only your AI actions are used up. You can still ask Vi questions, and do everything in your plan yourself, by hand.';

  @override
  String aiResets(String date) {
    return 'AI resets on $date. Upgrade for more AI.';
  }

  @override
  String aiResetsTop(String date) {
    return 'AI resets on $date.';
  }

  @override
  String get firmPlanTitle => 'Your firm\'s plan';

  @override
  String get firmPlanYourFirm => 'Your firm';

  @override
  String get firmPlanPaused => 'Paused';

  @override
  String firmPlanNote(String firm) {
    return '$firm looks after your AskVi plan. Ask them if you need more.';
  }

  @override
  String get upgradePlan => 'Upgrade plan';

  @override
  String get upgradeTitle => 'Upgrade your plan';

  @override
  String get upgradeBody =>
      'Plans cannot be changed in the app. Please upgrade on the AskVi website:';

  @override
  String get upgradeStep1 => 'Open askvi.ae in your browser.';

  @override
  String get upgradeStep2 => 'Sign in with the same account you use here.';

  @override
  String get upgradeStep3 => 'Open Billing and choose your plan.';

  @override
  String get upgradeAfter => 'Your new plan then works in the app too.';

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
  String get inboxUpgrade => 'Part of AskVi Business and Business Plus';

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

  @override
  String get navCreditNotes => 'Credit notes';

  @override
  String get navPaymentsIn => 'Payments received';

  @override
  String get navPaymentsOut => 'Payments made';

  @override
  String get navSuppliers => 'Suppliers';

  @override
  String get navVendorCredits => 'Supplier credits';

  @override
  String get navChart => 'Chart of accounts';

  @override
  String get navLedger => 'General ledger';

  @override
  String get navReconcile => 'Reconcile';

  @override
  String get navPayrollReports => 'Payroll reports';

  @override
  String get navReminders => 'Reminders';

  @override
  String get navBooksSettings => 'Books settings';

  @override
  String get navSecurity => 'Sign-in security';

  @override
  String get navApiKeys => 'API keys';

  @override
  String get payDraftTitle => 'Monthly draft';

  @override
  String get payDraftBody =>
      'On this day each month AskVi prepares the payroll draft and emails the owner and payroll admin. Nothing is approved or paid automatically.';

  @override
  String get payDraftDay => 'Day of the month (1 to 28)';

  @override
  String get payDraftOffHelp => 'Leave empty to turn it off.';

  @override
  String get payDraftSave => 'Save draft day';

  @override
  String get payPaidBy => 'Paid by';

  @override
  String get payGrossMonthly => 'Gross monthly';

  @override
  String get payViewOnly =>
      'Only the payroll owner or payroll admin can change employees.';

  @override
  String get payEmployeeTitle => 'Employee';

  @override
  String get payMissingWps => 'Missing WPS details';

  @override
  String get payMissingWpsNote => 'Cannot go into the WPS file';

  @override
  String get payBlocked => 'Cannot be paid in Stage 1';

  @override
  String get payBlockedNote => 'Not yet supported';

  @override
  String get payRepRun => 'Payroll';

  @override
  String get payRepCompare => 'Compare with (variance)';

  @override
  String get payRepNone => 'None';

  @override
  String payRepDraftRun(String month, int version) {
    return '$month · v$version (draft)';
  }

  @override
  String payRepRunLabel(String month, int version) {
    return '$month · v$version';
  }

  @override
  String get payRepDraftWarn =>
      'This payroll is not approved. Reports are marked DRAFT and may change.';

  @override
  String get payRepSummary => 'Monthly payroll summary';

  @override
  String get payRepEmployeesPaid => 'Employees paid';

  @override
  String get payRepBasic => 'Basic salaries';

  @override
  String get payRepAllowances => 'Recurring allowances';

  @override
  String get payRepGrossRegular => 'Gross regular salary';

  @override
  String get payRepOvertime => 'Overtime';

  @override
  String get payRepBonus => 'Bonuses';

  @override
  String get payRepExtras => 'Additional payments';

  @override
  String get payRepUnpaidLeave => 'Unpaid leave deductions';

  @override
  String get payRepAuthorised => 'Authorised deductions';

  @override
  String get payRepTotalDeductions => 'Total deductions';

  @override
  String get payRepNet => 'Net payroll';

  @override
  String get payRepDue => 'Wages due date';

  @override
  String get payRepVariance => 'Salary variance';

  @override
  String payRepVs(String now, String before) {
    return '$now vs $before';
  }

  @override
  String get payRepChange => 'Change';

  @override
  String get payRepNewPerson => 'new';

  @override
  String get payRepTotal => 'Total';

  @override
  String get payRepNoChange => 'No change';

  @override
  String get payDrvJoined => 'Joined';

  @override
  String get payDrvNotInCurrent => 'Not in current';

  @override
  String get payDrvSalary => 'Salary change';

  @override
  String get payDrvOvertime => 'Overtime';

  @override
  String get payDrvUnpaidLeave => 'Unpaid leave';

  @override
  String get payDrvBonus => 'Bonus';

  @override
  String get payRepFiles => 'Reports';

  @override
  String get payRepFilesNote =>
      'Every export is recorded in the audit log. The WPS file itself is downloaded from WPS & payments.';

  @override
  String get payRepCsv => 'CSV';

  @override
  String get payRepApproveFirst => 'Approve first';

  @override
  String get payRepNotYet => 'Not yet';

  @override
  String get payRepNoRuns => 'No payroll runs yet';

  @override
  String get payRepNoRunsBody =>
      'Payslips and reports appear once a month has been run.';

  @override
  String get payRepAllPayslips => 'All payslips';

  @override
  String get payExpSummary => 'Monthly payroll summary';

  @override
  String get payExpSummarySub => 'Totals by component for management';

  @override
  String get payExpSalary => 'Employee salary breakdown';

  @override
  String get payExpSalarySub =>
      'Basic, allowances, overtime, bonus, deductions and net';

  @override
  String get payExpBank => 'Bank transfer instruction summary';

  @override
  String get payExpBankSub =>
      'Who to pay, IBAN, routing code and amount. Contains bank details.';

  @override
  String get payExpWps => 'WPS file validation report';

  @override
  String get payExpWpsSub => 'Identifier, IBAN, routing and total checks';

  @override
  String get payExpStatus => 'Payment status report';

  @override
  String get payExpStatusSub =>
      'Per-employee reported, verified and unpaid status';

  @override
  String get payExpUnpaid => 'Unpaid and partially paid employees';

  @override
  String get payExpUnpaidSub => 'Across all approved payrolls';

  @override
  String get payExpVariance => 'Salary variance report';

  @override
  String get payExpVarianceSub => 'Needs a second payroll';

  @override
  String get payExpGratuity => 'Gratuity liability';

  @override
  String get payExpGratuitySub => 'Estimated as of today, federal scheme';

  @override
  String get payExpJournal => 'Payroll journals';

  @override
  String get payExpJournalSub => 'Every journal line';

  @override
  String get payExpAudit => 'Audit trail';

  @override
  String get payExpAuditSub => 'Every action, newest first';

  @override
  String get viDeleteChat => 'Delete chat';

  @override
  String get viDeleteChatBody =>
      'This chat and its messages will be deleted from the app and the website. This cannot be undone.';

  @override
  String get viChatDeleted => 'Chat deleted.';

  @override
  String viWorkedSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Worked through $count steps',
      one: 'Worked through 1 step',
    );
    return '$_temp0';
  }

  @override
  String get salesAddDiscount => 'Add a discount';

  @override
  String get salesWholeQuantity =>
      'Quantities must be whole numbers, as on the website.';

  @override
  String get salesPreparingPdf =>
      'Preparing your PDF. This takes a few seconds.';

  @override
  String salesQuoteSubject(String number, String company) {
    return 'Quotation $number · $company';
  }

  @override
  String get salesQuoteEmailNote =>
      'This is a quote only. It is not an invoice and does not post revenue, receivables or VAT.';

  @override
  String get salesNoCreditNotes => 'No credit notes yet';

  @override
  String get salesNoCreditNotesBody =>
      'To issue one, open an issued invoice and choose Credit note.';

  @override
  String get salesIssued => 'Issued';

  @override
  String salesAgainstInvoice(String number) {
    return 'Against $number';
  }

  @override
  String get salesOpenInvoice => 'Open the invoice';

  @override
  String get salesNoPaymentsIn => 'No payments received yet';

  @override
  String get salesNoPaymentsInBody => 'Record a payment on an issued invoice.';

  @override
  String get salesNoPaymentsOut => 'No payments made yet';

  @override
  String get salesNoPaymentsOutBody => 'Record a payment on a bill.';

  @override
  String get salesCustomersOwe => 'Customers still owe';

  @override
  String get salesYouStillOwe => 'You still owe';

  @override
  String get salesAppliedTo => 'Applied to';

  @override
  String get salesMethod => 'Method';

  @override
  String get salesAddSupplier => 'Add supplier';

  @override
  String get salesEditSupplier => 'Edit supplier';

  @override
  String get salesNoSuppliers => 'No suppliers yet';

  @override
  String get salesUsualCategory => 'Usual expense category';

  @override
  String get salesNoSupplierCredits => 'No supplier credits yet';

  @override
  String get salesNoSupplierCreditsBody =>
      'Post a bill first, then record the supplier\'s credit against it.';

  @override
  String get salesNewSupplierCredit => 'New supplier credit';

  @override
  String get salesSupplierCreditIntro =>
      'Credits your suppliers give you. A credit lowers a posted bill, its cost and the VAT you claimed.';

  @override
  String get salesBillLabel => 'Bill';

  @override
  String get salesExpenseAccount => 'Expense account';

  @override
  String get salesSupplierCreditDone => 'Supplier credit recorded.';

  @override
  String get salesSupplierCreditConfirm => 'Record this supplier credit?';

  @override
  String salesSupplierCreditConfirmBody(String amount) {
    return '$amount comes off this bill. A posted credit cannot be edited.';
  }

  @override
  String get salesNoOpenBills => 'No bills have a balance to credit.';

  @override
  String get salesSeveralReceipts => 'Several receipts';

  @override
  String get salesBulkIntro =>
      'Add receipts one at a time. Each is read, then saved as a draft expense for you to check before it goes into the books.';

  @override
  String get salesAddReceipt => 'Add a receipt';

  @override
  String salesSaveDrafts(int count) {
    return 'Save $count as drafts';
  }

  @override
  String get salesReceiptIncomplete =>
      'The supplier, receipt number or amount could not be read. Add this one on its own.';

  @override
  String salesBulkSaved(int count) {
    return '$count saved. Check each one, then record it in the books.';
  }

  @override
  String get salesNotSaved => 'Not saved';

  @override
  String get compRenewed => 'I have already renewed';

  @override
  String get compPausedNote =>
      'You told us this is renewed. Reminders are paused while our team checks. Upload the new document so the date can be updated.';

  @override
  String get compRenewedTitle => 'Already renewed?';

  @override
  String get compRenewedBody =>
      'Reminders for this date stop while our team checks. Upload the new document so the date can be updated.';

  @override
  String get compAskHelp => 'Ask your provider for a quote';

  @override
  String get remTitle => 'Reminders before anything expires.';

  @override
  String get remSub => 'Dates for the companies you own or follow.';

  @override
  String get remNoneTitle => 'No reminders yet';

  @override
  String get remNoneBody =>
      'Reminders are shown to company owners and the people they choose.';

  @override
  String get remOpenDates => 'Open dates';

  @override
  String get remNoDates => 'No open dates are recorded.';

  @override
  String get remEmailKinds => 'Which reminders to email me';

  @override
  String get remSaveChoices => 'Save choices';

  @override
  String get remKindsNote =>
      'Applies while reminder emails are on in Settings.';

  @override
  String remTeamTitle(String company) {
    return 'Also email these people about $company';
  }

  @override
  String get remSavePeople => 'Save people';

  @override
  String get remTeamNote =>
      'Each person must also switch on reminder emails in their own settings.';

  @override
  String get pplEmployees => 'Employees';

  @override
  String get pplWindowAll => 'All';

  @override
  String pplWindowDays(int days) {
    return '$days days';
  }

  @override
  String get pplNoEmployees => 'No employees yet';

  @override
  String get pplNoEmployeesBody =>
      'Visa, Emirates ID and labour card expiries appear here once employees are added.';

  @override
  String get pplNoExpiries => 'No expiries in this window';

  @override
  String get pplNoExpiriesBody =>
      'Visa, Emirates ID and labour card expiries appear here once they are recorded.';

  @override
  String get pplPassport => 'Passport';

  @override
  String get pplVisa => 'Residence visa';

  @override
  String get pplEid => 'Emirates ID';

  @override
  String get pplNotApplicable => 'Not applicable';

  @override
  String get pplNotProvided => 'Not provided';

  @override
  String get pplOnFile => 'On file';

  @override
  String pplExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get pplNoConfirmedExpiry => 'No confirmed expiry';

  @override
  String get pplIdentity => 'Identity';

  @override
  String get pplNationality => 'Nationality';

  @override
  String get pplDob => 'Date of birth';

  @override
  String get pplRoleTitle => 'Role in the company';

  @override
  String get pplEmployment => 'Employment';

  @override
  String get pplNotEmployee => 'Not an employee';

  @override
  String get pplNoRoles => 'No roles recorded';

  @override
  String get pplCorporate => 'Corporate entity';

  @override
  String get pplInactive => 'Inactive';

  @override
  String get pplEnded => 'Ended';

  @override
  String get pplPassportExpiry => 'Passport expiry';

  @override
  String get pplVisaExpiry => 'Residence visa expiry';

  @override
  String get pplEidExpiry => 'Emirates ID expiry';

  @override
  String get homeOwedToYou => 'Who owes you';

  @override
  String get homeYouOwe => 'You owe';

  @override
  String get homeCash => 'Cash';

  @override
  String get homeProfitYear => 'Profit this year';

  @override
  String homeMoneyNote(String company) {
    return '$company, posted books';
  }

  @override
  String get homeMoneyEmpty => 'Opens when Books has entries';

  @override
  String get homeMoneyTitle => 'Money';

  @override
  String get coRenewSoon => 'Renew soon';

  @override
  String get coLicenceRenewsIn => 'Licence renews in';

  @override
  String get coLicenceExpired => 'Licence expired';

  @override
  String coDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String coDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get coToday => 'Today';

  @override
  String get coOpenRequests => 'Open requests';

  @override
  String get coLicenceStatus => 'Licence status';

  @override
  String get docThisCompany => 'This company';

  @override
  String get docAllCompanies => 'All companies';

  @override
  String get bsetProfile => 'Business profile';

  @override
  String get bsetProfileNote =>
      'Legal details come from your company record. To change them, update the company profile.';

  @override
  String get bsetLegalName => 'Legal name';

  @override
  String get bsetLicenceNo => 'Trading / licence no.';

  @override
  String get bsetJurisdiction => 'Jurisdiction / form';

  @override
  String get bsetIncorporated => 'Incorporated';

  @override
  String get bsetCurrency => 'Currency';

  @override
  String get bsetCurrencyValue => 'AED · UAE dirham';

  @override
  String get bsetContact => 'Contact details printed on invoices';

  @override
  String get bsetPhone => 'Phone';

  @override
  String get bsetDefaults => 'Defaults for new invoices';

  @override
  String get bsetDefaultsNote =>
      'Used when you start a new invoice. You can still change them on each invoice.';

  @override
  String get bsetTerms => 'Payment terms';

  @override
  String get bsetEmirate => 'Emirate';

  @override
  String get bsetNoEmirate => 'Not set';

  @override
  String get bsetNotes => 'Notes';

  @override
  String get bsetNumbering => 'Numbering';

  @override
  String get bsetNextNumber => 'Next invoice number';

  @override
  String get bsetNumberNote =>
      'The final number is given when the invoice is saved to the books.';

  @override
  String get bsetVat => 'Value Added Tax';

  @override
  String get bsetVatRegistered => 'VAT registered';

  @override
  String get bsetTrn => 'TRN';

  @override
  String get bsetRegisteredSince => 'Registered since';

  @override
  String get bsetReturnPeriod => 'Return period';

  @override
  String get bsetSalesRate => 'Default sales rate';

  @override
  String get bsetStandardRate => 'Standard 5%';

  @override
  String get bsetCt => 'Corporate Tax';

  @override
  String get bsetCtRegistered => 'Registered for Corporate Tax';

  @override
  String get bsetCtTrn => 'CT TRN';

  @override
  String get bsetNotOnFile => 'Not on file';

  @override
  String get bsetAccounting => 'Accounting';

  @override
  String get bsetYearStarts => 'Financial year starts';

  @override
  String get bsetYearValue => '1 January · locked';

  @override
  String get bsetYearNote => 'Changing it needs AskVi support';

  @override
  String get bsetBaseCurrency => 'Base currency';

  @override
  String get bsetBaseCurrencyNote => 'Cannot change once journals exist';

  @override
  String get bsetAppearance => 'Appearance';

  @override
  String get bsetAppearanceNote =>
      'Design the tax invoice. Posted amounts, VAT and journals do not change.';

  @override
  String get bsetTemplate => 'Template';

  @override
  String get bsetColour => 'Colour';

  @override
  String get bsetLogo => 'Company logo';

  @override
  String get bsetNoLogo => 'No logo yet. Invoices show your company name.';

  @override
  String get bsetSaveDesign => 'Save company default';

  @override
  String get bsetOwnerOnly => 'Only the company owner can change this.';

  @override
  String get bsetFields => 'Industry and invoice fields';

  @override
  String get bsetFieldsNote =>
      'Pick your industry to add the details your customers expect, like chassis numbers, B/L numbers or project names. These never change amounts or VAT.';

  @override
  String get bsetIndustry => 'Industry';

  @override
  String get bsetNoIndustry => 'No industry pack';

  @override
  String bsetSuggested(String name) {
    return '$name (suggested)';
  }

  @override
  String get bsetOnInvoice => 'On the invoice';

  @override
  String get bsetOnLine => 'On each line';

  @override
  String get bsetAddField => 'Add a field';

  @override
  String get bsetFieldLabel => 'Field name';

  @override
  String get bsetFieldWhere => 'Where';

  @override
  String get bsetSaveFields => 'Save fields';

  @override
  String get bsetTooManyFields => 'That is the most fields allowed there.';

  @override
  String get secIntro =>
      'Off unless you turn it on. When it is on, AskVi asks for a 6-digit code from your authenticator app after your email or Google sign-in, to protect your companies, documents and accounting data.';

  @override
  String get secTitle => 'Two-step verification';

  @override
  String get secOn => 'On · Authenticator connected';

  @override
  String get secOff => 'Off · not set up';

  @override
  String get secSetUp => 'Set up authenticator';

  @override
  String get secAddBackup => 'Add backup authenticator';

  @override
  String get secEnrollHelp =>
      'In your authenticator app, add an account with this setup key, or open it straight in the authenticator app on this phone.';

  @override
  String get secOpenApp => 'Open in authenticator app';

  @override
  String get secKeyLabel => 'Setup key · keep private';

  @override
  String get secThenCode =>
      'Then enter a code below to finish. Setup is not active until that code is verified.';

  @override
  String get secCode => 'Authenticator code';

  @override
  String get secEnable => 'Enable two-step verification';

  @override
  String get secEnabled =>
      'Two-step verification is on. You can add a backup authenticator below.';

  @override
  String get secPrimary => 'Primary · connected';

  @override
  String get secBackup => 'Backup · connected';

  @override
  String get secRemove => 'Remove authenticator';

  @override
  String get secRemoveHelp =>
      'Enter a fresh code to confirm removal. Removing your last authenticator turns off two-step verification.';

  @override
  String get secConfirmRemove => 'Confirm removal';

  @override
  String get secRemoved => 'Authenticator removed.';

  @override
  String get secDiscard => 'Discard unfinished setup';

  @override
  String get secCodeSix => 'Enter the 6-digit code from your authenticator.';

  @override
  String get secFooter =>
      'Keep a backup authenticator before changing phones. Lost access? Try another enrolled authenticator; email sign-in alone cannot remove this protection.';

  @override
  String secAuthenticatorN(int n) {
    return 'Authenticator $n';
  }

  @override
  String get secCopyKey => 'Copy setup key';

  @override
  String get secCopied => 'Copied';

  @override
  String get akeyIntro =>
      'Let another system send customers, invoices, expenses and employees into AskVi.';

  @override
  String get akeyOwnersOnly => 'Only company owners can make keys';

  @override
  String get akeyOwnersOnlyBody =>
      'Ask the owner of your company to make a key, or add your own company first.';

  @override
  String get akeyMake => 'Make a key';

  @override
  String get akeyMakeHelp =>
      'A key works for one company only. Whatever it sends is saved as if you entered it yourself, so keep it secret. You can remove a key at any time.';

  @override
  String get akeyCompany => 'Company';

  @override
  String get akeyName => 'Key name (which system will use it)';

  @override
  String get akeyNameHint => 'For example: Shopify store';

  @override
  String get akeyMakeButton => 'Make API key';

  @override
  String akeyNew(String company) {
    return 'Your new key for $company. Copy it now: it will not be shown again.';
  }

  @override
  String get akeyCopy => 'Copy key';

  @override
  String get akeyYours => 'Your keys';

  @override
  String get akeyNone => 'No keys yet.';

  @override
  String akeyLive(int count) {
    return '$count live';
  }

  @override
  String akeyMeta(String made, String used) {
    return 'made $made · last used $used';
  }

  @override
  String get akeyNever => 'Never';

  @override
  String get akeyRemove => 'Remove';

  @override
  String get akeyRemoveTitle => 'Remove this key?';

  @override
  String akeyRemoveBody(String name) {
    return '$name stops working at once.';
  }

  @override
  String get akeyHowTo => 'How to use it';

  @override
  String akeyHowToBody(String base) {
    return 'Send JSON to $base with the header Authorization: Bearer askvi_… Amounts are AED before VAT. Add an Idempotency-Key header so a retried invoice or expense is saved only once.';
  }

  @override
  String get akeyNameNeeded =>
      'Give the key a name, such as the system that will use it.';

  @override
  String get rptPnlNote => 'Income minus expenses';

  @override
  String get rptBsNote => 'Assets, liabilities and equity';

  @override
  String get rptCashFlow => 'Cash flow';

  @override
  String get rptCfNote => 'Cash in and out';

  @override
  String get rptTrialBalance => 'Trial balance';

  @override
  String get rptTbNote => 'Debits and credits by account';

  @override
  String get rptReceivables => 'Receivables';

  @override
  String get rptPayables => 'Payables';

  @override
  String get rptLedgerNote => 'Account activity with running balance';

  @override
  String get rptChartNote => 'Categories behind every number';

  @override
  String get rptPeriod => 'Period';

  @override
  String get rptPeriodYtd => 'Year to date';

  @override
  String get rptPeriodMonth => 'This month';

  @override
  String get rptPeriodLastMonth => 'Last month';

  @override
  String get rptPeriodLastQuarter => 'Last quarter';

  @override
  String get rptPeriodLastYear => 'Last year';

  @override
  String get rptPeriodCustom => 'Choose dates';

  @override
  String rptAsAt(String date) {
    return 'As at $date';
  }

  @override
  String get rptUnknown => 'This report is not available.';

  @override
  String get rptFootnote => 'From posted journals only. Not a tax filing.';

  @override
  String get rptTbNotBalanced =>
      'The trial balance does not balance. Totals are not shown as checked.';

  @override
  String get rptTotalIncome => 'Total income';

  @override
  String get rptOperatingExpenses => 'Operating expenses';

  @override
  String get rptTotalOperatingExpenses => 'Total operating expenses';

  @override
  String get rptNetProfit => 'Net profit';

  @override
  String get rptRevenue => 'Revenue';

  @override
  String get rptNetMargin => 'Net margin';

  @override
  String get rptTotalAssets => 'Total assets';

  @override
  String get rptTotalLiabilities => 'Total liabilities';

  @override
  String get rptTotalEquity => 'Total equity';

  @override
  String get rptNetWorth => 'Net worth';

  @override
  String get rptTotalLiabEquity => 'Total liabilities and equity';

  @override
  String rptPriorYearsEarnings(String year) {
    return 'Profit from earlier years (before $year)';
  }

  @override
  String rptCurrentYearEarnings(String year) {
    return 'Current year earnings ($year to date)';
  }

  @override
  String get rptTotals => 'Totals';

  @override
  String get rptTotalDebit => 'Total debits';

  @override
  String get rptTotalCredit => 'Total credits';

  @override
  String get rptCashIn => 'Cash in';

  @override
  String get rptCashOut => 'Cash out';

  @override
  String get rptNetChange => 'Net change';

  @override
  String get rptCashAtStart => 'Cash at start of period';

  @override
  String get rptOperating => 'Operating activities';

  @override
  String get rptInvesting => 'Investing activities';

  @override
  String get rptFinancing => 'Financing activities';

  @override
  String get rptCashReceived => 'Cash received';

  @override
  String get rptCashPaid => 'Cash paid';

  @override
  String get rptOperatingNet => 'Net cash from operating activities';

  @override
  String get rptInvestingNet => 'Net cash from investing activities';

  @override
  String get rptFinancingNet => 'Net cash from financing activities';

  @override
  String get rptNetChangeInCash => 'Net change in cash';

  @override
  String get rptCashAtEnd => 'Cash at end of period';

  @override
  String get rptTotalReceivable => 'Total receivable';

  @override
  String get rptTotalPayable => 'Total payable';

  @override
  String get rptPastDue => 'Past due';

  @override
  String get rptPaidAheadCustomers =>
      'Paid by customers ahead (not yet matched to an invoice)';

  @override
  String get rptPaidAheadSuppliers =>
      'Paid to suppliers ahead (not yet matched to a bill)';

  @override
  String get rptNetOwedCustomers => 'Net owed by customers (balance sheet)';

  @override
  String get rptNetOwedSuppliers => 'Net owed to suppliers (balance sheet)';

  @override
  String rptOverdueInvoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices overdue',
      one: '1 invoice overdue',
      zero: 'No invoices overdue',
    );
    return '$_temp0';
  }

  @override
  String rptOverdueBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills overdue',
      one: '1 bill overdue',
      zero: 'No bills overdue',
    );
    return '$_temp0';
  }

  @override
  String get rptVatThisQuarter => 'VAT so far this quarter';

  @override
  String get lgrChooseAccount => 'Choose an account';

  @override
  String get lgrOpening => 'Opening balance';

  @override
  String get lgrClosing => 'Closing balance';

  @override
  String lgrEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No entries',
    );
    return '$_temp0';
  }

  @override
  String get lgrNoEntries =>
      'Nothing was posted to this account in the period.';

  @override
  String get lgrReversal => 'Reversal';

  @override
  String get lgrSrcInvoice => 'Invoice';

  @override
  String get lgrSrcBill => 'Bill';

  @override
  String get lgrSrcExpense => 'Expense';

  @override
  String get lgrSrcPayment => 'Payment';

  @override
  String get lgrSrcCreditNote => 'Credit note';

  @override
  String get lgrSrcJournal => 'Journal';

  @override
  String get lgrAddAccount => 'Add account';

  @override
  String get lgrAddNote =>
      'The account code is given for you. It starts with no entries.';

  @override
  String get lgrRenameNote =>
      'The new name is shown for this account. Posted amounts stay as they were.';

  @override
  String get lgrAccountName => 'Account name';

  @override
  String get lgrAccountType => 'Account type';

  @override
  String get lgrNameNeeded =>
      'Enter an account name, for example ENBD current or Office float.';

  @override
  String lgrAccountSaved(String name) {
    return '$name saved.';
  }

  @override
  String lgrAccountUpdated(String code) {
    return '$code updated.';
  }

  @override
  String get lgrSwitchOff => 'Switch off';

  @override
  String get lgrSwitchOn => 'Switch on';

  @override
  String get lgrSwitchedOff => 'Switched off';

  @override
  String lgrSwitchOffTitle(String name) {
    return 'Switch off $name?';
  }

  @override
  String get lgrSwitchOffBody =>
      'It is no longer offered for new entries. Posted amounts stay in the books.';

  @override
  String get lgrEarningsThisYear => 'Earnings this year';

  @override
  String get lgrBooksBalance => 'Books balance';

  @override
  String get lgrOutOfBalance => 'Out of balance';

  @override
  String get lgrSearch => 'Search accounts';

  @override
  String get bnkAddAccount => 'Add bank account';

  @override
  String get bnkAddNote =>
      'The account code is given for you. It starts with no entries.';

  @override
  String get bnkNameHint => 'e.g. Current account, main';

  @override
  String get bnkCannotRename =>
      'This account cannot be renamed yet. Try again later.';

  @override
  String get bnkBookBalances =>
      'Cash accounts from your chart of accounts. These are book balances, not bank balances.';

  @override
  String get bnkNoFeeds =>
      'Bank feeds are not connected. Import a statement to reconcile.';

  @override
  String get bnkReconcileButton => 'Reconcile';

  @override
  String get bnkIntro =>
      'Match your books to a statement. Import a CSV file from your bank. Matching never changes the books.';

  @override
  String get bnkImportCsv => 'Import statement (CSV)';

  @override
  String get bnkImportTitle => 'Import statement';

  @override
  String get bnkNoLines => 'No statement lines found in that file.';

  @override
  String bnkLinesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count statement lines found',
      one: '1 statement line found',
    );
    return '$_temp0';
  }

  @override
  String bnkImportLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count lines',
      one: 'Import 1 line',
    );
    return '$_temp0';
  }

  @override
  String get bnkImportNote => 'Importing the same file twice adds nothing.';

  @override
  String bnkAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines added.',
      one: '1 line added.',
    );
    return '$_temp0';
  }

  @override
  String bnkAddedSkipped(int added, int skipped) {
    return '$added added, $skipped already imported and skipped.';
  }

  @override
  String get bnkNoStatement => 'No statement imported for this account';

  @override
  String get bnkNoStatementBody =>
      'Download a CSV from your bank with a Date column, a description and either Amount or Debit and Credit columns, then import it.';

  @override
  String get bnkNotReconciled => 'Not reconciled';

  @override
  String bnkReconciledTo(String date) {
    return 'Reconciled to $date';
  }

  @override
  String get bnkBooksBalance => 'Books balance';

  @override
  String get bnkToMatch => 'Lines to match';

  @override
  String bnkStatementLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count statement lines',
      one: '1 statement line',
    );
    return '$_temp0';
  }

  @override
  String bnkMatched(String name) {
    return 'Matched: $name';
  }

  @override
  String get bnkIgnored => 'Ignored';

  @override
  String bnkSuggested(String name) {
    return 'Suggested: $name';
  }

  @override
  String get bnkNoMatch => 'No match found';

  @override
  String get bnkNoMatchNote =>
      'A line with no match is not in the books yet. Record the payment or expense, then come back, or ignore the line if it should stay out.';

  @override
  String bnkMatchTo(String name) {
    return 'Match to $name';
  }

  @override
  String get bnkRecordFirst => 'Record it first, then match it here';

  @override
  String get bnkRecordPayment => 'Record a payment received';

  @override
  String get bnkIgnore => 'Ignore';

  @override
  String get bnkIgnoreNote =>
      'Leave this line out, for example a fee you will book later';

  @override
  String get bnkUndo => 'Undo';

  @override
  String get bnkFinish => 'Finish';

  @override
  String get bnkStatementEnd => 'Statement end date';

  @override
  String get bnkClosingBalance => 'Statement closing balance (AED)';

  @override
  String get bnkAmountInvalid => 'Enter an amount, for example 12500.00';

  @override
  String get bnkBooksOnDate => 'Books balance on that date:';

  @override
  String get bnkEnterBalance =>
      'Enter the closing balance from your statement to see the difference.';

  @override
  String get bnkDifference => 'Difference:';

  @override
  String bnkBooksNotOnStatement(String amount) {
    return 'Books entries not on the statement yet: $amount';
  }

  @override
  String bnkLinesOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count statement lines are not matched or ignored yet.',
      one: '1 statement line is not matched or ignored yet.',
    );
    return '$_temp0';
  }

  @override
  String get bnkNotAgree =>
      'The statement balance does not agree with the books yet.';

  @override
  String get bnkFinishButton => 'Finish reconciliation';

  @override
  String get bsetTermReceipt => 'Due on receipt';

  @override
  String bsetTermNet(int days) {
    return 'Net $days days';
  }

  @override
  String get bsetAbuDhabi => 'Abu Dhabi';

  @override
  String get bsetDubai => 'Dubai';

  @override
  String get bsetSharjah => 'Sharjah';

  @override
  String get bsetAjman => 'Ajman';

  @override
  String get bsetUaq => 'Umm Al Quwain';

  @override
  String get bsetRak => 'Ras Al Khaimah';

  @override
  String get bsetFujairah => 'Fujairah';

  @override
  String get pplType => 'Type';

  @override
  String get payOvGrossRegular => 'Gross regular';

  @override
  String get payOvAdditional => 'Additional earnings';

  @override
  String get payOvAdditionalNote => 'Overtime, bonus and extras';

  @override
  String get payOvDeductions => 'Deductions';

  @override
  String get payOvDeductionsNote => 'Unpaid leave + authorised';

  @override
  String get payOvCost => 'Payroll cost';

  @override
  String get payOvChartTitle => 'Monthly payroll cost';

  @override
  String get payOvChartEmpty => 'No cost to show yet';

  @override
  String get payOvChartEmptyBody => 'Run a payroll to see the monthly cost.';

  @override
  String get payOvChartNote =>
      'Payroll cost from saved runs: wages earned (basic + allowances + overtime, bonus and extras) less unpaid leave.';

  @override
  String get payOvKeyVerified => 'Verified';

  @override
  String get payOvKeyApproved => 'Approved / awaiting payment';

  @override
  String get payOvKeyDraft => 'Draft (not approved)';

  @override
  String get payOvChecks => 'AskVi checks';

  @override
  String get payOvChecksEmpty => 'Nothing to flag yet';

  @override
  String get payOvChecksEmptyBody => 'Add employees and run a payroll.';

  @override
  String get payOvChecksNote =>
      'Rule-based checks on your data · no AI service involved.';

  @override
  String get payOvStand => 'Where things stand';

  @override
  String get payOvActive => 'Active employees';

  @override
  String payOvInactive(int count) {
    return '$count inactive';
  }

  @override
  String get payOvBasic => 'Total basic salaries';

  @override
  String get payOvBasicNote => 'Current monthly basic';

  @override
  String get payOvMonthlyGross => 'Monthly gross payroll';

  @override
  String get payOvTotalDeductions => 'Total deductions';

  @override
  String get payOvNet => 'Total net payroll';

  @override
  String get payOvAwaitingApproval => 'Awaiting approval';

  @override
  String get payOvNothingPending => 'Nothing pending';

  @override
  String get payOvAwaitingPayment => 'Awaiting payment confirmation';

  @override
  String payOvBatches(int count) {
    return '$count payroll batch(es)';
  }

  @override
  String get payOvReported => 'Reported, awaiting verification';

  @override
  String get payOvGratuity => 'Estimated gratuity liability';

  @override
  String get payOvGratuityNote => 'Federal scheme, as of today';

  @override
  String get payOvVerified => 'Verified payment records';

  @override
  String get payOvActivity => 'Recent activity';

  @override
  String get payOvActivityEmpty => 'No activity yet';

  @override
  String get payOvActivityEmptyBody =>
      'What your payroll team does is listed here.';

  @override
  String get payOvAuditLog => 'Audit log';

  @override
  String get payOvHistory => 'Payroll history';

  @override
  String get payOvHistorySub =>
      'Every version, its journals and the audit trail';

  @override
  String payOvDueBanner(String month, int days) {
    return 'Wages for $month are due in $days days.';
  }

  @override
  String payOvDueTodayBanner(String month) {
    return 'Wages for $month are due today.';
  }

  @override
  String payOvOverdueBanner(String month, int days) {
    return 'Wages for $month are $days days overdue.';
  }

  @override
  String get payOvFine =>
      'AskVi calculates payroll and prepares files. Salaries are paid outside AskVi through the employer’s bank, exchange house or WPS agent. “Verified” means an internal review of the employer’s evidence, not confirmation from a bank or MOHRE.';

  @override
  String get payStDraft => 'Draft';

  @override
  String get payStCalculated => 'Pending approval';

  @override
  String get payStSuperseded => 'Superseded';

  @override
  String get payStApproved => 'Approved';

  @override
  String get payStExported => 'Awaiting payment confirmation';

  @override
  String get payStPartly => 'Partially paid';

  @override
  String get payStReported => 'Pending verification';

  @override
  String get payStVerified => 'Paid and recorded';

  @override
  String get payStRejected => 'Payment rejected';

  @override
  String get payStCorrection => 'Correction required';

  @override
  String get payHLede =>
      'Every payroll version, the accounting journals it produced and the full audit trail.';

  @override
  String payHTabRuns(int count) {
    return 'Payroll runs ($count)';
  }

  @override
  String payHTabJournals(int count) {
    return 'Journal & ledger ($count)';
  }

  @override
  String payHTabAudit(int count) {
    return 'Audit log ($count)';
  }

  @override
  String payHVersion(int n) {
    return 'Version $n';
  }

  @override
  String get payHRevision => 'revision';

  @override
  String payHReplacedBy(int n) {
    return 'replaced by v$n';
  }

  @override
  String get payHApproved => 'Approved';

  @override
  String get payHViewSnapshot => 'View snapshot';

  @override
  String get payHContinue => 'Continue';

  @override
  String get payHNoRuns => 'No payroll runs yet';

  @override
  String get payHNoRunsBody => 'Each month you run is listed here.';

  @override
  String get payHLockNote =>
      'Approved payrolls are immutable snapshots. To correct one before payment, create a controlled revision (the original is kept as “Superseded”). After payment, record an adjustment in the next payroll.';

  @override
  String get payHJournals => 'Payroll journals';

  @override
  String get payHJournalsHelp =>
      'Posted to AskVi Books automatically: the accrual on approval, a payment once verified · Prepared = still waiting';

  @override
  String get payHNoJournals => 'No journals yet';

  @override
  String get payHNoJournalsBody =>
      'Approving a payroll prepares its accrual journal.';

  @override
  String get payHAccrual => 'Accrual on approval';

  @override
  String get payHPayment => 'Payment';

  @override
  String get payHBalanced => 'Balanced';

  @override
  String get payHNotBalanced => 'NOT BALANCED';

  @override
  String get payHPosted => 'Posted';

  @override
  String get payHPrepared => 'Prepared';

  @override
  String get payHReversed => 'Replaced · reversed in Books';

  @override
  String get payHWaitingPayment =>
      'Waiting for the payment to be verified before posting.';

  @override
  String get payHPost => 'Post to Books';

  @override
  String get payHPostedToast => 'Journal posted to AskVi Books.';

  @override
  String get payHDebit => 'Debit';

  @override
  String get payHCredit => 'Credit';

  @override
  String get payHTotal => 'Total';

  @override
  String get payHLedger => 'Payroll ledger';

  @override
  String get payHLedgerHelp => 'Balances from payroll journals posted to Books';

  @override
  String get payHLedgerEmpty => 'Nothing posted yet.';

  @override
  String get payHLedgerNote =>
      'Each journal has a unique key (accrual per payroll version, payment per payment record), so the same event can never be posted twice. Gratuity accruals and pension liabilities are not included.';

  @override
  String payHDr(String amount) {
    return '$amount Dr';
  }

  @override
  String payHCr(String amount) {
    return '$amount Cr';
  }

  @override
  String get payHExportAudit => 'Export audit CSV';

  @override
  String get payHExportJournal => 'Export journals CSV';

  @override
  String payWApprovedLine(String due, String when, String who) {
    return 'Wages due $due · approved $when by $who';
  }

  @override
  String get payWRecords => 'Records in file';

  @override
  String get payWValid => 'Valid';

  @override
  String get payWNotValid => 'Not valid';

  @override
  String get payWFileTotal => 'File total';

  @override
  String payWFileTotalNote(String scr, String net) {
    return 'SCR total $scr · payroll net $net';
  }

  @override
  String get payWMarkedPaid => 'Marked paid';

  @override
  String payWOf(int a, int b) {
    return '$a of $b';
  }

  @override
  String get payWValidation => 'WPS file validation';

  @override
  String payWEmployerLine(String id, String routing) {
    return 'Employer $id · routing $routing';
  }

  @override
  String get payWNotSet => 'not set';

  @override
  String get payWAllPassed =>
      'All checks passed: employer ID, routing codes, person IDs, UAE IBAN check digits, positive salaries and matching totals.';

  @override
  String get payWFixBefore => 'Fix the errors below before downloading.';

  @override
  String payWLastDownloaded(String when) {
    return 'Last downloaded $when';
  }

  @override
  String get payWNotDownloaded => 'Not downloaded yet';

  @override
  String get payWVerification => 'Verification';

  @override
  String get payWPendingPayments => 'Pending employee payments';

  @override
  String get payWReview => 'Internal documentary review';

  @override
  String get payWComplete => 'Complete';

  @override
  String payWToReview(int count) {
    return '$count to review';
  }

  @override
  String payWDownloadTemplate(String name) {
    return 'Download $name';
  }

  @override
  String get payWEditTemplates => 'Edit templates';

  @override
  String get payWCreateTemplate => 'Create a template';

  @override
  String get payWTemplatesNote =>
      'Your bank file templates are arranged from the approved figures. Not validated as WPS compliant: confirm the layout with your bank or exchange house.';

  @override
  String get payWJournals => 'Accounting journals';

  @override
  String get payWJournalsHelp =>
      'Posted to AskVi Books automatically: the accrual when the payroll is approved, a payment once it is verified. Post to Books retries anything still waiting.';

  @override
  String get payWCanPostLater => 'Can be posted once the payment is verified';

  @override
  String get payWNoJournals => 'No journals yet.';

  @override
  String get payWAudit => 'Audit history';

  @override
  String get payWAuditHelp => 'Every action on this batch';

  @override
  String payWRecordedBy(String who, String when) {
    return 'Recorded by $who · $when';
  }

  @override
  String payWReviewedBy(String who, String when) {
    return 'Reviewed by $who · $when';
  }

  @override
  String payWNotes(String text) {
    return 'Notes: $text';
  }

  @override
  String get payTTitle => 'Bank file templates';

  @override
  String get payTSub =>
      'Your own column layouts for your bank or exchange house';

  @override
  String get payTHelp =>
      'Arrange the approved salaries in the columns your bank or exchange house asks for. A template of your own is not automatically WPS compliant: confirm it with them before you rely on it.';

  @override
  String get payTAdd => 'Add or replace a template';

  @override
  String get payTName => 'Template name';

  @override
  String get payTNameHint => 'Using an existing name replaces that template.';

  @override
  String get payTSeparator => 'Separator';

  @override
  String get payTHeader => 'First line shows the column headings';

  @override
  String get payTWpsOnly => 'Only employees paid through WPS';

  @override
  String payTColumn(int n) {
    return 'Column $n';
  }

  @override
  String get payTNotUsed => 'Not used';

  @override
  String get payTHeading => 'Heading (optional)';

  @override
  String get payTAddColumn => 'Add a column';

  @override
  String get payTSave => 'Save template';

  @override
  String get payTSaved => 'Template saved.';

  @override
  String payTDelete(String name) {
    return 'Delete $name';
  }

  @override
  String get payTDeleteBody =>
      'The template is removed. Files already downloaded are not changed.';

  @override
  String get payTEmpty => 'No templates yet';

  @override
  String get teamActive => 'Active';

  @override
  String get teamPending => 'Pending';

  @override
  String get teamExpired => 'Expired';

  @override
  String get teamPendingTitle => 'Pending invitations';

  @override
  String get teamNoActive => 'No active teammates for this company yet.';

  @override
  String get teamEditRole => 'Edit role';

  @override
  String get teamResend => 'Resend';

  @override
  String get teamResent => 'Invitation sent again.';

  @override
  String get teamPermissions => 'Permissions';

  @override
  String get teamSaveAccess => 'Save access';

  @override
  String get teamRoleStaff => 'Staff';

  @override
  String get teamNoteStaff =>
      'Starts with no modules. Select only the staff permissions needed.';

  @override
  String get teamYourInvites => 'Invitations for you';

  @override
  String teamInviteTo(String company) {
    return 'Invitation to $company';
  }

  @override
  String get teamAccept => 'Accept';

  @override
  String get teamDecline => 'Decline';

  @override
  String teamAcceptedToast(String company) {
    return 'Invitation accepted. $company is now in your companies.';
  }

  @override
  String get teamDeclinedToast => 'Invitation declined.';

  @override
  String get teamDeclineTitle => 'Decline this invitation?';

  @override
  String teamDeclineBody(String company) {
    return 'You will not join $company. The owner can invite you again.';
  }

  @override
  String get teamAcceptClosed => 'Accepting invitations is not open yet.';

  @override
  String teamExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get payOvWps => 'WPS & payments';

  @override
  String get salesCurrency => 'Currency';

  @override
  String get salesBooksAed => 'Books (AED)';

  @override
  String salesRateCaption(String currency, String rate, String date) {
    return '1 $currency = $rate AED · CBUAE · $date';
  }

  @override
  String get salesRateLastTable => 'last published table';

  @override
  String get salesRateLoading => 'Loading live rate…';

  @override
  String get salesRateUnavailable => 'Live AED rate is not available yet.';

  @override
  String get ledgerPartly => 'partly';

  @override
  String get ledgerInBooksAed => 'In the books (AED)';

  @override
  String ledgerAedInBooks(String amount) {
    return '$amount in the books';
  }

  @override
  String ledgerPartlyNote(String amount, String currency) {
    return '$amount of entries have no $currency amount yet';
  }

  @override
  String get bnkCurrency => 'Currency';

  @override
  String get bnkCurrencyNote =>
      'A EUR or USD account shows its balance in that currency, with the AED value the books carry beside it.';

  @override
  String get rptCompare => 'Compare';

  @override
  String get rptCompareNone => 'No comparison';

  @override
  String get rptCompareYear => 'Same period last year';

  @override
  String get rptComparePeriod => 'Previous period';

  @override
  String rptVs(String amount) {
    return 'vs $amount';
  }

  @override
  String get rptExportCsv => 'CSV';

  @override
  String get rptExportExcel => 'Excel';

  @override
  String get rptFileSaved => 'File saved';

  @override
  String get impTitle => 'Import data';

  @override
  String get impEntryNote =>
      'Move from QuickBooks, Zoho Books or another system';

  @override
  String impIntro(String company) {
    return 'Bring your chart of accounts, customers, vendors and opening balances into $company. Nothing in your old system is changed, and you can run this again safely: anything already here is reused.';
  }

  @override
  String get impWhat =>
      'What this brings in: chart of accounts (bank accounts become AskVi bank accounts), customers and vendors, products and services, and opening balances. Unpaid invoices and bills come in one by one with their original numbers, so they can be paid in AskVi Books. Customer payments and credit notes not yet applied to an invoice go to Customer Deposits.';

  @override
  String get impStepSource => '1 · Where are you coming from?';

  @override
  String get impSourceQbo => 'QuickBooks Online';

  @override
  String get impSourceZoho => 'Zoho Books';

  @override
  String get impSourceOther => 'Another system or the AskVi template';

  @override
  String get impSourceFilesNote => 'Export three reports, upload them here';

  @override
  String get impSourceOtherNote => 'Sample files you can fill in';

  @override
  String impConnectTitle(String system) {
    return 'Connect $system directly';
  }

  @override
  String impNotSwitchedOn(String system) {
    return 'Live connection is not switched on for $system yet. Import from files below, which works today.';
  }

  @override
  String get impConnected => 'Connected (read-only)';

  @override
  String impConnectedTo(String name) {
    return 'Connected to $name (read-only)';
  }

  @override
  String impLoadFrom(String system) {
    return 'Load from $system';
  }

  @override
  String get impDisconnect => 'Disconnect';

  @override
  String impConnectButton(String system) {
    return 'Connect $system';
  }

  @override
  String get impConnectNote =>
      'You approve read-only access on their site. AskVi never changes your data there.';

  @override
  String get impConnectOk => 'Connected. You can now load your data below.';

  @override
  String get impConnectDenied =>
      'Access was not approved, so nothing was connected.';

  @override
  String get impConnectFailed =>
      'The connection could not be completed. Please try again.';

  @override
  String impHowTitle(String system) {
    return 'In $system';
  }

  @override
  String get impHowQbo1 => 'Reports → Account List → Export to Excel (or CSV).';

  @override
  String get impHowQbo2 =>
      'Reports → Customer Contact List and Vendor Contact List → Export.';

  @override
  String get impHowQbo3 =>
      'Reports → Trial Balance, set the date you are moving from → Export.';

  @override
  String get impHowZoho1 =>
      'Accountant → Chart of Accounts → ⋯ → Export Chart of Accounts.';

  @override
  String get impHowZoho2 =>
      'Sales → Customers and Purchases → Vendors → ⋯ → Export (or Settings → Data Backup).';

  @override
  String get impHowZoho3 =>
      'Reports → Accountant → Trial Balance, set the date you are moving from → Export.';

  @override
  String get impHowOther1 =>
      'Use the sample files below as a guide: one for accounts, one for customers or vendors, one for the trial balance.';

  @override
  String get impHowOther2 =>
      'Any system that can export a list to CSV or Excel works if it has the same columns.';

  @override
  String get impHowNote =>
      'Menu names differ a little between versions. Excel (.xlsx) and CSV files both work.';

  @override
  String get impStepFiles => '2 · Upload what you have (all optional)';

  @override
  String get impFileAccounts => 'Chart of accounts';

  @override
  String get impFileAccountsHint => 'Columns: Account name and Account type.';

  @override
  String get impFileTb => 'Trial balance';

  @override
  String get impFileTbHint =>
      'Columns: Account, Debit, Credit (or one Balance column).';

  @override
  String get impFileCustomers => 'Customers';

  @override
  String get impFileCustomersHint =>
      'Name, email, phone, address, tax number, terms, currency.';

  @override
  String get impFileVendors => 'Vendors';

  @override
  String get impFileVendorsHint => 'Same columns as customers.';

  @override
  String get impFileItems => 'Products and services';

  @override
  String get impFileItemsHint =>
      'Item name, SKU, type, selling price, purchase cost, tax.';

  @override
  String get impFileInvoices => 'Open invoices (unpaid)';

  @override
  String get impFileInvoicesHint =>
      'Invoice number, customer, date, due date, balance. The A/R Aging Detail report works.';

  @override
  String get impFileBills => 'Open bills (unpaid)';

  @override
  String get impFileBillsHint =>
      'Bill number, vendor, date, due date, balance. The A/P Aging Detail report works.';

  @override
  String get impFileCredits => 'Customer credits (unapplied)';

  @override
  String get impFileCreditsHint =>
      'Customer, date, number, unapplied amount. Filled from the A/R Aging Detail report if you upload it as open invoices.';

  @override
  String get impChooseFile => 'Choose file';

  @override
  String get impReplaceFile => 'Choose another file';

  @override
  String get impRemoveFile => 'Remove';

  @override
  String get impSample => 'Save the sample file';

  @override
  String impRows(int count) {
    return '$count rows';
  }

  @override
  String impSkippedContacts(int count) {
    return '$count contact(s) will be skipped';
  }

  @override
  String impSkippedItems(int count) {
    return '$count product(s) will be skipped';
  }

  @override
  String get impStepAccounts => '3 · Check how each account is classified';

  @override
  String impChooseTypes(int count) {
    return 'Choose a type for the $count account(s) marked below. AskVi Books needs one for each.';
  }

  @override
  String get impUsesReceivable =>
      'Uses the built-in Accounts receivable account';

  @override
  String get impUsesPayable => 'Uses the built-in Accounts payable account';

  @override
  String get impBecomesBank => 'Becomes an AskVi bank account';

  @override
  String get impNotInChart => 'not in the chart file';

  @override
  String get impChooseType => 'Choose a type';

  @override
  String get impStepOpening => '4 · Opening balances';

  @override
  String get impBalancesAsAt => 'Balances as at';

  @override
  String impPeriodNote(String start, String end) {
    return 'The date must fall inside your open period ($start to $end).';
  }

  @override
  String get impNoPeriod =>
      'There is no open accounting period yet, so opening balances cannot be posted.';

  @override
  String get impIncludePnl => 'Include income and expense balances';

  @override
  String get impIncludePnlNote =>
      'Tick this if you are moving part-way through a year and want year-to-date profit carried over; leave it off to start the year fresh and move last year\'s result into equity.';

  @override
  String impCreditsNote(int count, int customers, String amount) {
    return 'Customer credits not yet applied to an invoice ($count from $customers customers, $amount) go to Customer Deposits, one entry per customer.';
  }

  @override
  String impCreditsNeedInvoices(String amount) {
    return 'Customer credits ($amount) are only posted together with open invoices. Load the open invoices too.';
  }

  @override
  String impDocsNote(
    int invoices,
    String invoiceTotal,
    int bills,
    String billTotal,
  ) {
    return 'Open invoices ($invoices, $invoiceTotal) and bills ($bills, $billTotal) are posted one by one, so the receivable and payable lines of the trial balance are not posted again. Any difference between them goes to opening equity.';
  }

  @override
  String impTbTotals(String debit, String credit) {
    return 'Trial balance in your file: debits $debit · credits $credit';
  }

  @override
  String get impBalanced => 'balanced';

  @override
  String impDifference(String amount) {
    return 'difference $amount';
  }

  @override
  String get impRun => 'Import into AskVi Books';

  @override
  String get impRunning => 'Importing…';

  @override
  String get impFailed =>
      'The import stopped unexpectedly. Nothing is lost: run it again and it will skip what is already there.';

  @override
  String get impDone => 'Import finished';

  @override
  String impResAccounts(int added, int reused, int failed) {
    return 'Accounts: $added added, $reused already there, $failed not added.';
  }

  @override
  String impResContacts(int saved, int failed) {
    return 'Customers and vendors: $saved saved, $failed not saved.';
  }

  @override
  String impResItems(int added, int reused, int failed) {
    return 'Products and services: $added added, $reused already there, $failed not added.';
  }

  @override
  String impResDocs(int posted, String amount, int reused, int failed) {
    return 'Open invoices and bills: $posted posted ($amount), $reused already there, $failed not posted.';
  }

  @override
  String impResCredits(int posted, String amount, int reused) {
    return 'Customer credits: $posted customers posted ($amount), $reused already there.';
  }

  @override
  String impResOpeningPosted(int lines) {
    return 'Opening balances: posted ($lines lines).';
  }

  @override
  String get impResOpeningAlready =>
      'Opening balances: already posted earlier, so not posted again.';

  @override
  String impResOpeningFailed(String message) {
    return 'Opening balances: not posted. $message';
  }

  @override
  String get impResOpeningSkipped => 'Opening balances: not included.';

  @override
  String get impNotAdded => 'What was not added';

  @override
  String get impStartOver => 'Start again';

  @override
  String get impHistTitle => 'Full history from QuickBooks';

  @override
  String get impHistNote =>
      'Every invoice, payment, bill, expense, transfer and journal from a start date, with balances on that date. Your reports, unpaid invoices and VAT then continue here. Run it again any time before you stop using QuickBooks to bring in what changed.';

  @override
  String get impHistStart => 'Start date';

  @override
  String get impHistCheck => 'Check what will come in';

  @override
  String impHistPreview(int count, String date, int accounts) {
    return '$count entries since $date. $accounts accounts will be added.';
  }

  @override
  String impHistFresh(int count) {
    return 'Books already has $count entries. Start a fresh book: they are archived (kept, not shown in reports) and the QuickBooks history replaces them. Only the company owner can do this.';
  }

  @override
  String get impHistRun => 'Import full history';

  @override
  String get impHistReading => 'Reading QuickBooks…';

  @override
  String get impHistAccounts => 'Setting up accounts…';

  @override
  String get impHistOpening => 'Opening balances…';

  @override
  String impHistMonth(String month, int n, int total) {
    return '$month ($n of $total)…';
  }

  @override
  String get impHistFx => 'Euro, dollar and other currency accounts…';

  @override
  String impHistFxGap(String name, int count, String currency) {
    return '$name: $count entries have no $currency amount (AED is right)';
  }

  @override
  String impHistFxFailed(String message) {
    return 'Currency accounts: $message (AED balances are right)';
  }

  @override
  String get impHistComparing => 'Comparing with QuickBooks…';

  @override
  String get impHistDone => 'Done.';

  @override
  String impHistCounts(int posted, int replayed, int changed, int failed) {
    return '$posted added, $replayed already here, $changed to review, $failed not imported.';
  }

  @override
  String impHistMatch(String date, int count) {
    return '$date: all $count accounts match QuickBooks';
  }

  @override
  String impHistDiffer(String date, int count, int total) {
    return '$date: $count of $total accounts differ from QuickBooks';
  }

  @override
  String impHistDiffLine(String name, String qbo, String askvi) {
    return '$name: QuickBooks $qbo, AskVi $askvi';
  }

  @override
  String impHistProblems(int count) {
    return '$count entries need a look';
  }

  @override
  String get impHistKept =>
      'What was imported so far is kept; press Import again to carry on.';

  @override
  String get impHistNoAnswer => 'QuickBooks did not answer. Try again.';

  @override
  String get salesCannotEdit =>
      'You can view this invoice but your role cannot change it.';

  @override
  String get salesNoLinesToEdit =>
      'This invoice has no lines to change. Delete it and make a new one.';

  @override
  String get salesDueCustom => 'Choose a date';

  @override
  String get salesDueDate => 'Due date';

  @override
  String rptUnbalancedDiff(String amount) {
    return 'Difference: $amount';
  }

  @override
  String get rptUnbalancedHelp =>
      'Every entry posts equal debits and credits, so a difference usually comes from opening balances brought in unevenly or an entry on an account missing from the chart. Open the trial balance to see which accounts carry it, open that account\'s ledger, and correct the entry with a journal.';

  @override
  String get vatBox => 'Box';

  @override
  String vatBoxStandardIn(String emirate) {
    return 'Standard rated supplies, $emirate';
  }

  @override
  String get vatBoxStandardNoEmirate =>
      'Standard rated supplies, emirate not set';

  @override
  String get vatBoxTotalOutputs => 'Total outputs';

  @override
  String get vatBoxExpenses => 'Standard rated expenses';

  @override
  String get vatBoxTotalInputs => 'Total inputs';

  @override
  String get vatReturnTitle => 'VAT 201 return';

  @override
  String vatUnassignedNote(int count) {
    return '$count invoices have no place of supply, so they sit in the “emirate not set” row. The FTA return needs each sale in an emirate: set the place of supply on those invoices before you file.';
  }

  @override
  String vatWorkingPaper(int count) {
    return 'Built from $count posted documents. Credit notes appear as adjustments. Boxes for reverse charge, imports and tourist refunds are not tracked, so enter those on the FTA portal. This is a working paper, not a filed return.';
  }

  @override
  String get vatReturnsOnRecord => 'VAT returns on record';

  @override
  String get vatMarkFiled => 'Mark as filed';

  @override
  String vatMarkFiledTitle(String period) {
    return 'Mark $period as filed?';
  }

  @override
  String get vatMarkFiledBody =>
      'Record that this return was filed with the Federal Tax Authority outside AskVi.';

  @override
  String get vatMarkedFiled => 'Recorded as filed outside AskVi.';

  @override
  String salesFxBalance(String foreign, String aed) {
    return 'Still owed: $foreign ($aed in the books)';
  }

  @override
  String salesFxRate(String currency) {
    return 'Rate (1 $currency in AED)';
  }

  @override
  String get salesFxAedReceived => 'AED received by the bank';

  @override
  String get salesFxEnterBoth =>
      'Enter the amount in the invoice currency and the AED received.';

  @override
  String salesFxGain(String amount) {
    return 'Exchange gain $amount';
  }

  @override
  String salesFxLoss(String amount) {
    return 'Exchange loss $amount';
  }

  @override
  String get salesFxMarksPaid => 'Invoice will be marked Paid.';

  @override
  String salesFxStaysOpen(String currency) {
    return 'Invoice stays awaiting payment until the balance in $currency is cleared.';
  }

  @override
  String salesFxKeptInAccount(String currency) {
    return 'This account is kept in $currency: the amount received in $currency is recorded on it too.';
  }

  @override
  String salesFxCreditRate(String currency) {
    return 'Credited in $currency at the invoice\'s own rate, so it clears the same AED the invoice was booked at.';
  }

  @override
  String get cancelPlanTitle => 'Cancel your paid plan?';

  @override
  String get cancelPlanBody =>
      'The plan stays on until the end of the period you paid for, then stops. No more card payments are taken. Nothing is bought or charged now.';

  @override
  String get cancelPlanAction => 'Cancel paid plan';

  @override
  String get cancelPlanDone => 'Plan cancelled. It will not renew.';

  @override
  String get spendWholeQuantity =>
      'Use whole quantities on a bill or expense (no 1.5). Put the price for the whole amount instead.';

  @override
  String get spendFileTooLarge => 'The file is larger than 8 MB.';

  @override
  String get spendFiles => 'Files';

  @override
  String get spendNoFiles => 'No files kept with this one';

  @override
  String get spendAddFile => 'Add a file';

  @override
  String spendRateKept(String rate) {
    return 'VAT at $rate%, as saved on this one.';
  }

  @override
  String get spendPostedTitle => 'Already in the books';

  @override
  String get spendPostedBody =>
      'Only a draft can be changed. To correct this one, reverse its journal in Journals, then record it again.';

  @override
  String get spendArchived => 'This one is archived. Restore it to change it.';

  @override
  String get spendRestore => 'Restore';

  @override
  String get periodOpenTitle => 'Open the books?';

  @override
  String get periodOpenBody =>
      'No accounting period is open for this company yet. Opening the books sets up its accounts and an open period, as opening Books on the website does. Nothing is posted.';

  @override
  String get periodOpenAction => 'Open the books';

  @override
  String get periodOpened => 'The books are open.';

  @override
  String get periodTitle => 'Accounting period';

  @override
  String get periodOpenLabel => 'Open period';

  @override
  String get periodNone => 'No period is open';

  @override
  String get periodOpenBadge => 'Open';

  @override
  String estEditTitle(String number) {
    return 'Change $number';
  }

  @override
  String get estExpiryRule =>
      'The valid-until date cannot be before the estimate date.';

  @override
  String get estDiscountTooBig =>
      'The discount is not valid, or it is more than the estimate total.';

  @override
  String get estValidUntil => 'Valid until';

  @override
  String get estPaymentTerms => 'Payment terms';

  @override
  String get docSearch => 'Search file names';

  @override
  String docNoMatch(String query) {
    return 'No file name has “$query”';
  }

  @override
  String docShowing(int shown, int total) {
    return '$shown of $total';
  }

  @override
  String get docShowMore => 'Show more';

  @override
  String docSeeAll(num total) {
    return 'See all $total';
  }

  @override
  String get bsetImportTitle => 'Import';

  @override
  String get bsetImportData => 'Import data';

  @override
  String get bsetImportBody =>
      'Bring in history from QuickBooks or a spreadsheet';

  @override
  String get bsetLogoSaved => 'Logo saved. All invoices now show it.';

  @override
  String get bsetLogoRemoved =>
      'Logo removed. Invoices now show your company name.';

  @override
  String get bsetLogoGallery => 'Choose a photo';

  @override
  String get bsetLogoFile => 'Choose a file';

  @override
  String get bsetLogoType => 'Use a PNG or JPG image.';

  @override
  String get bsetLogoTooBig => 'Keep the logo under 280 KB.';

  @override
  String get bsetLogoReplace => 'Replace';

  @override
  String get bsetLogoRule =>
      'PNG or JPG, up to 280 KB. Shown on all your invoices, old and new. With no logo, invoices show your company name.';

  @override
  String get helpSearchHint => 'Search help, for example \"add an employee\"';

  @override
  String get helpTopics => 'Topics';

  @override
  String get helpPopular => 'Popular articles';

  @override
  String get helpResults => 'Results';

  @override
  String get helpNoResults => 'Nothing found';

  @override
  String get helpNoResultsBody =>
      'Try other words, or ask Vi. Vi answers in your own books.';

  @override
  String get helpOfflineShowing =>
      'No connection. Showing what was loaded before.';

  @override
  String helpArticleCount(int count) {
    return '$count articles';
  }

  @override
  String get helpStepsTitle => 'Steps';

  @override
  String get helpTipsTitle => 'Tips';

  @override
  String get helpRelatedTitle => 'Related articles';

  @override
  String get helpOpenScreen => 'Open this screen';

  @override
  String get helpAskViAbout => 'Ask Vi about this';

  @override
  String get helpStillStuck => 'Still stuck? Open a support ticket';

  @override
  String get helpArticleMissing => 'This article is not available';

  @override
  String get helpArticleMissingBody =>
      'It may have been renamed. Go back and search again.';

  @override
  String get rcptTitle => 'Sales receipts';

  @override
  String get rcptNew => 'New sales receipt';

  @override
  String get rcptSearchHint => 'Search by customer or number';

  @override
  String get rcptEmpty => 'No sales receipts yet';

  @override
  String get rcptEmptyBody =>
      'Use a sales receipt when the customer pays at the time of sale.';

  @override
  String get rcptNoMatch => 'No receipt matches your search';

  @override
  String get rcptTotalSum => 'Total of the receipts shown';

  @override
  String get rcptViewTitle => 'Sales receipt';

  @override
  String get rcptMethod => 'Payment method';

  @override
  String get rcptMethodCash => 'Cash';

  @override
  String get rcptMethodCard => 'Card';

  @override
  String get rcptMethodBank => 'Bank transfer';

  @override
  String get rcptMethodCheque => 'Cheque';

  @override
  String get rcptSave => 'Save receipt';

  @override
  String get rcptSaveSend => 'Save and send receipt';

  @override
  String get rcptSaved => 'Receipt saved';

  @override
  String get rcptNoAccount =>
      'Choose the bank or cash account the money went into.';

  @override
  String get rcptNoAccounts =>
      'No bank or cash account found. Add one on the website first.';

  @override
  String get rcptCannotPost =>
      'You can read receipts, but your role cannot create them.';

  @override
  String rcptPaidOn(String method) {
    return 'Paid by $method';
  }

  @override
  String get rcptPreview => 'Preview';

  @override
  String get rcptShare => 'Share';

  @override
  String get rcptLineTotal => 'Total';

  @override
  String get lightSalesReceipts => 'Sales receipts';

  @override
  String get lightSubscription => 'Subscription';

  @override
  String get lightSubscriptionSub => 'Your plan, usage and renewal date';

  @override
  String lightRenewsOn(String date) {
    return 'Renews on $date';
  }

  @override
  String lightEndsOn(String date) {
    return 'Ends on $date';
  }

  @override
  String lightFreeMonthNote(String date) {
    return 'AskVi Business is included until $date. After that the company moves to the Free plan.';
  }

  @override
  String get lightFullReports => 'Full reports on the website';

  @override
  String get lightFullReportsSub =>
      'Balance sheet, cash flow, comparisons and downloads';

  @override
  String get lightSave => 'Save';

  @override
  String get lightSaveSend => 'Save & send';

  @override
  String get lightSaveSendEstimate => 'Save and send';

  @override
  String get lightPreview => 'Preview';

  @override
  String get lightDownload => 'Download';

  @override
  String get lightShare => 'Share';

  @override
  String get lightNoPdfViewer =>
      'No app on this phone can open PDFs. Use Download or Share instead.';

  @override
  String get lightSavedNotIssued =>
      'Saved, but it could not be issued yet, so it was not sent.';

  @override
  String get lightRolesOnWeb =>
      'Detailed permissions can be set on the website.';

  @override
  String get lightSettingsProfile => 'Your profile';

  @override
  String get invProduct => 'Product or service';

  @override
  String get invProductHint => 'Choose a saved item, or type below';

  @override
  String get invProductSearch => 'Search products and services';

  @override
  String get invProductNone => 'No saved product matches.';

  @override
  String get invProductAdd => 'Add a new product';

  @override
  String get invProductClear => 'Remove the link to the saved item';

  @override
  String get invCustomerPick => 'Choose a saved customer';

  @override
  String get invCustomerSearch => 'Search customers';

  @override
  String get invCustomerNone => 'No saved customer matches.';

  @override
  String get invBillTo => 'Bill to details';

  @override
  String get invBillToNote =>
      'Saved on the customer, so the next invoice has them too.';

  @override
  String get invEmail => 'Email';

  @override
  String get invPhone => 'Phone';

  @override
  String get invTrn => 'TRN (15 digits)';

  @override
  String get invAddress => 'Address';

  @override
  String get invReference => 'PO / reference';

  @override
  String get invTrnBad => 'A TRN has 15 digits.';

  @override
  String get invEmailBad => 'Check the email address.';

  @override
  String get invDetails => 'Extra details';

  @override
  String get invLineDetails => 'Line details';

  @override
  String invFilled(int count) {
    return '$count filled';
  }

  @override
  String invPackHint(String pack) {
    return 'This looks like a $pack business. Turn on its invoice fields on the website (Books settings).';
  }

  @override
  String get invFieldNone => 'None';

  @override
  String get invFieldDate => 'Choose a date';

  @override
  String invFieldBad(String field) {
    return 'Check $field.';
  }

  @override
  String get legalTitle => 'Legal & agreements';

  @override
  String get legalAgreeTitle => 'Please review and agree';

  @override
  String get legalAgreeLede =>
      'Tick each box to continue. You can read every document first.';

  @override
  String get legalSupport => 'Help and support';

  @override
  String get legalSecurity => 'Security';

  @override
  String get legalDpa => 'Data processing agreement';

  @override
  String get legalServiceTerms => 'Professional services terms';

  @override
  String get legalHistory => 'What you accepted';

  @override
  String get legalNoHistory => 'Nothing recorded yet.';

  @override
  String get aiConsentTitle => 'Share data with AI providers?';

  @override
  String get aiConsentBody =>
      'To answer in Vi, turn speech into text and read documents, AskVi sends what you type, say or attach, with the company records needed, to Anthropic and OpenAI. They may process it outside your country.';

  @override
  String get aiAllow => 'Allow';

  @override
  String get aiNotAllowed =>
      'Not sent. Vi, voice and document reading need your permission to share data with the AI providers.';

  @override
  String get aiSharing => 'AI data sharing';

  @override
  String get dictTitle => 'Dictate';

  @override
  String get dictByPhone =>
      'Voice typing by your phone, which may send audio to Apple or Google.';

  @override
  String get dictListening =>
      'Start speaking. Your words appear here as you talk.';

  @override
  String get dictLiveOff =>
      'Live words aren’t available right now. Keep talking — your words appear when you tap Done.';

  @override
  String get dictAllow => 'Allow the microphone to begin…';

  @override
  String get dictHint =>
      'Pauses are fine. When you tap Done, punctuation and numbers are tidied up for you to check.';

  @override
  String dictSecondsLeft(int seconds) {
    return '$seconds seconds left — dictation stops at 5:00';
  }

  @override
  String get dictDone => 'Done';

  @override
  String get dictCancel => 'Cancel';

  @override
  String get dictPolishing => 'Adding punctuation, numbers and spelling';

  @override
  String get dictFinishing => 'Finishing your words…';

  @override
  String dictWaiting(int count) {
    return 'Waiting for a free slot — $count ahead of you';
  }

  @override
  String get dictServerNote =>
      'Processed on AskVi’s own servers. The recording is deleted as soon as it is transcribed.';

  @override
  String get dictUseWords => 'Use words so far';

  @override
  String get dictCheckEdit => 'Check and edit your words';

  @override
  String get dictDoubleCheck => 'Double-check these before you send';

  @override
  String get dictNothingSent => 'Nothing goes to Vi until you tap Send.';

  @override
  String get dictDiscard => 'Discard';

  @override
  String get dictRecordMore => 'Record more';

  @override
  String get dictAdd => 'Add to message';

  @override
  String get dictTryAgain => 'Try again';

  @override
  String get dictClose => 'Close';

  @override
  String get dictTooShort =>
      'That was too short. Hold on a little longer and speak.';

  @override
  String get dictNoMic =>
      'Microphone access is off. Allow it in your device settings, or type instead.';

  @override
  String get dictUnavailable =>
      'Dictation isn’t available right now. You can type instead.';

  @override
  String get dictNoSpeech =>
      'I didn’t hear any speech. Check your microphone and try again.';

  @override
  String get dictFailed =>
      'I couldn’t make out that recording. Try again, or type it.';

  @override
  String get dictLangAuto => 'Auto';

  @override
  String get dictLangEn => 'English';

  @override
  String get dictLangAr => 'العربية';

  @override
  String get dictOpen => 'Dictate';

  @override
  String dictRecordingNoLive(String language) {
    return 'Recording. Live words aren’t available for $language; your text appears when you tap Stop.';
  }

  @override
  String get dictKeepTalking => 'Keep talking. Pauses are fine.';

  @override
  String get dictStop => 'Stop';

  @override
  String get dictAdded => 'Added by voice. You can edit it before you send.';

  @override
  String get dictUsedLive =>
      'Used your live words so none are lost. Please check the wording.';

  @override
  String dictCheckBeforeSend(String items) {
    return 'Check before you send: $items';
  }

  @override
  String get setupProtectTitle => 'Stay protected';

  @override
  String get setupProtectBody =>
      'Turn on what you want. You can change it later in Settings.';

  @override
  String get protectNotifyTitle => 'Notifications';

  @override
  String get protectNotifySub => 'Licence, VAT and salary reminders';

  @override
  String get protectLockTitle => 'Face or fingerprint lock';

  @override
  String get protectLockSub => 'Open AskVi with your face or fingerprint';

  @override
  String get handSetupProtect => 'two quick things';

  @override
  String get problemInvoices => 'Invoices piling up?';

  @override
  String get problemReceipts => 'Receipts lost?';

  @override
  String get problemPayroll => 'Payroll file?';

  @override
  String get problemLicence => 'Licence expiring?';

  @override
  String get problemTax => 'VAT and CT due?';

  @override
  String get doneInvoice => 'Invoice created';

  @override
  String get doneExpense => 'Expense captured';

  @override
  String get donePayroll => 'Payroll file ready';

  @override
  String get doneReminder => 'Expiry reminder set';

  @override
  String get doneVat => 'VAT filing ready';

  @override
  String get doneCt => 'Corporate tax ready';

  @override
  String get codeVerified => 'Verified';

  @override
  String get handMorning => 'good morning';

  @override
  String get handAfternoon => 'good afternoon';

  @override
  String get handEvening => 'good evening';

  @override
  String get welcomeTitleTeam => 'Your AI team handles the rest.';

  @override
  String get welcomeTeam => 'Compliance, accounting and payroll';

  @override
  String get newToAskVi => 'New to AskVi?';

  @override
  String get handNeverMiss => 'Never miss a date';

  @override
  String get greetMorning => 'Good morning,';

  @override
  String get greetAfternoon => 'Good afternoon,';

  @override
  String get greetEvening => 'Good evening,';

  @override
  String get greetMorningAlone => 'Good morning.';

  @override
  String get greetAfternoonAlone => 'Good afternoon.';

  @override
  String get greetEveningAlone => 'Good evening.';

  @override
  String homeNeeds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things need your attention.',
      one: '1 thing needs your attention.',
    );
    return '$_temp0';
  }

  @override
  String get homeQuiet => 'Nothing needs you today.';

  @override
  String get reviewLabel => 'Review';

  @override
  String get quickInvoice => 'Invoice';

  @override
  String get quickExpense => 'Expense';

  @override
  String get quickScan => 'Scan';

  @override
  String payrollToApprove(String month) {
    return '$month payroll';
  }

  @override
  String payrollReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count employees · ready to approve',
      one: '1 employee · ready to approve',
    );
    return '$_temp0';
  }

  @override
  String overdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String get totalToPay => 'Total to pay';

  @override
  String get nothingPaidYet => 'Nothing is paid until you approve.';

  @override
  String get nextDate => 'Next date to watch';

  @override
  String get seeDates => 'See all dates';

  @override
  String get scanHint =>
      'Take a photo of the receipt and Vi fills in the form.';

  @override
  String get checkReading => 'AI Akash read your receipt. Please check it.';

  @override
  String dueWithin(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $days days',
      one: 'Due in 1 day',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String get viStepWorking => 'Working';

  @override
  String get viStepWaiting => 'Waiting';

  @override
  String get viStepDone => 'Done';

  @override
  String get viStepFailed => 'Not done';

  @override
  String get viWriting => 'Writing your answer';

  @override
  String viStepsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps done',
      one: '1 step done',
    );
    return '$_temp0';
  }

  @override
  String get navMenu => 'Menu';

  @override
  String get menuCompany => 'Company settings';

  @override
  String get menuHelp => 'Help and support';

  @override
  String get menuYouSub => 'Profile, security, language, sign out';

  @override
  String get menuBooksSub => 'Invoices, expenses, bills, customers';

  @override
  String get menuPayrollSub => 'Employees, payslips, WPS, gratuity';

  @override
  String get menuComplianceSub => 'Licences, visas, reminders, requests';

  @override
  String get menuReportsSub => 'Profit and loss, balance sheet, ledger';

  @override
  String get menuDocumentsSub => 'Company files, uploads, shared files';

  @override
  String get menuCompanySub => 'Details, people, team, plan';

  @override
  String get menuHelpSub => 'Advisor, tickets, guides, legal';

  @override
  String get addToBooks => 'Add to Books';

  @override
  String get addToPayroll => 'Add to Payroll';

  @override
  String get addToCompliance => 'Add to Compliance';

  @override
  String get groupSales => 'Sales';

  @override
  String get groupPurchases => 'Purchases';

  @override
  String get groupContacts => 'Contacts and products';

  @override
  String get groupPay => 'Pay';

  @override
  String get actInvoice => 'Create invoice';

  @override
  String get actEstimate => 'Create estimate';

  @override
  String get actReceipt => 'Create sales receipt';

  @override
  String get actReceivePayment => 'Receive payment';

  @override
  String get actExpense => 'Record expense';

  @override
  String get actBill => 'Create bill';

  @override
  String get actPaySupplier => 'Record supplier payment';

  @override
  String get actPayslip => 'Generate payslip';

  @override
  String get actSalaryPayment => 'Record salary payment';

  @override
  String get actGratuity => 'Calculate gratuity';

  @override
  String get actLicence => 'Update trade licence';

  @override
  String get actVisa => 'Add visa or ID';

  @override
  String get booksMore => 'Bank, VAT, payments and more';

  @override
  String get recentInvoices => 'Recent invoices';

  @override
  String get previousPayrolls => 'Previous payrolls';

  @override
  String netPayFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Net pay for $count employees',
      one: 'Net pay for 1 employee',
    );
    return '$_temp0';
  }

  @override
  String get saveDraft => 'Save draft';

  @override
  String get draftSaved => 'Draft saved. It is not in your books yet.';

  @override
  String get totalWithVat => 'Total including VAT';

  @override
  String get productsAndServices => 'Products and services';

  @override
  String get addIfNeeded => 'Add if needed';

  @override
  String get notesShort => 'Notes';

  @override
  String get scanReceiptTab => 'Scan receipt';

  @override
  String get enterManually => 'Enter manually';

  @override
  String get viReadReceipt => 'Vi read this receipt';

  @override
  String get replaceLabel => 'Replace';

  @override
  String includesVat(String amount) {
    return 'Includes $amount VAT';
  }

  @override
  String get splitLines => 'Split into lines';

  @override
  String get saveExpense => 'Save expense';

  @override
  String get saveBill => 'Save bill';

  @override
  String get listAll => 'All';

  @override
  String get listNoMatch => 'Nothing found';

  @override
  String get listShowAll => 'Show all';

  @override
  String get listOwesYou => 'Owes you';

  @override
  String listCapped(int count) {
    return 'These are the latest $count. Older ones are on the website.';
  }

  @override
  String get listMoneyIn => 'Money in';

  @override
  String get listMoneyOut => 'Money out';

  @override
  String get saleAnother => 'Add another product or service';

  @override
  String saleItemsCount(int count) {
    return 'Products and services ($count)';
  }

  @override
  String get saleOneTime => 'One-time item';

  @override
  String get saleOneTimeBody => 'Only on this document, not saved to your list';

  @override
  String saleUse(String text) {
    return 'Use \"$text\"';
  }

  @override
  String get saleCustomer => 'Customer';

  @override
  String get saleNewCustomer => 'Add new customer';

  @override
  String get saleNewProduct => 'Add new product or service';

  @override
  String get saleTypeName => 'Search or type a name';

  @override
  String get saleInvoiceDetails => 'Invoice details';

  @override
  String get saleEstimateDetails => 'Estimate details';

  @override
  String get saleReceiptDetails => 'Receipt details';

  @override
  String saleDue(String date) {
    return 'Due $date';
  }

  @override
  String saleValid(String date) {
    return 'Valid until $date';
  }

  @override
  String saleReceived(String date) {
    return 'Received $date';
  }

  @override
  String saleDated(String date) {
    return 'Dated $date';
  }

  @override
  String saleInto(String account) {
    return 'Paid into $account';
  }

  @override
  String get saleNeedCustomer => 'Add a customer first.';

  @override
  String get saleNeedItem => 'Add a product or service first.';

  @override
  String get saleItemNeeds => 'Enter a description, a quantity and a price.';

  @override
  String get saleAdd => 'Add';

  @override
  String get spendFor => 'What was it for?';

  @override
  String get spendItem => 'Item';

  @override
  String get spendAddItem => 'Add item';

  @override
  String get spendAnother => 'Add another item';

  @override
  String spendItemsCount(int count) {
    return 'Items ($count)';
  }

  @override
  String get spendNewSupplier => 'Add new supplier';

  @override
  String get spendNeedSupplier => 'Add a supplier first.';

  @override
  String get spendNeedItem => 'Add an item first.';

  @override
  String get spendBillDetails => 'Bill details';

  @override
  String get spendExpenseDetails => 'Expense details';

  @override
  String get spendAddNumber => 'Add their invoice or receipt number';

  @override
  String spendNumber(String number) {
    return 'No. $number';
  }

  @override
  String spendFrom(String account) {
    return 'Paid from $account';
  }

  @override
  String get spendVatIn => '5% VAT included';

  @override
  String get spendVatAdded => '5% VAT added';

  @override
  String get updateNow => 'Update AskVi';

  @override
  String get updateReadyTitle => 'A new version is ready';

  @override
  String get updateReadyBody =>
      'Update AskVi to get the newest features and fixes. It only takes a moment.';

  @override
  String get updateLater => 'Later';

  @override
  String get myProviders => 'My providers';

  @override
  String get myProvidersSub => 'Opens on the website';

  @override
  String get provTitle => 'My providers';

  @override
  String get provTitleOne => 'Provider';

  @override
  String get provAdd => 'Add provider';

  @override
  String get provEdit => 'Change provider';

  @override
  String get provSave => 'Save provider';

  @override
  String get provRenewals => 'Licence and visa renewals';

  @override
  String get provAccounting => 'Accounting';

  @override
  String get provVat => 'VAT';

  @override
  String get provCorporateTax => 'Corporate tax';

  @override
  String get provAudit => 'Audit';

  @override
  String get provCompany => 'Company name';

  @override
  String get provMobile => 'Mobile number';

  @override
  String get provDoes => 'What do they do for you?';

  @override
  String get provFormHelp =>
      'The company you already use. Vi emails them for quotes, only when you ask.';

  @override
  String get provNeedName => 'Enter the provider\'s company name.';

  @override
  String get provNeedEmail => 'Enter a valid email address.';

  @override
  String get provNeedArea => 'Choose what this provider does for you.';

  @override
  String get provFirstTitle => 'Add your provider first';

  @override
  String get provFirstBody =>
      'Your request goes to the company that renews your licence and visas. Add them once with their name, email and mobile number. Vi then asks them for a quote.';

  @override
  String get provEmptyTitle => 'Who renews your licence and visas?';

  @override
  String get provEmptyBody =>
      'Add your provider once. Vi asks them for a quote and the documents they need, and you see the answer here.';

  @override
  String get provAskTitle => 'Ask for a quote';

  @override
  String get provAsk => 'Send to provider';

  @override
  String get provAskWhat => 'What do you need?';

  @override
  String provAskBody(String name) {
    return 'Vi emails $name for a price and the documents they need.';
  }

  @override
  String get provAskShares =>
      'The email shows your company name, licence number, authority, the date, and your name and email. No documents. You decide on the quote.';

  @override
  String get provVisa => 'Visa renewal';

  @override
  String get provCard => 'Establishment card renewal';

  @override
  String get provOwnerOnly => 'Only an owner of the company can do this.';

  @override
  String get provQuotes => 'Quotes from your provider';

  @override
  String get provReady => 'Quote to check';

  @override
  String get provAccepted => 'Accepted';

  @override
  String get provDeclined => 'Declined';

  @override
  String get provNoAnswer => 'No answer';

  @override
  String get provExpired => 'Quote out of date';

  @override
  String get provFailed => 'Email failed';

  @override
  String get provClosed => 'Closed';

  @override
  String get provWaiting => 'Waiting for quote';

  @override
  String get provAccept => 'Accept quote';

  @override
  String get provDecline => 'Decline';

  @override
  String get provStop => 'Stop this request';

  @override
  String get provValid => 'Valid until';

  @override
  String get provDocuments => 'Documents they need';

  @override
  String get provNote => 'Their note';

  @override
  String get provCallThem =>
      'Please call them. You still get the quote here if they answer.';

  @override
  String get tplGroupAll => 'All';

  @override
  String get tplGroupBoxes => 'Boxes and lines';

  @override
  String get tplGroupStatement => 'Statement';

  @override
  String get tplGroupSimple => 'Simple';

  @override
  String get tplGroupColour => 'Colour';

  @override
  String get tplGroupTrade => 'By business';

  @override
  String get tplBoxed => 'Boxed';

  @override
  String get tplGrid => 'Full grid';

  @override
  String get tplProject => 'Project';

  @override
  String get tplStatement => 'Summary';

  @override
  String get tplCorporate => 'Corporate';

  @override
  String get tplLines => 'Clean lines';

  @override
  String get tplMinimal => 'Minimal';

  @override
  String get tplLetter => 'Letterhead';

  @override
  String get tplCompact => 'Compact';

  @override
  String get tplClassic => 'Classic';

  @override
  String get tplEditorial => 'Editorial';

  @override
  String get tplSidebar => 'Side panel';

  @override
  String get tplBold => 'Bold';

  @override
  String get tplModern => 'Modern';

  @override
  String get tplLuxe => 'Luxe';

  @override
  String get tplServices => 'Services';

  @override
  String get tplRetail => 'Shop';

  @override
  String get tplFreight => 'Trade and freight';

  @override
  String tplSamplePage(String name) {
    return '$name on an A4 page, with sample details';
  }

  @override
  String get tplOpenPage => 'Open the sample page';

  @override
  String get invTitleLabel => 'Document title';

  @override
  String get invTitleTax => 'Tax invoice';

  @override
  String get invTitlePlain => 'Invoice';

  @override
  String get invTitleNoTrn =>
      'A tax invoice needs your TRN, and your company has none saved. Add it on your company page at askvi.ae, or choose Invoice. You can still save it as it is.';

  @override
  String firmClosedTitle(String firm) {
    return '$firm looks after this for you';
  }

  @override
  String firmClosedBody(String company) {
    return 'This part is not open for $company. Contact your firm if you need it.';
  }

  @override
  String get firmContact => 'Contact your firm';

  @override
  String get firmRequest => 'Send a request';
}
