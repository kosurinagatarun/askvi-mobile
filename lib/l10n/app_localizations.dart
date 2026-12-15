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
  /// **'Your company, handled.'**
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
  /// **'Talk to an advisor'**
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
  /// **'Help and advisor'**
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
  /// **'The file itself could not be saved. Upload it later on askvi.ae.'**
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
  /// **'Owners, managers and employees appear here. Add them on askvi.ae.'**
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
  /// **'Start a request and an advisor will pick it up.'**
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
  /// **'The balance sheet does not balance. Check it on the website.'**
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
  /// **'Ask for a person to do the work'**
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
  /// **'First cancel your paid plan on the website, under Billing. Deleting the account would not stop the card payments.'**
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
  /// **'No accounting period is open. Open Books on the website.'**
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
  /// **'Enter a name, a code, a description and a price.'**
  String get productIncomplete;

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
  /// **'We remind you before a licence, visa or VAT date, and when your advisor replies.'**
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
  /// **'When your advisor needs something or finishes'**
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
  /// **'Update needed'**
  String get updateNeededTitle;

  /// No description provided for @updateNeededBody.
  ///
  /// In en, this message translates to:
  /// **'This version of AskVi is too old. Install the newest one to carry on.'**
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
  /// **'Your advisor'**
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
  /// **'Premium'**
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
  /// **'Part of AskVi Business and Premium'**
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
