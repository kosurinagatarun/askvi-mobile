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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get navCompany;

  /// No description provided for @navVi.
  ///
  /// In en, this message translates to:
  /// **'Ask Vi'**
  String get navVi;

  /// No description provided for @navBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get navBooks;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'{title} is next on the build list'**
  String comingSoon(String title);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'You run your business.'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Licences, VAT, payroll and books for your UAE business, with Vi to answer anything.'**
  String get welcomeBody;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @checkEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkEmail;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}.'**
  String codeSentTo(String email);

  /// No description provided for @emailYouCode.
  ///
  /// In en, this message translates to:
  /// **'We will email you a code. No password needed.'**
  String get emailYouCode;

  /// No description provided for @workEmail.
  ///
  /// In en, this message translates to:
  /// **'Work email'**
  String get workEmail;

  /// No description provided for @sixDigitCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get sixDigitCode;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @errEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your work email'**
  String get errEmail;

  /// No description provided for @errCodeFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get errCodeFormat;

  /// No description provided for @errTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a minute and ask for a new code.'**
  String get errTooMany;

  /// No description provided for @errSend.
  ///
  /// In en, this message translates to:
  /// **'We could not send the code. Check your connection and try again.'**
  String get errSend;

  /// No description provided for @errWrongCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not right or has expired. Ask for a new one.'**
  String get errWrongCode;

  /// No description provided for @errVerify.
  ///
  /// In en, this message translates to:
  /// **'We could not verify the code. Try again.'**
  String get errVerify;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Check and try again.'**
  String get errGeneric;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you need today?'**
  String get homeTitle;

  /// No description provided for @askViHint.
  ///
  /// In en, this message translates to:
  /// **'Ask Vi about your company'**
  String get askViHint;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get needsAttention;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @talkToAdvisor.
  ///
  /// In en, this message translates to:
  /// **'Connect with a specialist'**
  String get talkToAdvisor;

  /// No description provided for @searchOrAsk.
  ///
  /// In en, this message translates to:
  /// **'Search or ask Vi'**
  String get searchOrAsk;

  /// No description provided for @chooseCompany.
  ///
  /// In en, this message translates to:
  /// **'Choose a company'**
  String get chooseCompany;

  /// No description provided for @yourCompanies.
  ///
  /// In en, this message translates to:
  /// **'Your companies'**
  String get yourCompanies;

  /// No description provided for @licenceExpires.
  ///
  /// In en, this message translates to:
  /// **'Trade licence expiry'**
  String get licenceExpires;

  /// No description provided for @nothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due soon'**
  String get nothingDue;

  /// No description provided for @nothingDueBody.
  ///
  /// In en, this message translates to:
  /// **'No licence expires in the next 90 days.'**
  String get nothingDueBody;

  /// No description provided for @noCompanyTitle.
  ///
  /// In en, this message translates to:
  /// **'No company yet'**
  String get noCompanyTitle;

  /// No description provided for @noCompanyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your company to see its licence and dates.'**
  String get noCompanyBody;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get offlineBody;

  /// No description provided for @goneTitle.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get goneTitle;

  /// No description provided for @goneBody.
  ///
  /// In en, this message translates to:
  /// **'This is not here. It may belong to another company, or it was deleted.'**
  String get goneBody;

  /// No description provided for @serverTitle.
  ///
  /// In en, this message translates to:
  /// **'AskVi is not answering'**
  String get serverTitle;

  /// No description provided for @serverBody.
  ///
  /// In en, this message translates to:
  /// **'Try again in a minute. Your data is safe.'**
  String get serverBody;

  /// No description provided for @busyTitle.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment'**
  String get busyTitle;

  /// No description provided for @forbiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'This could not be opened'**
  String get forbiddenTitle;

  /// No description provided for @forbiddenBody.
  ///
  /// In en, this message translates to:
  /// **'Your account cannot open this.'**
  String get forbiddenBody;

  /// No description provided for @signedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get signedOutTitle;

  /// No description provided for @signedOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended.'**
  String get signedOutBody;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get fieldName;

  /// No description provided for @fieldPlace.
  ///
  /// In en, this message translates to:
  /// **'Jurisdiction'**
  String get fieldPlace;

  /// No description provided for @fieldExpiry.
  ///
  /// In en, this message translates to:
  /// **'Licence expiry'**
  String get fieldExpiry;

  /// No description provided for @fieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get fieldStatus;

  /// No description provided for @notRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get notRecorded;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @navOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navOverview;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navCompliance.
  ///
  /// In en, this message translates to:
  /// **'Compliance'**
  String get navCompliance;

  /// No description provided for @navDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get navDocuments;

  /// No description provided for @navPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get navPeople;

  /// No description provided for @navRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequests;

  /// No description provided for @navInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get navInvoices;

  /// No description provided for @navBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get navBills;

  /// No description provided for @navExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get navExpenses;

  /// No description provided for @navBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get navBank;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navVat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get navVat;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @navPayroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get navPayroll;

  /// No description provided for @navGratuity.
  ///
  /// In en, this message translates to:
  /// **'Gratuity'**
  String get navGratuity;

  /// No description provided for @navSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get navSupport;

  /// No description provided for @navHelp.
  ///
  /// In en, this message translates to:
  /// **'Help and specialists'**
  String get navHelp;

  /// No description provided for @navTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get navTeam;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navBilling.
  ///
  /// In en, this message translates to:
  /// **'Plan and billing'**
  String get navBilling;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} days left'**
  String daysLeft(int count);

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @twoStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-step code'**
  String get twoStepTitle;

  /// No description provided for @twoStepBody.
  ///
  /// In en, this message translates to:
  /// **'Open your authenticator app and enter the 6-digit code for AskVi.'**
  String get twoStepBody;

  /// No description provided for @errTwoStep.
  ///
  /// In en, this message translates to:
  /// **'That code is not right. Check your authenticator and try the newest one.'**
  String get errTwoStep;

  /// No description provided for @errGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in did not finish. Try again, or use your email.'**
  String get errGoogle;

  /// No description provided for @errApple.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in did not finish. Try again, or use your email.'**
  String get errApple;

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'AskVi is locked'**
  String get lockedTitle;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock AskVi'**
  String get unlockReason;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockBody.
  ///
  /// In en, this message translates to:
  /// **'Ask for your fingerprint, face or passcode when you open AskVi.'**
  String get appLockBody;

  /// No description provided for @appLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set a screen lock on this device to use this.'**
  String get appLockUnavailable;

  /// No description provided for @addCompany.
  ///
  /// In en, this message translates to:
  /// **'Add a company'**
  String get addCompany;

  /// No description provided for @addCompanyBody.
  ///
  /// In en, this message translates to:
  /// **'Start from your trade licence, or type the details yourself. Nothing is added until you confirm.'**
  String get addCompanyBody;

  /// No description provided for @scanCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the licence'**
  String get scanCamera;

  /// No description provided for @scanCameraBody.
  ///
  /// In en, this message translates to:
  /// **'Flat, well lit, whole page'**
  String get scanCameraBody;

  /// No description provided for @scanFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get scanFile;

  /// No description provided for @scanFileBody.
  ///
  /// In en, this message translates to:
  /// **'PDF or picture, up to 9 MB'**
  String get scanFileBody;

  /// No description provided for @typeItIn.
  ///
  /// In en, this message translates to:
  /// **'Type it in'**
  String get typeItIn;

  /// No description provided for @typeItInBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the details yourself.'**
  String get typeItInBody;

  /// No description provided for @scanPrivacy.
  ///
  /// In en, this message translates to:
  /// **'To read a licence, the file is sent to our AI provider. The file is kept with your company documents.'**
  String get scanPrivacy;

  /// No description provided for @scanReading.
  ///
  /// In en, this message translates to:
  /// **'Reading your licence. This can take up to a minute.'**
  String get scanReading;

  /// No description provided for @scanUnreadable.
  ///
  /// In en, this message translates to:
  /// **'We could not read this file clearly. Try a sharper photo or the PDF, or type it in.'**
  String get scanUnreadable;

  /// No description provided for @scanNotLicence.
  ///
  /// In en, this message translates to:
  /// **'This does not look like a UAE trade licence. Choose another file, or type it in.'**
  String get scanNotLicence;

  /// No description provided for @scanUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF or a picture (JPEG, PNG, WebP, HEIC).'**
  String get scanUnsupported;

  /// No description provided for @scanTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is larger than 9 MB. Choose a smaller one.'**
  String get scanTooLarge;

  /// No description provided for @scanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reading documents is not available right now. You can type the details in.'**
  String get scanUnavailable;

  /// No description provided for @scanNotStored.
  ///
  /// In en, this message translates to:
  /// **'The file itself could not be saved. Upload it later in Documents.'**
  String get scanNotStored;

  /// No description provided for @checkDetails.
  ///
  /// In en, this message translates to:
  /// **'Check what was read and correct anything wrong.'**
  String get checkDetails;

  /// No description provided for @fieldLegalName.
  ///
  /// In en, this message translates to:
  /// **'Legal name'**
  String get fieldLegalName;

  /// No description provided for @fieldLegalForm.
  ///
  /// In en, this message translates to:
  /// **'Legal form'**
  String get fieldLegalForm;

  /// No description provided for @fieldLicenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Licence number'**
  String get fieldLicenceNumber;

  /// No description provided for @fieldRegistrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Registration number'**
  String get fieldRegistrationNumber;

  /// No description provided for @fieldIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get fieldIssueDate;

  /// No description provided for @activities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activities;

  /// No description provided for @confirmAdd.
  ///
  /// In en, this message translates to:
  /// **'Confirm and add company'**
  String get confirmAdd;

  /// No description provided for @startAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get startAgain;

  /// No description provided for @errCompanyName.
  ///
  /// In en, this message translates to:
  /// **'Enter the company\'s legal name'**
  String get errCompanyName;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @cannotOpen.
  ///
  /// In en, this message translates to:
  /// **'This file could not be opened on this device.'**
  String get cannotOpen;

  /// No description provided for @needsAction.
  ///
  /// In en, this message translates to:
  /// **'Needs action'**
  String get needsAction;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @allClear.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention'**
  String get allClear;

  /// No description provided for @allClearBody.
  ///
  /// In en, this message translates to:
  /// **'Recorded dates will appear here before they are due.'**
  String get allClearBody;

  /// No description provided for @partialData.
  ///
  /// In en, this message translates to:
  /// **'Some companies could not be checked. This list may be incomplete.'**
  String get partialData;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @deadlines.
  ///
  /// In en, this message translates to:
  /// **'Deadlines'**
  String get deadlines;

  /// No description provided for @fieldEstablishmentNumber.
  ///
  /// In en, this message translates to:
  /// **'Establishment card number'**
  String get fieldEstablishmentNumber;

  /// No description provided for @fieldEstablishmentExpiry.
  ///
  /// In en, this message translates to:
  /// **'Establishment card expiry'**
  String get fieldEstablishmentExpiry;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @uploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload a document'**
  String get uploadDocument;

  /// No description provided for @documentType.
  ///
  /// In en, this message translates to:
  /// **'Kind of document'**
  String get documentType;

  /// No description provided for @noDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get noDocuments;

  /// No description provided for @noDocumentsBody.
  ///
  /// In en, this message translates to:
  /// **'Upload your licence and other company papers to keep them here.'**
  String get noDocumentsBody;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this document?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed for everyone with access to this company.'**
  String deleteBody(String name);

  /// No description provided for @uploaded.
  ///
  /// In en, this message translates to:
  /// **'Document uploaded'**
  String get uploaded;

  /// No description provided for @moreOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Only the newest 50 are shown. See the rest on askvi.ae.'**
  String get moreOnWeb;

  /// No description provided for @noPeople.
  ///
  /// In en, this message translates to:
  /// **'No people recorded'**
  String get noPeople;

  /// No description provided for @noPeopleBody.
  ///
  /// In en, this message translates to:
  /// **'Owners, managers and employees appear here. Add them with Add person.'**
  String get noPeopleBody;

  /// No description provided for @newRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get newRequest;

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get noRequests;

  /// No description provided for @noRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'Start a request for professional assistance. Nothing is shared with a provider until you authorise it.'**
  String get noRequestsBody;

  /// No description provided for @requestKind.
  ///
  /// In en, this message translates to:
  /// **'What do you need help with?'**
  String get requestKind;

  /// No description provided for @describeNeed.
  ///
  /// In en, this message translates to:
  /// **'Describe what you need'**
  String get describeNeed;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @youAsked.
  ///
  /// In en, this message translates to:
  /// **'You asked'**
  String get youAsked;

  /// No description provided for @neededFromYou.
  ///
  /// In en, this message translates to:
  /// **'Needed from you'**
  String get neededFromYou;

  /// No description provided for @updates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updates;

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get yourAnswer;

  /// No description provided for @sendAnswer.
  ///
  /// In en, this message translates to:
  /// **'Send answer'**
  String get sendAnswer;

  /// No description provided for @chooseDocument.
  ///
  /// In en, this message translates to:
  /// **'Choose one of your documents'**
  String get chooseDocument;

  /// No description provided for @answered.
  ///
  /// In en, this message translates to:
  /// **'Answer sent'**
  String get answered;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @noNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Updates about your requests and dates appear here.'**
  String get noNotificationsBody;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get unread;

  /// No description provided for @companyDetails.
  ///
  /// In en, this message translates to:
  /// **'Company contact details'**
  String get companyDetails;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @teamContacts.
  ///
  /// In en, this message translates to:
  /// **'Team contacts'**
  String get teamContacts;

  /// No description provided for @whoHasAccess.
  ///
  /// In en, this message translates to:
  /// **'Who has access'**
  String get whoHasAccess;

  /// No description provided for @manageOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Changing someone’s role and staff access are on askvi.ae.'**
  String get manageOnWeb;

  /// No description provided for @ownerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the company owner can see this.'**
  String get ownerOnly;

  /// No description provided for @kindLicence.
  ///
  /// In en, this message translates to:
  /// **'Trade licence expiry'**
  String get kindLicence;

  /// No description provided for @kindEstablishment.
  ///
  /// In en, this message translates to:
  /// **'Establishment card expiry'**
  String get kindEstablishment;

  /// No description provided for @kindPassport.
  ///
  /// In en, this message translates to:
  /// **'Passport expiry'**
  String get kindPassport;

  /// No description provided for @kindVisa.
  ///
  /// In en, this message translates to:
  /// **'Residence visa expiry'**
  String get kindVisa;

  /// No description provided for @kindEid.
  ///
  /// In en, this message translates to:
  /// **'Emirates ID expiry'**
  String get kindEid;

  /// No description provided for @kindCt.
  ///
  /// In en, this message translates to:
  /// **'Corporate tax filing'**
  String get kindCt;

  /// No description provided for @kindVat.
  ///
  /// In en, this message translates to:
  /// **'VAT return'**
  String get kindVat;

  /// No description provided for @kindOther.
  ///
  /// In en, this message translates to:
  /// **'Recorded date'**
  String get kindOther;

  /// No description provided for @docTradeLicence.
  ///
  /// In en, this message translates to:
  /// **'Trade licence'**
  String get docTradeLicence;

  /// No description provided for @docIncorporation.
  ///
  /// In en, this message translates to:
  /// **'Certificate of incorporation'**
  String get docIncorporation;

  /// No description provided for @docMoa.
  ///
  /// In en, this message translates to:
  /// **'Memorandum and articles'**
  String get docMoa;

  /// No description provided for @docResolution.
  ///
  /// In en, this message translates to:
  /// **'Board resolution'**
  String get docResolution;

  /// No description provided for @docPoa.
  ///
  /// In en, this message translates to:
  /// **'Power of attorney'**
  String get docPoa;

  /// No description provided for @docShareCert.
  ///
  /// In en, this message translates to:
  /// **'Share certificate'**
  String get docShareCert;

  /// No description provided for @docEstablishment.
  ///
  /// In en, this message translates to:
  /// **'Establishment card'**
  String get docEstablishment;

  /// No description provided for @docVat.
  ///
  /// In en, this message translates to:
  /// **'VAT certificate'**
  String get docVat;

  /// No description provided for @docCt.
  ///
  /// In en, this message translates to:
  /// **'Corporate tax certificate'**
  String get docCt;

  /// No description provided for @docLease.
  ///
  /// In en, this message translates to:
  /// **'Lease or Ejari'**
  String get docLease;

  /// No description provided for @docPassport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get docPassport;

  /// No description provided for @docEid.
  ///
  /// In en, this message translates to:
  /// **'Emirates ID'**
  String get docEid;

  /// No description provided for @docVisa.
  ///
  /// In en, this message translates to:
  /// **'Residence visa'**
  String get docVisa;

  /// No description provided for @docOther.
  ///
  /// In en, this message translates to:
  /// **'Other document'**
  String get docOther;

  /// No description provided for @reqAmendment.
  ///
  /// In en, this message translates to:
  /// **'Licence amendment'**
  String get reqAmendment;

  /// No description provided for @reqRenewal.
  ///
  /// In en, this message translates to:
  /// **'Licence renewal'**
  String get reqRenewal;

  /// No description provided for @reqShareholder.
  ///
  /// In en, this message translates to:
  /// **'Shareholder change'**
  String get reqShareholder;

  /// No description provided for @reqManager.
  ///
  /// In en, this message translates to:
  /// **'Manager or director change'**
  String get reqManager;

  /// No description provided for @reqActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity addition'**
  String get reqActivity;

  /// No description provided for @reqLiquidation.
  ///
  /// In en, this message translates to:
  /// **'Liquidation'**
  String get reqLiquidation;

  /// No description provided for @reqTax.
  ///
  /// In en, this message translates to:
  /// **'Tax and compliance support'**
  String get reqTax;

  /// No description provided for @reqDocument.
  ///
  /// In en, this message translates to:
  /// **'Document support'**
  String get reqDocument;

  /// No description provided for @reqOther.
  ///
  /// In en, this message translates to:
  /// **'Other professional service'**
  String get reqOther;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get statusSubmitted;

  /// No description provided for @statusAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get statusAssigned;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get statusWaiting;

  /// No description provided for @statusProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusProgress;

  /// No description provided for @statusReview.
  ///
  /// In en, this message translates to:
  /// **'Ready for review'**
  String get statusReview;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @roleShareholder.
  ///
  /// In en, this message translates to:
  /// **'Shareholder'**
  String get roleShareholder;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleDirector.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get roleDirector;

  /// No description provided for @roleEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get roleEmployee;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleUbo.
  ///
  /// In en, this message translates to:
  /// **'Beneficial owner'**
  String get roleUbo;

  /// No description provided for @viNewChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get viNewChat;

  /// No description provided for @viHistory.
  ///
  /// In en, this message translates to:
  /// **'Past chats'**
  String get viHistory;

  /// No description provided for @viNoChats.
  ///
  /// In en, this message translates to:
  /// **'No past chats yet.'**
  String get viNoChats;

  /// No description provided for @viScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask about'**
  String get viScopeTitle;

  /// No description provided for @viAllCompanies.
  ///
  /// In en, this message translates to:
  /// **'All companies'**
  String get viAllCompanies;

  /// No description provided for @viGeneral.
  ///
  /// In en, this message translates to:
  /// **'General question'**
  String get viGeneral;

  /// No description provided for @viCompanyNote.
  ///
  /// In en, this message translates to:
  /// **'Vi reads this company\'s records.'**
  String get viCompanyNote;

  /// No description provided for @viAllNote.
  ///
  /// In en, this message translates to:
  /// **'Dates and records across your companies.'**
  String get viAllNote;

  /// No description provided for @viGeneralNote.
  ///
  /// In en, this message translates to:
  /// **'No company records are used.'**
  String get viGeneralNote;

  /// No description provided for @viGreeting.
  ///
  /// In en, this message translates to:
  /// **'What can I help with?'**
  String get viGreeting;

  /// No description provided for @viThinking.
  ///
  /// In en, this message translates to:
  /// **'Vi is thinking'**
  String get viThinking;

  /// No description provided for @viNotSent.
  ///
  /// In en, this message translates to:
  /// **'Vi did not answer.'**
  String get viNotSent;

  /// No description provided for @viAttachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach a file'**
  String get viAttachFile;

  /// No description provided for @viAttachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get viAttachPhoto;

  /// No description provided for @viRemoveFile.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get viRemoveFile;

  /// No description provided for @viSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get viSend;

  /// No description provided for @viSuggestDue.
  ///
  /// In en, this message translates to:
  /// **'What is due next?'**
  String get viSuggestDue;

  /// No description provided for @viSuggestExpiry.
  ///
  /// In en, this message translates to:
  /// **'When does the licence expire?'**
  String get viSuggestExpiry;

  /// No description provided for @viSuggestDocs.
  ///
  /// In en, this message translates to:
  /// **'Which documents do we have?'**
  String get viSuggestDocs;

  /// No description provided for @viSuggestVisa.
  ///
  /// In en, this message translates to:
  /// **'Which visa expires next?'**
  String get viSuggestVisa;

  /// No description provided for @viSuggestMonth.
  ///
  /// In en, this message translates to:
  /// **'What is due this month?'**
  String get viSuggestMonth;

  /// No description provided for @viSuggestRenew.
  ///
  /// In en, this message translates to:
  /// **'How do I renew a trade licence?'**
  String get viSuggestRenew;

  /// No description provided for @viSuggestVat.
  ///
  /// In en, this message translates to:
  /// **'When must a company register for VAT?'**
  String get viSuggestVat;

  /// No description provided for @viOpenLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Open this link?'**
  String get viOpenLinkTitle;

  /// No description provided for @viOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get viOpenLink;

  /// No description provided for @viConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm a change'**
  String get viConfirmTitle;

  /// No description provided for @viConfirmLead.
  ///
  /// In en, this message translates to:
  /// **'Vi prepared this change for {company}. Nothing has been saved yet.'**
  String viConfirmLead(String company);

  /// No description provided for @viConfirmPayroll.
  ///
  /// In en, this message translates to:
  /// **'Create a draft payroll run for {month}'**
  String viConfirmPayroll(String month);

  /// No description provided for @viConfirmNote.
  ///
  /// In en, this message translates to:
  /// **'This only starts a draft. Calculating, approving and paying stay in Payroll, with their own checks.'**
  String get viConfirmNote;

  /// No description provided for @viConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Create the draft'**
  String get viConfirmButton;

  /// No description provided for @viConfirmDone.
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get viConfirmDone;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @statusPartPaid.
  ///
  /// In en, this message translates to:
  /// **'Part paid'**
  String get statusPartPaid;

  /// No description provided for @statusUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get statusUnpaid;

  /// No description provided for @statusSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get statusSaved;

  /// No description provided for @newInvoice.
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get newInvoice;

  /// No description provided for @noInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet'**
  String get noInvoices;

  /// No description provided for @noInvoicesBody.
  ///
  /// In en, this message translates to:
  /// **'Invoices you create here or on the website appear in this list.'**
  String get noInvoicesBody;

  /// No description provided for @invoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceTitle;

  /// No description provided for @notIssued.
  ///
  /// In en, this message translates to:
  /// **'Not issued'**
  String get notIssued;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dueOn;

  /// No description provided for @lineDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get lineDescription;

  /// No description provided for @lineQuantity.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get lineQuantity;

  /// No description provided for @linePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get linePrice;

  /// No description provided for @vatLabel.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get vatLabel;

  /// No description provided for @netAmount.
  ///
  /// In en, this message translates to:
  /// **'Before VAT'**
  String get netAmount;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalAmount;

  /// No description provided for @stillOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get stillOwed;

  /// No description provided for @issueInvoice.
  ///
  /// In en, this message translates to:
  /// **'Issue invoice'**
  String get issueInvoice;

  /// No description provided for @issueConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Issue this invoice?'**
  String get issueConfirmTitle;

  /// No description provided for @issueConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It gets its number and goes into your books. After that it cannot be edited; corrections are made on the website.'**
  String get issueConfirmBody;

  /// No description provided for @savedNotIssued.
  ///
  /// In en, this message translates to:
  /// **'Saved only. It is not in your books yet.'**
  String get savedNotIssued;

  /// No description provided for @invoiceIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer, and a description, quantity and price on every line.'**
  String get invoiceIncomplete;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerName;

  /// No description provided for @paymentDue.
  ///
  /// In en, this message translates to:
  /// **'Payment due'**
  String get paymentDue;

  /// No description provided for @dueOnReceipt.
  ///
  /// In en, this message translates to:
  /// **'On receipt'**
  String get dueOnReceipt;

  /// No description provided for @addLine.
  ///
  /// In en, this message translates to:
  /// **'Add a line'**
  String get addLine;

  /// No description provided for @removeLine.
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get removeLine;

  /// No description provided for @invoiceNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes on the invoice (optional)'**
  String get invoiceNotes;

  /// No description provided for @saveInvoice.
  ///
  /// In en, this message translates to:
  /// **'Save invoice'**
  String get saveInvoice;

  /// No description provided for @vatStandard.
  ///
  /// In en, this message translates to:
  /// **'5% VAT'**
  String get vatStandard;

  /// No description provided for @vatZero.
  ///
  /// In en, this message translates to:
  /// **'Zero rated'**
  String get vatZero;

  /// No description provided for @vatExempt.
  ///
  /// In en, this message translates to:
  /// **'Exempt'**
  String get vatExempt;

  /// No description provided for @cashAndBank.
  ///
  /// In en, this message translates to:
  /// **'Cash and bank'**
  String get cashAndBank;

  /// No description provided for @owedToYou.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get owedToYou;

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOwe;

  /// No description provided for @profitThisYear.
  ///
  /// In en, this message translates to:
  /// **'Profit this year'**
  String get profitThisYear;

  /// No description provided for @noBills.
  ///
  /// In en, this message translates to:
  /// **'No bills yet'**
  String get noBills;

  /// No description provided for @noExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get noExpenses;

  /// No description provided for @noAccounts.
  ///
  /// In en, this message translates to:
  /// **'No bank or cash account yet'**
  String get noAccounts;

  /// No description provided for @statementTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get statementTitle;

  /// No description provided for @balanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balanceLabel;

  /// No description provided for @noEntries.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet'**
  String get noEntries;

  /// No description provided for @notYetDue.
  ///
  /// In en, this message translates to:
  /// **'Not yet due'**
  String get notYetDue;

  /// No description provided for @late30.
  ///
  /// In en, this message translates to:
  /// **'1 to 30 days late'**
  String get late30;

  /// No description provided for @late60.
  ///
  /// In en, this message translates to:
  /// **'31 to 60 days late'**
  String get late60;

  /// No description provided for @late90.
  ///
  /// In en, this message translates to:
  /// **'61 to 90 days late'**
  String get late90;

  /// No description provided for @lateOlder.
  ///
  /// In en, this message translates to:
  /// **'Over 90 days late'**
  String get lateOlder;

  /// No description provided for @profitAndLoss.
  ///
  /// In en, this message translates to:
  /// **'Profit and loss'**
  String get profitAndLoss;

  /// No description provided for @nothingPosted.
  ///
  /// In en, this message translates to:
  /// **'Nothing is in the books for this period yet.'**
  String get nothingPosted;

  /// No description provided for @incomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get incomeLabel;

  /// No description provided for @expensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesLabel;

  /// No description provided for @profitLabel.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profitLabel;

  /// No description provided for @marginLabel.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get marginLabel;

  /// No description provided for @balanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Balance sheet'**
  String get balanceSheet;

  /// No description provided for @assetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get assetsLabel;

  /// No description provided for @liabilitiesLabel.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get liabilitiesLabel;

  /// No description provided for @equityLabel.
  ///
  /// In en, this message translates to:
  /// **'Equity'**
  String get equityLabel;

  /// No description provided for @sheetNotBalanced.
  ///
  /// In en, this message translates to:
  /// **'The balance sheet does not balance.'**
  String get sheetNotBalanced;

  /// No description provided for @vatOnSales.
  ///
  /// In en, this message translates to:
  /// **'VAT on sales'**
  String get vatOnSales;

  /// No description provided for @vatToRecover.
  ///
  /// In en, this message translates to:
  /// **'VAT to recover'**
  String get vatToRecover;

  /// No description provided for @vatPayable.
  ///
  /// In en, this message translates to:
  /// **'VAT to pay'**
  String get vatPayable;

  /// No description provided for @vatSupplies.
  ///
  /// In en, this message translates to:
  /// **'Amounts before VAT'**
  String get vatSupplies;

  /// No description provided for @totalSupplies.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get totalSupplies;

  /// No description provided for @totalPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get totalPurchases;

  /// No description provided for @vatFileOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'This is a summary. Check the full return on the website before filing with the tax authority.'**
  String get vatFileOnWebsite;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomer;

  /// No description provided for @noCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomers;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get emailOptional;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptional;

  /// No description provided for @trnOptional.
  ///
  /// In en, this message translates to:
  /// **'Tax number, TRN (optional)'**
  String get trnOptional;

  /// No description provided for @dueInDays.
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String dueInDays(int days);

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @nameAndAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer\'s name and address.'**
  String get nameAndAddress;

  /// No description provided for @runDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get runDraft;

  /// No description provided for @runCalculated.
  ///
  /// In en, this message translates to:
  /// **'To approve'**
  String get runCalculated;

  /// No description provided for @runApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get runApproved;

  /// No description provided for @runCorrection.
  ///
  /// In en, this message translates to:
  /// **'Needs correction'**
  String get runCorrection;

  /// No description provided for @chooseMonth.
  ///
  /// In en, this message translates to:
  /// **'Choose the month'**
  String get chooseMonth;

  /// No description provided for @employeesTitle.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employeesTitle;

  /// No description provided for @activeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String activeCount(int count);

  /// No description provided for @employeeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 employee} other{{count} employees}}'**
  String employeeCount(int count);

  /// No description provided for @startPayroll.
  ///
  /// In en, this message translates to:
  /// **'Start payroll'**
  String get startPayroll;

  /// No description provided for @noRuns.
  ///
  /// In en, this message translates to:
  /// **'No payroll yet'**
  String get noRuns;

  /// No description provided for @wagesDueOn.
  ///
  /// In en, this message translates to:
  /// **'Wages due'**
  String get wagesDueOn;

  /// No description provided for @regularPay.
  ///
  /// In en, this message translates to:
  /// **'Salary and allowances'**
  String get regularPay;

  /// No description provided for @additions.
  ///
  /// In en, this message translates to:
  /// **'Overtime, bonus and extras'**
  String get additions;

  /// No description provided for @deductionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Deductions'**
  String get deductionsLabel;

  /// No description provided for @netPay.
  ///
  /// In en, this message translates to:
  /// **'Net pay'**
  String get netPay;

  /// No description provided for @notIncluded.
  ///
  /// In en, this message translates to:
  /// **'Not included'**
  String get notIncluded;

  /// No description provided for @calculatePayroll.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculatePayroll;

  /// No description provided for @beforeCalculate.
  ///
  /// In en, this message translates to:
  /// **'Enter overtime, bonuses and deductions first. Calculating fixes the figures.'**
  String get beforeCalculate;

  /// No description provided for @approvePayroll.
  ///
  /// In en, this message translates to:
  /// **'Approve payroll'**
  String get approvePayroll;

  /// No description provided for @approveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve {month}?'**
  String approveTitle(String month);

  /// No description provided for @approveBody.
  ///
  /// In en, this message translates to:
  /// **'Net pay {amount}. The payroll is locked and recorded in your books. No money is paid by this.'**
  String approveBody(String amount);

  /// No description provided for @notInBooks.
  ///
  /// In en, this message translates to:
  /// **'Approved, but not yet in Books.'**
  String get notInBooks;

  /// No description provided for @noEmployees.
  ///
  /// In en, this message translates to:
  /// **'No employees yet'**
  String get noEmployees;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @joinedOn.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get joinedOn;

  /// No description provided for @basicPay.
  ///
  /// In en, this message translates to:
  /// **'Basic salary'**
  String get basicPay;

  /// No description provided for @housingPay.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get housingPay;

  /// No description provided for @transportPay.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transportPay;

  /// No description provided for @otherPay.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherPay;

  /// No description provided for @gratuityToday.
  ///
  /// In en, this message translates to:
  /// **'Owed if all left today'**
  String get gratuityToday;

  /// No description provided for @calculateOne.
  ///
  /// In en, this message translates to:
  /// **'Calculate for one person'**
  String get calculateOne;

  /// No description provided for @notCalculated.
  ///
  /// In en, this message translates to:
  /// **'Not calculated'**
  String get notCalculated;

  /// No description provided for @gratuityRules.
  ///
  /// In en, this message translates to:
  /// **'General UAE federal private-sector rules. They are not yet confirmed by a UAE labour-law adviser.'**
  String get gratuityRules;

  /// No description provided for @lastDay.
  ///
  /// In en, this message translates to:
  /// **'Last working day'**
  String get lastDay;

  /// No description provided for @unpaidDays.
  ///
  /// In en, this message translates to:
  /// **'Unpaid leave days'**
  String get unpaidDays;

  /// No description provided for @calculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculate;

  /// No description provided for @gratuityDue.
  ///
  /// In en, this message translates to:
  /// **'Gratuity'**
  String get gratuityDue;

  /// No description provided for @gratuityCapped.
  ///
  /// In en, this message translates to:
  /// **'The limit of two years of basic salary applied.'**
  String get gratuityCapped;

  /// No description provided for @gratuityIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Enter the joining date, a later last day, the basic salary and the unpaid days.'**
  String get gratuityIncomplete;

  /// No description provided for @newTicket.
  ///
  /// In en, this message translates to:
  /// **'New ticket'**
  String get newTicket;

  /// No description provided for @noTickets.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get noTickets;

  /// No description provided for @noTicketsBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the AskVi team for help and follow the replies here.'**
  String get noTicketsBody;

  /// No description provided for @ticketTitle.
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get ticketTitle;

  /// No description provided for @ticketSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get ticketSubject;

  /// No description provided for @ticketTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get ticketTopic;

  /// No description provided for @ticketPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get ticketPriority;

  /// No description provided for @noParticularCompany.
  ///
  /// In en, this message translates to:
  /// **'Not about one company'**
  String get noParticularCompany;

  /// No description provided for @ticketBody.
  ///
  /// In en, this message translates to:
  /// **'What do you need help with?'**
  String get ticketBody;

  /// No description provided for @sendTicket.
  ///
  /// In en, this message translates to:
  /// **'Send ticket'**
  String get sendTicket;

  /// No description provided for @ticketIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Write a subject and describe what you need.'**
  String get ticketIncomplete;

  /// No description provided for @attachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach a file'**
  String get attachFile;

  /// No description provided for @fileNotAttached.
  ///
  /// In en, this message translates to:
  /// **'Your message was sent, but the file was not attached.'**
  String get fileNotAttached;

  /// No description provided for @yourReply.
  ///
  /// In en, this message translates to:
  /// **'Your reply'**
  String get yourReply;

  /// No description provided for @sendReply.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get sendReply;

  /// No description provided for @closeTicket.
  ///
  /// In en, this message translates to:
  /// **'Close ticket'**
  String get closeTicket;

  /// No description provided for @reopenTicket.
  ///
  /// In en, this message translates to:
  /// **'Reopen ticket'**
  String get reopenTicket;

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'How did we do?'**
  String get rateTitle;

  /// No description provided for @rateScale.
  ///
  /// In en, this message translates to:
  /// **'1 is poor, 5 is very good.'**
  String get rateScale;

  /// No description provided for @sendRating.
  ///
  /// In en, this message translates to:
  /// **'Send rating'**
  String get sendRating;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @askviTeam.
  ///
  /// In en, this message translates to:
  /// **'AskVi team'**
  String get askviTeam;

  /// No description provided for @yourTeam.
  ///
  /// In en, this message translates to:
  /// **'Your team'**
  String get yourTeam;

  /// No description provided for @ticketMerged.
  ///
  /// In en, this message translates to:
  /// **'This ticket was joined with {number}.'**
  String ticketMerged(String number);

  /// No description provided for @topicBilling.
  ///
  /// In en, this message translates to:
  /// **'Billing and plans'**
  String get topicBilling;

  /// No description provided for @topicBooks.
  ///
  /// In en, this message translates to:
  /// **'Books and invoices'**
  String get topicBooks;

  /// No description provided for @topicCompany.
  ///
  /// In en, this message translates to:
  /// **'Company and licence'**
  String get topicCompany;

  /// No description provided for @topicTechnical.
  ///
  /// In en, this message translates to:
  /// **'Something is not working'**
  String get topicTechnical;

  /// No description provided for @topicOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get topicOther;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get priorityNormal;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get priorityUrgent;

  /// No description provided for @ticketOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ticketOpen;

  /// No description provided for @ticketInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get ticketInProgress;

  /// No description provided for @ticketWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get ticketWaiting;

  /// No description provided for @ticketResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get ticketResolved;

  /// No description provided for @ticketClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get ticketClosed;

  /// No description provided for @helpAskVi.
  ///
  /// In en, this message translates to:
  /// **'Ask Vi'**
  String get helpAskVi;

  /// No description provided for @helpAskViBody.
  ///
  /// In en, this message translates to:
  /// **'Quick answers about your company'**
  String get helpAskViBody;

  /// No description provided for @helpAdvisorBody.
  ///
  /// In en, this message translates to:
  /// **'Request professional assistance'**
  String get helpAdvisorBody;

  /// No description provided for @helpTicketBody.
  ///
  /// In en, this message translates to:
  /// **'Report a problem to the AskVi team'**
  String get helpTicketBody;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactUs;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @noPaidPlan.
  ///
  /// In en, this message translates to:
  /// **'No paid plan'**
  String get noPaidPlan;

  /// No description provided for @planActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get planActive;

  /// No description provided for @planTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get planTrial;

  /// No description provided for @planEnding.
  ///
  /// In en, this message translates to:
  /// **'Ends this period'**
  String get planEnding;

  /// No description provided for @planPaymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get planPaymentFailed;

  /// No description provided for @planEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get planEnded;

  /// No description provided for @planNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment not completed'**
  String get planNotPaid;

  /// No description provided for @billedYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get billedYearly;

  /// No description provided for @billedMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get billedMonthly;

  /// No description provided for @paidUntil.
  ///
  /// In en, this message translates to:
  /// **'Paid until'**
  String get paidUntil;

  /// No description provided for @updateCard.
  ///
  /// In en, this message translates to:
  /// **'Your last payment failed. Update your card to keep the plan.'**
  String get updateCard;

  /// No description provided for @billingOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'Open billing on the website'**
  String get billingOnWebsite;

  /// No description provided for @addPerson.
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get addPerson;

  /// No description provided for @editPerson.
  ///
  /// In en, this message translates to:
  /// **'Edit person'**
  String get editPerson;

  /// No description provided for @personName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get personName;

  /// No description provided for @kindPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get kindPerson;

  /// No description provided for @kindCompanyOwner.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get kindCompanyOwner;

  /// No description provided for @rolesLabel.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get rolesLabel;

  /// No description provided for @ownershipLabel.
  ///
  /// In en, this message translates to:
  /// **'Ownership % (optional)'**
  String get ownershipLabel;

  /// No description provided for @jobTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Job title (optional)'**
  String get jobTitleLabel;

  /// No description provided for @nameAndRole.
  ///
  /// In en, this message translates to:
  /// **'Enter the name and choose at least one role.'**
  String get nameAndRole;

  /// No description provided for @ownershipRange.
  ///
  /// In en, this message translates to:
  /// **'Enter ownership from 0 to 100, or leave it blank.'**
  String get ownershipRange;

  /// No description provided for @rolePartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get rolePartner;

  /// No description provided for @roleInvestor.
  ///
  /// In en, this message translates to:
  /// **'Investor'**
  String get roleInvestor;

  /// No description provided for @roleSignatory.
  ///
  /// In en, this message translates to:
  /// **'Signatory'**
  String get roleSignatory;

  /// No description provided for @roleAccountant.
  ///
  /// In en, this message translates to:
  /// **'Accountant'**
  String get roleAccountant;

  /// No description provided for @roleCompliance.
  ///
  /// In en, this message translates to:
  /// **'Compliance manager'**
  String get roleCompliance;

  /// No description provided for @invitePerson.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get invitePerson;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @accessLabel.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get accessLabel;

  /// No description provided for @notePartner.
  ///
  /// In en, this message translates to:
  /// **'Company records, documents, people, tax and requests, and can invite others. No accounting.'**
  String get notePartner;

  /// No description provided for @noteManager.
  ///
  /// In en, this message translates to:
  /// **'Sees the company, people and licences, and handles requests.'**
  String get noteManager;

  /// No description provided for @noteAccountant.
  ///
  /// In en, this message translates to:
  /// **'Accounting only: view, create and edit.'**
  String get noteAccountant;

  /// No description provided for @noteCompliance.
  ///
  /// In en, this message translates to:
  /// **'Licences, documents, reminders, tax, people and requests.'**
  String get noteCompliance;

  /// No description provided for @sendInvite.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get sendInvite;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get enterEmail;

  /// No description provided for @inviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent.'**
  String get inviteSent;

  /// No description provided for @inviteEmailFailed.
  ///
  /// In en, this message translates to:
  /// **'Invitation saved, but the email could not be sent.'**
  String get inviteEmailFailed;

  /// No description provided for @cancelInvite.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get cancelInvite;

  /// No description provided for @cancelInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this invitation?'**
  String get cancelInviteTitle;

  /// No description provided for @cancelInviteBody.
  ///
  /// In en, this message translates to:
  /// **'The link sent to {who} will stop working.'**
  String cancelInviteBody(String who);

  /// No description provided for @removeAccess.
  ///
  /// In en, this message translates to:
  /// **'Remove access'**
  String get removeAccess;

  /// No description provided for @removeAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove access?'**
  String get removeAccessTitle;

  /// No description provided for @removeAccessBody.
  ///
  /// In en, this message translates to:
  /// **'{who} will no longer be able to open {company}.'**
  String removeAccessBody(String who, String company);

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keepIt;

  /// No description provided for @viTeam.
  ///
  /// In en, this message translates to:
  /// **'AskVi team'**
  String get viTeam;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search pages and companies, or ask Vi'**
  String get searchHint;

  /// No description provided for @searchAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask Vi: {text}'**
  String searchAsk(String text);

  /// No description provided for @searchCompanies.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get searchCompanies;

  /// No description provided for @searchPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get searchPages;

  /// No description provided for @viSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak your question'**
  String get viSpeak;

  /// No description provided for @viStopSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get viStopSpeaking;

  /// No description provided for @viListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… tap stop when you are done.'**
  String get viListening;

  /// No description provided for @viHearing.
  ///
  /// In en, this message translates to:
  /// **'Writing down what you said…'**
  String get viHearing;

  /// No description provided for @viNoMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone in your device settings to speak to Vi.'**
  String get viNoMicrophone;

  /// No description provided for @viNotHeard.
  ///
  /// In en, this message translates to:
  /// **'I could not hear that. Please try again.'**
  String get viNotHeard;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteCompanies.
  ///
  /// In en, this message translates to:
  /// **'Erased for good, with their documents, books, payroll and requests: {names}'**
  String deleteCompanies(String names);

  /// No description provided for @deleteOnlyMe.
  ///
  /// In en, this message translates to:
  /// **'Your account and chats are erased. You own no company on your own.'**
  String get deleteOnlyMe;

  /// No description provided for @deleteLeaving.
  ///
  /// In en, this message translates to:
  /// **'You lose access, but these stay: {names}'**
  String deleteLeaving(String names);

  /// No description provided for @deleteWarning.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. UAE businesses usually have to keep accounting records for several years, so download what you need first.'**
  String get deleteWarning;

  /// No description provided for @emailMeCode.
  ///
  /// In en, this message translates to:
  /// **'Email me a code'**
  String get emailMeCode;

  /// No description provided for @emailCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code from your email'**
  String get emailCodeLabel;

  /// No description provided for @enterEmailCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from the email.'**
  String get enterEmailCode;

  /// No description provided for @deleteForGood.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteForGood;

  /// No description provided for @keepAccount.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get keepAccount;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeleted;

  /// No description provided for @deleteStaff.
  ///
  /// In en, this message translates to:
  /// **'A staff account is removed by another administrator.'**
  String get deleteStaff;

  /// No description provided for @deleteUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Account deletion is not available just now.'**
  String get deleteUnavailable;

  /// No description provided for @subscribeMonthly.
  ///
  /// In en, this message translates to:
  /// **'Subscribe monthly, {price}'**
  String subscribeMonthly(String price);

  /// No description provided for @subscribeYearly.
  ///
  /// In en, this message translates to:
  /// **'Subscribe yearly, {price}'**
  String subscribeYearly(String price);

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @manageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get manageSubscription;

  /// No description provided for @autoRenewNote.
  ///
  /// In en, this message translates to:
  /// **'AskVi Books AI renews each month or year until you cancel. Payment is taken by Apple. Cancel at least a day before renewal in your Apple account\'s Subscriptions.'**
  String get autoRenewNote;

  /// No description provided for @appleKeepsCharging.
  ///
  /// In en, this message translates to:
  /// **'Your plan is billed by Apple and goes on charging until you cancel it: Settings, your name, Subscriptions.'**
  String get appleKeepsCharging;

  /// No description provided for @cancelPlanFirst.
  ///
  /// In en, this message translates to:
  /// **'Your paid plan is still renewing by card. Deleting the account would not stop the card payments, so cancel the plan first. It runs to the end of the period you paid for.'**
  String get cancelPlanFirst;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @chooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose the bank or cash account.'**
  String get chooseAccount;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @paidInto.
  ///
  /// In en, this message translates to:
  /// **'Paid into'**
  String get paidInto;

  /// No description provided for @paidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get paidFrom;

  /// No description provided for @paymentOnlyRecords.
  ///
  /// In en, this message translates to:
  /// **'This records the payment in your books. No money is moved.'**
  String get paymentOnlyRecords;

  /// No description provided for @noOpenPeriod.
  ///
  /// In en, this message translates to:
  /// **'No accounting period is open. Open the books in Books settings, then try again.'**
  String get noOpenPeriod;

  /// No description provided for @savePdfLabel.
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get savePdfLabel;

  /// No description provided for @pdfSaved.
  ///
  /// In en, this message translates to:
  /// **'PDF saved.'**
  String get pdfSaved;

  /// No description provided for @emailDocument.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailDocument;

  /// No description provided for @messageOptional.
  ///
  /// In en, this message translates to:
  /// **'Message (optional)'**
  String get messageOptional;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send email'**
  String get sendEmail;

  /// No description provided for @creditNote.
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get creditNote;

  /// No description provided for @issueCreditNote.
  ///
  /// In en, this message translates to:
  /// **'Issue credit note'**
  String get issueCreditNote;

  /// No description provided for @nothingToCredit.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one item to credit.'**
  String get nothingToCredit;

  /// No description provided for @creditConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Issue this credit note?'**
  String get creditConfirmTitle;

  /// No description provided for @addBill.
  ///
  /// In en, this message translates to:
  /// **'Add bill'**
  String get addBill;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @recordInBooks.
  ///
  /// In en, this message translates to:
  /// **'Record in books'**
  String get recordInBooks;

  /// No description provided for @recordInBooksTitle.
  ///
  /// In en, this message translates to:
  /// **'Record in the books?'**
  String get recordInBooksTitle;

  /// No description provided for @spendIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Enter the supplier, a description and an amount.'**
  String get spendIncomplete;

  /// No description provided for @referenceRule.
  ///
  /// In en, this message translates to:
  /// **'Their invoice or receipt number: 2 to 30 letters, numbers or hyphens.'**
  String get referenceRule;

  /// No description provided for @receiptNotKept.
  ///
  /// In en, this message translates to:
  /// **'Saved, but the file could not be kept with it.'**
  String get receiptNotKept;

  /// No description provided for @savedRecordNext.
  ///
  /// In en, this message translates to:
  /// **'Saved. Tap it to record it in the books.'**
  String get savedRecordNext;

  /// No description provided for @photographReceipt.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photographReceipt;

  /// No description provided for @chooseReceipt.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get chooseReceipt;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get choosePhoto;

  /// No description provided for @receiptNotRead.
  ///
  /// In en, this message translates to:
  /// **'We could not read this one. Try a clearer photo, or fill in the form yourself. Your file stays attached.'**
  String get receiptNotRead;

  /// No description provided for @receiptForeign.
  ///
  /// In en, this message translates to:
  /// **'This receipt is in {currency}. Enter the amount in AED.'**
  String receiptForeign(String currency);

  /// No description provided for @readingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Reading it…'**
  String get readingReceipt;

  /// No description provided for @supplierName.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierName;

  /// No description provided for @supplierReference.
  ///
  /// In en, this message translates to:
  /// **'Their invoice or receipt number'**
  String get supplierReference;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @vatOutOfScope.
  ///
  /// In en, this message translates to:
  /// **'Out of scope'**
  String get vatOutOfScope;

  /// No description provided for @amountIncludesVat.
  ///
  /// In en, this message translates to:
  /// **'Amount includes VAT'**
  String get amountIncludesVat;

  /// No description provided for @navEstimates.
  ///
  /// In en, this message translates to:
  /// **'Estimates'**
  String get navEstimates;

  /// No description provided for @newEstimate.
  ///
  /// In en, this message translates to:
  /// **'New estimate'**
  String get newEstimate;

  /// No description provided for @noEstimates.
  ///
  /// In en, this message translates to:
  /// **'No estimates yet'**
  String get noEstimates;

  /// No description provided for @estimateSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get estimateSent;

  /// No description provided for @estimateAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get estimateAccepted;

  /// No description provided for @estimateDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get estimateDeclined;

  /// No description provided for @estimateExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get estimateExpired;

  /// No description provided for @estimateInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Invoiced'**
  String get estimateInvoiced;

  /// No description provided for @addCustomerFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a customer first, under Customers.'**
  String get addCustomerFirst;

  /// No description provided for @markSent.
  ///
  /// In en, this message translates to:
  /// **'Mark as sent'**
  String get markSent;

  /// No description provided for @markAccepted.
  ///
  /// In en, this message translates to:
  /// **'Mark as accepted'**
  String get markAccepted;

  /// No description provided for @markDeclined.
  ///
  /// In en, this message translates to:
  /// **'Mark as declined'**
  String get markDeclined;

  /// No description provided for @makeInvoice.
  ///
  /// In en, this message translates to:
  /// **'Make an invoice'**
  String get makeInvoice;

  /// No description provided for @openEstimateOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'This one has a discount. Open it on the website.'**
  String get openEstimateOnWebsite;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product or service'**
  String get addProduct;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No products or services yet'**
  String get noProducts;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get productName;

  /// No description provided for @productCode.
  ///
  /// In en, this message translates to:
  /// **'Code (SKU)'**
  String get productCode;

  /// No description provided for @productType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get productType;

  /// No description provided for @productService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get productService;

  /// No description provided for @productGoods.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get productGoods;

  /// No description provided for @productIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Enter a name and a price.'**
  String get productIncomplete;

  /// No description provided for @optionalLabel.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optionalLabel;

  /// No description provided for @navJournals.
  ///
  /// In en, this message translates to:
  /// **'Journals'**
  String get navJournals;

  /// No description provided for @newJournal.
  ///
  /// In en, this message translates to:
  /// **'New journal'**
  String get newJournal;

  /// No description provided for @paymentLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentLabel;

  /// No description provided for @reversalLabel.
  ///
  /// In en, this message translates to:
  /// **'Reversal'**
  String get reversalLabel;

  /// No description provided for @journalMemo.
  ///
  /// In en, this message translates to:
  /// **'What is it for?'**
  String get journalMemo;

  /// No description provided for @accountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountLabel;

  /// No description provided for @sideLabel.
  ///
  /// In en, this message translates to:
  /// **'Side'**
  String get sideLabel;

  /// No description provided for @debitLabel.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get debitLabel;

  /// No description provided for @creditLabel.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get creditLabel;

  /// No description provided for @journalIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Say what it is for, and give each line an account and an amount.'**
  String get journalIncomplete;

  /// No description provided for @journalUnbalanced.
  ///
  /// In en, this message translates to:
  /// **'Debits and credits must be equal.'**
  String get journalUnbalanced;

  /// No description provided for @postJournal.
  ///
  /// In en, this message translates to:
  /// **'Post journal'**
  String get postJournal;

  /// No description provided for @postJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'Post this journal?'**
  String get postJournalTitle;

  /// No description provided for @paymentTooMuch.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount up to {amount}.'**
  String paymentTooMuch(String amount);

  /// No description provided for @emailSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {email}.'**
  String emailSentTo(String email);

  /// No description provided for @creditConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} is taken off this invoice. A posted credit note cannot be edited.'**
  String creditConfirmBody(String amount);

  /// No description provided for @recordInBooksBody.
  ///
  /// In en, this message translates to:
  /// **'{supplier}, {amount}. Once recorded it cannot be edited.'**
  String recordInBooksBody(String supplier, String amount);

  /// No description provided for @checkWhatWasRead.
  ///
  /// In en, this message translates to:
  /// **'Check what was read from {name} before saving.'**
  String checkWhatWasRead(String name);

  /// No description provided for @postJournalBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} on each side. A posted journal cannot be edited.'**
  String postJournalBody(String amount);

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String inDays(int days);

  /// No description provided for @addEmployee.
  ///
  /// In en, this message translates to:
  /// **'Add employee'**
  String get addEmployee;

  /// No description provided for @editEmployee.
  ///
  /// In en, this message translates to:
  /// **'Edit employee'**
  String get editEmployee;

  /// No description provided for @employeeSaved.
  ///
  /// In en, this message translates to:
  /// **'Employee saved.'**
  String get employeeSaved;

  /// No description provided for @enterJoiningDate.
  ///
  /// In en, this message translates to:
  /// **'Choose the joining date'**
  String get enterJoiningDate;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @employeeNumber.
  ///
  /// In en, this message translates to:
  /// **'Employee number'**
  String get employeeNumber;

  /// No description provided for @jobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get jobTitle;

  /// No description provided for @department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get department;

  /// No description provided for @nationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get nationality;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @activeLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeLabel;

  /// No description provided for @onNotice.
  ///
  /// In en, this message translates to:
  /// **'On notice'**
  String get onNotice;

  /// No description provided for @jurisdictionLabel.
  ///
  /// In en, this message translates to:
  /// **'Jurisdiction'**
  String get jurisdictionLabel;

  /// No description provided for @mainland.
  ///
  /// In en, this message translates to:
  /// **'Mainland (MOHRE)'**
  String get mainland;

  /// No description provided for @freeZoneFederal.
  ///
  /// In en, this message translates to:
  /// **'Free zone (federal labour law)'**
  String get freeZoneFederal;

  /// No description provided for @difcNo.
  ///
  /// In en, this message translates to:
  /// **'DIFC: not supported'**
  String get difcNo;

  /// No description provided for @adgmNo.
  ///
  /// In en, this message translates to:
  /// **'ADGM: not supported'**
  String get adgmNo;

  /// No description provided for @contractType.
  ///
  /// In en, this message translates to:
  /// **'Contract type'**
  String get contractType;

  /// No description provided for @fullTime.
  ///
  /// In en, this message translates to:
  /// **'Full-time'**
  String get fullTime;

  /// No description provided for @partTimeNo.
  ///
  /// In en, this message translates to:
  /// **'Part-time: not supported'**
  String get partTimeNo;

  /// No description provided for @temporaryNo.
  ///
  /// In en, this message translates to:
  /// **'Temporary: not supported'**
  String get temporaryNo;

  /// No description provided for @hoursPerDay.
  ///
  /// In en, this message translates to:
  /// **'Working hours per day'**
  String get hoursPerDay;

  /// No description provided for @leaveBalance.
  ///
  /// In en, this message translates to:
  /// **'Leave balance (days)'**
  String get leaveBalance;

  /// No description provided for @overtimeEligible.
  ///
  /// In en, this message translates to:
  /// **'Eligible for overtime'**
  String get overtimeEligible;

  /// No description provided for @gratuityEligible.
  ///
  /// In en, this message translates to:
  /// **'Eligible for gratuity'**
  String get gratuityEligible;

  /// No description provided for @pensionApplies.
  ///
  /// In en, this message translates to:
  /// **'Pension (GPSSA) applies'**
  String get pensionApplies;

  /// No description provided for @altScheme.
  ///
  /// In en, this message translates to:
  /// **'Alternative end-of-service scheme'**
  String get altScheme;

  /// No description provided for @monthlySalary.
  ///
  /// In en, this message translates to:
  /// **'Monthly salary'**
  String get monthlySalary;

  /// No description provided for @salaryStarts.
  ///
  /// In en, this message translates to:
  /// **'This salary starts on'**
  String get salaryStarts;

  /// No description provided for @salaryDateHint.
  ///
  /// In en, this message translates to:
  /// **'Change the date to add a new salary. Keep it to correct the current one.'**
  String get salaryDateHint;

  /// No description provided for @howPaid.
  ///
  /// In en, this message translates to:
  /// **'How this employee is paid'**
  String get howPaid;

  /// No description provided for @payMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get payMethod;

  /// No description provided for @payWpsBank.
  ///
  /// In en, this message translates to:
  /// **'WPS: bank account'**
  String get payWpsBank;

  /// No description provided for @payWpsExchange.
  ///
  /// In en, this message translates to:
  /// **'WPS: exchange house'**
  String get payWpsExchange;

  /// No description provided for @paySalaryCard.
  ///
  /// In en, this message translates to:
  /// **'WPS: salary card'**
  String get paySalaryCard;

  /// No description provided for @payOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside WPS (cheque or cash)'**
  String get payOutside;

  /// No description provided for @wpsPersonId.
  ///
  /// In en, this message translates to:
  /// **'WPS person ID (14 digits)'**
  String get wpsPersonId;

  /// No description provided for @storedReplace.
  ///
  /// In en, this message translates to:
  /// **'Stored. Enter a new one only to replace it.'**
  String get storedReplace;

  /// No description provided for @cardNumber.
  ///
  /// In en, this message translates to:
  /// **'Salary card number (16 digits)'**
  String get cardNumber;

  /// No description provided for @ibanLabel.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get ibanLabel;

  /// No description provided for @routingCode.
  ///
  /// In en, this message translates to:
  /// **'Agent routing code (9 digits)'**
  String get routingCode;

  /// No description provided for @cannotBeIncluded.
  ///
  /// In en, this message translates to:
  /// **'This person cannot be included in this month.'**
  String get cannotBeIncluded;

  /// No description provided for @includeInRun.
  ///
  /// In en, this message translates to:
  /// **'Include in this payroll'**
  String get includeInRun;

  /// No description provided for @dayOvertime.
  ///
  /// In en, this message translates to:
  /// **'Day overtime (hours)'**
  String get dayOvertime;

  /// No description provided for @nightOvertime.
  ///
  /// In en, this message translates to:
  /// **'Night overtime (hours)'**
  String get nightOvertime;

  /// No description provided for @bonusLabel.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get bonusLabel;

  /// No description provided for @extraPayments.
  ///
  /// In en, this message translates to:
  /// **'Other payments'**
  String get extraPayments;

  /// No description provided for @addExtra.
  ///
  /// In en, this message translates to:
  /// **'Add a payment'**
  String get addExtra;

  /// No description provided for @addDeduction.
  ///
  /// In en, this message translates to:
  /// **'Add a deduction'**
  String get addDeduction;

  /// No description provided for @deductAdvance.
  ///
  /// In en, this message translates to:
  /// **'Salary advance recovery'**
  String get deductAdvance;

  /// No description provided for @deductLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan recovery'**
  String get deductLoan;

  /// No description provided for @deductCourt.
  ///
  /// In en, this message translates to:
  /// **'Court-ordered'**
  String get deductCourt;

  /// No description provided for @deductOther.
  ///
  /// In en, this message translates to:
  /// **'Other, with written consent'**
  String get deductOther;

  /// No description provided for @authorisationRef.
  ///
  /// In en, this message translates to:
  /// **'Authorisation reference'**
  String get authorisationRef;

  /// No description provided for @authorisationOnFile.
  ///
  /// In en, this message translates to:
  /// **'Written authorisation is on file'**
  String get authorisationOnFile;

  /// No description provided for @numbersOnly.
  ///
  /// In en, this message translates to:
  /// **'Enter hours, days and amounts as numbers.'**
  String get numbersOnly;

  /// No description provided for @tapToEnter.
  ///
  /// In en, this message translates to:
  /// **'Tap a person to enter overtime, bonus, unpaid leave or deductions.'**
  String get tapToEnter;

  /// No description provided for @paymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments and bank file'**
  String get paymentsTitle;

  /// No description provided for @noMoneyMoves.
  ///
  /// In en, this message translates to:
  /// **'AskVi does not pay salaries or connect to banks. This only records what you paid.'**
  String get noMoneyMoves;

  /// No description provided for @recordedPaid.
  ///
  /// In en, this message translates to:
  /// **'Recorded as paid'**
  String get recordedPaid;

  /// No description provided for @checkedPaid.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get checkedPaid;

  /// No description provided for @stillToPay.
  ///
  /// In en, this message translates to:
  /// **'Still to pay'**
  String get stillToPay;

  /// No description provided for @wpsFile.
  ///
  /// In en, this message translates to:
  /// **'WPS bank file'**
  String get wpsFile;

  /// No description provided for @wpsTestOnly.
  ///
  /// In en, this message translates to:
  /// **'This file is a sample layout, not for submission. Ask your bank or exchange house for its exact format.'**
  String get wpsTestOnly;

  /// No description provided for @downloadWps.
  ///
  /// In en, this message translates to:
  /// **'Save the sample file'**
  String get downloadWps;

  /// No description provided for @fileSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved.'**
  String get fileSaved;

  /// No description provided for @paymentRecords.
  ///
  /// In en, this message translates to:
  /// **'Payment records'**
  String get paymentRecords;

  /// No description provided for @waitingCheck.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be checked'**
  String get waitingCheck;

  /// No description provided for @rejectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejectedLabel;

  /// No description provided for @verifyLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark as checked'**
  String get verifyLabel;

  /// No description provided for @rejectLabel.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectLabel;

  /// No description provided for @rejectReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejecting'**
  String get rejectReason;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Check this payment?'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In en, this message translates to:
  /// **'You confirm you have seen evidence for {reference}, {amount}. It is then posted to Books.'**
  String verifyBody(String reference, String amount);

  /// No description provided for @someoneElseChecks.
  ///
  /// In en, this message translates to:
  /// **'You recorded this one, so someone else must check it.'**
  String get someoneElseChecks;

  /// No description provided for @leaveOut.
  ///
  /// In en, this message translates to:
  /// **'Leave out'**
  String get leaveOut;

  /// No description provided for @bankOrExchange.
  ///
  /// In en, this message translates to:
  /// **'Bank or exchange house'**
  String get bankOrExchange;

  /// No description provided for @paymentReference.
  ///
  /// In en, this message translates to:
  /// **'Payment reference'**
  String get paymentReference;

  /// No description provided for @amountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get amountPaid;

  /// No description provided for @amountDiffers.
  ///
  /// In en, this message translates to:
  /// **'The amount differs from {expected}. I confirm it is right.'**
  String amountDiffers(String expected);

  /// No description provided for @paymentDeclaration.
  ///
  /// In en, this message translates to:
  /// **'I declare that these salaries were paid as entered'**
  String get paymentDeclaration;

  /// No description provided for @paymentIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Choose who was paid, and enter the bank, reference and amount.'**
  String get paymentIncomplete;

  /// No description provided for @declareFirst.
  ///
  /// In en, this message translates to:
  /// **'Tick the declaration first.'**
  String get declareFirst;

  /// No description provided for @confirmDifferenceFirst.
  ///
  /// In en, this message translates to:
  /// **'Confirm the different amount first.'**
  String get confirmDifferenceFirst;

  /// No description provided for @payrollSettingsOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'Payroll settings, payroll team and corrections are on the website.'**
  String get payrollSettingsOnWebsite;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Not paid: failed'**
  String get paymentFailed;

  /// No description provided for @editLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editLabel;

  /// No description provided for @removeLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeLabel;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @editInvoice.
  ///
  /// In en, this message translates to:
  /// **'Edit invoice'**
  String get editInvoice;

  /// No description provided for @editBill.
  ///
  /// In en, this message translates to:
  /// **'Edit bill'**
  String get editBill;

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get editExpense;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomer;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @removeNamedTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeNamedTitle(String name);

  /// No description provided for @removeRecordBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is removed from your lists. What is already in the books stays as it is.'**
  String removeRecordBody(String name);

  /// No description provided for @editOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'This one has details the app cannot change. Edit it on the website.'**
  String get editOnWebsite;

  /// No description provided for @payslipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payslips'**
  String get payslipsTitle;

  /// No description provided for @payslipDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft: this payroll is not approved and may change.'**
  String get payslipDraft;

  /// No description provided for @earningsLabel.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earningsLabel;

  /// No description provided for @totalEarnings.
  ///
  /// In en, this message translates to:
  /// **'Total earnings'**
  String get totalEarnings;

  /// No description provided for @totalDeductions.
  ///
  /// In en, this message translates to:
  /// **'Total deductions'**
  String get totalDeductions;

  /// No description provided for @handHome.
  ///
  /// In en, this message translates to:
  /// **'good to see you'**
  String get handHome;

  /// No description provided for @handVi.
  ///
  /// In en, this message translates to:
  /// **'ask anything'**
  String get handVi;

  /// No description provided for @handWelcome.
  ///
  /// In en, this message translates to:
  /// **'welcome to AskVi'**
  String get handWelcome;

  /// No description provided for @introDatesHand.
  ///
  /// In en, this message translates to:
  /// **'never miss a date'**
  String get introDatesHand;

  /// No description provided for @introDatesTitle.
  ///
  /// In en, this message translates to:
  /// **'See what is due before it is'**
  String get introDatesTitle;

  /// No description provided for @introDatesBody.
  ///
  /// In en, this message translates to:
  /// **'Licences, visas, VAT and corporate tax dates for your UAE company, soonest first.'**
  String get introDatesBody;

  /// No description provided for @introBooksHand.
  ///
  /// In en, this message translates to:
  /// **'numbers that add up'**
  String get introBooksHand;

  /// No description provided for @introBooksTitle.
  ///
  /// In en, this message translates to:
  /// **'Books and payroll in your pocket'**
  String get introBooksTitle;

  /// No description provided for @introBooksBody.
  ///
  /// In en, this message translates to:
  /// **'Raise invoices, record bills, check VAT and prepare payroll. AskVi does not move your money.'**
  String get introBooksBody;

  /// No description provided for @introViHand.
  ///
  /// In en, this message translates to:
  /// **'just ask'**
  String get introViHand;

  /// No description provided for @introViTitle.
  ///
  /// In en, this message translates to:
  /// **'Vi answers from your records'**
  String get introViTitle;

  /// No description provided for @introViBody.
  ///
  /// In en, this message translates to:
  /// **'Ask about a date, a document or an amount, and ask for a person when you need one.'**
  String get introViBody;

  /// No description provided for @nextLabel.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextLabel;

  /// No description provided for @skipLabel.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipLabel;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get goHome;

  /// No description provided for @setupNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get setupNotifyTitle;

  /// No description provided for @setupNotifyBody.
  ///
  /// In en, this message translates to:
  /// **'We remind you before a licence, visa or VAT date, and when your specialist replies.'**
  String get setupNotifyBody;

  /// No description provided for @setupCameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera and microphone'**
  String get setupCameraTitle;

  /// No description provided for @setupCameraBody.
  ///
  /// In en, this message translates to:
  /// **'Photograph a licence or a receipt, and speak to Vi instead of typing.'**
  String get setupCameraBody;

  /// No description provided for @allowLabel.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allowLabel;

  /// No description provided for @signOutAsk.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutAsk;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will need a new code from your email to come back.'**
  String get signOutBody;

  /// No description provided for @setupLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on app lock'**
  String get setupLockTitle;

  /// No description provided for @setupBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get setupBackTitle;

  /// No description provided for @setupBackBody.
  ///
  /// In en, this message translates to:
  /// **'Your companies are here. Go home to pick up where you left off.'**
  String get setupBackBody;

  /// No description provided for @setupDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You are ready to go'**
  String get setupDoneTitle;

  /// No description provided for @setupDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first company from your trade licence. It takes about two minutes.'**
  String get setupDoneBody;

  /// No description provided for @navLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get navLanguage;

  /// No description provided for @navAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get navAbout;

  /// No description provided for @sameAsDevice.
  ///
  /// In en, this message translates to:
  /// **'Same as this device'**
  String get sameAsDevice;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {number}'**
  String versionLabel(String number);

  /// No description provided for @soonestFirst.
  ///
  /// In en, this message translates to:
  /// **'Soonest first'**
  String get soonestFirst;

  /// No description provided for @daysUntil.
  ///
  /// In en, this message translates to:
  /// **'days until'**
  String get daysUntil;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @recNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get recNumber;

  /// No description provided for @recDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get recDate;

  /// No description provided for @recTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get recTotal;

  /// No description provided for @recCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get recCategory;

  /// No description provided for @recDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get recDue;

  /// No description provided for @handBooks.
  ///
  /// In en, this message translates to:
  /// **'your numbers'**
  String get handBooks;

  /// No description provided for @handPayroll.
  ///
  /// In en, this message translates to:
  /// **'pay day'**
  String get handPayroll;

  /// No description provided for @handGratuity.
  ///
  /// In en, this message translates to:
  /// **'end of service'**
  String get handGratuity;

  /// No description provided for @monthlyPay.
  ///
  /// In en, this message translates to:
  /// **'Monthly pay'**
  String get monthlyPay;

  /// No description provided for @grossPay.
  ///
  /// In en, this message translates to:
  /// **'Gross pay'**
  String get grossPay;

  /// No description provided for @latestRun.
  ///
  /// In en, this message translates to:
  /// **'Latest payroll'**
  String get latestRun;

  /// No description provided for @handCompany.
  ///
  /// In en, this message translates to:
  /// **'your company'**
  String get handCompany;

  /// No description provided for @handCompliance.
  ///
  /// In en, this message translates to:
  /// **'stay ahead'**
  String get handCompliance;

  /// No description provided for @recRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get recRoles;

  /// No description provided for @recOwnership.
  ///
  /// In en, this message translates to:
  /// **'Ownership'**
  String get recOwnership;

  /// No description provided for @compSub.
  ///
  /// In en, this message translates to:
  /// **'Recorded dates, soonest first'**
  String get compSub;

  /// No description provided for @groupHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get groupHelp;

  /// No description provided for @groupCompany.
  ///
  /// In en, this message translates to:
  /// **'Your company'**
  String get groupCompany;

  /// No description provided for @groupYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get groupYou;

  /// No description provided for @newCount.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String newCount(int count);

  /// No description provided for @handPlan.
  ///
  /// In en, this message translates to:
  /// **'your plan'**
  String get handPlan;

  /// No description provided for @handHelp.
  ///
  /// In en, this message translates to:
  /// **'we are here'**
  String get handHelp;

  /// No description provided for @supportSub.
  ///
  /// In en, this message translates to:
  /// **'We usually answer within a working day.'**
  String get supportSub;

  /// No description provided for @teamSub.
  ///
  /// In en, this message translates to:
  /// **'People who can sign in to this company.'**
  String get teamSub;

  /// No description provided for @viComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about your company'**
  String get viComposerHint;

  /// No description provided for @groupSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get groupSecurity;

  /// No description provided for @groupAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get groupAccount;

  /// No description provided for @handWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'welcome back'**
  String get handWelcomeBack;

  /// No description provided for @handNearlyThere.
  ///
  /// In en, this message translates to:
  /// **'nearly there'**
  String get handNearlyThere;

  /// No description provided for @paymentsShort.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsShort;

  /// No description provided for @groupApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get groupApp;

  /// No description provided for @handSetupNotify.
  ///
  /// In en, this message translates to:
  /// **'never miss a date'**
  String get handSetupNotify;

  /// No description provided for @handSetupCamera.
  ///
  /// In en, this message translates to:
  /// **'point and send'**
  String get handSetupCamera;

  /// No description provided for @handSetupLock.
  ///
  /// In en, this message translates to:
  /// **'keep it private'**
  String get handSetupLock;

  /// No description provided for @handSetupDone.
  ///
  /// In en, this message translates to:
  /// **'all set'**
  String get handSetupDone;

  /// No description provided for @handTwoMinutes.
  ///
  /// In en, this message translates to:
  /// **'two minutes'**
  String get handTwoMinutes;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @moreProfile.
  ///
  /// In en, this message translates to:
  /// **'Your name and mobile'**
  String get moreProfile;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @noticeSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Choose what rings your phone. Everything still shows in the app.'**
  String get noticeSettingsSub;

  /// No description provided for @noticeDates.
  ///
  /// In en, this message translates to:
  /// **'Dates coming up'**
  String get noticeDates;

  /// No description provided for @noticeDatesNote.
  ///
  /// In en, this message translates to:
  /// **'Licences, visas, VAT and corporate tax'**
  String get noticeDatesNote;

  /// No description provided for @noticeRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get noticeRequests;

  /// No description provided for @noticeRequestsNote.
  ///
  /// In en, this message translates to:
  /// **'When your specialist needs something or finishes'**
  String get noticeRequestsNote;

  /// No description provided for @noticeTickets.
  ///
  /// In en, this message translates to:
  /// **'Support tickets'**
  String get noticeTickets;

  /// No description provided for @noticeTicketsNote.
  ///
  /// In en, this message translates to:
  /// **'Replies and status changes'**
  String get noticeTicketsNote;

  /// No description provided for @updateNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Update AskVi'**
  String get updateNeededTitle;

  /// No description provided for @updateNeededBody.
  ///
  /// In en, this message translates to:
  /// **'A new version of AskVi is ready. Update now to carry on.'**
  String get updateNeededBody;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Under maintenance'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceBody.
  ///
  /// In en, this message translates to:
  /// **'AskVi is being worked on. Please try again shortly.'**
  String get maintenanceBody;

  /// No description provided for @openAReport.
  ///
  /// In en, this message translates to:
  /// **'Open a report'**
  String get openAReport;

  /// No description provided for @profitAndLossNote.
  ///
  /// In en, this message translates to:
  /// **'Income and costs this year'**
  String get profitAndLossNote;

  /// No description provided for @balanceSheetNote.
  ///
  /// In en, this message translates to:
  /// **'What you own and owe'**
  String get balanceSheetNote;

  /// No description provided for @receivablesNote.
  ///
  /// In en, this message translates to:
  /// **'Who owes you, by age'**
  String get receivablesNote;

  /// No description provided for @payablesNote.
  ///
  /// In en, this message translates to:
  /// **'What you owe, by age'**
  String get payablesNote;

  /// No description provided for @owesLabel.
  ///
  /// In en, this message translates to:
  /// **'Owes'**
  String get owesLabel;

  /// No description provided for @moreSupport.
  ///
  /// In en, this message translates to:
  /// **'Tickets with the AskVi team'**
  String get moreSupport;

  /// No description provided for @moreHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask Vi or a person'**
  String get moreHelp;

  /// No description provided for @moreTeam.
  ///
  /// In en, this message translates to:
  /// **'Who can sign in'**
  String get moreTeam;

  /// No description provided for @moreBilling.
  ///
  /// In en, this message translates to:
  /// **'Your plan and invoices'**
  String get moreBilling;

  /// No description provided for @moreSettings.
  ///
  /// In en, this message translates to:
  /// **'App lock and your account'**
  String get moreSettings;

  /// No description provided for @moreLanguage.
  ///
  /// In en, this message translates to:
  /// **'English or Arabic'**
  String get moreLanguage;

  /// No description provided for @moreAbout.
  ///
  /// In en, this message translates to:
  /// **'Version, terms and privacy'**
  String get moreAbout;

  /// No description provided for @tapToAnswer.
  ///
  /// In en, this message translates to:
  /// **'Tap to answer'**
  String get tapToAnswer;

  /// No description provided for @waitingLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waitingLabel;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @yesterdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterdayLabel;

  /// No description provided for @earlierLabel.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlierLabel;

  /// No description provided for @ticketsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get ticketsOpen;

  /// No description provided for @ticketsClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get ticketsClosed;

  /// No description provided for @openSourceLicences.
  ///
  /// In en, this message translates to:
  /// **'Open source licences'**
  String get openSourceLicences;

  /// No description provided for @sendNewCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get sendNewCode;

  /// No description provided for @newCodeSent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way.'**
  String get newCodeSent;

  /// No description provided for @codeTenMinutes.
  ///
  /// In en, this message translates to:
  /// **'It works for 10 minutes.'**
  String get codeTenMinutes;

  /// No description provided for @setupLockBody.
  ///
  /// In en, this message translates to:
  /// **'Ask for your face, fingerprint or screen lock each time AskVi opens, so your books stay yours.'**
  String get setupLockBody;

  /// No description provided for @cameraRowLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraRowLabel;

  /// No description provided for @cameraRowSub.
  ///
  /// In en, this message translates to:
  /// **'Licences and receipts'**
  String get cameraRowSub;

  /// No description provided for @micRowLabel.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get micRowLabel;

  /// No description provided for @micRowSub.
  ///
  /// In en, this message translates to:
  /// **'Talk to Vi'**
  String get micRowSub;

  /// No description provided for @allowNotificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotificationsLabel;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createYourAccount;

  /// No description provided for @createAccountLede.
  ///
  /// In en, this message translates to:
  /// **'Use your work email. We will send a code to check it.'**
  String get createAccountLede;

  /// No description provided for @alreadyHaveSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in instead.'**
  String get alreadyHaveSignIn;

  /// No description provided for @errName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get errName;

  /// No description provided for @errMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a mobile number with the country code'**
  String get errMobile;

  /// No description provided for @recType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get recType;

  /// No description provided for @recPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get recPrice;

  /// No description provided for @recPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get recPhone;

  /// No description provided for @recTrn.
  ///
  /// In en, this message translates to:
  /// **'TRN'**
  String get recTrn;

  /// No description provided for @recSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get recSource;

  /// No description provided for @handReports.
  ///
  /// In en, this message translates to:
  /// **'how you are doing'**
  String get handReports;

  /// No description provided for @handVat.
  ///
  /// In en, this message translates to:
  /// **'tax, made simple'**
  String get handVat;

  /// No description provided for @handBank.
  ///
  /// In en, this message translates to:
  /// **'where your money is'**
  String get handBank;

  /// No description provided for @recBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get recBalance;

  /// No description provided for @recAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get recAccount;

  /// No description provided for @subjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subjectLabel;

  /// No description provided for @emailSubject.
  ///
  /// In en, this message translates to:
  /// **'Invoice {number} from {company}'**
  String emailSubject(String number, String company);

  /// No description provided for @attachedLabel.
  ///
  /// In en, this message translates to:
  /// **'Attached'**
  String get attachedLabel;

  /// No description provided for @pdfFile.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get pdfFile;

  /// No description provided for @viewLabel.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewLabel;

  /// No description provided for @downloadLabel.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadLabel;

  /// No description provided for @shareLabel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareLabel;

  /// No description provided for @renameLabel.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameLabel;

  /// No description provided for @renameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename file'**
  String get renameTitle;

  /// No description provided for @fileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get fileName;

  /// No description provided for @personLabel.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get personLabel;

  /// No description provided for @serviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get serviceLabel;

  /// No description provided for @serviceLength.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{1 year} other{{years} years}} {months, plural, =1{1 month} other{{months} months}}'**
  String serviceLength(int years, int months);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @notStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get notStarted;

  /// No description provided for @fileSize.
  ///
  /// In en, this message translates to:
  /// **'{mb} MB'**
  String fileSize(double mb);

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @yourAdvisor.
  ///
  /// In en, this message translates to:
  /// **'Your specialist'**
  String get yourAdvisor;

  /// No description provided for @callUs.
  ///
  /// In en, this message translates to:
  /// **'Call us'**
  String get callUs;

  /// No description provided for @askViTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask Vi'**
  String get askViTitle;

  /// No description provided for @aboutAskVi.
  ///
  /// In en, this message translates to:
  /// **'About AskVi'**
  String get aboutAskVi;

  /// No description provided for @trnLabel.
  ///
  /// In en, this message translates to:
  /// **'TRN'**
  String get trnLabel;

  /// No description provided for @nextReturn.
  ///
  /// In en, this message translates to:
  /// **'Next return'**
  String get nextReturn;

  /// No description provided for @pastReturns.
  ///
  /// In en, this message translates to:
  /// **'Past returns'**
  String get pastReturns;

  /// No description provided for @filedOn.
  ///
  /// In en, this message translates to:
  /// **'Filed'**
  String get filedOn;

  /// No description provided for @filedLabel.
  ///
  /// In en, this message translates to:
  /// **'Filed'**
  String get filedLabel;

  /// No description provided for @periodRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String periodRange(String from, String to);

  /// No description provided for @creditReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get creditReason;

  /// No description provided for @payslipCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payslip} other{{count} payslips}}'**
  String payslipCount(int count);

  /// No description provided for @totalOf.
  ///
  /// In en, this message translates to:
  /// **'Total {amount}'**
  String totalOf(String amount);

  /// No description provided for @netOf.
  ///
  /// In en, this message translates to:
  /// **'Net {amount}'**
  String netOf(String amount);

  /// No description provided for @setAsideLabel.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get setAsideLabel;

  /// No description provided for @notSetYet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSetYet;

  /// No description provided for @recordSetAside.
  ///
  /// In en, this message translates to:
  /// **'Record what you set aside'**
  String get recordSetAside;

  /// No description provided for @setAsideNote.
  ///
  /// In en, this message translates to:
  /// **'The amount you have put aside for gratuity. You type it in; AskVi does not move money.'**
  String get setAsideNote;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reasonLabel;

  /// No description provided for @reasonResigned.
  ///
  /// In en, this message translates to:
  /// **'Resigned'**
  String get reasonResigned;

  /// No description provided for @reasonContractEnded.
  ///
  /// In en, this message translates to:
  /// **'Contract ended'**
  String get reasonContractEnded;

  /// No description provided for @reasonCompanyEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended by the company'**
  String get reasonCompanyEnded;

  /// No description provided for @reasonSameAmount.
  ///
  /// In en, this message translates to:
  /// **'The amount is worked out the same way for each reason. If someone is dismissed for serious misconduct it can change: ask your advisor.'**
  String get reasonSameAmount;

  /// No description provided for @amountBeforeVat.
  ///
  /// In en, this message translates to:
  /// **'Amount before VAT'**
  String get amountBeforeVat;

  /// No description provided for @creditTotal.
  ///
  /// In en, this message translates to:
  /// **'Credit total'**
  String get creditTotal;

  /// No description provided for @creditTooMuch.
  ///
  /// In en, this message translates to:
  /// **'The amount is more than the invoice.'**
  String get creditTooMuch;

  /// No description provided for @expiryOptional.
  ///
  /// In en, this message translates to:
  /// **'Expiry date (optional)'**
  String get expiryOptional;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'expires'**
  String get expiresOn;

  /// No description provided for @messageOnWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Message on WhatsApp'**
  String get messageOnWhatsApp;

  /// No description provided for @paymentMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethodTitle;

  /// No description provided for @cardEnding.
  ///
  /// In en, this message translates to:
  /// **'{brand} ending {last4}'**
  String cardEnding(String brand, String last4);

  /// No description provided for @cardExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {month}/{year}'**
  String cardExpires(String month, String year);

  /// No description provided for @invoicesFromAskVi.
  ///
  /// In en, this message translates to:
  /// **'Invoices from AskVi'**
  String get invoicesFromAskVi;

  /// No description provided for @payThisMonthOnly.
  ///
  /// In en, this message translates to:
  /// **'Changes here apply to this month only. The employee record stays as it is.'**
  String get payThisMonthOnly;

  /// No description provided for @navRefer.
  ///
  /// In en, this message translates to:
  /// **'Refer and earn'**
  String get navRefer;

  /// No description provided for @moreRefer.
  ///
  /// In en, this message translates to:
  /// **'Earn when people you refer pay for AskVi'**
  String get moreRefer;

  /// No description provided for @handRefer.
  ///
  /// In en, this message translates to:
  /// **'share AskVi'**
  String get handRefer;

  /// No description provided for @referJoinSub.
  ///
  /// In en, this message translates to:
  /// **'Share AskVi with other business owners. It is free to join.'**
  String get referJoinSub;

  /// No description provided for @referPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Mobile number (optional)'**
  String get referPhoneOptional;

  /// No description provided for @referAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to the referral programme terms'**
  String get referAgree;

  /// No description provided for @referReadTerms.
  ///
  /// In en, this message translates to:
  /// **'Read the terms'**
  String get referReadTerms;

  /// No description provided for @referJoin.
  ///
  /// In en, this message translates to:
  /// **'Join and get my link'**
  String get referJoin;

  /// No description provided for @referMustAgree.
  ///
  /// In en, this message translates to:
  /// **'Tick the box to agree to the terms.'**
  String get referMustAgree;

  /// No description provided for @referJoined.
  ///
  /// In en, this message translates to:
  /// **'You have joined. Share your link to start earning.'**
  String get referJoined;

  /// No description provided for @referYourLink.
  ///
  /// In en, this message translates to:
  /// **'Your link'**
  String get referYourLink;

  /// No description provided for @referYourCode.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get referYourCode;

  /// No description provided for @copyLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyLabel;

  /// No description provided for @copiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copiedLabel;

  /// No description provided for @referVisits.
  ///
  /// In en, this message translates to:
  /// **'Link visits'**
  String get referVisits;

  /// No description provided for @referSignedUp.
  ///
  /// In en, this message translates to:
  /// **'Signed up'**
  String get referSignedUp;

  /// No description provided for @referPaying.
  ///
  /// In en, this message translates to:
  /// **'Paying'**
  String get referPaying;

  /// No description provided for @referRewards.
  ///
  /// In en, this message translates to:
  /// **'Your rewards'**
  String get referRewards;

  /// No description provided for @referRewardsLine.
  ///
  /// In en, this message translates to:
  /// **'Pending {pending} · Approved {approved} · Paid {paid}'**
  String referRewardsLine(String pending, String approved, String paid);

  /// No description provided for @referPeople.
  ///
  /// In en, this message translates to:
  /// **'People you referred'**
  String get referPeople;

  /// No description provided for @referNoPeople.
  ///
  /// In en, this message translates to:
  /// **'No one yet. Share your link to get started.'**
  String get referNoPeople;

  /// No description provided for @referStatusSignedUp.
  ///
  /// In en, this message translates to:
  /// **'Signed up'**
  String get referStatusSignedUp;

  /// No description provided for @referStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paying customer'**
  String get referStatusPaid;

  /// No description provided for @referStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Not eligible'**
  String get referStatusRejected;

  /// No description provided for @referHow.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get referHow;

  /// No description provided for @referSignedUpOn.
  ///
  /// In en, this message translates to:
  /// **'Signed up on'**
  String get referSignedUpOn;

  /// No description provided for @referFirstPaid.
  ///
  /// In en, this message translates to:
  /// **'First payment'**
  String get referFirstPaid;

  /// No description provided for @referTheyPaid.
  ///
  /// In en, this message translates to:
  /// **'They paid'**
  String get referTheyPaid;

  /// No description provided for @referYourReward.
  ///
  /// In en, this message translates to:
  /// **'Your reward'**
  String get referYourReward;

  /// No description provided for @referViaLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get referViaLink;

  /// No description provided for @referViaCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get referViaCode;

  /// No description provided for @referViaInvite.
  ///
  /// In en, this message translates to:
  /// **'Email invite'**
  String get referViaInvite;

  /// No description provided for @referViaManual.
  ///
  /// In en, this message translates to:
  /// **'Added by AskVi'**
  String get referViaManual;

  /// No description provided for @referOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get referOnWeb;

  /// No description provided for @referOnAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android app'**
  String get referOnAndroid;

  /// No description provided for @referOnIos.
  ///
  /// In en, this message translates to:
  /// **'iPhone app'**
  String get referOnIos;

  /// No description provided for @rewardPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get rewardPending;

  /// No description provided for @rewardApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get rewardApproved;

  /// No description provided for @rewardPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get rewardPaid;

  /// No description provided for @rewardMixed.
  ///
  /// In en, this message translates to:
  /// **'Part paid'**
  String get rewardMixed;

  /// No description provided for @referRule.
  ///
  /// In en, this message translates to:
  /// **'How you earn'**
  String get referRule;

  /// No description provided for @referPaused.
  ///
  /// In en, this message translates to:
  /// **'Your link is paused, so new sign-ups are not counted. Contact AskVi if you need help.'**
  String get referPaused;

  /// No description provided for @referInvites.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 email invite sent} other{{count} email invites sent}}'**
  String referInvites(int count);

  /// No description provided for @haveCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Have a referral code?'**
  String get haveCodeTitle;

  /// No description provided for @haveCodeBody.
  ///
  /// In en, this message translates to:
  /// **'If someone told you about AskVi, enter their code. Codes can be added in the first 30 days after signing up.'**
  String get haveCodeBody;

  /// No description provided for @referCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Referral code'**
  String get referCodeLabel;

  /// No description provided for @applyCode.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyCode;

  /// No description provided for @referCodeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter the code you were given.'**
  String get referCodeEmpty;

  /// No description provided for @referredBy.
  ///
  /// In en, this message translates to:
  /// **'You were referred by {name}.'**
  String referredBy(String name);

  /// No description provided for @referAutoLinked.
  ///
  /// In en, this message translates to:
  /// **'Your account is linked to the person who shared AskVi with you.'**
  String get referAutoLinked;

  /// No description provided for @totalInDirham.
  ///
  /// In en, this message translates to:
  /// **'Total in AED'**
  String get totalInDirham;

  /// No description provided for @discountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discountLabel;

  /// No description provided for @discountPercent.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get discountPercent;

  /// No description provided for @discountAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get discountAmount;

  /// No description provided for @amountsOnSave.
  ///
  /// In en, this message translates to:
  /// **'The amounts in {currency} are worked out when you save, as on the website.'**
  String amountsOnSave(String currency);

  /// No description provided for @payrollSettings.
  ///
  /// In en, this message translates to:
  /// **'Payroll settings'**
  String get payrollSettings;

  /// No description provided for @payrollTeam.
  ///
  /// In en, this message translates to:
  /// **'Payroll team'**
  String get payrollTeam;

  /// No description provided for @roleFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance reviewer'**
  String get roleFinance;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Payroll admin'**
  String get roleAdmin;

  /// No description provided for @youLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youLabel;

  /// No description provided for @invitedTeammate.
  ///
  /// In en, this message translates to:
  /// **'Invited teammate'**
  String get invitedTeammate;

  /// No description provided for @notOnTeam.
  ///
  /// In en, this message translates to:
  /// **'Not on the payroll team'**
  String get notOnTeam;

  /// No description provided for @teamRules.
  ///
  /// In en, this message translates to:
  /// **'Payroll admin prepares runs. Owner approves runs. Payroll admin or owner records payments. Finance reviewer verifies or rejects payments. Nobody can verify a payment they recorded. An invited teammate can be a payroll admin or finance reviewer, not the owner.'**
  String get teamRules;

  /// No description provided for @companyPayrollDetails.
  ///
  /// In en, this message translates to:
  /// **'Company payroll details'**
  String get companyPayrollDetails;

  /// No description provided for @salaryBank.
  ///
  /// In en, this message translates to:
  /// **'Salary bank or WPS agent'**
  String get salaryBank;

  /// No description provided for @employerWpsId.
  ///
  /// In en, this message translates to:
  /// **'Employer WPS ID (13 digits)'**
  String get employerWpsId;

  /// No description provided for @employerRouting.
  ///
  /// In en, this message translates to:
  /// **'Employer routing code (9 digits)'**
  String get employerRouting;

  /// No description provided for @calculationPolicy.
  ///
  /// In en, this message translates to:
  /// **'Calculation policy'**
  String get calculationPolicy;

  /// No description provided for @policyNote.
  ///
  /// In en, this message translates to:
  /// **'These policies need contractual and legal validation before use. Changing them affects payrolls you calculate from now on, never an approved one.'**
  String get policyNote;

  /// No description provided for @dayPayDays.
  ///
  /// In en, this message translates to:
  /// **'Days used for a day\'s pay'**
  String get dayPayDays;

  /// No description provided for @dayPayHelp.
  ///
  /// In en, this message translates to:
  /// **'Overtime per hour and unpaid leave per day are worked out by dividing by this.'**
  String get dayPayHelp;

  /// No description provided for @deductionWarning.
  ///
  /// In en, this message translates to:
  /// **'Deduction warning (% of wages)'**
  String get deductionWarning;

  /// No description provided for @deductionWarningHelp.
  ///
  /// In en, this message translates to:
  /// **'A warning only; deductions are never blocked.'**
  String get deductionWarningHelp;

  /// No description provided for @dayOtRate.
  ///
  /// In en, this message translates to:
  /// **'Daytime overtime rate'**
  String get dayOtRate;

  /// No description provided for @nightOtRate.
  ///
  /// In en, this message translates to:
  /// **'Night-time overtime rate'**
  String get nightOtRate;

  /// No description provided for @onlyOwnerAdminSettings.
  ///
  /// In en, this message translates to:
  /// **'Only the payroll owner or payroll admin can change settings.'**
  String get onlyOwnerAdminSettings;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get settingsSaved;

  /// No description provided for @teamSaved.
  ///
  /// In en, this message translates to:
  /// **'Payroll team updated.'**
  String get teamSaved;

  /// No description provided for @payrollRole.
  ///
  /// In en, this message translates to:
  /// **'Payroll role'**
  String get payrollRole;

  /// No description provided for @removeFromTeam.
  ///
  /// In en, this message translates to:
  /// **'Remove from team'**
  String get removeFromTeam;

  /// No description provided for @payrollSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Employer WPS ID, calculation policy and who is on the payroll team'**
  String get payrollSettingsBody;

  /// No description provided for @markCorrection.
  ///
  /// In en, this message translates to:
  /// **'Mark correction required'**
  String get markCorrection;

  /// No description provided for @markedCorrection.
  ///
  /// In en, this message translates to:
  /// **'Marked as needing correction.'**
  String get markedCorrection;

  /// No description provided for @whatToCorrect.
  ///
  /// In en, this message translates to:
  /// **'What needs to be corrected?'**
  String get whatToCorrect;

  /// No description provided for @correctionRequested.
  ///
  /// In en, this message translates to:
  /// **'Correction requested'**
  String get correctionRequested;

  /// No description provided for @createRevision.
  ///
  /// In en, this message translates to:
  /// **'Create controlled revision'**
  String get createRevision;

  /// No description provided for @reviseTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a revision?'**
  String get reviseTitle;

  /// No description provided for @reviseBody.
  ///
  /// In en, this message translates to:
  /// **'The approved version is kept as superseded and a new draft is made from it. This only works while no payment is recorded against it.'**
  String get reviseBody;

  /// No description provided for @revisionCreated.
  ///
  /// In en, this message translates to:
  /// **'Controlled revision created. The earlier version is kept as superseded.'**
  String get revisionCreated;

  /// No description provided for @revisionNote.
  ///
  /// In en, this message translates to:
  /// **'A revision is allowed only when no payment is recorded against this payroll, or every one has been rejected.'**
  String get revisionNote;

  /// No description provided for @attachProof.
  ///
  /// In en, this message translates to:
  /// **'Attach payment confirmation'**
  String get attachProof;

  /// No description provided for @proofOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional. A PDF, PNG or JPG from your bank, up to 5 MB.'**
  String get proofOptional;

  /// No description provided for @proofTypes.
  ///
  /// In en, this message translates to:
  /// **'Attach a PDF, PNG or JPG as proof.'**
  String get proofTypes;

  /// No description provided for @proofTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The proof file is larger than 5 MB.'**
  String get proofTooLarge;

  /// No description provided for @viewProof.
  ///
  /// In en, this message translates to:
  /// **'View proof'**
  String get viewProof;

  /// No description provided for @planFreeName.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get planFreeName;

  /// No description provided for @planStarterName.
  ///
  /// In en, this message translates to:
  /// **'Starter'**
  String get planStarterName;

  /// No description provided for @planBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get planBusinessName;

  /// No description provided for @planPremiumName.
  ///
  /// In en, this message translates to:
  /// **'Business Plus'**
  String get planPremiumName;

  /// No description provided for @freeMonthBadge.
  ///
  /// In en, this message translates to:
  /// **'Free month · {days} days left'**
  String freeMonthBadge(int days);

  /// No description provided for @freeMonthNote.
  ///
  /// In en, this message translates to:
  /// **'AskVi Business is free until {date}, no card needed. After that the company moves to Free unless you choose a plan.'**
  String freeMonthNote(String date);

  /// No description provided for @usageThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Used this month'**
  String get usageThisMonth;

  /// No description provided for @usageInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get usageInvoices;

  /// No description provided for @usageAiRequests.
  ///
  /// In en, this message translates to:
  /// **'AI requests'**
  String get usageAiRequests;

  /// No description provided for @usageAiActions.
  ///
  /// In en, this message translates to:
  /// **'AI actions'**
  String get usageAiActions;

  /// No description provided for @usageOf.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit}'**
  String usageOf(int used, int limit);

  /// No description provided for @usageUnlimited.
  ///
  /// In en, this message translates to:
  /// **'{used} used · unlimited'**
  String usageUnlimited(int used);

  /// No description provided for @usageNotIncluded.
  ///
  /// In en, this message translates to:
  /// **'Not in this plan'**
  String get usageNotIncluded;

  /// No description provided for @usageAllUsed.
  ///
  /// In en, this message translates to:
  /// **'All {limit} used'**
  String usageAllUsed(int limit);

  /// No description provided for @usageStaff.
  ///
  /// In en, this message translates to:
  /// **'{used} used · no limit'**
  String usageStaff(int used);

  /// No description provided for @usageStaffNote.
  ///
  /// In en, this message translates to:
  /// **'Staff account: plan limits do not apply to you.'**
  String get usageStaffNote;

  /// No description provided for @usageResets.
  ///
  /// In en, this message translates to:
  /// **'Your limit is reached. It resets on {date}. Upgrade for more.'**
  String usageResets(String date);

  /// No description provided for @usageResetsTop.
  ///
  /// In en, this message translates to:
  /// **'Your limit is reached. It resets on {date}.'**
  String usageResetsTop(String date);

  /// No description provided for @planWasCancelled.
  ///
  /// In en, this message translates to:
  /// **'Your {plan} plan was cancelled.'**
  String planWasCancelled(String plan);

  /// No description provided for @planWasEnded.
  ///
  /// In en, this message translates to:
  /// **'Your {plan} plan ended on {date}.'**
  String planWasEnded(String plan, String date);

  /// No description provided for @aiOnlyUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Only your AI is used up. You can still do everything in your plan yourself, by hand.'**
  String get aiOnlyUsedUp;

  /// No description provided for @aiActionsUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Only your AI actions are used up. You can still ask Vi questions, and do everything in your plan yourself, by hand.'**
  String get aiActionsUsedUp;

  /// No description provided for @aiResets.
  ///
  /// In en, this message translates to:
  /// **'AI resets on {date}. Upgrade for more AI.'**
  String aiResets(String date);

  /// No description provided for @aiResetsTop.
  ///
  /// In en, this message translates to:
  /// **'AI resets on {date}.'**
  String aiResetsTop(String date);

  /// No description provided for @firmPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Your firm\'s plan'**
  String get firmPlanTitle;

  /// No description provided for @firmPlanYourFirm.
  ///
  /// In en, this message translates to:
  /// **'Your firm'**
  String get firmPlanYourFirm;

  /// No description provided for @firmPlanPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get firmPlanPaused;

  /// No description provided for @firmPlanNote.
  ///
  /// In en, this message translates to:
  /// **'{firm} looks after your AskVi plan. Ask them if you need more.'**
  String firmPlanNote(String firm);

  /// No description provided for @upgradePlan.
  ///
  /// In en, this message translates to:
  /// **'Upgrade plan'**
  String get upgradePlan;

  /// No description provided for @upgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade your plan'**
  String get upgradeTitle;

  /// No description provided for @upgradeBody.
  ///
  /// In en, this message translates to:
  /// **'Plans cannot be changed in the app. Please upgrade on the AskVi website:'**
  String get upgradeBody;

  /// No description provided for @upgradeStep1.
  ///
  /// In en, this message translates to:
  /// **'Open askvi.ae in your browser.'**
  String get upgradeStep1;

  /// No description provided for @upgradeStep2.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the same account you use here.'**
  String get upgradeStep2;

  /// No description provided for @upgradeStep3.
  ///
  /// In en, this message translates to:
  /// **'Open Billing and choose your plan.'**
  String get upgradeStep3;

  /// No description provided for @upgradeAfter.
  ///
  /// In en, this message translates to:
  /// **'Your new plan then works in the app too.'**
  String get upgradeAfter;

  /// No description provided for @celebrateTitle.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! Business is yours, free'**
  String get celebrateTitle;

  /// No description provided for @celebrateBody.
  ///
  /// In en, this message translates to:
  /// **'{company} has AskVi Business (AED 199 a month) free until {date}. No card needed. Explore everything:'**
  String celebrateBody(String company, String date);

  /// No description provided for @celebrateBadge.
  ///
  /// In en, this message translates to:
  /// **'Free for 30 days'**
  String get celebrateBadge;

  /// No description provided for @celebrateF1.
  ///
  /// In en, this message translates to:
  /// **'Unlimited invoices, VAT and reports'**
  String get celebrateF1;

  /// No description provided for @celebrateF2.
  ///
  /// In en, this message translates to:
  /// **'Payroll and WPS for 5 employees'**
  String get celebrateF2;

  /// No description provided for @celebrateF3.
  ///
  /// In en, this message translates to:
  /// **'Sarah, Akash and Raya: 500 AI requests a month'**
  String get celebrateF3;

  /// No description provided for @celebrateF4.
  ///
  /// In en, this message translates to:
  /// **'AI bank reconciliation for 3 accounts'**
  String get celebrateF4;

  /// No description provided for @celebrateF5.
  ///
  /// In en, this message translates to:
  /// **'5 users and 10 GB of documents'**
  String get celebrateF5;

  /// No description provided for @startExploring.
  ///
  /// In en, this message translates to:
  /// **'Start exploring'**
  String get startExploring;

  /// No description provided for @ncEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AskVi'**
  String get ncEyebrow;

  /// No description provided for @ncTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s set up your company'**
  String get ncTitle;

  /// No description provided for @ncLede.
  ///
  /// In en, this message translates to:
  /// **'You have not added a company yet. Add your company details to explore every feature: Books, VAT, payroll and your AI team.'**
  String get ncLede;

  /// No description provided for @ncOffer.
  ///
  /// In en, this message translates to:
  /// **'AskVi Business free for 30 days (AED 199 a month) starts when you add your company. No card needed.'**
  String get ncOffer;

  /// No description provided for @ncAddCompany.
  ///
  /// In en, this message translates to:
  /// **'Add my company'**
  String get ncAddCompany;

  /// No description provided for @ncNewCompany.
  ///
  /// In en, this message translates to:
  /// **'Start a new UAE company'**
  String get ncNewCompany;

  /// No description provided for @ncNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Everything fills in once your company is added.'**
  String get ncNothingYet;

  /// No description provided for @ncCompanies.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get ncCompanies;

  /// No description provided for @ncInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get ncInvoices;

  /// No description provided for @ncEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get ncEmployees;

  /// No description provided for @ncStep1.
  ///
  /// In en, this message translates to:
  /// **'Add your company'**
  String get ncStep1;

  /// No description provided for @ncStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Scan your trade licence and Vi reads the details, or type them in. About five minutes.'**
  String get ncStep1Body;

  /// No description provided for @ncStep2.
  ///
  /// In en, this message translates to:
  /// **'Explore Books and payroll'**
  String get ncStep2;

  /// No description provided for @ncStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Send invoices, track VAT, run payroll and WPS.'**
  String get ncStep2Body;

  /// No description provided for @ncStep3.
  ///
  /// In en, this message translates to:
  /// **'Meet your AI team'**
  String get ncStep3;

  /// No description provided for @ncStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Sarah keeps you compliant, Akash does the accounting and Raya runs payroll.'**
  String get ncStep3Body;

  /// No description provided for @ncStartNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get ncStartNow;

  /// No description provided for @ncAskFirst.
  ///
  /// In en, this message translates to:
  /// **'Ask Vi a question first'**
  String get ncAskFirst;

  /// No description provided for @deleteDraft.
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get deleteDraft;

  /// No description provided for @deleteDraftConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this draft invoice? It was never issued, so your books do not change. You cannot undo this.'**
  String get deleteDraftConfirm;

  /// No description provided for @draftDeleted.
  ///
  /// In en, this message translates to:
  /// **'Draft deleted. Your books did not change.'**
  String get draftDeleted;

  /// No description provided for @editDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get editDetails;

  /// No description provided for @deleteCompany.
  ///
  /// In en, this message translates to:
  /// **'Delete company'**
  String get deleteCompany;

  /// No description provided for @deleteCompanyIntro.
  ///
  /// In en, this message translates to:
  /// **'Added this company by mistake? You can delete it while nothing has been added to it yet.'**
  String get deleteCompanyIntro;

  /// No description provided for @deleteCompanyBlocked.
  ///
  /// In en, this message translates to:
  /// **'This company cannot be deleted here because it has {reasons}. You can still edit its details. Contact AskVi support if it should be removed.'**
  String deleteCompanyBlocked(String reasons);

  /// No description provided for @deleteCompanyConfirm.
  ///
  /// In en, this message translates to:
  /// **'This removes {company} from AskVi. Type the company name to confirm.'**
  String deleteCompanyConfirm(String company);

  /// No description provided for @companyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Company deleted.'**
  String get companyDeleted;

  /// No description provided for @companySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get companySaved;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox brief'**
  String get inboxTitle;

  /// No description provided for @inboxHand.
  ///
  /// In en, this message translates to:
  /// **'Vi reads your email'**
  String get inboxHand;

  /// No description provided for @inboxLede.
  ///
  /// In en, this message translates to:
  /// **'Every morning at 8:00 Dubai time, Vi reads your new email and tells you what needs you. Read only: Vi never sends, deletes or moves email.'**
  String get inboxLede;

  /// No description provided for @inboxUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Part of AskVi Business and Business Plus'**
  String get inboxUpgrade;

  /// No description provided for @inboxConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect mailbox'**
  String get inboxConnect;

  /// No description provided for @inboxConnecting.
  ///
  /// In en, this message translates to:
  /// **'Checking the mailbox…'**
  String get inboxConnecting;

  /// No description provided for @inboxEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get inboxEmail;

  /// No description provided for @inboxService.
  ///
  /// In en, this message translates to:
  /// **'Email service'**
  String get inboxService;

  /// No description provided for @inboxPassword.
  ///
  /// In en, this message translates to:
  /// **'Password or app password'**
  String get inboxPassword;

  /// No description provided for @inboxServer.
  ///
  /// In en, this message translates to:
  /// **'IMAP server'**
  String get inboxServer;

  /// No description provided for @inboxPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get inboxPort;

  /// No description provided for @inboxLogin.
  ///
  /// In en, this message translates to:
  /// **'Login name (only if different)'**
  String get inboxLogin;

  /// No description provided for @inboxConsent.
  ///
  /// In en, this message translates to:
  /// **'I allow Vi to read new email in this mailbox every morning, read only, to write my brief. Vi never sends, deletes or moves email. Only the brief is kept. I can disconnect at any time.'**
  String get inboxConsent;

  /// No description provided for @inboxConnected.
  ///
  /// In en, this message translates to:
  /// **'Mailbox connected. Your first brief comes tomorrow at 8:00, or tap Check now.'**
  String get inboxConnected;

  /// No description provided for @inboxCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get inboxCheckNow;

  /// No description provided for @inboxChecking.
  ///
  /// In en, this message translates to:
  /// **'Vi is reading your email…'**
  String get inboxChecking;

  /// No description provided for @inboxDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get inboxDisconnect;

  /// No description provided for @inboxDisconnectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop Vi reading {email} and delete the saved password?'**
  String inboxDisconnectConfirm(String email);

  /// No description provided for @inboxFirstSoon.
  ///
  /// In en, this message translates to:
  /// **'Your first brief is on its way. Vi makes it every morning before 8:00.'**
  String get inboxFirstSoon;

  /// No description provided for @inboxNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing that needs you.'**
  String get inboxNothing;

  /// No description provided for @inboxNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get inboxNeedsAttention;

  /// No description provided for @inboxConnectedBadge.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get inboxConnectedBadge;

  /// No description provided for @inboxEmailsRead.
  ///
  /// In en, this message translates to:
  /// **'{count} new emails read'**
  String inboxEmailsRead(int count);

  /// No description provided for @inboxDraftReply.
  ///
  /// In en, this message translates to:
  /// **'Draft reply with Vi'**
  String get inboxDraftReply;

  /// No description provided for @inboxAddBill.
  ///
  /// In en, this message translates to:
  /// **'Add bill to Books'**
  String get inboxAddBill;

  /// No description provided for @inboxAddDeadline.
  ///
  /// In en, this message translates to:
  /// **'Add a deadline'**
  String get inboxAddDeadline;

  /// No description provided for @inboxUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get inboxUrgent;

  /// No description provided for @inboxToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get inboxToday;

  /// No description provided for @inboxSafety.
  ///
  /// In en, this message translates to:
  /// **'Read only. Vi keeps this short brief, not your emails, and nothing is sent or added to Books until you tap a button.'**
  String get inboxSafety;

  /// No description provided for @catCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get catCustomer;

  /// No description provided for @catMoney.
  ///
  /// In en, this message translates to:
  /// **'Bills and payments'**
  String get catMoney;

  /// No description provided for @catGovernment.
  ///
  /// In en, this message translates to:
  /// **'Government and compliance'**
  String get catGovernment;

  /// No description provided for @catStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff and payroll'**
  String get catStaff;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @viApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get viApprove;

  /// No description provided for @viAttachUploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get viAttachUploadFile;

  /// No description provided for @viAttachTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get viAttachTakePhoto;

  /// No description provided for @viAttachUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload photo'**
  String get viAttachUploadPhoto;

  /// No description provided for @viAttachFromDocs.
  ///
  /// In en, this message translates to:
  /// **'From your AskVi documents'**
  String get viAttachFromDocs;

  /// No description provided for @viDocsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your AskVi documents'**
  String get viDocsTitle;

  /// No description provided for @viDocsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search documents'**
  String get viDocsSearch;

  /// No description provided for @viDocsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get viDocsAll;

  /// No description provided for @viDocsLicence.
  ///
  /// In en, this message translates to:
  /// **'Licence'**
  String get viDocsLicence;

  /// No description provided for @viDocsIds.
  ///
  /// In en, this message translates to:
  /// **'Passports & IDs'**
  String get viDocsIds;

  /// No description provided for @viDocsContracts.
  ///
  /// In en, this message translates to:
  /// **'Contracts'**
  String get viDocsContracts;

  /// No description provided for @viDocsTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get viDocsTax;

  /// No description provided for @viDocsOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get viDocsOther;

  /// No description provided for @viDocsNone.
  ///
  /// In en, this message translates to:
  /// **'No documents match.'**
  String get viDocsNone;

  /// No description provided for @viDocsAttach.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Attach} =1{Attach 1 document} other{Attach {count} documents}}'**
  String viDocsAttach(int count);

  /// No description provided for @viDocsAttaching.
  ///
  /// In en, this message translates to:
  /// **'Attaching…'**
  String get viDocsAttaching;

  /// No description provided for @viAttachMenu.
  ///
  /// In en, this message translates to:
  /// **'Add files or photos'**
  String get viAttachMenu;

  /// No description provided for @viReport.
  ///
  /// In en, this message translates to:
  /// **'Report this answer'**
  String get viReport;

  /// No description provided for @viReportWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong or misleading'**
  String get viReportWrong;

  /// No description provided for @viReportOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive or harmful'**
  String get viReportOffensive;

  /// No description provided for @viReportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get viReportOther;

  /// No description provided for @viReportNote.
  ///
  /// In en, this message translates to:
  /// **'What was wrong? (optional)'**
  String get viReportNote;

  /// No description provided for @viReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get viReportSend;

  /// No description provided for @viReportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks, the AskVi team will look at this answer.'**
  String get viReportThanks;

  /// No description provided for @navCreditNotes.
  ///
  /// In en, this message translates to:
  /// **'Credit notes'**
  String get navCreditNotes;

  /// No description provided for @navPaymentsIn.
  ///
  /// In en, this message translates to:
  /// **'Payments received'**
  String get navPaymentsIn;

  /// No description provided for @navPaymentsOut.
  ///
  /// In en, this message translates to:
  /// **'Payments made'**
  String get navPaymentsOut;

  /// No description provided for @navSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get navSuppliers;

  /// No description provided for @navVendorCredits.
  ///
  /// In en, this message translates to:
  /// **'Supplier credits'**
  String get navVendorCredits;

  /// No description provided for @navChart.
  ///
  /// In en, this message translates to:
  /// **'Chart of accounts'**
  String get navChart;

  /// No description provided for @navLedger.
  ///
  /// In en, this message translates to:
  /// **'General ledger'**
  String get navLedger;

  /// No description provided for @navReconcile.
  ///
  /// In en, this message translates to:
  /// **'Reconcile'**
  String get navReconcile;

  /// No description provided for @navPayrollReports.
  ///
  /// In en, this message translates to:
  /// **'Payroll reports'**
  String get navPayrollReports;

  /// No description provided for @navReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get navReminders;

  /// No description provided for @navBooksSettings.
  ///
  /// In en, this message translates to:
  /// **'Books settings'**
  String get navBooksSettings;

  /// No description provided for @navSecurity.
  ///
  /// In en, this message translates to:
  /// **'Sign-in security'**
  String get navSecurity;

  /// No description provided for @navApiKeys.
  ///
  /// In en, this message translates to:
  /// **'API keys'**
  String get navApiKeys;

  /// No description provided for @payDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly draft'**
  String get payDraftTitle;

  /// No description provided for @payDraftBody.
  ///
  /// In en, this message translates to:
  /// **'On this day each month AskVi prepares the payroll draft and emails the owner and payroll admin. Nothing is approved or paid automatically.'**
  String get payDraftBody;

  /// No description provided for @payDraftDay.
  ///
  /// In en, this message translates to:
  /// **'Day of the month (1 to 28)'**
  String get payDraftDay;

  /// No description provided for @payDraftOffHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to turn it off.'**
  String get payDraftOffHelp;

  /// No description provided for @payDraftSave.
  ///
  /// In en, this message translates to:
  /// **'Save draft day'**
  String get payDraftSave;

  /// No description provided for @payPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get payPaidBy;

  /// No description provided for @payGrossMonthly.
  ///
  /// In en, this message translates to:
  /// **'Gross monthly'**
  String get payGrossMonthly;

  /// No description provided for @payViewOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the payroll owner or payroll admin can change employees.'**
  String get payViewOnly;

  /// No description provided for @payEmployeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get payEmployeeTitle;

  /// No description provided for @payMissingWps.
  ///
  /// In en, this message translates to:
  /// **'Missing WPS details'**
  String get payMissingWps;

  /// No description provided for @payMissingWpsNote.
  ///
  /// In en, this message translates to:
  /// **'Cannot go into the WPS file'**
  String get payMissingWpsNote;

  /// No description provided for @payBlocked.
  ///
  /// In en, this message translates to:
  /// **'Cannot be paid in Stage 1'**
  String get payBlocked;

  /// No description provided for @payBlockedNote.
  ///
  /// In en, this message translates to:
  /// **'Not yet supported'**
  String get payBlockedNote;

  /// No description provided for @payRepRun.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get payRepRun;

  /// No description provided for @payRepCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare with (variance)'**
  String get payRepCompare;

  /// No description provided for @payRepNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get payRepNone;

  /// No description provided for @payRepDraftRun.
  ///
  /// In en, this message translates to:
  /// **'{month} · v{version} (draft)'**
  String payRepDraftRun(String month, int version);

  /// No description provided for @payRepRunLabel.
  ///
  /// In en, this message translates to:
  /// **'{month} · v{version}'**
  String payRepRunLabel(String month, int version);

  /// No description provided for @payRepDraftWarn.
  ///
  /// In en, this message translates to:
  /// **'This payroll is not approved. Reports are marked DRAFT and may change.'**
  String get payRepDraftWarn;

  /// No description provided for @payRepSummary.
  ///
  /// In en, this message translates to:
  /// **'Monthly payroll summary'**
  String get payRepSummary;

  /// No description provided for @payRepEmployeesPaid.
  ///
  /// In en, this message translates to:
  /// **'Employees paid'**
  String get payRepEmployeesPaid;

  /// No description provided for @payRepBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic salaries'**
  String get payRepBasic;

  /// No description provided for @payRepAllowances.
  ///
  /// In en, this message translates to:
  /// **'Recurring allowances'**
  String get payRepAllowances;

  /// No description provided for @payRepGrossRegular.
  ///
  /// In en, this message translates to:
  /// **'Gross regular salary'**
  String get payRepGrossRegular;

  /// No description provided for @payRepOvertime.
  ///
  /// In en, this message translates to:
  /// **'Overtime'**
  String get payRepOvertime;

  /// No description provided for @payRepBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonuses'**
  String get payRepBonus;

  /// No description provided for @payRepExtras.
  ///
  /// In en, this message translates to:
  /// **'Additional payments'**
  String get payRepExtras;

  /// No description provided for @payRepUnpaidLeave.
  ///
  /// In en, this message translates to:
  /// **'Unpaid leave deductions'**
  String get payRepUnpaidLeave;

  /// No description provided for @payRepAuthorised.
  ///
  /// In en, this message translates to:
  /// **'Authorised deductions'**
  String get payRepAuthorised;

  /// No description provided for @payRepTotalDeductions.
  ///
  /// In en, this message translates to:
  /// **'Total deductions'**
  String get payRepTotalDeductions;

  /// No description provided for @payRepNet.
  ///
  /// In en, this message translates to:
  /// **'Net payroll'**
  String get payRepNet;

  /// No description provided for @payRepDue.
  ///
  /// In en, this message translates to:
  /// **'Wages due date'**
  String get payRepDue;

  /// No description provided for @payRepVariance.
  ///
  /// In en, this message translates to:
  /// **'Salary variance'**
  String get payRepVariance;

  /// No description provided for @payRepVs.
  ///
  /// In en, this message translates to:
  /// **'{now} vs {before}'**
  String payRepVs(String now, String before);

  /// No description provided for @payRepChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get payRepChange;

  /// No description provided for @payRepNewPerson.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get payRepNewPerson;

  /// No description provided for @payRepTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get payRepTotal;

  /// No description provided for @payRepNoChange.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get payRepNoChange;

  /// No description provided for @payDrvJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get payDrvJoined;

  /// No description provided for @payDrvNotInCurrent.
  ///
  /// In en, this message translates to:
  /// **'Not in current'**
  String get payDrvNotInCurrent;

  /// No description provided for @payDrvSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary change'**
  String get payDrvSalary;

  /// No description provided for @payDrvOvertime.
  ///
  /// In en, this message translates to:
  /// **'Overtime'**
  String get payDrvOvertime;

  /// No description provided for @payDrvUnpaidLeave.
  ///
  /// In en, this message translates to:
  /// **'Unpaid leave'**
  String get payDrvUnpaidLeave;

  /// No description provided for @payDrvBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get payDrvBonus;

  /// No description provided for @payRepFiles.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get payRepFiles;

  /// No description provided for @payRepFilesNote.
  ///
  /// In en, this message translates to:
  /// **'Every export is recorded in the audit log. The WPS file itself is downloaded from WPS & payments.'**
  String get payRepFilesNote;

  /// No description provided for @payRepCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get payRepCsv;

  /// No description provided for @payRepApproveFirst.
  ///
  /// In en, this message translates to:
  /// **'Approve first'**
  String get payRepApproveFirst;

  /// No description provided for @payRepNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get payRepNotYet;

  /// No description provided for @payRepNoRuns.
  ///
  /// In en, this message translates to:
  /// **'No payroll runs yet'**
  String get payRepNoRuns;

  /// No description provided for @payRepNoRunsBody.
  ///
  /// In en, this message translates to:
  /// **'Payslips and reports appear once a month has been run.'**
  String get payRepNoRunsBody;

  /// No description provided for @payRepAllPayslips.
  ///
  /// In en, this message translates to:
  /// **'All payslips'**
  String get payRepAllPayslips;

  /// No description provided for @payExpSummary.
  ///
  /// In en, this message translates to:
  /// **'Monthly payroll summary'**
  String get payExpSummary;

  /// No description provided for @payExpSummarySub.
  ///
  /// In en, this message translates to:
  /// **'Totals by component for management'**
  String get payExpSummarySub;

  /// No description provided for @payExpSalary.
  ///
  /// In en, this message translates to:
  /// **'Employee salary breakdown'**
  String get payExpSalary;

  /// No description provided for @payExpSalarySub.
  ///
  /// In en, this message translates to:
  /// **'Basic, allowances, overtime, bonus, deductions and net'**
  String get payExpSalarySub;

  /// No description provided for @payExpBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer instruction summary'**
  String get payExpBank;

  /// No description provided for @payExpBankSub.
  ///
  /// In en, this message translates to:
  /// **'Who to pay, IBAN, routing code and amount. Contains bank details.'**
  String get payExpBankSub;

  /// No description provided for @payExpWps.
  ///
  /// In en, this message translates to:
  /// **'WPS file validation report'**
  String get payExpWps;

  /// No description provided for @payExpWpsSub.
  ///
  /// In en, this message translates to:
  /// **'Identifier, IBAN, routing and total checks'**
  String get payExpWpsSub;

  /// No description provided for @payExpStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment status report'**
  String get payExpStatus;

  /// No description provided for @payExpStatusSub.
  ///
  /// In en, this message translates to:
  /// **'Per-employee reported, verified and unpaid status'**
  String get payExpStatusSub;

  /// No description provided for @payExpUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid and partially paid employees'**
  String get payExpUnpaid;

  /// No description provided for @payExpUnpaidSub.
  ///
  /// In en, this message translates to:
  /// **'Across all approved payrolls'**
  String get payExpUnpaidSub;

  /// No description provided for @payExpVariance.
  ///
  /// In en, this message translates to:
  /// **'Salary variance report'**
  String get payExpVariance;

  /// No description provided for @payExpVarianceSub.
  ///
  /// In en, this message translates to:
  /// **'Needs a second payroll'**
  String get payExpVarianceSub;

  /// No description provided for @payExpGratuity.
  ///
  /// In en, this message translates to:
  /// **'Gratuity liability'**
  String get payExpGratuity;

  /// No description provided for @payExpGratuitySub.
  ///
  /// In en, this message translates to:
  /// **'Estimated as of today, federal scheme'**
  String get payExpGratuitySub;

  /// No description provided for @payExpJournal.
  ///
  /// In en, this message translates to:
  /// **'Payroll journals'**
  String get payExpJournal;

  /// No description provided for @payExpJournalSub.
  ///
  /// In en, this message translates to:
  /// **'Every journal line'**
  String get payExpJournalSub;

  /// No description provided for @payExpAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit trail'**
  String get payExpAudit;

  /// No description provided for @payExpAuditSub.
  ///
  /// In en, this message translates to:
  /// **'Every action, newest first'**
  String get payExpAuditSub;

  /// No description provided for @viDeleteChat.
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get viDeleteChat;

  /// No description provided for @viDeleteChatBody.
  ///
  /// In en, this message translates to:
  /// **'This chat and its messages will be deleted from the app and the website. This cannot be undone.'**
  String get viDeleteChatBody;

  /// No description provided for @viChatDeleted.
  ///
  /// In en, this message translates to:
  /// **'Chat deleted.'**
  String get viChatDeleted;

  /// No description provided for @viWorkedSteps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Worked through 1 step} other{Worked through {count} steps}}'**
  String viWorkedSteps(int count);

  /// No description provided for @salesAddDiscount.
  ///
  /// In en, this message translates to:
  /// **'Add a discount'**
  String get salesAddDiscount;

  /// No description provided for @salesWholeQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantities must be whole numbers, as on the website.'**
  String get salesWholeQuantity;

  /// No description provided for @salesPreparingPdf.
  ///
  /// In en, this message translates to:
  /// **'Preparing your PDF. This takes a few seconds.'**
  String get salesPreparingPdf;

  /// No description provided for @salesQuoteSubject.
  ///
  /// In en, this message translates to:
  /// **'Quotation {number} · {company}'**
  String salesQuoteSubject(String number, String company);

  /// No description provided for @salesQuoteEmailNote.
  ///
  /// In en, this message translates to:
  /// **'This is a quote only. It is not an invoice and does not post revenue, receivables or VAT.'**
  String get salesQuoteEmailNote;

  /// No description provided for @salesNoCreditNotes.
  ///
  /// In en, this message translates to:
  /// **'No credit notes yet'**
  String get salesNoCreditNotes;

  /// No description provided for @salesNoCreditNotesBody.
  ///
  /// In en, this message translates to:
  /// **'To issue one, open an issued invoice and choose Credit note.'**
  String get salesNoCreditNotesBody;

  /// No description provided for @salesIssued.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get salesIssued;

  /// No description provided for @salesAgainstInvoice.
  ///
  /// In en, this message translates to:
  /// **'Against {number}'**
  String salesAgainstInvoice(String number);

  /// No description provided for @salesOpenInvoice.
  ///
  /// In en, this message translates to:
  /// **'Open the invoice'**
  String get salesOpenInvoice;

  /// No description provided for @salesNoPaymentsIn.
  ///
  /// In en, this message translates to:
  /// **'No payments received yet'**
  String get salesNoPaymentsIn;

  /// No description provided for @salesNoPaymentsInBody.
  ///
  /// In en, this message translates to:
  /// **'Record a payment on an issued invoice.'**
  String get salesNoPaymentsInBody;

  /// No description provided for @salesNoPaymentsOut.
  ///
  /// In en, this message translates to:
  /// **'No payments made yet'**
  String get salesNoPaymentsOut;

  /// No description provided for @salesNoPaymentsOutBody.
  ///
  /// In en, this message translates to:
  /// **'Record a payment on a bill.'**
  String get salesNoPaymentsOutBody;

  /// No description provided for @salesCustomersOwe.
  ///
  /// In en, this message translates to:
  /// **'Customers still owe'**
  String get salesCustomersOwe;

  /// No description provided for @salesYouStillOwe.
  ///
  /// In en, this message translates to:
  /// **'You still owe'**
  String get salesYouStillOwe;

  /// No description provided for @salesAppliedTo.
  ///
  /// In en, this message translates to:
  /// **'Applied to'**
  String get salesAppliedTo;

  /// No description provided for @salesMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get salesMethod;

  /// No description provided for @salesAddSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add supplier'**
  String get salesAddSupplier;

  /// No description provided for @salesEditSupplier.
  ///
  /// In en, this message translates to:
  /// **'Edit supplier'**
  String get salesEditSupplier;

  /// No description provided for @salesNoSuppliers.
  ///
  /// In en, this message translates to:
  /// **'No suppliers yet'**
  String get salesNoSuppliers;

  /// No description provided for @salesUsualCategory.
  ///
  /// In en, this message translates to:
  /// **'Usual expense category'**
  String get salesUsualCategory;

  /// No description provided for @salesNoSupplierCredits.
  ///
  /// In en, this message translates to:
  /// **'No supplier credits yet'**
  String get salesNoSupplierCredits;

  /// No description provided for @salesNoSupplierCreditsBody.
  ///
  /// In en, this message translates to:
  /// **'Post a bill first, then record the supplier\'s credit against it.'**
  String get salesNoSupplierCreditsBody;

  /// No description provided for @salesNewSupplierCredit.
  ///
  /// In en, this message translates to:
  /// **'New supplier credit'**
  String get salesNewSupplierCredit;

  /// No description provided for @salesSupplierCreditIntro.
  ///
  /// In en, this message translates to:
  /// **'Credits your suppliers give you. A credit lowers a posted bill, its cost and the VAT you claimed.'**
  String get salesSupplierCreditIntro;

  /// No description provided for @salesBillLabel.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get salesBillLabel;

  /// No description provided for @salesExpenseAccount.
  ///
  /// In en, this message translates to:
  /// **'Expense account'**
  String get salesExpenseAccount;

  /// No description provided for @salesSupplierCreditDone.
  ///
  /// In en, this message translates to:
  /// **'Supplier credit recorded.'**
  String get salesSupplierCreditDone;

  /// No description provided for @salesSupplierCreditConfirm.
  ///
  /// In en, this message translates to:
  /// **'Record this supplier credit?'**
  String get salesSupplierCreditConfirm;

  /// No description provided for @salesSupplierCreditConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} comes off this bill. A posted credit cannot be edited.'**
  String salesSupplierCreditConfirmBody(String amount);

  /// No description provided for @salesNoOpenBills.
  ///
  /// In en, this message translates to:
  /// **'No bills have a balance to credit.'**
  String get salesNoOpenBills;

  /// No description provided for @salesSeveralReceipts.
  ///
  /// In en, this message translates to:
  /// **'Several receipts'**
  String get salesSeveralReceipts;

  /// No description provided for @salesBulkIntro.
  ///
  /// In en, this message translates to:
  /// **'Add receipts one at a time. Each is read, then saved as a draft expense for you to check before it goes into the books.'**
  String get salesBulkIntro;

  /// No description provided for @salesAddReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add a receipt'**
  String get salesAddReceipt;

  /// No description provided for @salesSaveDrafts.
  ///
  /// In en, this message translates to:
  /// **'Save {count} as drafts'**
  String salesSaveDrafts(int count);

  /// No description provided for @salesReceiptIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The supplier, receipt number or amount could not be read. Add this one on its own.'**
  String get salesReceiptIncomplete;

  /// No description provided for @salesBulkSaved.
  ///
  /// In en, this message translates to:
  /// **'{count} saved. Check each one, then record it in the books.'**
  String salesBulkSaved(int count);

  /// No description provided for @salesNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get salesNotSaved;

  /// No description provided for @compRenewed.
  ///
  /// In en, this message translates to:
  /// **'I have already renewed'**
  String get compRenewed;

  /// No description provided for @compPausedNote.
  ///
  /// In en, this message translates to:
  /// **'You told us this is renewed. Reminders are paused while our team checks. Upload the new document so the date can be updated.'**
  String get compPausedNote;

  /// No description provided for @compRenewedTitle.
  ///
  /// In en, this message translates to:
  /// **'Already renewed?'**
  String get compRenewedTitle;

  /// No description provided for @compRenewedBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders for this date stop while our team checks. Upload the new document so the date can be updated.'**
  String get compRenewedBody;

  /// No description provided for @compAskHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask your provider for a quote'**
  String get compAskHelp;

  /// No description provided for @remTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders before anything expires.'**
  String get remTitle;

  /// No description provided for @remSub.
  ///
  /// In en, this message translates to:
  /// **'Dates for the companies you own or follow.'**
  String get remSub;

  /// No description provided for @remNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get remNoneTitle;

  /// No description provided for @remNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders are shown to company owners and the people they choose.'**
  String get remNoneBody;

  /// No description provided for @remOpenDates.
  ///
  /// In en, this message translates to:
  /// **'Open dates'**
  String get remOpenDates;

  /// No description provided for @remNoDates.
  ///
  /// In en, this message translates to:
  /// **'No open dates are recorded.'**
  String get remNoDates;

  /// No description provided for @remEmailKinds.
  ///
  /// In en, this message translates to:
  /// **'Which reminders to email me'**
  String get remEmailKinds;

  /// No description provided for @remSaveChoices.
  ///
  /// In en, this message translates to:
  /// **'Save choices'**
  String get remSaveChoices;

  /// No description provided for @remKindsNote.
  ///
  /// In en, this message translates to:
  /// **'Applies while reminder emails are on in Settings.'**
  String get remKindsNote;

  /// No description provided for @remTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Also email these people about {company}'**
  String remTeamTitle(String company);

  /// No description provided for @remSavePeople.
  ///
  /// In en, this message translates to:
  /// **'Save people'**
  String get remSavePeople;

  /// No description provided for @remTeamNote.
  ///
  /// In en, this message translates to:
  /// **'Each person must also switch on reminder emails in their own settings.'**
  String get remTeamNote;

  /// No description provided for @pplEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get pplEmployees;

  /// No description provided for @pplWindowAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get pplWindowAll;

  /// No description provided for @pplWindowDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String pplWindowDays(int days);

  /// No description provided for @pplNoEmployees.
  ///
  /// In en, this message translates to:
  /// **'No employees yet'**
  String get pplNoEmployees;

  /// No description provided for @pplNoEmployeesBody.
  ///
  /// In en, this message translates to:
  /// **'Visa, Emirates ID and labour card expiries appear here once employees are added.'**
  String get pplNoEmployeesBody;

  /// No description provided for @pplNoExpiries.
  ///
  /// In en, this message translates to:
  /// **'No expiries in this window'**
  String get pplNoExpiries;

  /// No description provided for @pplNoExpiriesBody.
  ///
  /// In en, this message translates to:
  /// **'Visa, Emirates ID and labour card expiries appear here once they are recorded.'**
  String get pplNoExpiriesBody;

  /// No description provided for @pplPassport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get pplPassport;

  /// No description provided for @pplVisa.
  ///
  /// In en, this message translates to:
  /// **'Residence visa'**
  String get pplVisa;

  /// No description provided for @pplEid.
  ///
  /// In en, this message translates to:
  /// **'Emirates ID'**
  String get pplEid;

  /// No description provided for @pplNotApplicable.
  ///
  /// In en, this message translates to:
  /// **'Not applicable'**
  String get pplNotApplicable;

  /// No description provided for @pplNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get pplNotProvided;

  /// No description provided for @pplOnFile.
  ///
  /// In en, this message translates to:
  /// **'On file'**
  String get pplOnFile;

  /// No description provided for @pplExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String pplExpires(String date);

  /// No description provided for @pplNoConfirmedExpiry.
  ///
  /// In en, this message translates to:
  /// **'No confirmed expiry'**
  String get pplNoConfirmedExpiry;

  /// No description provided for @pplIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get pplIdentity;

  /// No description provided for @pplNationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get pplNationality;

  /// No description provided for @pplDob.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get pplDob;

  /// No description provided for @pplRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Role in the company'**
  String get pplRoleTitle;

  /// No description provided for @pplEmployment.
  ///
  /// In en, this message translates to:
  /// **'Employment'**
  String get pplEmployment;

  /// No description provided for @pplNotEmployee.
  ///
  /// In en, this message translates to:
  /// **'Not an employee'**
  String get pplNotEmployee;

  /// No description provided for @pplNoRoles.
  ///
  /// In en, this message translates to:
  /// **'No roles recorded'**
  String get pplNoRoles;

  /// No description provided for @pplCorporate.
  ///
  /// In en, this message translates to:
  /// **'Corporate entity'**
  String get pplCorporate;

  /// No description provided for @pplInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get pplInactive;

  /// No description provided for @pplEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get pplEnded;

  /// No description provided for @pplPassportExpiry.
  ///
  /// In en, this message translates to:
  /// **'Passport expiry'**
  String get pplPassportExpiry;

  /// No description provided for @pplVisaExpiry.
  ///
  /// In en, this message translates to:
  /// **'Residence visa expiry'**
  String get pplVisaExpiry;

  /// No description provided for @pplEidExpiry.
  ///
  /// In en, this message translates to:
  /// **'Emirates ID expiry'**
  String get pplEidExpiry;

  /// No description provided for @homeOwedToYou.
  ///
  /// In en, this message translates to:
  /// **'Who owes you'**
  String get homeOwedToYou;

  /// No description provided for @homeYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get homeYouOwe;

  /// No description provided for @homeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get homeCash;

  /// No description provided for @homeProfitYear.
  ///
  /// In en, this message translates to:
  /// **'Profit this year'**
  String get homeProfitYear;

  /// No description provided for @homeMoneyNote.
  ///
  /// In en, this message translates to:
  /// **'{company}, posted books'**
  String homeMoneyNote(String company);

  /// No description provided for @homeMoneyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Opens when Books has entries'**
  String get homeMoneyEmpty;

  /// No description provided for @homeMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get homeMoneyTitle;

  /// No description provided for @coRenewSoon.
  ///
  /// In en, this message translates to:
  /// **'Renew soon'**
  String get coRenewSoon;

  /// No description provided for @coLicenceRenewsIn.
  ///
  /// In en, this message translates to:
  /// **'Licence renews in'**
  String get coLicenceRenewsIn;

  /// No description provided for @coLicenceExpired.
  ///
  /// In en, this message translates to:
  /// **'Licence expired'**
  String get coLicenceExpired;

  /// No description provided for @coDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String coDaysCount(int count);

  /// No description provided for @coDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String coDaysAgo(int count);

  /// No description provided for @coToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get coToday;

  /// No description provided for @coOpenRequests.
  ///
  /// In en, this message translates to:
  /// **'Open requests'**
  String get coOpenRequests;

  /// No description provided for @coLicenceStatus.
  ///
  /// In en, this message translates to:
  /// **'Licence status'**
  String get coLicenceStatus;

  /// No description provided for @docThisCompany.
  ///
  /// In en, this message translates to:
  /// **'This company'**
  String get docThisCompany;

  /// No description provided for @docAllCompanies.
  ///
  /// In en, this message translates to:
  /// **'All companies'**
  String get docAllCompanies;

  /// No description provided for @bsetProfile.
  ///
  /// In en, this message translates to:
  /// **'Business profile'**
  String get bsetProfile;

  /// No description provided for @bsetProfileNote.
  ///
  /// In en, this message translates to:
  /// **'Legal details come from your company record. To change them, update the company profile.'**
  String get bsetProfileNote;

  /// No description provided for @bsetLegalName.
  ///
  /// In en, this message translates to:
  /// **'Legal name'**
  String get bsetLegalName;

  /// No description provided for @bsetLicenceNo.
  ///
  /// In en, this message translates to:
  /// **'Trading / licence no.'**
  String get bsetLicenceNo;

  /// No description provided for @bsetJurisdiction.
  ///
  /// In en, this message translates to:
  /// **'Jurisdiction / form'**
  String get bsetJurisdiction;

  /// No description provided for @bsetIncorporated.
  ///
  /// In en, this message translates to:
  /// **'Incorporated'**
  String get bsetIncorporated;

  /// No description provided for @bsetCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get bsetCurrency;

  /// No description provided for @bsetCurrencyValue.
  ///
  /// In en, this message translates to:
  /// **'AED · UAE dirham'**
  String get bsetCurrencyValue;

  /// No description provided for @bsetContact.
  ///
  /// In en, this message translates to:
  /// **'Contact details printed on invoices'**
  String get bsetContact;

  /// No description provided for @bsetPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get bsetPhone;

  /// No description provided for @bsetDefaults.
  ///
  /// In en, this message translates to:
  /// **'Defaults for new invoices'**
  String get bsetDefaults;

  /// No description provided for @bsetDefaultsNote.
  ///
  /// In en, this message translates to:
  /// **'Used when you start a new invoice. You can still change them on each invoice.'**
  String get bsetDefaultsNote;

  /// No description provided for @bsetTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get bsetTerms;

  /// No description provided for @bsetEmirate.
  ///
  /// In en, this message translates to:
  /// **'Emirate'**
  String get bsetEmirate;

  /// No description provided for @bsetNoEmirate.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get bsetNoEmirate;

  /// No description provided for @bsetNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get bsetNotes;

  /// No description provided for @bsetNumbering.
  ///
  /// In en, this message translates to:
  /// **'Numbering'**
  String get bsetNumbering;

  /// No description provided for @bsetNextNumber.
  ///
  /// In en, this message translates to:
  /// **'Next invoice number'**
  String get bsetNextNumber;

  /// No description provided for @bsetNumberNote.
  ///
  /// In en, this message translates to:
  /// **'The final number is given when the invoice is saved to the books.'**
  String get bsetNumberNote;

  /// No description provided for @bsetVat.
  ///
  /// In en, this message translates to:
  /// **'Value Added Tax'**
  String get bsetVat;

  /// No description provided for @bsetVatRegistered.
  ///
  /// In en, this message translates to:
  /// **'VAT registered'**
  String get bsetVatRegistered;

  /// No description provided for @bsetTrn.
  ///
  /// In en, this message translates to:
  /// **'TRN'**
  String get bsetTrn;

  /// No description provided for @bsetRegisteredSince.
  ///
  /// In en, this message translates to:
  /// **'Registered since'**
  String get bsetRegisteredSince;

  /// No description provided for @bsetReturnPeriod.
  ///
  /// In en, this message translates to:
  /// **'Return period'**
  String get bsetReturnPeriod;

  /// No description provided for @bsetSalesRate.
  ///
  /// In en, this message translates to:
  /// **'Default sales rate'**
  String get bsetSalesRate;

  /// No description provided for @bsetStandardRate.
  ///
  /// In en, this message translates to:
  /// **'Standard 5%'**
  String get bsetStandardRate;

  /// No description provided for @bsetCt.
  ///
  /// In en, this message translates to:
  /// **'Corporate Tax'**
  String get bsetCt;

  /// No description provided for @bsetCtRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered for Corporate Tax'**
  String get bsetCtRegistered;

  /// No description provided for @bsetCtTrn.
  ///
  /// In en, this message translates to:
  /// **'CT TRN'**
  String get bsetCtTrn;

  /// No description provided for @bsetNotOnFile.
  ///
  /// In en, this message translates to:
  /// **'Not on file'**
  String get bsetNotOnFile;

  /// No description provided for @bsetAccounting.
  ///
  /// In en, this message translates to:
  /// **'Accounting'**
  String get bsetAccounting;

  /// No description provided for @bsetYearStarts.
  ///
  /// In en, this message translates to:
  /// **'Financial year starts'**
  String get bsetYearStarts;

  /// No description provided for @bsetYearValue.
  ///
  /// In en, this message translates to:
  /// **'1 January · locked'**
  String get bsetYearValue;

  /// No description provided for @bsetYearNote.
  ///
  /// In en, this message translates to:
  /// **'Changing it needs AskVi support'**
  String get bsetYearNote;

  /// No description provided for @bsetBaseCurrency.
  ///
  /// In en, this message translates to:
  /// **'Base currency'**
  String get bsetBaseCurrency;

  /// No description provided for @bsetBaseCurrencyNote.
  ///
  /// In en, this message translates to:
  /// **'Cannot change once journals exist'**
  String get bsetBaseCurrencyNote;

  /// No description provided for @bsetAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get bsetAppearance;

  /// No description provided for @bsetAppearanceNote.
  ///
  /// In en, this message translates to:
  /// **'Design the tax invoice. Posted amounts, VAT and journals do not change.'**
  String get bsetAppearanceNote;

  /// No description provided for @bsetTemplate.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get bsetTemplate;

  /// No description provided for @bsetColour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get bsetColour;

  /// No description provided for @bsetLogo.
  ///
  /// In en, this message translates to:
  /// **'Company logo'**
  String get bsetLogo;

  /// No description provided for @bsetNoLogo.
  ///
  /// In en, this message translates to:
  /// **'No logo yet. Invoices show your company name.'**
  String get bsetNoLogo;

  /// No description provided for @bsetSaveDesign.
  ///
  /// In en, this message translates to:
  /// **'Save company default'**
  String get bsetSaveDesign;

  /// No description provided for @bsetOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the company owner can change this.'**
  String get bsetOwnerOnly;

  /// No description provided for @bsetFields.
  ///
  /// In en, this message translates to:
  /// **'Industry and invoice fields'**
  String get bsetFields;

  /// No description provided for @bsetFieldsNote.
  ///
  /// In en, this message translates to:
  /// **'Pick your industry to add the details your customers expect, like chassis numbers, B/L numbers or project names. These never change amounts or VAT.'**
  String get bsetFieldsNote;

  /// No description provided for @bsetIndustry.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get bsetIndustry;

  /// No description provided for @bsetNoIndustry.
  ///
  /// In en, this message translates to:
  /// **'No industry pack'**
  String get bsetNoIndustry;

  /// No description provided for @bsetSuggested.
  ///
  /// In en, this message translates to:
  /// **'{name} (suggested)'**
  String bsetSuggested(String name);

  /// No description provided for @bsetOnInvoice.
  ///
  /// In en, this message translates to:
  /// **'On the invoice'**
  String get bsetOnInvoice;

  /// No description provided for @bsetOnLine.
  ///
  /// In en, this message translates to:
  /// **'On each line'**
  String get bsetOnLine;

  /// No description provided for @bsetAddField.
  ///
  /// In en, this message translates to:
  /// **'Add a field'**
  String get bsetAddField;

  /// No description provided for @bsetFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Field name'**
  String get bsetFieldLabel;

  /// No description provided for @bsetFieldWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get bsetFieldWhere;

  /// No description provided for @bsetSaveFields.
  ///
  /// In en, this message translates to:
  /// **'Save fields'**
  String get bsetSaveFields;

  /// No description provided for @bsetTooManyFields.
  ///
  /// In en, this message translates to:
  /// **'That is the most fields allowed there.'**
  String get bsetTooManyFields;

  /// No description provided for @secIntro.
  ///
  /// In en, this message translates to:
  /// **'Off unless you turn it on. When it is on, AskVi asks for a 6-digit code from your authenticator app after your email or Google sign-in, to protect your companies, documents and accounting data.'**
  String get secIntro;

  /// No description provided for @secTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification'**
  String get secTitle;

  /// No description provided for @secOn.
  ///
  /// In en, this message translates to:
  /// **'On · Authenticator connected'**
  String get secOn;

  /// No description provided for @secOff.
  ///
  /// In en, this message translates to:
  /// **'Off · not set up'**
  String get secOff;

  /// No description provided for @secSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up authenticator'**
  String get secSetUp;

  /// No description provided for @secAddBackup.
  ///
  /// In en, this message translates to:
  /// **'Add backup authenticator'**
  String get secAddBackup;

  /// No description provided for @secEnrollHelp.
  ///
  /// In en, this message translates to:
  /// **'In your authenticator app, add an account with this setup key, or open it straight in the authenticator app on this phone.'**
  String get secEnrollHelp;

  /// No description provided for @secOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open in authenticator app'**
  String get secOpenApp;

  /// No description provided for @secKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Setup key · keep private'**
  String get secKeyLabel;

  /// No description provided for @secThenCode.
  ///
  /// In en, this message translates to:
  /// **'Then enter a code below to finish. Setup is not active until that code is verified.'**
  String get secThenCode;

  /// No description provided for @secCode.
  ///
  /// In en, this message translates to:
  /// **'Authenticator code'**
  String get secCode;

  /// No description provided for @secEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable two-step verification'**
  String get secEnable;

  /// No description provided for @secEnabled.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification is on. You can add a backup authenticator below.'**
  String get secEnabled;

  /// No description provided for @secPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary · connected'**
  String get secPrimary;

  /// No description provided for @secBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup · connected'**
  String get secBackup;

  /// No description provided for @secRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove authenticator'**
  String get secRemove;

  /// No description provided for @secRemoveHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter a fresh code to confirm removal. Removing your last authenticator turns off two-step verification.'**
  String get secRemoveHelp;

  /// No description provided for @secConfirmRemove.
  ///
  /// In en, this message translates to:
  /// **'Confirm removal'**
  String get secConfirmRemove;

  /// No description provided for @secRemoved.
  ///
  /// In en, this message translates to:
  /// **'Authenticator removed.'**
  String get secRemoved;

  /// No description provided for @secDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard unfinished setup'**
  String get secDiscard;

  /// No description provided for @secCodeSix.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator.'**
  String get secCodeSix;

  /// No description provided for @secFooter.
  ///
  /// In en, this message translates to:
  /// **'Keep a backup authenticator before changing phones. Lost access? Try another enrolled authenticator; email sign-in alone cannot remove this protection.'**
  String get secFooter;

  /// No description provided for @secAuthenticatorN.
  ///
  /// In en, this message translates to:
  /// **'Authenticator {n}'**
  String secAuthenticatorN(int n);

  /// No description provided for @secCopyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy setup key'**
  String get secCopyKey;

  /// No description provided for @secCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get secCopied;

  /// No description provided for @akeyIntro.
  ///
  /// In en, this message translates to:
  /// **'Let another system send customers, invoices, expenses and employees into AskVi.'**
  String get akeyIntro;

  /// No description provided for @akeyOwnersOnly.
  ///
  /// In en, this message translates to:
  /// **'Only company owners can make keys'**
  String get akeyOwnersOnly;

  /// No description provided for @akeyOwnersOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the owner of your company to make a key, or add your own company first.'**
  String get akeyOwnersOnlyBody;

  /// No description provided for @akeyMake.
  ///
  /// In en, this message translates to:
  /// **'Make a key'**
  String get akeyMake;

  /// No description provided for @akeyMakeHelp.
  ///
  /// In en, this message translates to:
  /// **'A key works for one company only. Whatever it sends is saved as if you entered it yourself, so keep it secret. You can remove a key at any time.'**
  String get akeyMakeHelp;

  /// No description provided for @akeyCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get akeyCompany;

  /// No description provided for @akeyName.
  ///
  /// In en, this message translates to:
  /// **'Key name (which system will use it)'**
  String get akeyName;

  /// No description provided for @akeyNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Shopify store'**
  String get akeyNameHint;

  /// No description provided for @akeyMakeButton.
  ///
  /// In en, this message translates to:
  /// **'Make API key'**
  String get akeyMakeButton;

  /// No description provided for @akeyNew.
  ///
  /// In en, this message translates to:
  /// **'Your new key for {company}. Copy it now: it will not be shown again.'**
  String akeyNew(String company);

  /// No description provided for @akeyCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get akeyCopy;

  /// No description provided for @akeyYours.
  ///
  /// In en, this message translates to:
  /// **'Your keys'**
  String get akeyYours;

  /// No description provided for @akeyNone.
  ///
  /// In en, this message translates to:
  /// **'No keys yet.'**
  String get akeyNone;

  /// No description provided for @akeyLive.
  ///
  /// In en, this message translates to:
  /// **'{count} live'**
  String akeyLive(int count);

  /// No description provided for @akeyMeta.
  ///
  /// In en, this message translates to:
  /// **'made {made} · last used {used}'**
  String akeyMeta(String made, String used);

  /// No description provided for @akeyNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get akeyNever;

  /// No description provided for @akeyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get akeyRemove;

  /// No description provided for @akeyRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this key?'**
  String get akeyRemoveTitle;

  /// No description provided for @akeyRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'{name} stops working at once.'**
  String akeyRemoveBody(String name);

  /// No description provided for @akeyHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to use it'**
  String get akeyHowTo;

  /// No description provided for @akeyHowToBody.
  ///
  /// In en, this message translates to:
  /// **'Send JSON to {base} with the header Authorization: Bearer askvi_… Amounts are AED before VAT. Add an Idempotency-Key header so a retried invoice or expense is saved only once.'**
  String akeyHowToBody(String base);

  /// No description provided for @akeyNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Give the key a name, such as the system that will use it.'**
  String get akeyNameNeeded;

  /// No description provided for @rptPnlNote.
  ///
  /// In en, this message translates to:
  /// **'Income minus expenses'**
  String get rptPnlNote;

  /// No description provided for @rptBsNote.
  ///
  /// In en, this message translates to:
  /// **'Assets, liabilities and equity'**
  String get rptBsNote;

  /// No description provided for @rptCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Cash flow'**
  String get rptCashFlow;

  /// No description provided for @rptCfNote.
  ///
  /// In en, this message translates to:
  /// **'Cash in and out'**
  String get rptCfNote;

  /// No description provided for @rptTrialBalance.
  ///
  /// In en, this message translates to:
  /// **'Trial balance'**
  String get rptTrialBalance;

  /// No description provided for @rptTbNote.
  ///
  /// In en, this message translates to:
  /// **'Debits and credits by account'**
  String get rptTbNote;

  /// No description provided for @rptReceivables.
  ///
  /// In en, this message translates to:
  /// **'Receivables'**
  String get rptReceivables;

  /// No description provided for @rptPayables.
  ///
  /// In en, this message translates to:
  /// **'Payables'**
  String get rptPayables;

  /// No description provided for @rptLedgerNote.
  ///
  /// In en, this message translates to:
  /// **'Account activity with running balance'**
  String get rptLedgerNote;

  /// No description provided for @rptChartNote.
  ///
  /// In en, this message translates to:
  /// **'Categories behind every number'**
  String get rptChartNote;

  /// No description provided for @rptPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get rptPeriod;

  /// No description provided for @rptPeriodYtd.
  ///
  /// In en, this message translates to:
  /// **'Year to date'**
  String get rptPeriodYtd;

  /// No description provided for @rptPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get rptPeriodMonth;

  /// No description provided for @rptPeriodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get rptPeriodLastMonth;

  /// No description provided for @rptPeriodLastQuarter.
  ///
  /// In en, this message translates to:
  /// **'Last quarter'**
  String get rptPeriodLastQuarter;

  /// No description provided for @rptPeriodLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get rptPeriodLastYear;

  /// No description provided for @rptPeriodCustom.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get rptPeriodCustom;

  /// No description provided for @rptAsAt.
  ///
  /// In en, this message translates to:
  /// **'As at {date}'**
  String rptAsAt(String date);

  /// No description provided for @rptUnknown.
  ///
  /// In en, this message translates to:
  /// **'This report is not available.'**
  String get rptUnknown;

  /// No description provided for @rptFootnote.
  ///
  /// In en, this message translates to:
  /// **'From posted journals only. Not a tax filing.'**
  String get rptFootnote;

  /// No description provided for @rptTbNotBalanced.
  ///
  /// In en, this message translates to:
  /// **'The trial balance does not balance. Totals are not shown as checked.'**
  String get rptTbNotBalanced;

  /// No description provided for @rptTotalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total income'**
  String get rptTotalIncome;

  /// No description provided for @rptOperatingExpenses.
  ///
  /// In en, this message translates to:
  /// **'Operating expenses'**
  String get rptOperatingExpenses;

  /// No description provided for @rptTotalOperatingExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total operating expenses'**
  String get rptTotalOperatingExpenses;

  /// No description provided for @rptNetProfit.
  ///
  /// In en, this message translates to:
  /// **'Net profit'**
  String get rptNetProfit;

  /// No description provided for @rptRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get rptRevenue;

  /// No description provided for @rptNetMargin.
  ///
  /// In en, this message translates to:
  /// **'Net margin'**
  String get rptNetMargin;

  /// No description provided for @rptTotalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total assets'**
  String get rptTotalAssets;

  /// No description provided for @rptTotalLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Total liabilities'**
  String get rptTotalLiabilities;

  /// No description provided for @rptTotalEquity.
  ///
  /// In en, this message translates to:
  /// **'Total equity'**
  String get rptTotalEquity;

  /// No description provided for @rptNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get rptNetWorth;

  /// No description provided for @rptTotalLiabEquity.
  ///
  /// In en, this message translates to:
  /// **'Total liabilities and equity'**
  String get rptTotalLiabEquity;

  /// No description provided for @rptPriorYearsEarnings.
  ///
  /// In en, this message translates to:
  /// **'Profit from earlier years (before {year})'**
  String rptPriorYearsEarnings(String year);

  /// No description provided for @rptCurrentYearEarnings.
  ///
  /// In en, this message translates to:
  /// **'Current year earnings ({year} to date)'**
  String rptCurrentYearEarnings(String year);

  /// No description provided for @rptTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get rptTotals;

  /// No description provided for @rptTotalDebit.
  ///
  /// In en, this message translates to:
  /// **'Total debits'**
  String get rptTotalDebit;

  /// No description provided for @rptTotalCredit.
  ///
  /// In en, this message translates to:
  /// **'Total credits'**
  String get rptTotalCredit;

  /// No description provided for @rptCashIn.
  ///
  /// In en, this message translates to:
  /// **'Cash in'**
  String get rptCashIn;

  /// No description provided for @rptCashOut.
  ///
  /// In en, this message translates to:
  /// **'Cash out'**
  String get rptCashOut;

  /// No description provided for @rptNetChange.
  ///
  /// In en, this message translates to:
  /// **'Net change'**
  String get rptNetChange;

  /// No description provided for @rptCashAtStart.
  ///
  /// In en, this message translates to:
  /// **'Cash at start of period'**
  String get rptCashAtStart;

  /// No description provided for @rptOperating.
  ///
  /// In en, this message translates to:
  /// **'Operating activities'**
  String get rptOperating;

  /// No description provided for @rptInvesting.
  ///
  /// In en, this message translates to:
  /// **'Investing activities'**
  String get rptInvesting;

  /// No description provided for @rptFinancing.
  ///
  /// In en, this message translates to:
  /// **'Financing activities'**
  String get rptFinancing;

  /// No description provided for @rptCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get rptCashReceived;

  /// No description provided for @rptCashPaid.
  ///
  /// In en, this message translates to:
  /// **'Cash paid'**
  String get rptCashPaid;

  /// No description provided for @rptOperatingNet.
  ///
  /// In en, this message translates to:
  /// **'Net cash from operating activities'**
  String get rptOperatingNet;

  /// No description provided for @rptInvestingNet.
  ///
  /// In en, this message translates to:
  /// **'Net cash from investing activities'**
  String get rptInvestingNet;

  /// No description provided for @rptFinancingNet.
  ///
  /// In en, this message translates to:
  /// **'Net cash from financing activities'**
  String get rptFinancingNet;

  /// No description provided for @rptNetChangeInCash.
  ///
  /// In en, this message translates to:
  /// **'Net change in cash'**
  String get rptNetChangeInCash;

  /// No description provided for @rptCashAtEnd.
  ///
  /// In en, this message translates to:
  /// **'Cash at end of period'**
  String get rptCashAtEnd;

  /// No description provided for @rptTotalReceivable.
  ///
  /// In en, this message translates to:
  /// **'Total receivable'**
  String get rptTotalReceivable;

  /// No description provided for @rptTotalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total payable'**
  String get rptTotalPayable;

  /// No description provided for @rptPastDue.
  ///
  /// In en, this message translates to:
  /// **'Past due'**
  String get rptPastDue;

  /// No description provided for @rptPaidAheadCustomers.
  ///
  /// In en, this message translates to:
  /// **'Paid by customers ahead (not yet matched to an invoice)'**
  String get rptPaidAheadCustomers;

  /// No description provided for @rptPaidAheadSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Paid to suppliers ahead (not yet matched to a bill)'**
  String get rptPaidAheadSuppliers;

  /// No description provided for @rptNetOwedCustomers.
  ///
  /// In en, this message translates to:
  /// **'Net owed by customers (balance sheet)'**
  String get rptNetOwedCustomers;

  /// No description provided for @rptNetOwedSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Net owed to suppliers (balance sheet)'**
  String get rptNetOwedSuppliers;

  /// No description provided for @rptOverdueInvoices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No invoices overdue} =1{1 invoice overdue} other{{count} invoices overdue}}'**
  String rptOverdueInvoices(int count);

  /// No description provided for @rptOverdueBills.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No bills overdue} =1{1 bill overdue} other{{count} bills overdue}}'**
  String rptOverdueBills(int count);

  /// No description provided for @rptVatThisQuarter.
  ///
  /// In en, this message translates to:
  /// **'VAT so far this quarter'**
  String get rptVatThisQuarter;

  /// No description provided for @lgrChooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose an account'**
  String get lgrChooseAccount;

  /// No description provided for @lgrOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get lgrOpening;

  /// No description provided for @lgrClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing balance'**
  String get lgrClosing;

  /// No description provided for @lgrEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries} =1{1 entry} other{{count} entries}}'**
  String lgrEntries(int count);

  /// No description provided for @lgrNoEntries.
  ///
  /// In en, this message translates to:
  /// **'Nothing was posted to this account in the period.'**
  String get lgrNoEntries;

  /// No description provided for @lgrReversal.
  ///
  /// In en, this message translates to:
  /// **'Reversal'**
  String get lgrReversal;

  /// No description provided for @lgrSrcInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get lgrSrcInvoice;

  /// No description provided for @lgrSrcBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get lgrSrcBill;

  /// No description provided for @lgrSrcExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get lgrSrcExpense;

  /// No description provided for @lgrSrcPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get lgrSrcPayment;

  /// No description provided for @lgrSrcCreditNote.
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get lgrSrcCreditNote;

  /// No description provided for @lgrSrcJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get lgrSrcJournal;

  /// No description provided for @lgrAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get lgrAddAccount;

  /// No description provided for @lgrAddNote.
  ///
  /// In en, this message translates to:
  /// **'The account code is given for you. It starts with no entries.'**
  String get lgrAddNote;

  /// No description provided for @lgrRenameNote.
  ///
  /// In en, this message translates to:
  /// **'The new name is shown for this account. Posted amounts stay as they were.'**
  String get lgrRenameNote;

  /// No description provided for @lgrAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get lgrAccountName;

  /// No description provided for @lgrAccountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get lgrAccountType;

  /// No description provided for @lgrNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter an account name, for example ENBD current or Office float.'**
  String get lgrNameNeeded;

  /// No description provided for @lgrAccountSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved.'**
  String lgrAccountSaved(String name);

  /// No description provided for @lgrAccountUpdated.
  ///
  /// In en, this message translates to:
  /// **'{code} updated.'**
  String lgrAccountUpdated(String code);

  /// No description provided for @lgrSwitchOff.
  ///
  /// In en, this message translates to:
  /// **'Switch off'**
  String get lgrSwitchOff;

  /// No description provided for @lgrSwitchOn.
  ///
  /// In en, this message translates to:
  /// **'Switch on'**
  String get lgrSwitchOn;

  /// No description provided for @lgrSwitchedOff.
  ///
  /// In en, this message translates to:
  /// **'Switched off'**
  String get lgrSwitchedOff;

  /// No description provided for @lgrSwitchOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch off {name}?'**
  String lgrSwitchOffTitle(String name);

  /// No description provided for @lgrSwitchOffBody.
  ///
  /// In en, this message translates to:
  /// **'It is no longer offered for new entries. Posted amounts stay in the books.'**
  String get lgrSwitchOffBody;

  /// No description provided for @lgrEarningsThisYear.
  ///
  /// In en, this message translates to:
  /// **'Earnings this year'**
  String get lgrEarningsThisYear;

  /// No description provided for @lgrBooksBalance.
  ///
  /// In en, this message translates to:
  /// **'Books balance'**
  String get lgrBooksBalance;

  /// No description provided for @lgrOutOfBalance.
  ///
  /// In en, this message translates to:
  /// **'Out of balance'**
  String get lgrOutOfBalance;

  /// No description provided for @lgrSearch.
  ///
  /// In en, this message translates to:
  /// **'Search accounts'**
  String get lgrSearch;

  /// No description provided for @bnkAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Add bank account'**
  String get bnkAddAccount;

  /// No description provided for @bnkAddNote.
  ///
  /// In en, this message translates to:
  /// **'The account code is given for you. It starts with no entries.'**
  String get bnkAddNote;

  /// No description provided for @bnkNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Current account, main'**
  String get bnkNameHint;

  /// No description provided for @bnkCannotRename.
  ///
  /// In en, this message translates to:
  /// **'This account cannot be renamed yet. Try again later.'**
  String get bnkCannotRename;

  /// No description provided for @bnkBookBalances.
  ///
  /// In en, this message translates to:
  /// **'Cash accounts from your chart of accounts. These are book balances, not bank balances.'**
  String get bnkBookBalances;

  /// No description provided for @bnkNoFeeds.
  ///
  /// In en, this message translates to:
  /// **'Bank feeds are not connected. Import a statement to reconcile.'**
  String get bnkNoFeeds;

  /// No description provided for @bnkReconcileButton.
  ///
  /// In en, this message translates to:
  /// **'Reconcile'**
  String get bnkReconcileButton;

  /// No description provided for @bnkIntro.
  ///
  /// In en, this message translates to:
  /// **'Match your books to a statement. Import a CSV file from your bank. Matching never changes the books.'**
  String get bnkIntro;

  /// No description provided for @bnkImportCsv.
  ///
  /// In en, this message translates to:
  /// **'Import statement (CSV)'**
  String get bnkImportCsv;

  /// No description provided for @bnkImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import statement'**
  String get bnkImportTitle;

  /// No description provided for @bnkNoLines.
  ///
  /// In en, this message translates to:
  /// **'No statement lines found in that file.'**
  String get bnkNoLines;

  /// No description provided for @bnkLinesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 statement line found} other{{count} statement lines found}}'**
  String bnkLinesFound(int count);

  /// No description provided for @bnkImportLines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 line} other{Import {count} lines}}'**
  String bnkImportLines(int count);

  /// No description provided for @bnkImportNote.
  ///
  /// In en, this message translates to:
  /// **'Importing the same file twice adds nothing.'**
  String get bnkImportNote;

  /// No description provided for @bnkAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line added.} other{{count} lines added.}}'**
  String bnkAdded(int count);

  /// No description provided for @bnkAddedSkipped.
  ///
  /// In en, this message translates to:
  /// **'{added} added, {skipped} already imported and skipped.'**
  String bnkAddedSkipped(int added, int skipped);

  /// No description provided for @bnkNoStatement.
  ///
  /// In en, this message translates to:
  /// **'No statement imported for this account'**
  String get bnkNoStatement;

  /// No description provided for @bnkNoStatementBody.
  ///
  /// In en, this message translates to:
  /// **'Download a CSV from your bank with a Date column, a description and either Amount or Debit and Credit columns, then import it.'**
  String get bnkNoStatementBody;

  /// No description provided for @bnkNotReconciled.
  ///
  /// In en, this message translates to:
  /// **'Not reconciled'**
  String get bnkNotReconciled;

  /// No description provided for @bnkReconciledTo.
  ///
  /// In en, this message translates to:
  /// **'Reconciled to {date}'**
  String bnkReconciledTo(String date);

  /// No description provided for @bnkBooksBalance.
  ///
  /// In en, this message translates to:
  /// **'Books balance'**
  String get bnkBooksBalance;

  /// No description provided for @bnkToMatch.
  ///
  /// In en, this message translates to:
  /// **'Lines to match'**
  String get bnkToMatch;

  /// No description provided for @bnkStatementLines.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 statement line} other{{count} statement lines}}'**
  String bnkStatementLines(int count);

  /// No description provided for @bnkMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched: {name}'**
  String bnkMatched(String name);

  /// No description provided for @bnkIgnored.
  ///
  /// In en, this message translates to:
  /// **'Ignored'**
  String get bnkIgnored;

  /// No description provided for @bnkSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested: {name}'**
  String bnkSuggested(String name);

  /// No description provided for @bnkNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No match found'**
  String get bnkNoMatch;

  /// No description provided for @bnkNoMatchNote.
  ///
  /// In en, this message translates to:
  /// **'A line with no match is not in the books yet. Record the payment or expense, then come back, or ignore the line if it should stay out.'**
  String get bnkNoMatchNote;

  /// No description provided for @bnkMatchTo.
  ///
  /// In en, this message translates to:
  /// **'Match to {name}'**
  String bnkMatchTo(String name);

  /// No description provided for @bnkRecordFirst.
  ///
  /// In en, this message translates to:
  /// **'Record it first, then match it here'**
  String get bnkRecordFirst;

  /// No description provided for @bnkRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record a payment received'**
  String get bnkRecordPayment;

  /// No description provided for @bnkIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get bnkIgnore;

  /// No description provided for @bnkIgnoreNote.
  ///
  /// In en, this message translates to:
  /// **'Leave this line out, for example a fee you will book later'**
  String get bnkIgnoreNote;

  /// No description provided for @bnkUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get bnkUndo;

  /// No description provided for @bnkFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get bnkFinish;

  /// No description provided for @bnkStatementEnd.
  ///
  /// In en, this message translates to:
  /// **'Statement end date'**
  String get bnkStatementEnd;

  /// No description provided for @bnkClosingBalance.
  ///
  /// In en, this message translates to:
  /// **'Statement closing balance (AED)'**
  String get bnkClosingBalance;

  /// No description provided for @bnkAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount, for example 12500.00'**
  String get bnkAmountInvalid;

  /// No description provided for @bnkBooksOnDate.
  ///
  /// In en, this message translates to:
  /// **'Books balance on that date:'**
  String get bnkBooksOnDate;

  /// No description provided for @bnkEnterBalance.
  ///
  /// In en, this message translates to:
  /// **'Enter the closing balance from your statement to see the difference.'**
  String get bnkEnterBalance;

  /// No description provided for @bnkDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference:'**
  String get bnkDifference;

  /// No description provided for @bnkBooksNotOnStatement.
  ///
  /// In en, this message translates to:
  /// **'Books entries not on the statement yet: {amount}'**
  String bnkBooksNotOnStatement(String amount);

  /// No description provided for @bnkLinesOpen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 statement line is not matched or ignored yet.} other{{count} statement lines are not matched or ignored yet.}}'**
  String bnkLinesOpen(int count);

  /// No description provided for @bnkNotAgree.
  ///
  /// In en, this message translates to:
  /// **'The statement balance does not agree with the books yet.'**
  String get bnkNotAgree;

  /// No description provided for @bnkFinishButton.
  ///
  /// In en, this message translates to:
  /// **'Finish reconciliation'**
  String get bnkFinishButton;

  /// No description provided for @bsetTermReceipt.
  ///
  /// In en, this message translates to:
  /// **'Due on receipt'**
  String get bsetTermReceipt;

  /// No description provided for @bsetTermNet.
  ///
  /// In en, this message translates to:
  /// **'Net {days} days'**
  String bsetTermNet(int days);

  /// No description provided for @bsetAbuDhabi.
  ///
  /// In en, this message translates to:
  /// **'Abu Dhabi'**
  String get bsetAbuDhabi;

  /// No description provided for @bsetDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai'**
  String get bsetDubai;

  /// No description provided for @bsetSharjah.
  ///
  /// In en, this message translates to:
  /// **'Sharjah'**
  String get bsetSharjah;

  /// No description provided for @bsetAjman.
  ///
  /// In en, this message translates to:
  /// **'Ajman'**
  String get bsetAjman;

  /// No description provided for @bsetUaq.
  ///
  /// In en, this message translates to:
  /// **'Umm Al Quwain'**
  String get bsetUaq;

  /// No description provided for @bsetRak.
  ///
  /// In en, this message translates to:
  /// **'Ras Al Khaimah'**
  String get bsetRak;

  /// No description provided for @bsetFujairah.
  ///
  /// In en, this message translates to:
  /// **'Fujairah'**
  String get bsetFujairah;

  /// No description provided for @pplType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get pplType;

  /// No description provided for @payOvGrossRegular.
  ///
  /// In en, this message translates to:
  /// **'Gross regular'**
  String get payOvGrossRegular;

  /// No description provided for @payOvAdditional.
  ///
  /// In en, this message translates to:
  /// **'Additional earnings'**
  String get payOvAdditional;

  /// No description provided for @payOvAdditionalNote.
  ///
  /// In en, this message translates to:
  /// **'Overtime, bonus and extras'**
  String get payOvAdditionalNote;

  /// No description provided for @payOvDeductions.
  ///
  /// In en, this message translates to:
  /// **'Deductions'**
  String get payOvDeductions;

  /// No description provided for @payOvDeductionsNote.
  ///
  /// In en, this message translates to:
  /// **'Unpaid leave + authorised'**
  String get payOvDeductionsNote;

  /// No description provided for @payOvCost.
  ///
  /// In en, this message translates to:
  /// **'Payroll cost'**
  String get payOvCost;

  /// No description provided for @payOvChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly payroll cost'**
  String get payOvChartTitle;

  /// No description provided for @payOvChartEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cost to show yet'**
  String get payOvChartEmpty;

  /// No description provided for @payOvChartEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Run a payroll to see the monthly cost.'**
  String get payOvChartEmptyBody;

  /// No description provided for @payOvChartNote.
  ///
  /// In en, this message translates to:
  /// **'Payroll cost from saved runs: wages earned (basic + allowances + overtime, bonus and extras) less unpaid leave.'**
  String get payOvChartNote;

  /// No description provided for @payOvKeyVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get payOvKeyVerified;

  /// No description provided for @payOvKeyApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved / awaiting payment'**
  String get payOvKeyApproved;

  /// No description provided for @payOvKeyDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft (not approved)'**
  String get payOvKeyDraft;

  /// No description provided for @payOvChecks.
  ///
  /// In en, this message translates to:
  /// **'AskVi checks'**
  String get payOvChecks;

  /// No description provided for @payOvChecksEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to flag yet'**
  String get payOvChecksEmpty;

  /// No description provided for @payOvChecksEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add employees and run a payroll.'**
  String get payOvChecksEmptyBody;

  /// No description provided for @payOvChecksNote.
  ///
  /// In en, this message translates to:
  /// **'Rule-based checks on your data · no AI service involved.'**
  String get payOvChecksNote;

  /// No description provided for @payOvStand.
  ///
  /// In en, this message translates to:
  /// **'Where things stand'**
  String get payOvStand;

  /// No description provided for @payOvActive.
  ///
  /// In en, this message translates to:
  /// **'Active employees'**
  String get payOvActive;

  /// No description provided for @payOvInactive.
  ///
  /// In en, this message translates to:
  /// **'{count} inactive'**
  String payOvInactive(int count);

  /// No description provided for @payOvBasic.
  ///
  /// In en, this message translates to:
  /// **'Total basic salaries'**
  String get payOvBasic;

  /// No description provided for @payOvBasicNote.
  ///
  /// In en, this message translates to:
  /// **'Current monthly basic'**
  String get payOvBasicNote;

  /// No description provided for @payOvMonthlyGross.
  ///
  /// In en, this message translates to:
  /// **'Monthly gross payroll'**
  String get payOvMonthlyGross;

  /// No description provided for @payOvTotalDeductions.
  ///
  /// In en, this message translates to:
  /// **'Total deductions'**
  String get payOvTotalDeductions;

  /// No description provided for @payOvNet.
  ///
  /// In en, this message translates to:
  /// **'Total net payroll'**
  String get payOvNet;

  /// No description provided for @payOvAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get payOvAwaitingApproval;

  /// No description provided for @payOvNothingPending.
  ///
  /// In en, this message translates to:
  /// **'Nothing pending'**
  String get payOvNothingPending;

  /// No description provided for @payOvAwaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment confirmation'**
  String get payOvAwaitingPayment;

  /// No description provided for @payOvBatches.
  ///
  /// In en, this message translates to:
  /// **'{count} payroll batch(es)'**
  String payOvBatches(int count);

  /// No description provided for @payOvReported.
  ///
  /// In en, this message translates to:
  /// **'Reported, awaiting verification'**
  String get payOvReported;

  /// No description provided for @payOvGratuity.
  ///
  /// In en, this message translates to:
  /// **'Estimated gratuity liability'**
  String get payOvGratuity;

  /// No description provided for @payOvGratuityNote.
  ///
  /// In en, this message translates to:
  /// **'Federal scheme, as of today'**
  String get payOvGratuityNote;

  /// No description provided for @payOvVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified payment records'**
  String get payOvVerified;

  /// No description provided for @payOvActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get payOvActivity;

  /// No description provided for @payOvActivityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get payOvActivityEmpty;

  /// No description provided for @payOvActivityEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'What your payroll team does is listed here.'**
  String get payOvActivityEmptyBody;

  /// No description provided for @payOvAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get payOvAuditLog;

  /// No description provided for @payOvHistory.
  ///
  /// In en, this message translates to:
  /// **'Payroll history'**
  String get payOvHistory;

  /// No description provided for @payOvHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Every version, its journals and the audit trail'**
  String get payOvHistorySub;

  /// No description provided for @payOvDueBanner.
  ///
  /// In en, this message translates to:
  /// **'Wages for {month} are due in {days} days.'**
  String payOvDueBanner(String month, int days);

  /// No description provided for @payOvDueTodayBanner.
  ///
  /// In en, this message translates to:
  /// **'Wages for {month} are due today.'**
  String payOvDueTodayBanner(String month);

  /// No description provided for @payOvOverdueBanner.
  ///
  /// In en, this message translates to:
  /// **'Wages for {month} are {days} days overdue.'**
  String payOvOverdueBanner(String month, int days);

  /// No description provided for @payOvFine.
  ///
  /// In en, this message translates to:
  /// **'AskVi calculates payroll and prepares files. Salaries are paid outside AskVi through the employer’s bank, exchange house or WPS agent. “Verified” means an internal review of the employer’s evidence, not confirmation from a bank or MOHRE.'**
  String get payOvFine;

  /// No description provided for @payStDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get payStDraft;

  /// No description provided for @payStCalculated.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get payStCalculated;

  /// No description provided for @payStSuperseded.
  ///
  /// In en, this message translates to:
  /// **'Superseded'**
  String get payStSuperseded;

  /// No description provided for @payStApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get payStApproved;

  /// No description provided for @payStExported.
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment confirmation'**
  String get payStExported;

  /// No description provided for @payStPartly.
  ///
  /// In en, this message translates to:
  /// **'Partially paid'**
  String get payStPartly;

  /// No description provided for @payStReported.
  ///
  /// In en, this message translates to:
  /// **'Pending verification'**
  String get payStReported;

  /// No description provided for @payStVerified.
  ///
  /// In en, this message translates to:
  /// **'Paid and recorded'**
  String get payStVerified;

  /// No description provided for @payStRejected.
  ///
  /// In en, this message translates to:
  /// **'Payment rejected'**
  String get payStRejected;

  /// No description provided for @payStCorrection.
  ///
  /// In en, this message translates to:
  /// **'Correction required'**
  String get payStCorrection;

  /// No description provided for @payHLede.
  ///
  /// In en, this message translates to:
  /// **'Every payroll version, the accounting journals it produced and the full audit trail.'**
  String get payHLede;

  /// No description provided for @payHTabRuns.
  ///
  /// In en, this message translates to:
  /// **'Payroll runs ({count})'**
  String payHTabRuns(int count);

  /// No description provided for @payHTabJournals.
  ///
  /// In en, this message translates to:
  /// **'Journal & ledger ({count})'**
  String payHTabJournals(int count);

  /// No description provided for @payHTabAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit log ({count})'**
  String payHTabAudit(int count);

  /// No description provided for @payHVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {n}'**
  String payHVersion(int n);

  /// No description provided for @payHRevision.
  ///
  /// In en, this message translates to:
  /// **'revision'**
  String get payHRevision;

  /// No description provided for @payHReplacedBy.
  ///
  /// In en, this message translates to:
  /// **'replaced by v{n}'**
  String payHReplacedBy(int n);

  /// No description provided for @payHApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get payHApproved;

  /// No description provided for @payHViewSnapshot.
  ///
  /// In en, this message translates to:
  /// **'View snapshot'**
  String get payHViewSnapshot;

  /// No description provided for @payHContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get payHContinue;

  /// No description provided for @payHNoRuns.
  ///
  /// In en, this message translates to:
  /// **'No payroll runs yet'**
  String get payHNoRuns;

  /// No description provided for @payHNoRunsBody.
  ///
  /// In en, this message translates to:
  /// **'Each month you run is listed here.'**
  String get payHNoRunsBody;

  /// No description provided for @payHLockNote.
  ///
  /// In en, this message translates to:
  /// **'Approved payrolls are immutable snapshots. To correct one before payment, create a controlled revision (the original is kept as “Superseded”). After payment, record an adjustment in the next payroll.'**
  String get payHLockNote;

  /// No description provided for @payHJournals.
  ///
  /// In en, this message translates to:
  /// **'Payroll journals'**
  String get payHJournals;

  /// No description provided for @payHJournalsHelp.
  ///
  /// In en, this message translates to:
  /// **'Posted to AskVi Books automatically: the accrual on approval, a payment once verified · Prepared = still waiting'**
  String get payHJournalsHelp;

  /// No description provided for @payHNoJournals.
  ///
  /// In en, this message translates to:
  /// **'No journals yet'**
  String get payHNoJournals;

  /// No description provided for @payHNoJournalsBody.
  ///
  /// In en, this message translates to:
  /// **'Approving a payroll prepares its accrual journal.'**
  String get payHNoJournalsBody;

  /// No description provided for @payHAccrual.
  ///
  /// In en, this message translates to:
  /// **'Accrual on approval'**
  String get payHAccrual;

  /// No description provided for @payHPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payHPayment;

  /// No description provided for @payHBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get payHBalanced;

  /// No description provided for @payHNotBalanced.
  ///
  /// In en, this message translates to:
  /// **'NOT BALANCED'**
  String get payHNotBalanced;

  /// No description provided for @payHPosted.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get payHPosted;

  /// No description provided for @payHPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared'**
  String get payHPrepared;

  /// No description provided for @payHReversed.
  ///
  /// In en, this message translates to:
  /// **'Replaced · reversed in Books'**
  String get payHReversed;

  /// No description provided for @payHWaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the payment to be verified before posting.'**
  String get payHWaitingPayment;

  /// No description provided for @payHPost.
  ///
  /// In en, this message translates to:
  /// **'Post to Books'**
  String get payHPost;

  /// No description provided for @payHPostedToast.
  ///
  /// In en, this message translates to:
  /// **'Journal posted to AskVi Books.'**
  String get payHPostedToast;

  /// No description provided for @payHDebit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get payHDebit;

  /// No description provided for @payHCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get payHCredit;

  /// No description provided for @payHTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get payHTotal;

  /// No description provided for @payHLedger.
  ///
  /// In en, this message translates to:
  /// **'Payroll ledger'**
  String get payHLedger;

  /// No description provided for @payHLedgerHelp.
  ///
  /// In en, this message translates to:
  /// **'Balances from payroll journals posted to Books'**
  String get payHLedgerHelp;

  /// No description provided for @payHLedgerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing posted yet.'**
  String get payHLedgerEmpty;

  /// No description provided for @payHLedgerNote.
  ///
  /// In en, this message translates to:
  /// **'Each journal has a unique key (accrual per payroll version, payment per payment record), so the same event can never be posted twice. Gratuity accruals and pension liabilities are not included.'**
  String get payHLedgerNote;

  /// No description provided for @payHDr.
  ///
  /// In en, this message translates to:
  /// **'{amount} Dr'**
  String payHDr(String amount);

  /// No description provided for @payHCr.
  ///
  /// In en, this message translates to:
  /// **'{amount} Cr'**
  String payHCr(String amount);

  /// No description provided for @payHExportAudit.
  ///
  /// In en, this message translates to:
  /// **'Export audit CSV'**
  String get payHExportAudit;

  /// No description provided for @payHExportJournal.
  ///
  /// In en, this message translates to:
  /// **'Export journals CSV'**
  String get payHExportJournal;

  /// No description provided for @payWApprovedLine.
  ///
  /// In en, this message translates to:
  /// **'Wages due {due} · approved {when} by {who}'**
  String payWApprovedLine(String due, String when, String who);

  /// No description provided for @payWRecords.
  ///
  /// In en, this message translates to:
  /// **'Records in file'**
  String get payWRecords;

  /// No description provided for @payWValid.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get payWValid;

  /// No description provided for @payWNotValid.
  ///
  /// In en, this message translates to:
  /// **'Not valid'**
  String get payWNotValid;

  /// No description provided for @payWFileTotal.
  ///
  /// In en, this message translates to:
  /// **'File total'**
  String get payWFileTotal;

  /// No description provided for @payWFileTotalNote.
  ///
  /// In en, this message translates to:
  /// **'SCR total {scr} · payroll net {net}'**
  String payWFileTotalNote(String scr, String net);

  /// No description provided for @payWMarkedPaid.
  ///
  /// In en, this message translates to:
  /// **'Marked paid'**
  String get payWMarkedPaid;

  /// No description provided for @payWOf.
  ///
  /// In en, this message translates to:
  /// **'{a} of {b}'**
  String payWOf(int a, int b);

  /// No description provided for @payWValidation.
  ///
  /// In en, this message translates to:
  /// **'WPS file validation'**
  String get payWValidation;

  /// No description provided for @payWEmployerLine.
  ///
  /// In en, this message translates to:
  /// **'Employer {id} · routing {routing}'**
  String payWEmployerLine(String id, String routing);

  /// No description provided for @payWNotSet.
  ///
  /// In en, this message translates to:
  /// **'not set'**
  String get payWNotSet;

  /// No description provided for @payWAllPassed.
  ///
  /// In en, this message translates to:
  /// **'All checks passed: employer ID, routing codes, person IDs, UAE IBAN check digits, positive salaries and matching totals.'**
  String get payWAllPassed;

  /// No description provided for @payWFixBefore.
  ///
  /// In en, this message translates to:
  /// **'Fix the errors below before downloading.'**
  String get payWFixBefore;

  /// No description provided for @payWLastDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Last downloaded {when}'**
  String payWLastDownloaded(String when);

  /// No description provided for @payWNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded yet'**
  String get payWNotDownloaded;

  /// No description provided for @payWVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get payWVerification;

  /// No description provided for @payWPendingPayments.
  ///
  /// In en, this message translates to:
  /// **'Pending employee payments'**
  String get payWPendingPayments;

  /// No description provided for @payWReview.
  ///
  /// In en, this message translates to:
  /// **'Internal documentary review'**
  String get payWReview;

  /// No description provided for @payWComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get payWComplete;

  /// No description provided for @payWToReview.
  ///
  /// In en, this message translates to:
  /// **'{count} to review'**
  String payWToReview(int count);

  /// No description provided for @payWDownloadTemplate.
  ///
  /// In en, this message translates to:
  /// **'Download {name}'**
  String payWDownloadTemplate(String name);

  /// No description provided for @payWEditTemplates.
  ///
  /// In en, this message translates to:
  /// **'Edit templates'**
  String get payWEditTemplates;

  /// No description provided for @payWCreateTemplate.
  ///
  /// In en, this message translates to:
  /// **'Create a template'**
  String get payWCreateTemplate;

  /// No description provided for @payWTemplatesNote.
  ///
  /// In en, this message translates to:
  /// **'Your bank file templates are arranged from the approved figures. Not validated as WPS compliant: confirm the layout with your bank or exchange house.'**
  String get payWTemplatesNote;

  /// No description provided for @payWJournals.
  ///
  /// In en, this message translates to:
  /// **'Accounting journals'**
  String get payWJournals;

  /// No description provided for @payWJournalsHelp.
  ///
  /// In en, this message translates to:
  /// **'Posted to AskVi Books automatically: the accrual when the payroll is approved, a payment once it is verified. Post to Books retries anything still waiting.'**
  String get payWJournalsHelp;

  /// No description provided for @payWCanPostLater.
  ///
  /// In en, this message translates to:
  /// **'Can be posted once the payment is verified'**
  String get payWCanPostLater;

  /// No description provided for @payWNoJournals.
  ///
  /// In en, this message translates to:
  /// **'No journals yet.'**
  String get payWNoJournals;

  /// No description provided for @payWAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit history'**
  String get payWAudit;

  /// No description provided for @payWAuditHelp.
  ///
  /// In en, this message translates to:
  /// **'Every action on this batch'**
  String get payWAuditHelp;

  /// No description provided for @payWRecordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded by {who} · {when}'**
  String payWRecordedBy(String who, String when);

  /// No description provided for @payWReviewedBy.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by {who} · {when}'**
  String payWReviewedBy(String who, String when);

  /// No description provided for @payWNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes: {text}'**
  String payWNotes(String text);

  /// No description provided for @payTTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank file templates'**
  String get payTTitle;

  /// No description provided for @payTSub.
  ///
  /// In en, this message translates to:
  /// **'Your own column layouts for your bank or exchange house'**
  String get payTSub;

  /// No description provided for @payTHelp.
  ///
  /// In en, this message translates to:
  /// **'Arrange the approved salaries in the columns your bank or exchange house asks for. A template of your own is not automatically WPS compliant: confirm it with them before you rely on it.'**
  String get payTHelp;

  /// No description provided for @payTAdd.
  ///
  /// In en, this message translates to:
  /// **'Add or replace a template'**
  String get payTAdd;

  /// No description provided for @payTName.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get payTName;

  /// No description provided for @payTNameHint.
  ///
  /// In en, this message translates to:
  /// **'Using an existing name replaces that template.'**
  String get payTNameHint;

  /// No description provided for @payTSeparator.
  ///
  /// In en, this message translates to:
  /// **'Separator'**
  String get payTSeparator;

  /// No description provided for @payTHeader.
  ///
  /// In en, this message translates to:
  /// **'First line shows the column headings'**
  String get payTHeader;

  /// No description provided for @payTWpsOnly.
  ///
  /// In en, this message translates to:
  /// **'Only employees paid through WPS'**
  String get payTWpsOnly;

  /// No description provided for @payTColumn.
  ///
  /// In en, this message translates to:
  /// **'Column {n}'**
  String payTColumn(int n);

  /// No description provided for @payTNotUsed.
  ///
  /// In en, this message translates to:
  /// **'Not used'**
  String get payTNotUsed;

  /// No description provided for @payTHeading.
  ///
  /// In en, this message translates to:
  /// **'Heading (optional)'**
  String get payTHeading;

  /// No description provided for @payTAddColumn.
  ///
  /// In en, this message translates to:
  /// **'Add a column'**
  String get payTAddColumn;

  /// No description provided for @payTSave.
  ///
  /// In en, this message translates to:
  /// **'Save template'**
  String get payTSave;

  /// No description provided for @payTSaved.
  ///
  /// In en, this message translates to:
  /// **'Template saved.'**
  String get payTSaved;

  /// No description provided for @payTDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String payTDelete(String name);

  /// No description provided for @payTDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The template is removed. Files already downloaded are not changed.'**
  String get payTDeleteBody;

  /// No description provided for @payTEmpty.
  ///
  /// In en, this message translates to:
  /// **'No templates yet'**
  String get payTEmpty;

  /// No description provided for @teamActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get teamActive;

  /// No description provided for @teamPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get teamPending;

  /// No description provided for @teamExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get teamExpired;

  /// No description provided for @teamPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending invitations'**
  String get teamPendingTitle;

  /// No description provided for @teamNoActive.
  ///
  /// In en, this message translates to:
  /// **'No active teammates for this company yet.'**
  String get teamNoActive;

  /// No description provided for @teamEditRole.
  ///
  /// In en, this message translates to:
  /// **'Edit role'**
  String get teamEditRole;

  /// No description provided for @teamResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get teamResend;

  /// No description provided for @teamResent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent again.'**
  String get teamResent;

  /// No description provided for @teamPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get teamPermissions;

  /// No description provided for @teamSaveAccess.
  ///
  /// In en, this message translates to:
  /// **'Save access'**
  String get teamSaveAccess;

  /// No description provided for @teamRoleStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get teamRoleStaff;

  /// No description provided for @teamNoteStaff.
  ///
  /// In en, this message translates to:
  /// **'Starts with no modules. Select only the staff permissions needed.'**
  String get teamNoteStaff;

  /// No description provided for @teamYourInvites.
  ///
  /// In en, this message translates to:
  /// **'Invitations for you'**
  String get teamYourInvites;

  /// No description provided for @teamInviteTo.
  ///
  /// In en, this message translates to:
  /// **'Invitation to {company}'**
  String teamInviteTo(String company);

  /// No description provided for @teamAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get teamAccept;

  /// No description provided for @teamDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get teamDecline;

  /// No description provided for @teamAcceptedToast.
  ///
  /// In en, this message translates to:
  /// **'Invitation accepted. {company} is now in your companies.'**
  String teamAcceptedToast(String company);

  /// No description provided for @teamDeclinedToast.
  ///
  /// In en, this message translates to:
  /// **'Invitation declined.'**
  String get teamDeclinedToast;

  /// No description provided for @teamDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline this invitation?'**
  String get teamDeclineTitle;

  /// No description provided for @teamDeclineBody.
  ///
  /// In en, this message translates to:
  /// **'You will not join {company}. The owner can invite you again.'**
  String teamDeclineBody(String company);

  /// No description provided for @teamAcceptClosed.
  ///
  /// In en, this message translates to:
  /// **'Accepting invitations is not open yet.'**
  String get teamAcceptClosed;

  /// No description provided for @teamExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String teamExpires(String date);

  /// No description provided for @payOvWps.
  ///
  /// In en, this message translates to:
  /// **'WPS & payments'**
  String get payOvWps;

  /// No description provided for @salesCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get salesCurrency;

  /// No description provided for @salesBooksAed.
  ///
  /// In en, this message translates to:
  /// **'Books (AED)'**
  String get salesBooksAed;

  /// No description provided for @salesRateCaption.
  ///
  /// In en, this message translates to:
  /// **'1 {currency} = {rate} AED · CBUAE · {date}'**
  String salesRateCaption(String currency, String rate, String date);

  /// No description provided for @salesRateLastTable.
  ///
  /// In en, this message translates to:
  /// **'last published table'**
  String get salesRateLastTable;

  /// No description provided for @salesRateLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading live rate…'**
  String get salesRateLoading;

  /// No description provided for @salesRateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Live AED rate is not available yet.'**
  String get salesRateUnavailable;

  /// No description provided for @ledgerPartly.
  ///
  /// In en, this message translates to:
  /// **'partly'**
  String get ledgerPartly;

  /// No description provided for @ledgerInBooksAed.
  ///
  /// In en, this message translates to:
  /// **'In the books (AED)'**
  String get ledgerInBooksAed;

  /// No description provided for @ledgerAedInBooks.
  ///
  /// In en, this message translates to:
  /// **'{amount} in the books'**
  String ledgerAedInBooks(String amount);

  /// No description provided for @ledgerPartlyNote.
  ///
  /// In en, this message translates to:
  /// **'{amount} of entries have no {currency} amount yet'**
  String ledgerPartlyNote(String amount, String currency);

  /// No description provided for @bnkCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get bnkCurrency;

  /// No description provided for @bnkCurrencyNote.
  ///
  /// In en, this message translates to:
  /// **'A EUR or USD account shows its balance in that currency, with the AED value the books carry beside it.'**
  String get bnkCurrencyNote;

  /// No description provided for @rptCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get rptCompare;

  /// No description provided for @rptCompareNone.
  ///
  /// In en, this message translates to:
  /// **'No comparison'**
  String get rptCompareNone;

  /// No description provided for @rptCompareYear.
  ///
  /// In en, this message translates to:
  /// **'Same period last year'**
  String get rptCompareYear;

  /// No description provided for @rptComparePeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get rptComparePeriod;

  /// No description provided for @rptVs.
  ///
  /// In en, this message translates to:
  /// **'vs {amount}'**
  String rptVs(String amount);

  /// No description provided for @rptExportCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get rptExportCsv;

  /// No description provided for @rptExportExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get rptExportExcel;

  /// No description provided for @rptFileSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get rptFileSaved;

  /// No description provided for @impTitle.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get impTitle;

  /// No description provided for @impEntryNote.
  ///
  /// In en, this message translates to:
  /// **'Move from QuickBooks, Zoho Books or another system'**
  String get impEntryNote;

  /// No description provided for @impIntro.
  ///
  /// In en, this message translates to:
  /// **'Bring your chart of accounts, customers, vendors and opening balances into {company}. Nothing in your old system is changed, and you can run this again safely: anything already here is reused.'**
  String impIntro(String company);

  /// No description provided for @impWhat.
  ///
  /// In en, this message translates to:
  /// **'What this brings in: chart of accounts (bank accounts become AskVi bank accounts), customers and vendors, products and services, and opening balances. Unpaid invoices and bills come in one by one with their original numbers, so they can be paid in AskVi Books. Customer payments and credit notes not yet applied to an invoice go to Customer Deposits.'**
  String get impWhat;

  /// No description provided for @impStepSource.
  ///
  /// In en, this message translates to:
  /// **'1 · Where are you coming from?'**
  String get impStepSource;

  /// No description provided for @impSourceQbo.
  ///
  /// In en, this message translates to:
  /// **'QuickBooks Online'**
  String get impSourceQbo;

  /// No description provided for @impSourceZoho.
  ///
  /// In en, this message translates to:
  /// **'Zoho Books'**
  String get impSourceZoho;

  /// No description provided for @impSourceOther.
  ///
  /// In en, this message translates to:
  /// **'Another system or the AskVi template'**
  String get impSourceOther;

  /// No description provided for @impSourceFilesNote.
  ///
  /// In en, this message translates to:
  /// **'Export three reports, upload them here'**
  String get impSourceFilesNote;

  /// No description provided for @impSourceOtherNote.
  ///
  /// In en, this message translates to:
  /// **'Sample files you can fill in'**
  String get impSourceOtherNote;

  /// No description provided for @impConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect {system} directly'**
  String impConnectTitle(String system);

  /// No description provided for @impNotSwitchedOn.
  ///
  /// In en, this message translates to:
  /// **'Live connection is not switched on for {system} yet. Import from files below, which works today.'**
  String impNotSwitchedOn(String system);

  /// No description provided for @impConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected (read-only)'**
  String get impConnected;

  /// No description provided for @impConnectedTo.
  ///
  /// In en, this message translates to:
  /// **'Connected to {name} (read-only)'**
  String impConnectedTo(String name);

  /// No description provided for @impLoadFrom.
  ///
  /// In en, this message translates to:
  /// **'Load from {system}'**
  String impLoadFrom(String system);

  /// No description provided for @impDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get impDisconnect;

  /// No description provided for @impConnectButton.
  ///
  /// In en, this message translates to:
  /// **'Connect {system}'**
  String impConnectButton(String system);

  /// No description provided for @impConnectNote.
  ///
  /// In en, this message translates to:
  /// **'You approve read-only access on their site. AskVi never changes your data there.'**
  String get impConnectNote;

  /// No description provided for @impConnectOk.
  ///
  /// In en, this message translates to:
  /// **'Connected. You can now load your data below.'**
  String get impConnectOk;

  /// No description provided for @impConnectDenied.
  ///
  /// In en, this message translates to:
  /// **'Access was not approved, so nothing was connected.'**
  String get impConnectDenied;

  /// No description provided for @impConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'The connection could not be completed. Please try again.'**
  String get impConnectFailed;

  /// No description provided for @impHowTitle.
  ///
  /// In en, this message translates to:
  /// **'In {system}'**
  String impHowTitle(String system);

  /// No description provided for @impHowQbo1.
  ///
  /// In en, this message translates to:
  /// **'Reports → Account List → Export to Excel (or CSV).'**
  String get impHowQbo1;

  /// No description provided for @impHowQbo2.
  ///
  /// In en, this message translates to:
  /// **'Reports → Customer Contact List and Vendor Contact List → Export.'**
  String get impHowQbo2;

  /// No description provided for @impHowQbo3.
  ///
  /// In en, this message translates to:
  /// **'Reports → Trial Balance, set the date you are moving from → Export.'**
  String get impHowQbo3;

  /// No description provided for @impHowZoho1.
  ///
  /// In en, this message translates to:
  /// **'Accountant → Chart of Accounts → ⋯ → Export Chart of Accounts.'**
  String get impHowZoho1;

  /// No description provided for @impHowZoho2.
  ///
  /// In en, this message translates to:
  /// **'Sales → Customers and Purchases → Vendors → ⋯ → Export (or Settings → Data Backup).'**
  String get impHowZoho2;

  /// No description provided for @impHowZoho3.
  ///
  /// In en, this message translates to:
  /// **'Reports → Accountant → Trial Balance, set the date you are moving from → Export.'**
  String get impHowZoho3;

  /// No description provided for @impHowOther1.
  ///
  /// In en, this message translates to:
  /// **'Use the sample files below as a guide: one for accounts, one for customers or vendors, one for the trial balance.'**
  String get impHowOther1;

  /// No description provided for @impHowOther2.
  ///
  /// In en, this message translates to:
  /// **'Any system that can export a list to CSV or Excel works if it has the same columns.'**
  String get impHowOther2;

  /// No description provided for @impHowNote.
  ///
  /// In en, this message translates to:
  /// **'Menu names differ a little between versions. Excel (.xlsx) and CSV files both work.'**
  String get impHowNote;

  /// No description provided for @impStepFiles.
  ///
  /// In en, this message translates to:
  /// **'2 · Upload what you have (all optional)'**
  String get impStepFiles;

  /// No description provided for @impFileAccounts.
  ///
  /// In en, this message translates to:
  /// **'Chart of accounts'**
  String get impFileAccounts;

  /// No description provided for @impFileAccountsHint.
  ///
  /// In en, this message translates to:
  /// **'Columns: Account name and Account type.'**
  String get impFileAccountsHint;

  /// No description provided for @impFileTb.
  ///
  /// In en, this message translates to:
  /// **'Trial balance'**
  String get impFileTb;

  /// No description provided for @impFileTbHint.
  ///
  /// In en, this message translates to:
  /// **'Columns: Account, Debit, Credit (or one Balance column).'**
  String get impFileTbHint;

  /// No description provided for @impFileCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get impFileCustomers;

  /// No description provided for @impFileCustomersHint.
  ///
  /// In en, this message translates to:
  /// **'Name, email, phone, address, tax number, terms, currency.'**
  String get impFileCustomersHint;

  /// No description provided for @impFileVendors.
  ///
  /// In en, this message translates to:
  /// **'Vendors'**
  String get impFileVendors;

  /// No description provided for @impFileVendorsHint.
  ///
  /// In en, this message translates to:
  /// **'Same columns as customers.'**
  String get impFileVendorsHint;

  /// No description provided for @impFileItems.
  ///
  /// In en, this message translates to:
  /// **'Products and services'**
  String get impFileItems;

  /// No description provided for @impFileItemsHint.
  ///
  /// In en, this message translates to:
  /// **'Item name, SKU, type, selling price, purchase cost, tax.'**
  String get impFileItemsHint;

  /// No description provided for @impFileInvoices.
  ///
  /// In en, this message translates to:
  /// **'Open invoices (unpaid)'**
  String get impFileInvoices;

  /// No description provided for @impFileInvoicesHint.
  ///
  /// In en, this message translates to:
  /// **'Invoice number, customer, date, due date, balance. The A/R Aging Detail report works.'**
  String get impFileInvoicesHint;

  /// No description provided for @impFileBills.
  ///
  /// In en, this message translates to:
  /// **'Open bills (unpaid)'**
  String get impFileBills;

  /// No description provided for @impFileBillsHint.
  ///
  /// In en, this message translates to:
  /// **'Bill number, vendor, date, due date, balance. The A/P Aging Detail report works.'**
  String get impFileBillsHint;

  /// No description provided for @impFileCredits.
  ///
  /// In en, this message translates to:
  /// **'Customer credits (unapplied)'**
  String get impFileCredits;

  /// No description provided for @impFileCreditsHint.
  ///
  /// In en, this message translates to:
  /// **'Customer, date, number, unapplied amount. Filled from the A/R Aging Detail report if you upload it as open invoices.'**
  String get impFileCreditsHint;

  /// No description provided for @impChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get impChooseFile;

  /// No description provided for @impReplaceFile.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get impReplaceFile;

  /// No description provided for @impRemoveFile.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get impRemoveFile;

  /// No description provided for @impSample.
  ///
  /// In en, this message translates to:
  /// **'Save the sample file'**
  String get impSample;

  /// No description provided for @impRows.
  ///
  /// In en, this message translates to:
  /// **'{count} rows'**
  String impRows(int count);

  /// No description provided for @impSkippedContacts.
  ///
  /// In en, this message translates to:
  /// **'{count} contact(s) will be skipped'**
  String impSkippedContacts(int count);

  /// No description provided for @impSkippedItems.
  ///
  /// In en, this message translates to:
  /// **'{count} product(s) will be skipped'**
  String impSkippedItems(int count);

  /// No description provided for @impStepAccounts.
  ///
  /// In en, this message translates to:
  /// **'3 · Check how each account is classified'**
  String get impStepAccounts;

  /// No description provided for @impChooseTypes.
  ///
  /// In en, this message translates to:
  /// **'Choose a type for the {count} account(s) marked below. AskVi Books needs one for each.'**
  String impChooseTypes(int count);

  /// No description provided for @impUsesReceivable.
  ///
  /// In en, this message translates to:
  /// **'Uses the built-in Accounts receivable account'**
  String get impUsesReceivable;

  /// No description provided for @impUsesPayable.
  ///
  /// In en, this message translates to:
  /// **'Uses the built-in Accounts payable account'**
  String get impUsesPayable;

  /// No description provided for @impBecomesBank.
  ///
  /// In en, this message translates to:
  /// **'Becomes an AskVi bank account'**
  String get impBecomesBank;

  /// No description provided for @impNotInChart.
  ///
  /// In en, this message translates to:
  /// **'not in the chart file'**
  String get impNotInChart;

  /// No description provided for @impChooseType.
  ///
  /// In en, this message translates to:
  /// **'Choose a type'**
  String get impChooseType;

  /// No description provided for @impStepOpening.
  ///
  /// In en, this message translates to:
  /// **'4 · Opening balances'**
  String get impStepOpening;

  /// No description provided for @impBalancesAsAt.
  ///
  /// In en, this message translates to:
  /// **'Balances as at'**
  String get impBalancesAsAt;

  /// No description provided for @impPeriodNote.
  ///
  /// In en, this message translates to:
  /// **'The date must fall inside your open period ({start} to {end}).'**
  String impPeriodNote(String start, String end);

  /// No description provided for @impNoPeriod.
  ///
  /// In en, this message translates to:
  /// **'There is no open accounting period yet, so opening balances cannot be posted.'**
  String get impNoPeriod;

  /// No description provided for @impIncludePnl.
  ///
  /// In en, this message translates to:
  /// **'Include income and expense balances'**
  String get impIncludePnl;

  /// No description provided for @impIncludePnlNote.
  ///
  /// In en, this message translates to:
  /// **'Tick this if you are moving part-way through a year and want year-to-date profit carried over; leave it off to start the year fresh and move last year\'s result into equity.'**
  String get impIncludePnlNote;

  /// No description provided for @impCreditsNote.
  ///
  /// In en, this message translates to:
  /// **'Customer credits not yet applied to an invoice ({count} from {customers} customers, {amount}) go to Customer Deposits, one entry per customer.'**
  String impCreditsNote(int count, int customers, String amount);

  /// No description provided for @impCreditsNeedInvoices.
  ///
  /// In en, this message translates to:
  /// **'Customer credits ({amount}) are only posted together with open invoices. Load the open invoices too.'**
  String impCreditsNeedInvoices(String amount);

  /// No description provided for @impDocsNote.
  ///
  /// In en, this message translates to:
  /// **'Open invoices ({invoices}, {invoiceTotal}) and bills ({bills}, {billTotal}) are posted one by one, so the receivable and payable lines of the trial balance are not posted again. Any difference between them goes to opening equity.'**
  String impDocsNote(
    int invoices,
    String invoiceTotal,
    int bills,
    String billTotal,
  );

  /// No description provided for @impTbTotals.
  ///
  /// In en, this message translates to:
  /// **'Trial balance in your file: debits {debit} · credits {credit}'**
  String impTbTotals(String debit, String credit);

  /// No description provided for @impBalanced.
  ///
  /// In en, this message translates to:
  /// **'balanced'**
  String get impBalanced;

  /// No description provided for @impDifference.
  ///
  /// In en, this message translates to:
  /// **'difference {amount}'**
  String impDifference(String amount);

  /// No description provided for @impRun.
  ///
  /// In en, this message translates to:
  /// **'Import into AskVi Books'**
  String get impRun;

  /// No description provided for @impRunning.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get impRunning;

  /// No description provided for @impFailed.
  ///
  /// In en, this message translates to:
  /// **'The import stopped unexpectedly. Nothing is lost: run it again and it will skip what is already there.'**
  String get impFailed;

  /// No description provided for @impDone.
  ///
  /// In en, this message translates to:
  /// **'Import finished'**
  String get impDone;

  /// No description provided for @impResAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts: {added} added, {reused} already there, {failed} not added.'**
  String impResAccounts(int added, int reused, int failed);

  /// No description provided for @impResContacts.
  ///
  /// In en, this message translates to:
  /// **'Customers and vendors: {saved} saved, {failed} not saved.'**
  String impResContacts(int saved, int failed);

  /// No description provided for @impResItems.
  ///
  /// In en, this message translates to:
  /// **'Products and services: {added} added, {reused} already there, {failed} not added.'**
  String impResItems(int added, int reused, int failed);

  /// No description provided for @impResDocs.
  ///
  /// In en, this message translates to:
  /// **'Open invoices and bills: {posted} posted ({amount}), {reused} already there, {failed} not posted.'**
  String impResDocs(int posted, String amount, int reused, int failed);

  /// No description provided for @impResCredits.
  ///
  /// In en, this message translates to:
  /// **'Customer credits: {posted} customers posted ({amount}), {reused} already there.'**
  String impResCredits(int posted, String amount, int reused);

  /// No description provided for @impResOpeningPosted.
  ///
  /// In en, this message translates to:
  /// **'Opening balances: posted ({lines} lines).'**
  String impResOpeningPosted(int lines);

  /// No description provided for @impResOpeningAlready.
  ///
  /// In en, this message translates to:
  /// **'Opening balances: already posted earlier, so not posted again.'**
  String get impResOpeningAlready;

  /// No description provided for @impResOpeningFailed.
  ///
  /// In en, this message translates to:
  /// **'Opening balances: not posted. {message}'**
  String impResOpeningFailed(String message);

  /// No description provided for @impResOpeningSkipped.
  ///
  /// In en, this message translates to:
  /// **'Opening balances: not included.'**
  String get impResOpeningSkipped;

  /// No description provided for @impNotAdded.
  ///
  /// In en, this message translates to:
  /// **'What was not added'**
  String get impNotAdded;

  /// No description provided for @impStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get impStartOver;

  /// No description provided for @impHistTitle.
  ///
  /// In en, this message translates to:
  /// **'Full history from QuickBooks'**
  String get impHistTitle;

  /// No description provided for @impHistNote.
  ///
  /// In en, this message translates to:
  /// **'Every invoice, payment, bill, expense, transfer and journal from a start date, with balances on that date. Your reports, unpaid invoices and VAT then continue here. Run it again any time before you stop using QuickBooks to bring in what changed.'**
  String get impHistNote;

  /// No description provided for @impHistStart.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get impHistStart;

  /// No description provided for @impHistCheck.
  ///
  /// In en, this message translates to:
  /// **'Check what will come in'**
  String get impHistCheck;

  /// No description provided for @impHistPreview.
  ///
  /// In en, this message translates to:
  /// **'{count} entries since {date}. {accounts} accounts will be added.'**
  String impHistPreview(int count, String date, int accounts);

  /// No description provided for @impHistFresh.
  ///
  /// In en, this message translates to:
  /// **'Books already has {count} entries. Start a fresh book: they are archived (kept, not shown in reports) and the QuickBooks history replaces them. Only the company owner can do this.'**
  String impHistFresh(int count);

  /// No description provided for @impHistRun.
  ///
  /// In en, this message translates to:
  /// **'Import full history'**
  String get impHistRun;

  /// No description provided for @impHistReading.
  ///
  /// In en, this message translates to:
  /// **'Reading QuickBooks…'**
  String get impHistReading;

  /// No description provided for @impHistAccounts.
  ///
  /// In en, this message translates to:
  /// **'Setting up accounts…'**
  String get impHistAccounts;

  /// No description provided for @impHistOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening balances…'**
  String get impHistOpening;

  /// No description provided for @impHistMonth.
  ///
  /// In en, this message translates to:
  /// **'{month} ({n} of {total})…'**
  String impHistMonth(String month, int n, int total);

  /// No description provided for @impHistFx.
  ///
  /// In en, this message translates to:
  /// **'Euro, dollar and other currency accounts…'**
  String get impHistFx;

  /// No description provided for @impHistFxGap.
  ///
  /// In en, this message translates to:
  /// **'{name}: {count} entries have no {currency} amount (AED is right)'**
  String impHistFxGap(String name, int count, String currency);

  /// No description provided for @impHistFxFailed.
  ///
  /// In en, this message translates to:
  /// **'Currency accounts: {message} (AED balances are right)'**
  String impHistFxFailed(String message);

  /// No description provided for @impHistComparing.
  ///
  /// In en, this message translates to:
  /// **'Comparing with QuickBooks…'**
  String get impHistComparing;

  /// No description provided for @impHistDone.
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get impHistDone;

  /// No description provided for @impHistCounts.
  ///
  /// In en, this message translates to:
  /// **'{posted} added, {replayed} already here, {changed} to review, {failed} not imported.'**
  String impHistCounts(int posted, int replayed, int changed, int failed);

  /// No description provided for @impHistMatch.
  ///
  /// In en, this message translates to:
  /// **'{date}: all {count} accounts match QuickBooks'**
  String impHistMatch(String date, int count);

  /// No description provided for @impHistDiffer.
  ///
  /// In en, this message translates to:
  /// **'{date}: {count} of {total} accounts differ from QuickBooks'**
  String impHistDiffer(String date, int count, int total);

  /// No description provided for @impHistDiffLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: QuickBooks {qbo}, AskVi {askvi}'**
  String impHistDiffLine(String name, String qbo, String askvi);

  /// No description provided for @impHistProblems.
  ///
  /// In en, this message translates to:
  /// **'{count} entries need a look'**
  String impHistProblems(int count);

  /// No description provided for @impHistKept.
  ///
  /// In en, this message translates to:
  /// **'What was imported so far is kept; press Import again to carry on.'**
  String get impHistKept;

  /// No description provided for @impHistNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'QuickBooks did not answer. Try again.'**
  String get impHistNoAnswer;

  /// No description provided for @salesCannotEdit.
  ///
  /// In en, this message translates to:
  /// **'You can view this invoice but your role cannot change it.'**
  String get salesCannotEdit;

  /// No description provided for @salesNoLinesToEdit.
  ///
  /// In en, this message translates to:
  /// **'This invoice has no lines to change. Delete it and make a new one.'**
  String get salesNoLinesToEdit;

  /// No description provided for @salesDueCustom.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get salesDueCustom;

  /// No description provided for @salesDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get salesDueDate;

  /// No description provided for @rptUnbalancedDiff.
  ///
  /// In en, this message translates to:
  /// **'Difference: {amount}'**
  String rptUnbalancedDiff(String amount);

  /// No description provided for @rptUnbalancedHelp.
  ///
  /// In en, this message translates to:
  /// **'Every entry posts equal debits and credits, so a difference usually comes from opening balances brought in unevenly or an entry on an account missing from the chart. Open the trial balance to see which accounts carry it, open that account\'s ledger, and correct the entry with a journal.'**
  String get rptUnbalancedHelp;

  /// No description provided for @vatBox.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get vatBox;

  /// No description provided for @vatBoxStandardIn.
  ///
  /// In en, this message translates to:
  /// **'Standard rated supplies, {emirate}'**
  String vatBoxStandardIn(String emirate);

  /// No description provided for @vatBoxStandardNoEmirate.
  ///
  /// In en, this message translates to:
  /// **'Standard rated supplies, emirate not set'**
  String get vatBoxStandardNoEmirate;

  /// No description provided for @vatBoxTotalOutputs.
  ///
  /// In en, this message translates to:
  /// **'Total outputs'**
  String get vatBoxTotalOutputs;

  /// No description provided for @vatBoxExpenses.
  ///
  /// In en, this message translates to:
  /// **'Standard rated expenses'**
  String get vatBoxExpenses;

  /// No description provided for @vatBoxTotalInputs.
  ///
  /// In en, this message translates to:
  /// **'Total inputs'**
  String get vatBoxTotalInputs;

  /// No description provided for @vatReturnTitle.
  ///
  /// In en, this message translates to:
  /// **'VAT 201 return'**
  String get vatReturnTitle;

  /// No description provided for @vatUnassignedNote.
  ///
  /// In en, this message translates to:
  /// **'{count} invoices have no place of supply, so they sit in the “emirate not set” row. The FTA return needs each sale in an emirate: set the place of supply on those invoices before you file.'**
  String vatUnassignedNote(int count);

  /// No description provided for @vatWorkingPaper.
  ///
  /// In en, this message translates to:
  /// **'Built from {count} posted documents. Credit notes appear as adjustments. Boxes for reverse charge, imports and tourist refunds are not tracked, so enter those on the FTA portal. This is a working paper, not a filed return.'**
  String vatWorkingPaper(int count);

  /// No description provided for @vatReturnsOnRecord.
  ///
  /// In en, this message translates to:
  /// **'VAT returns on record'**
  String get vatReturnsOnRecord;

  /// No description provided for @vatMarkFiled.
  ///
  /// In en, this message translates to:
  /// **'Mark as filed'**
  String get vatMarkFiled;

  /// No description provided for @vatMarkFiledTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark {period} as filed?'**
  String vatMarkFiledTitle(String period);

  /// No description provided for @vatMarkFiledBody.
  ///
  /// In en, this message translates to:
  /// **'Record that this return was filed with the Federal Tax Authority outside AskVi.'**
  String get vatMarkFiledBody;

  /// No description provided for @vatMarkedFiled.
  ///
  /// In en, this message translates to:
  /// **'Recorded as filed outside AskVi.'**
  String get vatMarkedFiled;

  /// No description provided for @salesFxBalance.
  ///
  /// In en, this message translates to:
  /// **'Still owed: {foreign} ({aed} in the books)'**
  String salesFxBalance(String foreign, String aed);

  /// No description provided for @salesFxRate.
  ///
  /// In en, this message translates to:
  /// **'Rate (1 {currency} in AED)'**
  String salesFxRate(String currency);

  /// No description provided for @salesFxAedReceived.
  ///
  /// In en, this message translates to:
  /// **'AED received by the bank'**
  String get salesFxAedReceived;

  /// No description provided for @salesFxEnterBoth.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount in the invoice currency and the AED received.'**
  String get salesFxEnterBoth;

  /// No description provided for @salesFxGain.
  ///
  /// In en, this message translates to:
  /// **'Exchange gain {amount}'**
  String salesFxGain(String amount);

  /// No description provided for @salesFxLoss.
  ///
  /// In en, this message translates to:
  /// **'Exchange loss {amount}'**
  String salesFxLoss(String amount);

  /// No description provided for @salesFxMarksPaid.
  ///
  /// In en, this message translates to:
  /// **'Invoice will be marked Paid.'**
  String get salesFxMarksPaid;

  /// No description provided for @salesFxStaysOpen.
  ///
  /// In en, this message translates to:
  /// **'Invoice stays awaiting payment until the balance in {currency} is cleared.'**
  String salesFxStaysOpen(String currency);

  /// No description provided for @salesFxKeptInAccount.
  ///
  /// In en, this message translates to:
  /// **'This account is kept in {currency}: the amount received in {currency} is recorded on it too.'**
  String salesFxKeptInAccount(String currency);

  /// No description provided for @salesFxCreditRate.
  ///
  /// In en, this message translates to:
  /// **'Credited in {currency} at the invoice\'s own rate, so it clears the same AED the invoice was booked at.'**
  String salesFxCreditRate(String currency);

  /// No description provided for @cancelPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel your paid plan?'**
  String get cancelPlanTitle;

  /// No description provided for @cancelPlanBody.
  ///
  /// In en, this message translates to:
  /// **'The plan stays on until the end of the period you paid for, then stops. No more card payments are taken. Nothing is bought or charged now.'**
  String get cancelPlanBody;

  /// No description provided for @cancelPlanAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel paid plan'**
  String get cancelPlanAction;

  /// No description provided for @cancelPlanDone.
  ///
  /// In en, this message translates to:
  /// **'Plan cancelled. It will not renew.'**
  String get cancelPlanDone;

  /// No description provided for @spendWholeQuantity.
  ///
  /// In en, this message translates to:
  /// **'Use whole quantities on a bill or expense (no 1.5). Put the price for the whole amount instead.'**
  String get spendWholeQuantity;

  /// No description provided for @spendFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 8 MB.'**
  String get spendFileTooLarge;

  /// No description provided for @spendFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get spendFiles;

  /// No description provided for @spendNoFiles.
  ///
  /// In en, this message translates to:
  /// **'No files kept with this one'**
  String get spendNoFiles;

  /// No description provided for @spendAddFile.
  ///
  /// In en, this message translates to:
  /// **'Add a file'**
  String get spendAddFile;

  /// No description provided for @spendRateKept.
  ///
  /// In en, this message translates to:
  /// **'VAT at {rate}%, as saved on this one.'**
  String spendRateKept(String rate);

  /// No description provided for @spendPostedTitle.
  ///
  /// In en, this message translates to:
  /// **'Already in the books'**
  String get spendPostedTitle;

  /// No description provided for @spendPostedBody.
  ///
  /// In en, this message translates to:
  /// **'Only a draft can be changed. To correct this one, reverse its journal in Journals, then record it again.'**
  String get spendPostedBody;

  /// No description provided for @spendArchived.
  ///
  /// In en, this message translates to:
  /// **'This one is archived. Restore it to change it.'**
  String get spendArchived;

  /// No description provided for @spendRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get spendRestore;

  /// No description provided for @periodOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Open the books?'**
  String get periodOpenTitle;

  /// No description provided for @periodOpenBody.
  ///
  /// In en, this message translates to:
  /// **'No accounting period is open for this company yet. Opening the books sets up its accounts and an open period, as opening Books on the website does. Nothing is posted.'**
  String get periodOpenBody;

  /// No description provided for @periodOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open the books'**
  String get periodOpenAction;

  /// No description provided for @periodOpened.
  ///
  /// In en, this message translates to:
  /// **'The books are open.'**
  String get periodOpened;

  /// No description provided for @periodTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounting period'**
  String get periodTitle;

  /// No description provided for @periodOpenLabel.
  ///
  /// In en, this message translates to:
  /// **'Open period'**
  String get periodOpenLabel;

  /// No description provided for @periodNone.
  ///
  /// In en, this message translates to:
  /// **'No period is open'**
  String get periodNone;

  /// No description provided for @periodOpenBadge.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get periodOpenBadge;

  /// No description provided for @estEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Change {number}'**
  String estEditTitle(String number);

  /// No description provided for @estExpiryRule.
  ///
  /// In en, this message translates to:
  /// **'The valid-until date cannot be before the estimate date.'**
  String get estExpiryRule;

  /// No description provided for @estDiscountTooBig.
  ///
  /// In en, this message translates to:
  /// **'The discount is not valid, or it is more than the estimate total.'**
  String get estDiscountTooBig;

  /// No description provided for @estValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get estValidUntil;

  /// No description provided for @estPaymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get estPaymentTerms;

  /// No description provided for @docSearch.
  ///
  /// In en, this message translates to:
  /// **'Search file names'**
  String get docSearch;

  /// No description provided for @docNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No file name has “{query}”'**
  String docNoMatch(String query);

  /// No description provided for @docShowing.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total}'**
  String docShowing(int shown, int total);

  /// No description provided for @docShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get docShowMore;

  /// No description provided for @docSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {total}'**
  String docSeeAll(num total);

  /// No description provided for @bsetImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get bsetImportTitle;

  /// No description provided for @bsetImportData.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get bsetImportData;

  /// No description provided for @bsetImportBody.
  ///
  /// In en, this message translates to:
  /// **'Bring in history from QuickBooks or a spreadsheet'**
  String get bsetImportBody;

  /// No description provided for @bsetLogoSaved.
  ///
  /// In en, this message translates to:
  /// **'Logo saved. All invoices now show it.'**
  String get bsetLogoSaved;

  /// No description provided for @bsetLogoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Logo removed. Invoices now show your company name.'**
  String get bsetLogoRemoved;

  /// No description provided for @bsetLogoGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get bsetLogoGallery;

  /// No description provided for @bsetLogoFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get bsetLogoFile;

  /// No description provided for @bsetLogoType.
  ///
  /// In en, this message translates to:
  /// **'Use a PNG or JPG image.'**
  String get bsetLogoType;

  /// No description provided for @bsetLogoTooBig.
  ///
  /// In en, this message translates to:
  /// **'Keep the logo under 280 KB.'**
  String get bsetLogoTooBig;

  /// No description provided for @bsetLogoReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get bsetLogoReplace;

  /// No description provided for @bsetLogoRule.
  ///
  /// In en, this message translates to:
  /// **'PNG or JPG, up to 280 KB. Shown on all your invoices, old and new. With no logo, invoices show your company name.'**
  String get bsetLogoRule;

  /// No description provided for @helpSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search help, for example \"add an employee\"'**
  String get helpSearchHint;

  /// No description provided for @helpTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get helpTopics;

  /// No description provided for @helpPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular articles'**
  String get helpPopular;

  /// No description provided for @helpResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get helpResults;

  /// No description provided for @helpNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get helpNoResults;

  /// No description provided for @helpNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try other words, or ask Vi. Vi answers in your own books.'**
  String get helpNoResultsBody;

  /// No description provided for @helpOfflineShowing.
  ///
  /// In en, this message translates to:
  /// **'No connection. Showing what was loaded before.'**
  String get helpOfflineShowing;

  /// No description provided for @helpArticleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} articles'**
  String helpArticleCount(int count);

  /// No description provided for @helpStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get helpStepsTitle;

  /// No description provided for @helpTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get helpTipsTitle;

  /// No description provided for @helpRelatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Related articles'**
  String get helpRelatedTitle;

  /// No description provided for @helpOpenScreen.
  ///
  /// In en, this message translates to:
  /// **'Open this screen'**
  String get helpOpenScreen;

  /// No description provided for @helpAskViAbout.
  ///
  /// In en, this message translates to:
  /// **'Ask Vi about this'**
  String get helpAskViAbout;

  /// No description provided for @helpStillStuck.
  ///
  /// In en, this message translates to:
  /// **'Still stuck? Open a support ticket'**
  String get helpStillStuck;

  /// No description provided for @helpArticleMissing.
  ///
  /// In en, this message translates to:
  /// **'This article is not available'**
  String get helpArticleMissing;

  /// No description provided for @helpArticleMissingBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been renamed. Go back and search again.'**
  String get helpArticleMissingBody;

  /// No description provided for @rcptTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales receipts'**
  String get rcptTitle;

  /// No description provided for @rcptNew.
  ///
  /// In en, this message translates to:
  /// **'New sales receipt'**
  String get rcptNew;

  /// No description provided for @rcptSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by customer or number'**
  String get rcptSearchHint;

  /// No description provided for @rcptEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sales receipts yet'**
  String get rcptEmpty;

  /// No description provided for @rcptEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Use a sales receipt when the customer pays at the time of sale.'**
  String get rcptEmptyBody;

  /// No description provided for @rcptNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No receipt matches your search'**
  String get rcptNoMatch;

  /// No description provided for @rcptTotalSum.
  ///
  /// In en, this message translates to:
  /// **'Total of the receipts shown'**
  String get rcptTotalSum;

  /// No description provided for @rcptViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales receipt'**
  String get rcptViewTitle;

  /// No description provided for @rcptMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get rcptMethod;

  /// No description provided for @rcptMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get rcptMethodCash;

  /// No description provided for @rcptMethodCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get rcptMethodCard;

  /// No description provided for @rcptMethodBank.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get rcptMethodBank;

  /// No description provided for @rcptMethodCheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get rcptMethodCheque;

  /// No description provided for @rcptSave.
  ///
  /// In en, this message translates to:
  /// **'Save receipt'**
  String get rcptSave;

  /// No description provided for @rcptSaveSend.
  ///
  /// In en, this message translates to:
  /// **'Save and send receipt'**
  String get rcptSaveSend;

  /// No description provided for @rcptSaved.
  ///
  /// In en, this message translates to:
  /// **'Receipt saved'**
  String get rcptSaved;

  /// No description provided for @rcptNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose the bank or cash account the money went into.'**
  String get rcptNoAccount;

  /// No description provided for @rcptNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'No bank or cash account found. Add one on the website first.'**
  String get rcptNoAccounts;

  /// No description provided for @rcptCannotPost.
  ///
  /// In en, this message translates to:
  /// **'You can read receipts, but your role cannot create them.'**
  String get rcptCannotPost;

  /// No description provided for @rcptPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid by {method}'**
  String rcptPaidOn(String method);

  /// No description provided for @rcptPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get rcptPreview;

  /// No description provided for @rcptShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get rcptShare;

  /// No description provided for @rcptLineTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get rcptLineTotal;

  /// No description provided for @lightSalesReceipts.
  ///
  /// In en, this message translates to:
  /// **'Sales receipts'**
  String get lightSalesReceipts;

  /// No description provided for @lightSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get lightSubscription;

  /// No description provided for @lightSubscriptionSub.
  ///
  /// In en, this message translates to:
  /// **'Your plan, usage and renewal date'**
  String get lightSubscriptionSub;

  /// No description provided for @lightRenewsOn.
  ///
  /// In en, this message translates to:
  /// **'Renews on {date}'**
  String lightRenewsOn(String date);

  /// No description provided for @lightEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}'**
  String lightEndsOn(String date);

  /// No description provided for @lightFreeMonthNote.
  ///
  /// In en, this message translates to:
  /// **'AskVi Business is included until {date}. After that the company moves to the Free plan.'**
  String lightFreeMonthNote(String date);

  /// No description provided for @lightFullReports.
  ///
  /// In en, this message translates to:
  /// **'Full reports on the website'**
  String get lightFullReports;

  /// No description provided for @lightFullReportsSub.
  ///
  /// In en, this message translates to:
  /// **'Balance sheet, cash flow, comparisons and downloads'**
  String get lightFullReportsSub;

  /// No description provided for @lightSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get lightSave;

  /// No description provided for @lightSaveSend.
  ///
  /// In en, this message translates to:
  /// **'Save & send'**
  String get lightSaveSend;

  /// No description provided for @lightSaveSendEstimate.
  ///
  /// In en, this message translates to:
  /// **'Save and send'**
  String get lightSaveSendEstimate;

  /// No description provided for @lightPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get lightPreview;

  /// No description provided for @lightDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get lightDownload;

  /// No description provided for @lightShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get lightShare;

  /// No description provided for @lightNoPdfViewer.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open PDFs. Use Download or Share instead.'**
  String get lightNoPdfViewer;

  /// No description provided for @lightSavedNotIssued.
  ///
  /// In en, this message translates to:
  /// **'Saved, but it could not be issued yet, so it was not sent.'**
  String get lightSavedNotIssued;

  /// No description provided for @lightRolesOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Detailed permissions can be set on the website.'**
  String get lightRolesOnWeb;

  /// No description provided for @lightSettingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get lightSettingsProfile;

  /// No description provided for @invProduct.
  ///
  /// In en, this message translates to:
  /// **'Product or service'**
  String get invProduct;

  /// No description provided for @invProductHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a saved item, or type below'**
  String get invProductHint;

  /// No description provided for @invProductSearch.
  ///
  /// In en, this message translates to:
  /// **'Search products and services'**
  String get invProductSearch;

  /// No description provided for @invProductNone.
  ///
  /// In en, this message translates to:
  /// **'No saved product matches.'**
  String get invProductNone;

  /// No description provided for @invProductAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a new product'**
  String get invProductAdd;

  /// No description provided for @invProductClear.
  ///
  /// In en, this message translates to:
  /// **'Remove the link to the saved item'**
  String get invProductClear;

  /// No description provided for @invCustomerPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a saved customer'**
  String get invCustomerPick;

  /// No description provided for @invCustomerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search customers'**
  String get invCustomerSearch;

  /// No description provided for @invCustomerNone.
  ///
  /// In en, this message translates to:
  /// **'No saved customer matches.'**
  String get invCustomerNone;

  /// No description provided for @invBillTo.
  ///
  /// In en, this message translates to:
  /// **'Bill to details'**
  String get invBillTo;

  /// No description provided for @invBillToNote.
  ///
  /// In en, this message translates to:
  /// **'Saved on the customer, so the next invoice has them too.'**
  String get invBillToNote;

  /// No description provided for @invEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get invEmail;

  /// No description provided for @invPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get invPhone;

  /// No description provided for @invTrn.
  ///
  /// In en, this message translates to:
  /// **'TRN (15 digits)'**
  String get invTrn;

  /// No description provided for @invAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get invAddress;

  /// No description provided for @invReference.
  ///
  /// In en, this message translates to:
  /// **'PO / reference'**
  String get invReference;

  /// No description provided for @invTrnBad.
  ///
  /// In en, this message translates to:
  /// **'A TRN has 15 digits.'**
  String get invTrnBad;

  /// No description provided for @invEmailBad.
  ///
  /// In en, this message translates to:
  /// **'Check the email address.'**
  String get invEmailBad;

  /// No description provided for @invDetails.
  ///
  /// In en, this message translates to:
  /// **'Extra details'**
  String get invDetails;

  /// No description provided for @invLineDetails.
  ///
  /// In en, this message translates to:
  /// **'Line details'**
  String get invLineDetails;

  /// No description provided for @invFilled.
  ///
  /// In en, this message translates to:
  /// **'{count} filled'**
  String invFilled(int count);

  /// No description provided for @invPackHint.
  ///
  /// In en, this message translates to:
  /// **'This looks like a {pack} business. Turn on its invoice fields on the website (Books settings).'**
  String invPackHint(String pack);

  /// No description provided for @invFieldNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get invFieldNone;

  /// No description provided for @invFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get invFieldDate;

  /// No description provided for @invFieldBad.
  ///
  /// In en, this message translates to:
  /// **'Check {field}.'**
  String invFieldBad(String field);

  /// No description provided for @legalTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal & agreements'**
  String get legalTitle;

  /// No description provided for @legalAgreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Please review and agree'**
  String get legalAgreeTitle;

  /// No description provided for @legalAgreeLede.
  ///
  /// In en, this message translates to:
  /// **'Tick each box to continue. You can read every document first.'**
  String get legalAgreeLede;

  /// No description provided for @legalSupport.
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get legalSupport;

  /// No description provided for @legalSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get legalSecurity;

  /// No description provided for @legalDpa.
  ///
  /// In en, this message translates to:
  /// **'Data processing agreement'**
  String get legalDpa;

  /// No description provided for @legalServiceTerms.
  ///
  /// In en, this message translates to:
  /// **'Professional services terms'**
  String get legalServiceTerms;

  /// No description provided for @legalHistory.
  ///
  /// In en, this message translates to:
  /// **'What you accepted'**
  String get legalHistory;

  /// No description provided for @legalNoHistory.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet.'**
  String get legalNoHistory;

  /// No description provided for @aiConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Share data with AI providers?'**
  String get aiConsentTitle;

  /// No description provided for @aiConsentBody.
  ///
  /// In en, this message translates to:
  /// **'To answer in Vi, turn speech into text and read documents, AskVi sends what you type, say or attach, with the company records needed, to Anthropic and OpenAI. They may process it outside your country.'**
  String get aiConsentBody;

  /// No description provided for @aiAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get aiAllow;

  /// No description provided for @aiNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Vi, voice and document reading need your permission to share data with the AI providers.'**
  String get aiNotAllowed;

  /// No description provided for @aiSharing.
  ///
  /// In en, this message translates to:
  /// **'AI data sharing'**
  String get aiSharing;

  /// No description provided for @dictTitle.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get dictTitle;

  /// No description provided for @dictByPhone.
  ///
  /// In en, this message translates to:
  /// **'Voice typing by your phone, which may send audio to Apple or Google.'**
  String get dictByPhone;

  /// No description provided for @dictListening.
  ///
  /// In en, this message translates to:
  /// **'Start speaking. Your words appear here as you talk.'**
  String get dictListening;

  /// No description provided for @dictLiveOff.
  ///
  /// In en, this message translates to:
  /// **'Live words aren’t available right now. Keep talking — your words appear when you tap Done.'**
  String get dictLiveOff;

  /// No description provided for @dictAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone to begin…'**
  String get dictAllow;

  /// No description provided for @dictHint.
  ///
  /// In en, this message translates to:
  /// **'Pauses are fine. When you tap Done, punctuation and numbers are tidied up for you to check.'**
  String get dictHint;

  /// No description provided for @dictSecondsLeft.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds left — dictation stops at 5:00'**
  String dictSecondsLeft(int seconds);

  /// No description provided for @dictDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get dictDone;

  /// No description provided for @dictCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dictCancel;

  /// No description provided for @dictPolishing.
  ///
  /// In en, this message translates to:
  /// **'Adding punctuation, numbers and spelling'**
  String get dictPolishing;

  /// No description provided for @dictFinishing.
  ///
  /// In en, this message translates to:
  /// **'Finishing your words…'**
  String get dictFinishing;

  /// No description provided for @dictWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a free slot — {count} ahead of you'**
  String dictWaiting(int count);

  /// No description provided for @dictServerNote.
  ///
  /// In en, this message translates to:
  /// **'Processed on AskVi’s own servers. The recording is deleted as soon as it is transcribed.'**
  String get dictServerNote;

  /// No description provided for @dictUseWords.
  ///
  /// In en, this message translates to:
  /// **'Use words so far'**
  String get dictUseWords;

  /// No description provided for @dictCheckEdit.
  ///
  /// In en, this message translates to:
  /// **'Check and edit your words'**
  String get dictCheckEdit;

  /// No description provided for @dictDoubleCheck.
  ///
  /// In en, this message translates to:
  /// **'Double-check these before you send'**
  String get dictDoubleCheck;

  /// No description provided for @dictNothingSent.
  ///
  /// In en, this message translates to:
  /// **'Nothing goes to Vi until you tap Send.'**
  String get dictNothingSent;

  /// No description provided for @dictDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get dictDiscard;

  /// No description provided for @dictRecordMore.
  ///
  /// In en, this message translates to:
  /// **'Record more'**
  String get dictRecordMore;

  /// No description provided for @dictAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to message'**
  String get dictAdd;

  /// No description provided for @dictTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get dictTryAgain;

  /// No description provided for @dictClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get dictClose;

  /// No description provided for @dictTooShort.
  ///
  /// In en, this message translates to:
  /// **'That was too short. Hold on a little longer and speak.'**
  String get dictTooShort;

  /// No description provided for @dictNoMic.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is off. Allow it in your device settings, or type instead.'**
  String get dictNoMic;

  /// No description provided for @dictUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Dictation isn’t available right now. You can type instead.'**
  String get dictUnavailable;

  /// No description provided for @dictNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'I didn’t hear any speech. Check your microphone and try again.'**
  String get dictNoSpeech;

  /// No description provided for @dictFailed.
  ///
  /// In en, this message translates to:
  /// **'I couldn’t make out that recording. Try again, or type it.'**
  String get dictFailed;

  /// No description provided for @dictLangAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get dictLangAuto;

  /// No description provided for @dictLangEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get dictLangEn;

  /// No description provided for @dictLangAr.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get dictLangAr;

  /// No description provided for @dictOpen.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get dictOpen;

  /// No description provided for @dictRecordingNoLive.
  ///
  /// In en, this message translates to:
  /// **'Recording. Live words aren’t available for {language}; your text appears when you tap Stop.'**
  String dictRecordingNoLive(String language);

  /// No description provided for @dictKeepTalking.
  ///
  /// In en, this message translates to:
  /// **'Keep talking. Pauses are fine.'**
  String get dictKeepTalking;

  /// No description provided for @dictStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get dictStop;

  /// No description provided for @dictAdded.
  ///
  /// In en, this message translates to:
  /// **'Added by voice. You can edit it before you send.'**
  String get dictAdded;

  /// No description provided for @dictUsedLive.
  ///
  /// In en, this message translates to:
  /// **'Used your live words so none are lost. Please check the wording.'**
  String get dictUsedLive;

  /// No description provided for @dictCheckBeforeSend.
  ///
  /// In en, this message translates to:
  /// **'Check before you send: {items}'**
  String dictCheckBeforeSend(String items);

  /// No description provided for @setupProtectTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay protected'**
  String get setupProtectTitle;

  /// No description provided for @setupProtectBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on what you want. You can change it later in Settings.'**
  String get setupProtectBody;

  /// No description provided for @protectNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get protectNotifyTitle;

  /// No description provided for @protectNotifySub.
  ///
  /// In en, this message translates to:
  /// **'Licence, VAT and salary reminders'**
  String get protectNotifySub;

  /// No description provided for @protectLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Face or fingerprint lock'**
  String get protectLockTitle;

  /// No description provided for @protectLockSub.
  ///
  /// In en, this message translates to:
  /// **'Open AskVi with your face or fingerprint'**
  String get protectLockSub;

  /// No description provided for @handSetupProtect.
  ///
  /// In en, this message translates to:
  /// **'two quick things'**
  String get handSetupProtect;

  /// No description provided for @problemInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices piling up?'**
  String get problemInvoices;

  /// No description provided for @problemReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts lost?'**
  String get problemReceipts;

  /// No description provided for @problemPayroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll file?'**
  String get problemPayroll;

  /// No description provided for @problemLicence.
  ///
  /// In en, this message translates to:
  /// **'Licence expiring?'**
  String get problemLicence;

  /// No description provided for @problemTax.
  ///
  /// In en, this message translates to:
  /// **'VAT and CT due?'**
  String get problemTax;

  /// No description provided for @doneInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice created'**
  String get doneInvoice;

  /// No description provided for @doneExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense captured'**
  String get doneExpense;

  /// No description provided for @donePayroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll file ready'**
  String get donePayroll;

  /// No description provided for @doneReminder.
  ///
  /// In en, this message translates to:
  /// **'Expiry reminder set'**
  String get doneReminder;

  /// No description provided for @doneVat.
  ///
  /// In en, this message translates to:
  /// **'VAT filing ready'**
  String get doneVat;

  /// No description provided for @doneCt.
  ///
  /// In en, this message translates to:
  /// **'Corporate tax ready'**
  String get doneCt;

  /// No description provided for @codeVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get codeVerified;

  /// No description provided for @handMorning.
  ///
  /// In en, this message translates to:
  /// **'good morning'**
  String get handMorning;

  /// No description provided for @handAfternoon.
  ///
  /// In en, this message translates to:
  /// **'good afternoon'**
  String get handAfternoon;

  /// No description provided for @handEvening.
  ///
  /// In en, this message translates to:
  /// **'good evening'**
  String get handEvening;

  /// No description provided for @welcomeTitleTeam.
  ///
  /// In en, this message translates to:
  /// **'Your AI team handles the rest.'**
  String get welcomeTitleTeam;

  /// No description provided for @welcomeTeam.
  ///
  /// In en, this message translates to:
  /// **'Compliance, accounting and payroll'**
  String get welcomeTeam;

  /// No description provided for @newToAskVi.
  ///
  /// In en, this message translates to:
  /// **'New to AskVi?'**
  String get newToAskVi;

  /// No description provided for @handNeverMiss.
  ///
  /// In en, this message translates to:
  /// **'Never miss a date'**
  String get handNeverMiss;

  /// No description provided for @greetMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get greetMorning;

  /// No description provided for @greetAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,'**
  String get greetAfternoon;

  /// No description provided for @greetEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,'**
  String get greetEvening;

  /// No description provided for @greetMorningAlone.
  ///
  /// In en, this message translates to:
  /// **'Good morning.'**
  String get greetMorningAlone;

  /// No description provided for @greetAfternoonAlone.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon.'**
  String get greetAfternoonAlone;

  /// No description provided for @greetEveningAlone.
  ///
  /// In en, this message translates to:
  /// **'Good evening.'**
  String get greetEveningAlone;

  /// No description provided for @homeNeeds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 thing needs your attention.} other{{count} things need your attention.}}'**
  String homeNeeds(int count);

  /// No description provided for @homeQuiet.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs you today.'**
  String get homeQuiet;

  /// No description provided for @reviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewLabel;

  /// No description provided for @quickInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get quickInvoice;

  /// No description provided for @quickExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get quickExpense;

  /// No description provided for @quickScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get quickScan;

  /// No description provided for @payrollToApprove.
  ///
  /// In en, this message translates to:
  /// **'{month} payroll'**
  String payrollToApprove(String month);

  /// No description provided for @payrollReady.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 employee · ready to approve} other{{count} employees · ready to approve}}'**
  String payrollReady(int count);

  /// No description provided for @overdueDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{1 day overdue} other{{days} days overdue}}'**
  String overdueDays(int days);

  /// No description provided for @totalToPay.
  ///
  /// In en, this message translates to:
  /// **'Total to pay'**
  String get totalToPay;

  /// No description provided for @nothingPaidYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing is paid until you approve.'**
  String get nothingPaidYet;

  /// No description provided for @nextDate.
  ///
  /// In en, this message translates to:
  /// **'Next date to watch'**
  String get nextDate;

  /// No description provided for @seeDates.
  ///
  /// In en, this message translates to:
  /// **'See all dates'**
  String get seeDates;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the receipt and Vi fills in the form.'**
  String get scanHint;

  /// No description provided for @checkReading.
  ///
  /// In en, this message translates to:
  /// **'AI Akash read your receipt. Please check it.'**
  String get checkReading;

  /// No description provided for @dueWithin.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Due today} one{Due in 1 day} other{Due in {days} days}}'**
  String dueWithin(int days);

  /// No description provided for @viStepWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get viStepWorking;

  /// No description provided for @viStepWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get viStepWaiting;

  /// No description provided for @viStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get viStepDone;

  /// No description provided for @viStepFailed.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get viStepFailed;

  /// No description provided for @viWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing your answer'**
  String get viWriting;

  /// No description provided for @viStepsDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 step done} other{{count} steps done}}'**
  String viStepsDone(int count);

  /// No description provided for @navMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @menuCompany.
  ///
  /// In en, this message translates to:
  /// **'Company settings'**
  String get menuCompany;

  /// No description provided for @menuHelp.
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get menuHelp;

  /// No description provided for @menuYouSub.
  ///
  /// In en, this message translates to:
  /// **'Profile, security, language, sign out'**
  String get menuYouSub;

  /// No description provided for @menuBooksSub.
  ///
  /// In en, this message translates to:
  /// **'Invoices, expenses, bills, customers'**
  String get menuBooksSub;

  /// No description provided for @menuPayrollSub.
  ///
  /// In en, this message translates to:
  /// **'Employees, payslips, WPS, gratuity'**
  String get menuPayrollSub;

  /// No description provided for @menuComplianceSub.
  ///
  /// In en, this message translates to:
  /// **'Licences, visas, reminders, requests'**
  String get menuComplianceSub;

  /// No description provided for @menuReportsSub.
  ///
  /// In en, this message translates to:
  /// **'Profit and loss, balance sheet, ledger'**
  String get menuReportsSub;

  /// No description provided for @menuDocumentsSub.
  ///
  /// In en, this message translates to:
  /// **'Company files, uploads, shared files'**
  String get menuDocumentsSub;

  /// No description provided for @menuCompanySub.
  ///
  /// In en, this message translates to:
  /// **'Details, people, team, plan'**
  String get menuCompanySub;

  /// No description provided for @menuHelpSub.
  ///
  /// In en, this message translates to:
  /// **'Advisor, tickets, guides, legal'**
  String get menuHelpSub;

  /// No description provided for @addToBooks.
  ///
  /// In en, this message translates to:
  /// **'Add to Books'**
  String get addToBooks;

  /// No description provided for @addToPayroll.
  ///
  /// In en, this message translates to:
  /// **'Add to Payroll'**
  String get addToPayroll;

  /// No description provided for @addToCompliance.
  ///
  /// In en, this message translates to:
  /// **'Add to Compliance'**
  String get addToCompliance;

  /// No description provided for @groupSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get groupSales;

  /// No description provided for @groupPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get groupPurchases;

  /// No description provided for @groupContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts and products'**
  String get groupContacts;

  /// No description provided for @groupPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get groupPay;

  /// No description provided for @actInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create invoice'**
  String get actInvoice;

  /// No description provided for @actEstimate.
  ///
  /// In en, this message translates to:
  /// **'Create estimate'**
  String get actEstimate;

  /// No description provided for @actReceipt.
  ///
  /// In en, this message translates to:
  /// **'Create sales receipt'**
  String get actReceipt;

  /// No description provided for @actReceivePayment.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get actReceivePayment;

  /// No description provided for @actExpense.
  ///
  /// In en, this message translates to:
  /// **'Record expense'**
  String get actExpense;

  /// No description provided for @actBill.
  ///
  /// In en, this message translates to:
  /// **'Create bill'**
  String get actBill;

  /// No description provided for @actPaySupplier.
  ///
  /// In en, this message translates to:
  /// **'Record supplier payment'**
  String get actPaySupplier;

  /// No description provided for @actPayslip.
  ///
  /// In en, this message translates to:
  /// **'Generate payslip'**
  String get actPayslip;

  /// No description provided for @actSalaryPayment.
  ///
  /// In en, this message translates to:
  /// **'Record salary payment'**
  String get actSalaryPayment;

  /// No description provided for @actGratuity.
  ///
  /// In en, this message translates to:
  /// **'Calculate gratuity'**
  String get actGratuity;

  /// No description provided for @actLicence.
  ///
  /// In en, this message translates to:
  /// **'Update trade licence'**
  String get actLicence;

  /// No description provided for @actVisa.
  ///
  /// In en, this message translates to:
  /// **'Add visa or ID'**
  String get actVisa;

  /// No description provided for @booksMore.
  ///
  /// In en, this message translates to:
  /// **'Bank, VAT, payments and more'**
  String get booksMore;

  /// No description provided for @recentInvoices.
  ///
  /// In en, this message translates to:
  /// **'Recent invoices'**
  String get recentInvoices;

  /// No description provided for @previousPayrolls.
  ///
  /// In en, this message translates to:
  /// **'Previous payrolls'**
  String get previousPayrolls;

  /// No description provided for @netPayFor.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Net pay for 1 employee} other{Net pay for {count} employees}}'**
  String netPayFor(int count);

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get saveDraft;

  /// No description provided for @draftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved. It is not in your books yet.'**
  String get draftSaved;

  /// No description provided for @totalWithVat.
  ///
  /// In en, this message translates to:
  /// **'Total including VAT'**
  String get totalWithVat;

  /// No description provided for @productsAndServices.
  ///
  /// In en, this message translates to:
  /// **'Products and services'**
  String get productsAndServices;

  /// No description provided for @addIfNeeded.
  ///
  /// In en, this message translates to:
  /// **'Add if needed'**
  String get addIfNeeded;

  /// No description provided for @notesShort.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesShort;

  /// No description provided for @scanReceiptTab.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get scanReceiptTab;

  /// No description provided for @enterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get enterManually;

  /// No description provided for @viReadReceipt.
  ///
  /// In en, this message translates to:
  /// **'Vi read this receipt'**
  String get viReadReceipt;

  /// No description provided for @replaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceLabel;

  /// No description provided for @includesVat.
  ///
  /// In en, this message translates to:
  /// **'Includes {amount} VAT'**
  String includesVat(String amount);

  /// No description provided for @splitLines.
  ///
  /// In en, this message translates to:
  /// **'Split into lines'**
  String get splitLines;

  /// No description provided for @saveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save expense'**
  String get saveExpense;

  /// No description provided for @saveBill.
  ///
  /// In en, this message translates to:
  /// **'Save bill'**
  String get saveBill;

  /// No description provided for @listAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get listAll;

  /// No description provided for @listNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get listNoMatch;

  /// No description provided for @listShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get listShowAll;

  /// No description provided for @listOwesYou.
  ///
  /// In en, this message translates to:
  /// **'Owes you'**
  String get listOwesYou;

  /// No description provided for @listCapped.
  ///
  /// In en, this message translates to:
  /// **'These are the latest {count}. Older ones are on the website.'**
  String listCapped(int count);

  /// No description provided for @listMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get listMoneyIn;

  /// No description provided for @listMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get listMoneyOut;

  /// No description provided for @saleAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another product or service'**
  String get saleAnother;

  /// No description provided for @saleItemsCount.
  ///
  /// In en, this message translates to:
  /// **'Products and services ({count})'**
  String saleItemsCount(int count);

  /// No description provided for @saleOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time item'**
  String get saleOneTime;

  /// No description provided for @saleOneTimeBody.
  ///
  /// In en, this message translates to:
  /// **'Only on this document, not saved to your list'**
  String get saleOneTimeBody;

  /// No description provided for @saleUse.
  ///
  /// In en, this message translates to:
  /// **'Use \"{text}\"'**
  String saleUse(String text);

  /// No description provided for @saleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get saleCustomer;

  /// No description provided for @saleNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add new customer'**
  String get saleNewCustomer;

  /// No description provided for @saleNewProduct.
  ///
  /// In en, this message translates to:
  /// **'Add new product or service'**
  String get saleNewProduct;

  /// No description provided for @saleTypeName.
  ///
  /// In en, this message translates to:
  /// **'Search or type a name'**
  String get saleTypeName;

  /// No description provided for @saleInvoiceDetails.
  ///
  /// In en, this message translates to:
  /// **'Invoice details'**
  String get saleInvoiceDetails;

  /// No description provided for @saleEstimateDetails.
  ///
  /// In en, this message translates to:
  /// **'Estimate details'**
  String get saleEstimateDetails;

  /// No description provided for @saleReceiptDetails.
  ///
  /// In en, this message translates to:
  /// **'Receipt details'**
  String get saleReceiptDetails;

  /// No description provided for @saleDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String saleDue(String date);

  /// No description provided for @saleValid.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String saleValid(String date);

  /// No description provided for @saleReceived.
  ///
  /// In en, this message translates to:
  /// **'Received {date}'**
  String saleReceived(String date);

  /// No description provided for @saleDated.
  ///
  /// In en, this message translates to:
  /// **'Dated {date}'**
  String saleDated(String date);

  /// No description provided for @saleInto.
  ///
  /// In en, this message translates to:
  /// **'Paid into {account}'**
  String saleInto(String account);

  /// No description provided for @saleNeedCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add a customer first.'**
  String get saleNeedCustomer;

  /// No description provided for @saleNeedItem.
  ///
  /// In en, this message translates to:
  /// **'Add a product or service first.'**
  String get saleNeedItem;

  /// No description provided for @saleItemNeeds.
  ///
  /// In en, this message translates to:
  /// **'Enter a description, a quantity and a price.'**
  String get saleItemNeeds;

  /// No description provided for @saleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get saleAdd;

  /// No description provided for @spendFor.
  ///
  /// In en, this message translates to:
  /// **'What was it for?'**
  String get spendFor;

  /// No description provided for @spendItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get spendItem;

  /// No description provided for @spendAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get spendAddItem;

  /// No description provided for @spendAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another item'**
  String get spendAnother;

  /// No description provided for @spendItemsCount.
  ///
  /// In en, this message translates to:
  /// **'Items ({count})'**
  String spendItemsCount(int count);

  /// No description provided for @spendNewSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add new supplier'**
  String get spendNewSupplier;

  /// No description provided for @spendNeedSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add a supplier first.'**
  String get spendNeedSupplier;

  /// No description provided for @spendNeedItem.
  ///
  /// In en, this message translates to:
  /// **'Add an item first.'**
  String get spendNeedItem;

  /// No description provided for @spendBillDetails.
  ///
  /// In en, this message translates to:
  /// **'Bill details'**
  String get spendBillDetails;

  /// No description provided for @spendExpenseDetails.
  ///
  /// In en, this message translates to:
  /// **'Expense details'**
  String get spendExpenseDetails;

  /// No description provided for @spendAddNumber.
  ///
  /// In en, this message translates to:
  /// **'Add their invoice or receipt number'**
  String get spendAddNumber;

  /// No description provided for @spendNumber.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String spendNumber(String number);

  /// No description provided for @spendFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from {account}'**
  String spendFrom(String account);

  /// No description provided for @spendVatIn.
  ///
  /// In en, this message translates to:
  /// **'5% VAT included'**
  String get spendVatIn;

  /// No description provided for @spendVatAdded.
  ///
  /// In en, this message translates to:
  /// **'5% VAT added'**
  String get spendVatAdded;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update AskVi'**
  String get updateNow;

  /// No description provided for @updateReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'A new version is ready'**
  String get updateReadyTitle;

  /// No description provided for @updateReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Update AskVi to get the newest features and fixes. It only takes a moment.'**
  String get updateReadyBody;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @myProviders.
  ///
  /// In en, this message translates to:
  /// **'My providers'**
  String get myProviders;

  /// No description provided for @myProvidersSub.
  ///
  /// In en, this message translates to:
  /// **'Opens on the website'**
  String get myProvidersSub;

  /// No description provided for @provTitle.
  ///
  /// In en, this message translates to:
  /// **'My providers'**
  String get provTitle;

  /// No description provided for @provTitleOne.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get provTitleOne;

  /// No description provided for @provAdd.
  ///
  /// In en, this message translates to:
  /// **'Add provider'**
  String get provAdd;

  /// No description provided for @provEdit.
  ///
  /// In en, this message translates to:
  /// **'Change provider'**
  String get provEdit;

  /// No description provided for @provSave.
  ///
  /// In en, this message translates to:
  /// **'Save provider'**
  String get provSave;

  /// No description provided for @provRenewals.
  ///
  /// In en, this message translates to:
  /// **'Licence and visa renewals'**
  String get provRenewals;

  /// No description provided for @provAccounting.
  ///
  /// In en, this message translates to:
  /// **'Accounting'**
  String get provAccounting;

  /// No description provided for @provVat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get provVat;

  /// No description provided for @provCorporateTax.
  ///
  /// In en, this message translates to:
  /// **'Corporate tax'**
  String get provCorporateTax;

  /// No description provided for @provAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit'**
  String get provAudit;

  /// No description provided for @provCompany.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get provCompany;

  /// No description provided for @provMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get provMobile;

  /// No description provided for @provDoes.
  ///
  /// In en, this message translates to:
  /// **'What do they do for you?'**
  String get provDoes;

  /// No description provided for @provFormHelp.
  ///
  /// In en, this message translates to:
  /// **'The company you already use. Vi emails them for quotes, only when you ask.'**
  String get provFormHelp;

  /// No description provided for @provNeedName.
  ///
  /// In en, this message translates to:
  /// **'Enter the provider\'s company name.'**
  String get provNeedName;

  /// No description provided for @provNeedEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get provNeedEmail;

  /// No description provided for @provNeedArea.
  ///
  /// In en, this message translates to:
  /// **'Choose what this provider does for you.'**
  String get provNeedArea;

  /// No description provided for @provFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your provider first'**
  String get provFirstTitle;

  /// No description provided for @provFirstBody.
  ///
  /// In en, this message translates to:
  /// **'Your request goes to the company that renews your licence and visas. Add them once with their name, email and mobile number. Vi then asks them for a quote.'**
  String get provFirstBody;

  /// No description provided for @provEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Who renews your licence and visas?'**
  String get provEmptyTitle;

  /// No description provided for @provEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your provider once. Vi asks them for a quote and the documents they need, and you see the answer here.'**
  String get provEmptyBody;

  /// No description provided for @provAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for a quote'**
  String get provAskTitle;

  /// No description provided for @provAsk.
  ///
  /// In en, this message translates to:
  /// **'Send to provider'**
  String get provAsk;

  /// No description provided for @provAskWhat.
  ///
  /// In en, this message translates to:
  /// **'What do you need?'**
  String get provAskWhat;

  /// No description provided for @provAskBody.
  ///
  /// In en, this message translates to:
  /// **'Vi emails {name} for a price and the documents they need.'**
  String provAskBody(String name);

  /// No description provided for @provAskShares.
  ///
  /// In en, this message translates to:
  /// **'The email shows your company name, licence number, authority, the date, and your name and email. No documents. You decide on the quote.'**
  String get provAskShares;

  /// No description provided for @provVisa.
  ///
  /// In en, this message translates to:
  /// **'Visa renewal'**
  String get provVisa;

  /// No description provided for @provCard.
  ///
  /// In en, this message translates to:
  /// **'Establishment card renewal'**
  String get provCard;

  /// No description provided for @provOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only an owner of the company can do this.'**
  String get provOwnerOnly;

  /// No description provided for @provQuotes.
  ///
  /// In en, this message translates to:
  /// **'Quotes from your provider'**
  String get provQuotes;

  /// No description provided for @provReady.
  ///
  /// In en, this message translates to:
  /// **'Quote to check'**
  String get provReady;

  /// No description provided for @provAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get provAccepted;

  /// No description provided for @provDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get provDeclined;

  /// No description provided for @provNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get provNoAnswer;

  /// No description provided for @provExpired.
  ///
  /// In en, this message translates to:
  /// **'Quote out of date'**
  String get provExpired;

  /// No description provided for @provFailed.
  ///
  /// In en, this message translates to:
  /// **'Email failed'**
  String get provFailed;

  /// No description provided for @provClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get provClosed;

  /// No description provided for @provWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for quote'**
  String get provWaiting;

  /// No description provided for @provAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept quote'**
  String get provAccept;

  /// No description provided for @provDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get provDecline;

  /// No description provided for @provStop.
  ///
  /// In en, this message translates to:
  /// **'Stop this request'**
  String get provStop;

  /// No description provided for @provValid.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get provValid;

  /// No description provided for @provDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents they need'**
  String get provDocuments;

  /// No description provided for @provNote.
  ///
  /// In en, this message translates to:
  /// **'Their note'**
  String get provNote;

  /// No description provided for @provCallThem.
  ///
  /// In en, this message translates to:
  /// **'Please call them. You still get the quote here if they answer.'**
  String get provCallThem;

  /// No description provided for @tplGroupAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tplGroupAll;

  /// No description provided for @tplGroupBoxes.
  ///
  /// In en, this message translates to:
  /// **'Boxes and lines'**
  String get tplGroupBoxes;

  /// No description provided for @tplGroupStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get tplGroupStatement;

  /// No description provided for @tplGroupSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get tplGroupSimple;

  /// No description provided for @tplGroupColour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get tplGroupColour;

  /// No description provided for @tplGroupTrade.
  ///
  /// In en, this message translates to:
  /// **'By business'**
  String get tplGroupTrade;

  /// No description provided for @tplBoxed.
  ///
  /// In en, this message translates to:
  /// **'Boxed'**
  String get tplBoxed;

  /// No description provided for @tplGrid.
  ///
  /// In en, this message translates to:
  /// **'Full grid'**
  String get tplGrid;

  /// No description provided for @tplProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get tplProject;

  /// No description provided for @tplStatement.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get tplStatement;

  /// No description provided for @tplCorporate.
  ///
  /// In en, this message translates to:
  /// **'Corporate'**
  String get tplCorporate;

  /// No description provided for @tplLines.
  ///
  /// In en, this message translates to:
  /// **'Clean lines'**
  String get tplLines;

  /// No description provided for @tplMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get tplMinimal;

  /// No description provided for @tplLetter.
  ///
  /// In en, this message translates to:
  /// **'Letterhead'**
  String get tplLetter;

  /// No description provided for @tplCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get tplCompact;

  /// No description provided for @tplClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get tplClassic;

  /// No description provided for @tplEditorial.
  ///
  /// In en, this message translates to:
  /// **'Editorial'**
  String get tplEditorial;

  /// No description provided for @tplSidebar.
  ///
  /// In en, this message translates to:
  /// **'Side panel'**
  String get tplSidebar;

  /// No description provided for @tplBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get tplBold;

  /// No description provided for @tplModern.
  ///
  /// In en, this message translates to:
  /// **'Modern'**
  String get tplModern;

  /// No description provided for @tplLuxe.
  ///
  /// In en, this message translates to:
  /// **'Luxe'**
  String get tplLuxe;

  /// No description provided for @tplServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get tplServices;

  /// No description provided for @tplRetail.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get tplRetail;

  /// No description provided for @tplFreight.
  ///
  /// In en, this message translates to:
  /// **'Trade and freight'**
  String get tplFreight;

  /// No description provided for @tplSamplePage.
  ///
  /// In en, this message translates to:
  /// **'{name} on an A4 page, with sample details'**
  String tplSamplePage(String name);

  /// No description provided for @tplOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open the sample page'**
  String get tplOpenPage;

  /// No description provided for @invTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Document title'**
  String get invTitleLabel;

  /// No description provided for @invTitleTax.
  ///
  /// In en, this message translates to:
  /// **'Tax invoice'**
  String get invTitleTax;

  /// No description provided for @invTitlePlain.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invTitlePlain;

  /// No description provided for @invTitleNoTrn.
  ///
  /// In en, this message translates to:
  /// **'A tax invoice needs your TRN, and your company has none saved. Add it on your company page at askvi.ae, or choose Invoice. You can still save it as it is.'**
  String get invTitleNoTrn;

  /// No description provided for @firmClosedTitle.
  ///
  /// In en, this message translates to:
  /// **'{firm} looks after this for you'**
  String firmClosedTitle(String firm);

  /// No description provided for @firmClosedBody.
  ///
  /// In en, this message translates to:
  /// **'This part is not open for {company}. Contact your firm if you need it.'**
  String firmClosedBody(String company);

  /// No description provided for @firmContact.
  ///
  /// In en, this message translates to:
  /// **'Contact your firm'**
  String get firmContact;

  /// No description provided for @firmRequest.
  ///
  /// In en, this message translates to:
  /// **'Send a request'**
  String get firmRequest;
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
