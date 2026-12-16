import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';
import 'app_localizations_ur.dart';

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
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('kn'),
    Locale('mr'),
    Locale('ta'),
    Locale('te'),
    Locale('ur')
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @navCustomerQr.
  ///
  /// In en, this message translates to:
  /// **'Customer QR'**
  String get navCustomerQr;

  /// No description provided for @navSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get navSupport;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @navDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get navDevices;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get actionYes;

  /// No description provided for @actionNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get actionNo;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginWithUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get loginWithUsername;

  /// No description provided for @loginWithMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get loginWithMobile;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @enterMpin.
  ///
  /// In en, this message translates to:
  /// **'Enter your MPIN to continue'**
  String get enterMpin;

  /// No description provided for @setMpin.
  ///
  /// In en, this message translates to:
  /// **'Set your MPIN'**
  String get setMpin;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get homeGreeting;

  /// No description provided for @homeOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get homeOverdue;

  /// No description provided for @homeActiveDevices.
  ///
  /// In en, this message translates to:
  /// **'Active devices'**
  String get homeActiveDevices;

  /// No description provided for @homeKeysLeft.
  ///
  /// In en, this message translates to:
  /// **'Keys left'**
  String get homeKeysLeft;

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// No description provided for @searchCustomers.
  ///
  /// In en, this message translates to:
  /// **'Search customers'**
  String get searchCustomers;

  /// No description provided for @noEmi.
  ///
  /// In en, this message translates to:
  /// **'No EMI'**
  String get noEmi;

  /// No description provided for @fullyPaid.
  ///
  /// In en, this message translates to:
  /// **'Fully paid'**
  String get fullyPaid;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomer;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The app will show in the language you pick.'**
  String get languageSubtitle;

  /// No description provided for @setLanguageButton.
  ///
  /// In en, this message translates to:
  /// **'Set Language'**
  String get setLanguageButton;

  /// No description provided for @languageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Language updated'**
  String get languageUpdated;

  /// No description provided for @homeMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get homeMenu;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeNotificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Notifications, unread'**
  String get homeNotificationsUnread;

  /// No description provided for @homeDeviceEcosystem.
  ///
  /// In en, this message translates to:
  /// **'Device Ecosystem'**
  String get homeDeviceEcosystem;

  /// No description provided for @homeEcosystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage all your devices across platforms'**
  String get homeEcosystemSubtitle;

  /// No description provided for @homeTotalDevices.
  ///
  /// In en, this message translates to:
  /// **'Total Devices'**
  String get homeTotalDevices;

  /// No description provided for @homeOnline.
  ///
  /// In en, this message translates to:
  /// **'online'**
  String get homeOnline;

  /// No description provided for @homeAvailableKeys.
  ///
  /// In en, this message translates to:
  /// **'Available Keys'**
  String get homeAvailableKeys;

  /// No description provided for @homeUninstallCustomers.
  ///
  /// In en, this message translates to:
  /// **'Uninstall Customers'**
  String get homeUninstallCustomers;

  /// No description provided for @homePendingEmi.
  ///
  /// In en, this message translates to:
  /// **'Pending EMI'**
  String get homePendingEmi;

  /// No description provided for @homeReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get homeReports;

  /// No description provided for @homeInstallationVideo.
  ///
  /// In en, this message translates to:
  /// **'Installation Video'**
  String get homeInstallationVideo;

  /// No description provided for @homeAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get homeAddCustomer;

  /// No description provided for @homeNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get homeNeedsAttention;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeNoOverdue.
  ///
  /// In en, this message translates to:
  /// **'No overdue EMIs. Every customer is paid up.'**
  String get homeNoOverdue;

  /// No description provided for @homeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your data. Pull down to try again.'**
  String get homeLoadError;

  /// No description provided for @statusLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get statusLocked;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @qrSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask the customer to scan this with their phone camera to download the Prime Locker app.'**
  String get qrSheetSubtitle;

  /// No description provided for @actionCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get actionCopyLink;

  /// No description provided for @toastLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get toastLinkCopied;

  /// No description provided for @custTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get custTitle;

  /// No description provided for @actionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// No description provided for @actionCloseSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get actionCloseSearch;

  /// No description provided for @custSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, mobile or IMEI'**
  String get custSearchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get statusInactive;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusUninstalled.
  ///
  /// In en, this message translates to:
  /// **'Uninstalled'**
  String get statusUninstalled;

  /// No description provided for @custLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading customers…'**
  String get custLoading;

  /// No description provided for @custNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get custNoneYet;

  /// No description provided for @custNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No customers match'**
  String get custNoMatch;

  /// No description provided for @custEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a customer and enrol their phone.'**
  String get custEmptyHint;

  /// No description provided for @custNoMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or search by mobile number or IMEI.'**
  String get custNoMatchHint;

  /// No description provided for @custNoFinance.
  ///
  /// In en, this message translates to:
  /// **'No finance company'**
  String get custNoFinance;

  /// No description provided for @fieldMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get fieldMobile;

  /// No description provided for @fieldImei1.
  ///
  /// In en, this message translates to:
  /// **'IMEI 1'**
  String get fieldImei1;

  /// No description provided for @fieldImei2.
  ///
  /// In en, this message translates to:
  /// **'IMEI 2'**
  String get fieldImei2;

  /// No description provided for @fieldImeiShort.
  ///
  /// In en, this message translates to:
  /// **'IMEI'**
  String get fieldImeiShort;

  /// No description provided for @fieldActivated.
  ///
  /// In en, this message translates to:
  /// **'Activated'**
  String get fieldActivated;

  /// No description provided for @fieldLoanBy.
  ///
  /// In en, this message translates to:
  /// **'Loan By'**
  String get fieldLoanBy;

  /// No description provided for @fieldCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get fieldCustomerName;

  /// No description provided for @actionViewMore.
  ///
  /// In en, this message translates to:
  /// **'VIEW MORE DETAILS'**
  String get actionViewMore;

  /// No description provided for @actionViewLess.
  ///
  /// In en, this message translates to:
  /// **'VIEW LESS DETAILS'**
  String get actionViewLess;

  /// No description provided for @supTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supTitle;

  /// No description provided for @supSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Call, WhatsApp or raise a request'**
  String get supSubtitle;

  /// No description provided for @supNewRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get supNewRequest;

  /// No description provided for @supNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get supNeedHelp;

  /// No description provided for @supNeedHelpSub.
  ///
  /// In en, this message translates to:
  /// **'We’re here for you. Reach us in your language.'**
  String get supNeedHelpSub;

  /// No description provided for @actionCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get actionCall;

  /// No description provided for @actionWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get actionWhatsApp;

  /// No description provided for @supHours1.
  ///
  /// In en, this message translates to:
  /// **'Mon–Sat, 10–7'**
  String get supHours1;

  /// No description provided for @supContact.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get supContact;

  /// No description provided for @supCustomerSupport.
  ///
  /// In en, this message translates to:
  /// **'Customer support'**
  String get supCustomerSupport;

  /// No description provided for @supSalesKeys.
  ///
  /// In en, this message translates to:
  /// **'Sales and keys'**
  String get supSalesKeys;

  /// No description provided for @supTeam.
  ///
  /// In en, this message translates to:
  /// **'Support team'**
  String get supTeam;

  /// No description provided for @supSalesExec.
  ///
  /// In en, this message translates to:
  /// **'Sales Executive'**
  String get supSalesExec;

  /// No description provided for @langKannada.
  ///
  /// In en, this message translates to:
  /// **'Kannada'**
  String get langKannada;

  /// No description provided for @langHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get langHindi;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @supPhoneSupport.
  ///
  /// In en, this message translates to:
  /// **'Phone support'**
  String get supPhoneSupport;

  /// No description provided for @supPhoneHours.
  ///
  /// In en, this message translates to:
  /// **'Everyday, 10 AM – 7 PM'**
  String get supPhoneHours;

  /// No description provided for @supWhatsReply.
  ///
  /// In en, this message translates to:
  /// **'Reply within 2 minutes'**
  String get supWhatsReply;

  /// No description provided for @supRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get supRequests;

  /// No description provided for @supRequestsAns.
  ///
  /// In en, this message translates to:
  /// **'Answered the same day'**
  String get supRequestsAns;

  /// No description provided for @supYourRequests.
  ///
  /// In en, this message translates to:
  /// **'Your requests'**
  String get supYourRequests;

  /// No description provided for @supNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet.'**
  String get supNoRequests;

  /// No description provided for @reqOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get reqOpen;

  /// No description provided for @reqInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get reqInProgress;

  /// No description provided for @reqResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get reqResolved;

  /// No description provided for @catUnlockCode.
  ///
  /// In en, this message translates to:
  /// **'Unlock code'**
  String get catUnlockCode;

  /// No description provided for @catNotLocking.
  ///
  /// In en, this message translates to:
  /// **'Phone not locking'**
  String get catNotLocking;

  /// No description provided for @catPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get catPayment;

  /// No description provided for @catAppIssue.
  ///
  /// In en, this message translates to:
  /// **'App issue'**
  String get catAppIssue;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @supWhichCustomer.
  ///
  /// In en, this message translates to:
  /// **'Which customer or device?'**
  String get supWhichCustomer;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseGallery;

  /// No description provided for @supCantOpenCamera.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the camera. Allow access in Settings.'**
  String get supCantOpenCamera;

  /// No description provided for @supCantOpenPhotos.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open your photos. Allow access in Settings.'**
  String get supCantOpenPhotos;

  /// No description provided for @supSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get supSendRequest;

  /// No description provided for @supReqSentPrefix.
  ///
  /// In en, this message translates to:
  /// **'Request '**
  String get supReqSentPrefix;

  /// No description provided for @supReqSentSuffix.
  ///
  /// In en, this message translates to:
  /// **' sent — support will call you back.'**
  String get supReqSentSuffix;

  /// No description provided for @supWhatProblem.
  ///
  /// In en, this message translates to:
  /// **'What’s the problem?'**
  String get supWhatProblem;

  /// No description provided for @supCustomerOrDevice.
  ///
  /// In en, this message translates to:
  /// **'Customer or device'**
  String get supCustomerOrDevice;

  /// No description provided for @supOptionalTap.
  ///
  /// In en, this message translates to:
  /// **'Optional · tap to pick'**
  String get supOptionalTap;

  /// No description provided for @supDescribe.
  ///
  /// In en, this message translates to:
  /// **'Describe it'**
  String get supDescribe;

  /// No description provided for @supDescribeHint.
  ///
  /// In en, this message translates to:
  /// **'Customer entered code 731 204 but it says invalid. Phone has no SIM right now.'**
  String get supDescribeHint;

  /// No description provided for @supAddScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Add a screenshot'**
  String get supAddScreenshot;

  /// No description provided for @actionReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get actionReplace;

  /// No description provided for @supWaIntro.
  ///
  /// In en, this message translates to:
  /// **'Hi, this is '**
  String get supWaIntro;

  /// No description provided for @supWaIntro2.
  ///
  /// In en, this message translates to:
  /// **'. I need help with '**
  String get supWaIntro2;

  /// No description provided for @qrScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer QR'**
  String get qrScreenTitle;

  /// No description provided for @qrFsInstruction.
  ///
  /// In en, this message translates to:
  /// **'Hold the other phone’s scanner over this code.\nRotate your phone sideways for a bigger code.'**
  String get qrFsInstruction;

  /// No description provided for @qrTapClose.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to close'**
  String get qrTapClose;

  /// No description provided for @qrMdmSetup.
  ///
  /// In en, this message translates to:
  /// **'MDM SETUP'**
  String get qrMdmSetup;

  /// No description provided for @qrPhoneSetup.
  ///
  /// In en, this message translates to:
  /// **'Phone Setup QR'**
  String get qrPhoneSetup;

  /// No description provided for @qrNewDevice.
  ///
  /// In en, this message translates to:
  /// **'New device'**
  String get qrNewDevice;

  /// No description provided for @qrRunningDevice.
  ///
  /// In en, this message translates to:
  /// **'Running device'**
  String get qrRunningDevice;

  /// No description provided for @step1.
  ///
  /// In en, this message translates to:
  /// **'STEP 1'**
  String get step1;

  /// No description provided for @step2.
  ///
  /// In en, this message translates to:
  /// **'STEP 2'**
  String get step2;

  /// No description provided for @qrStepPrefix.
  ///
  /// In en, this message translates to:
  /// **'STEP '**
  String get qrStepPrefix;

  /// No description provided for @qrStep2Wifi.
  ///
  /// In en, this message translates to:
  /// **'STEP 2 · WIFI ACTIVATION'**
  String get qrStep2Wifi;

  /// No description provided for @qrMdmEnrollment.
  ///
  /// In en, this message translates to:
  /// **'MDM Enrollment QR'**
  String get qrMdmEnrollment;

  /// No description provided for @qrNewNote.
  ///
  /// In en, this message translates to:
  /// **'New / factory-reset phone: on the first Welcome screen, tap the same spot 6–7 times, then scan this QR. This installs Prime Locker as the device owner.'**
  String get qrNewNote;

  /// No description provided for @qrMdmEmpty.
  ///
  /// In en, this message translates to:
  /// **'The MDM enrollment QR isn’t available yet. Ask support to enable the setup QR for your account.'**
  String get qrMdmEmpty;

  /// No description provided for @qrDownloadCustApp.
  ///
  /// In en, this message translates to:
  /// **'Download customer app'**
  String get qrDownloadCustApp;

  /// No description provided for @qrRunNote.
  ///
  /// In en, this message translates to:
  /// **'Already-running phone: scan this with the normal camera to download and install the customer app, then enable Developer Options → Wireless debugging.'**
  String get qrRunNote;

  /// No description provided for @qrAppDlEmpty.
  ///
  /// In en, this message translates to:
  /// **'The app-download QR isn’t available yet. Ask support to enable it for your account.'**
  String get qrAppDlEmpty;

  /// No description provided for @qrWirelessActivation.
  ///
  /// In en, this message translates to:
  /// **'Wireless Activation QR'**
  String get qrWirelessActivation;

  /// No description provided for @qrWifiNote.
  ///
  /// In en, this message translates to:
  /// **'Open the Prime Locker app on the phone and scan this QR to activate it over Wi-Fi. Allow Device Administrator permission when asked.'**
  String get qrWifiNote;

  /// No description provided for @qrWifiEmpty.
  ///
  /// In en, this message translates to:
  /// **'The wireless activation QR isn’t available yet. Add your first MDM customer, or ask support to enable it.'**
  String get qrWifiEmpty;

  /// No description provided for @qrTapEnlarge.
  ///
  /// In en, this message translates to:
  /// **'Tap the QR to enlarge — rotate your phone sideways for easy scanning.'**
  String get qrTapEnlarge;

  /// No description provided for @qrCustIntro.
  ///
  /// In en, this message translates to:
  /// **'After the phone is set up, the customer scans this QR to install the Prime Locker app — no Customer ID is needed, the app detects the device by its IMEI.'**
  String get qrCustIntro;

  /// No description provided for @qrLinkNotSetup.
  ///
  /// In en, this message translates to:
  /// **'The customer app link isn’t set up yet.'**
  String get qrLinkNotSetup;

  /// No description provided for @qrLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Download link copied'**
  String get qrLinkCopied;

  /// No description provided for @qrCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy download link'**
  String get qrCopyLink;

  /// No description provided for @qrImgLoadFail.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the enrollment QR image.\nCheck this phone’s internet and try again, or ask support to re-share the MDM QR.'**
  String get qrImgLoadFail;

  /// No description provided for @qrGivePrefix.
  ///
  /// In en, this message translates to:
  /// **'Give the customer app to '**
  String get qrGivePrefix;

  /// No description provided for @qrStep1AskScan.
  ///
  /// In en, this message translates to:
  /// **'Ask the customer to scan this QR with their phone camera and install the Prime Locker app.'**
  String get qrStep1AskScan;

  /// No description provided for @qrSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the app'**
  String get qrSignIn;

  /// No description provided for @qrSignInText.
  ///
  /// In en, this message translates to:
  /// **'Open the app on the customer’s phone — no Customer ID or password is needed. The app detects the device by its IMEI and walks the customer through the phone setup.'**
  String get qrSignInText;

  /// No description provided for @cdTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get cdTitle;

  /// No description provided for @cdNotInList.
  ///
  /// In en, this message translates to:
  /// **'This customer isn’t in your list any more.'**
  String get cdNotInList;

  /// No description provided for @cdActivateQ.
  ///
  /// In en, this message translates to:
  /// **'Mark phone as active?'**
  String get cdActivateQ;

  /// No description provided for @cdActivateMsgMdm.
  ///
  /// In en, this message translates to:
  /// **'Do this only after %name%’s phone has scanned the setup QR and finished setup. After this, customer details can’t be edited.'**
  String get cdActivateMsgMdm;

  /// No description provided for @cdActivateMsgLock.
  ///
  /// In en, this message translates to:
  /// **'Do this only after the lock is installed on %name%’s phone. After this, customer details can’t be edited.'**
  String get cdActivateMsgLock;

  /// No description provided for @cdMarkActive.
  ///
  /// In en, this message translates to:
  /// **'Mark active'**
  String get cdMarkActive;

  /// No description provided for @cdNowActive.
  ///
  /// In en, this message translates to:
  /// **'%name% is now Active'**
  String get cdNowActive;

  /// No description provided for @cdUninstallQ.
  ///
  /// In en, this message translates to:
  /// **'Uninstall the lock?'**
  String get cdUninstallQ;

  /// No description provided for @cdUninstallMsg.
  ///
  /// In en, this message translates to:
  /// **'This removes the lock from %name%’s %model% for good. You won’t be able to lock it again, and the customer shows as Uninstalled.'**
  String get cdUninstallMsg;

  /// No description provided for @cdUninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get cdUninstall;

  /// No description provided for @cdLockUninstalled.
  ///
  /// In en, this message translates to:
  /// **'Lock uninstalled'**
  String get cdLockUninstalled;

  /// No description provided for @cdAlternative.
  ///
  /// In en, this message translates to:
  /// **'Alternative'**
  String get cdAlternative;

  /// No description provided for @cdDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get cdDevice;

  /// No description provided for @cdLockedBy.
  ///
  /// In en, this message translates to:
  /// **'Locked by'**
  String get cdLockedBy;

  /// No description provided for @cdAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get cdAddress;

  /// No description provided for @cdLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get cdLastSeen;

  /// No description provided for @cdEditDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit customer details'**
  String get cdEditDetails;

  /// No description provided for @cdPhoneSetupMarkActive.
  ///
  /// In en, this message translates to:
  /// **'Phone is set up · Mark active'**
  String get cdPhoneSetupMarkActive;

  /// No description provided for @cdAllEmisPaid.
  ///
  /// In en, this message translates to:
  /// **'All EMIs are paid. Uninstall the lock to hand the phone over fully.'**
  String get cdAllEmisPaid;

  /// No description provided for @cdNoEmiUninstall.
  ///
  /// In en, this message translates to:
  /// **'No EMI on this phone, so the lock can be uninstalled.'**
  String get cdNoEmiUninstall;

  /// No description provided for @cdUninstalling.
  ///
  /// In en, this message translates to:
  /// **'Uninstalling…'**
  String get cdUninstalling;

  /// No description provided for @cdUninstallLock.
  ///
  /// In en, this message translates to:
  /// **'Uninstall lock'**
  String get cdUninstallLock;

  /// No description provided for @cdLockUninstalledMsg.
  ///
  /// In en, this message translates to:
  /// **'Lock uninstalled. This phone fully belongs to the customer.'**
  String get cdLockUninstalledMsg;

  /// No description provided for @cdViewMore.
  ///
  /// In en, this message translates to:
  /// **'View more details'**
  String get cdViewMore;

  /// No description provided for @cdReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Phone is active, so customer details are read-only.'**
  String get cdReadOnly;

  /// No description provided for @cdTamper.
  ///
  /// In en, this message translates to:
  /// **'Google DLC reported a tamper attempt on this phone and locked it.'**
  String get cdTamper;

  /// No description provided for @cdCmdFailed.
  ///
  /// In en, this message translates to:
  /// **'The last Google DLC command failed%err%. The phone may not match what you see here.'**
  String get cdCmdFailed;

  /// No description provided for @cdSentAgain.
  ///
  /// In en, this message translates to:
  /// **'Sent to Google DLC again'**
  String get cdSentAgain;

  /// No description provided for @cdNotLocked.
  ///
  /// In en, this message translates to:
  /// **'Not locked'**
  String get cdNotLocked;

  /// No description provided for @cdPrimeLockerApp.
  ///
  /// In en, this message translates to:
  /// **'Prime Locker app'**
  String get cdPrimeLockerApp;

  /// No description provided for @cdStEnrolled.
  ///
  /// In en, this message translates to:
  /// **'enrolled'**
  String get cdStEnrolled;

  /// No description provided for @cdStLocked.
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get cdStLocked;

  /// No description provided for @cdStUnlocked.
  ///
  /// In en, this message translates to:
  /// **'unlocked'**
  String get cdStUnlocked;

  /// No description provided for @cdStFailed.
  ///
  /// In en, this message translates to:
  /// **'last command failed'**
  String get cdStFailed;

  /// No description provided for @cdStTamper.
  ///
  /// In en, this message translates to:
  /// **'tamper alert'**
  String get cdStTamper;

  /// No description provided for @cdTabLock.
  ///
  /// In en, this message translates to:
  /// **'Lock Controls'**
  String get cdTabLock;

  /// No description provided for @cdTabEmi.
  ///
  /// In en, this message translates to:
  /// **'EMI Details'**
  String get cdTabEmi;

  /// No description provided for @cdTabSchedule.
  ///
  /// In en, this message translates to:
  /// **'EMI Schedule'**
  String get cdTabSchedule;

  /// No description provided for @cdTabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get cdTabMore;

  /// No description provided for @cdLockControlsSub.
  ///
  /// In en, this message translates to:
  /// **'Manage your device and apps'**
  String get cdLockControlsSub;

  /// No description provided for @cdWaitingForPhone.
  ///
  /// In en, this message translates to:
  /// **'Waiting for phone'**
  String get cdWaitingForPhone;

  /// No description provided for @cdDeviceLockedPill.
  ///
  /// In en, this message translates to:
  /// **'Device Locked'**
  String get cdDeviceLockedPill;

  /// No description provided for @cdDeviceUnlockedPill.
  ///
  /// In en, this message translates to:
  /// **'Device Unlocked'**
  String get cdDeviceUnlockedPill;

  /// No description provided for @cdWaitMdm.
  ///
  /// In en, this message translates to:
  /// **'Registered with MDM. Factory reset the phone, tap 6 times on its Welcome screen and scan the setup QR. Controls work after that.'**
  String get cdWaitMdm;

  /// No description provided for @cdWaitDlc.
  ///
  /// In en, this message translates to:
  /// **'Registered with Google DLC. DLC installs itself as soon as the phone is switched on and connected to the internet. Controls work after that.'**
  String get cdWaitDlc;

  /// No description provided for @cdNoPhoneEnrolled.
  ///
  /// In en, this message translates to:
  /// **'No phone is enrolled for this customer yet.'**
  String get cdNoPhoneEnrolled;

  /// No description provided for @cdMdmFooter.
  ///
  /// In en, this message translates to:
  /// **'This phone is managed with MDM (QR setup). After the last EMI is paid, tap Uninstall lock at the top of this page.'**
  String get cdMdmFooter;

  /// No description provided for @cdDlcFooter.
  ///
  /// In en, this message translates to:
  /// **'This phone is locked with Google DLC. DLC supports lock, unlock, reminders and unlock by code. App blocking, location, SIM details and wallpaper aren’t available on DLC phones.'**
  String get cdDlcFooter;

  /// No description provided for @cdModelLocked.
  ///
  /// In en, this message translates to:
  /// **'%model% locked'**
  String get cdModelLocked;

  /// No description provided for @cdModelUnlocked.
  ///
  /// In en, this message translates to:
  /// **'%model% unlocked'**
  String get cdModelUnlocked;

  /// No description provided for @cdLockPhoneQ.
  ///
  /// In en, this message translates to:
  /// **'Lock %name%’s phone?'**
  String get cdLockPhoneQ;

  /// No description provided for @cdUnlockPhoneQ.
  ///
  /// In en, this message translates to:
  /// **'Unlock %name%’s phone?'**
  String get cdUnlockPhoneQ;

  /// No description provided for @cdLockMsg.
  ///
  /// In en, this message translates to:
  /// **'The %model% shows the payment screen. Only calls and emergency features keep working.'**
  String get cdLockMsg;

  /// No description provided for @cdLockMsgRp.
  ///
  /// In en, this message translates to:
  /// **' The lock goes through RocketPay.'**
  String get cdLockMsgRp;

  /// No description provided for @cdUnlockMsgOverdue.
  ///
  /// In en, this message translates to:
  /// **'%amount% is still overdue. Without a payment it locks again after the grace period.'**
  String get cdUnlockMsgOverdue;

  /// No description provided for @cdUnlockMsgNormal.
  ///
  /// In en, this message translates to:
  /// **'The payment screen is removed and the phone works normally.'**
  String get cdUnlockMsgNormal;

  /// No description provided for @cdLockDevice.
  ///
  /// In en, this message translates to:
  /// **'Lock device'**
  String get cdLockDevice;

  /// No description provided for @cdUnlockDevice.
  ///
  /// In en, this message translates to:
  /// **'Unlock device'**
  String get cdUnlockDevice;

  /// No description provided for @cdHideAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide apps'**
  String get cdHideAppsTitle;

  /// No description provided for @cdHideAppsSub.
  ///
  /// In en, this message translates to:
  /// **'Picked apps are hidden and can’t be opened.'**
  String get cdHideAppsSub;

  /// No description provided for @cdNoAppsHidden.
  ///
  /// In en, this message translates to:
  /// **'No apps hidden'**
  String get cdNoAppsHidden;

  /// No description provided for @cdAppsHiddenCount.
  ///
  /// In en, this message translates to:
  /// **'apps hidden'**
  String get cdAppsHiddenCount;

  /// No description provided for @cdNoAppsOnPhone.
  ///
  /// In en, this message translates to:
  /// **'No apps are hidden on this phone.'**
  String get cdNoAppsOnPhone;

  /// No description provided for @cdShowAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Show apps'**
  String get cdShowAppsTitle;

  /// No description provided for @cdShowAppsSub.
  ///
  /// In en, this message translates to:
  /// **'Untick the apps to make visible again.'**
  String get cdShowAppsSub;

  /// No description provided for @cdAppsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Apps updated'**
  String get cdAppsUpdated;

  /// No description provided for @cdWallSent.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper sent to the phone'**
  String get cdWallSent;

  /// No description provided for @cdLocUpdated.
  ///
  /// In en, this message translates to:
  /// **'Location updated'**
  String get cdLocUpdated;

  /// No description provided for @cdSimDetails.
  ///
  /// In en, this message translates to:
  /// **'SIM details'**
  String get cdSimDetails;

  /// No description provided for @cdSimNone.
  ///
  /// In en, this message translates to:
  /// **'The phone hasn’t reported its SIM yet. SIM change alerts appear here and in Notifications.'**
  String get cdSimNone;

  /// No description provided for @cdDualSim.
  ///
  /// In en, this message translates to:
  /// **'Dual-SIM phone'**
  String get cdDualSim;

  /// No description provided for @cdSingleSim.
  ///
  /// In en, this message translates to:
  /// **'Single-SIM phone'**
  String get cdSingleSim;

  /// No description provided for @cdSimCleared.
  ///
  /// In en, this message translates to:
  /// **'SIM change alert cleared'**
  String get cdSimCleared;

  /// No description provided for @imei1Label.
  ///
  /// In en, this message translates to:
  /// **'IMEI 1'**
  String get imei1Label;

  /// No description provided for @imei2Label.
  ///
  /// In en, this message translates to:
  /// **'IMEI 2'**
  String get imei2Label;

  /// No description provided for @cdMobileOnRecord.
  ///
  /// In en, this message translates to:
  /// **'Mobile on record'**
  String get cdMobileOnRecord;

  /// No description provided for @cdSim.
  ///
  /// In en, this message translates to:
  /// **'SIM'**
  String get cdSim;

  /// No description provided for @cdNoActiveSim.
  ///
  /// In en, this message translates to:
  /// **'No active SIM reported'**
  String get cdNoActiveSim;

  /// No description provided for @cdSimChanges.
  ///
  /// In en, this message translates to:
  /// **'SIM changes'**
  String get cdSimChanges;

  /// No description provided for @cdRecentSimChanges.
  ///
  /// In en, this message translates to:
  /// **'Recent SIM changes'**
  String get cdRecentSimChanges;

  /// No description provided for @cdOfflineLock.
  ///
  /// In en, this message translates to:
  /// **'Offline lock'**
  String get cdOfflineLock;

  /// No description provided for @cdOfflineLockDlc.
  ///
  /// In en, this message translates to:
  /// **'Google DLC phones stay locked without internet: once locked, the lock holds until Google DLC unlocks it. Use Lock Device; if the phone is offline it locks as soon as it connects.'**
  String get cdOfflineLockDlc;

  /// No description provided for @cdOfflineLockApp.
  ///
  /// In en, this message translates to:
  /// **'Use Lock Device. The Prime Locker app applies the lock the next time the phone connects.'**
  String get cdOfflineLockApp;

  /// No description provided for @cdFullReminder.
  ///
  /// In en, this message translates to:
  /// **'Full-screen reminder'**
  String get cdFullReminder;

  /// No description provided for @cdTextReminder.
  ///
  /// In en, this message translates to:
  /// **'Text reminder'**
  String get cdTextReminder;

  /// No description provided for @cdFullReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Covers %name%’s screen until it’s dismissed.'**
  String get cdFullReminderSub;

  /// No description provided for @cdTextReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Shows as a notification on %name%’s phone.'**
  String get cdTextReminderSub;

  /// No description provided for @cdMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get cdMessageLabel;

  /// No description provided for @cdReminderHint.
  ///
  /// In en, this message translates to:
  /// **'Your EMI is due. Please pay at %store%.'**
  String get cdReminderHint;

  /// No description provided for @actionSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get actionSend;

  /// No description provided for @cdEmiReminder.
  ///
  /// In en, this message translates to:
  /// **'EMI reminder'**
  String get cdEmiReminder;

  /// No description provided for @cdReminderSent.
  ///
  /// In en, this message translates to:
  /// **'Reminder sent'**
  String get cdReminderSent;

  /// No description provided for @cdSirenQ.
  ///
  /// In en, this message translates to:
  /// **'Play siren on %name%’s phone?'**
  String get cdSirenQ;

  /// No description provided for @cdSirenMsg.
  ///
  /// In en, this message translates to:
  /// **'A loud warning sound plays on the %model%, even if it’s on silent.'**
  String get cdSirenMsg;

  /// No description provided for @cdPlaySiren.
  ///
  /// In en, this message translates to:
  /// **'Play siren'**
  String get cdPlaySiren;

  /// No description provided for @cdSirenSent.
  ///
  /// In en, this message translates to:
  /// **'Siren sent to the phone'**
  String get cdSirenSent;

  /// No description provided for @cdOfflineCode.
  ///
  /// In en, this message translates to:
  /// **'Offline unlock code'**
  String get cdOfflineCode;

  /// No description provided for @cdOfflineCodeSub.
  ///
  /// In en, this message translates to:
  /// **'Tell %name% to type this code on the locked phone. It works without internet.'**
  String get cdOfflineCodeSub;

  /// No description provided for @cdUninstallPhoneQ.
  ///
  /// In en, this message translates to:
  /// **'Uninstall %name%’s phone?'**
  String get cdUninstallPhoneQ;

  /// No description provided for @cdUninstallPhoneMsg.
  ///
  /// In en, this message translates to:
  /// **'This removes the lock and unenrolls the %model% from the MDM. Use it for a return, or to free the phone so it can be set up again. The enrolment can’t be undone.'**
  String get cdUninstallPhoneMsg;

  /// No description provided for @cdUninstallDevice.
  ///
  /// In en, this message translates to:
  /// **'Uninstall device'**
  String get cdUninstallDevice;

  /// No description provided for @cdDeviceUninstalled.
  ///
  /// In en, this message translates to:
  /// **'%name%’s device has been uninstalled'**
  String get cdDeviceUninstalled;

  /// No description provided for @cdTileLock.
  ///
  /// In en, this message translates to:
  /// **'Lock Device'**
  String get cdTileLock;

  /// No description provided for @cdTileLockSub.
  ///
  /// In en, this message translates to:
  /// **'Lock the device remotely'**
  String get cdTileLockSub;

  /// No description provided for @cdTileUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock Device'**
  String get cdTileUnlock;

  /// No description provided for @cdTileUnlockSub.
  ///
  /// In en, this message translates to:
  /// **'Unlock the device remotely'**
  String get cdTileUnlockSub;

  /// No description provided for @cdTileSocialLock.
  ///
  /// In en, this message translates to:
  /// **'Social Media Lock'**
  String get cdTileSocialLock;

  /// No description provided for @cdSocialBlocked.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp, Instagram, YouTube blocked'**
  String get cdSocialBlocked;

  /// No description provided for @cdSocialOpen.
  ///
  /// In en, this message translates to:
  /// **'Calls and UPI apps stay open'**
  String get cdSocialOpen;

  /// No description provided for @cdSocialBlockApps.
  ///
  /// In en, this message translates to:
  /// **'Block social media apps'**
  String get cdSocialBlockApps;

  /// No description provided for @cdSocialBlockedSnack.
  ///
  /// In en, this message translates to:
  /// **'Social media blocked'**
  String get cdSocialBlockedSnack;

  /// No description provided for @cdSocialAllowedSnack.
  ///
  /// In en, this message translates to:
  /// **'Social media allowed'**
  String get cdSocialAllowedSnack;

  /// No description provided for @cdTileCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera Block'**
  String get cdTileCamera;

  /// No description provided for @cdCameraOff.
  ///
  /// In en, this message translates to:
  /// **'Camera is off'**
  String get cdCameraOff;

  /// No description provided for @cdCameraOn.
  ///
  /// In en, this message translates to:
  /// **'Camera is on'**
  String get cdCameraOn;

  /// No description provided for @cdCameraBlockedSnack.
  ///
  /// In en, this message translates to:
  /// **'Camera blocked'**
  String get cdCameraBlockedSnack;

  /// No description provided for @cdCameraAllowedSnack.
  ///
  /// In en, this message translates to:
  /// **'Camera allowed'**
  String get cdCameraAllowedSnack;

  /// No description provided for @cdTileHideIcon.
  ///
  /// In en, this message translates to:
  /// **'Hide App Icon'**
  String get cdTileHideIcon;

  /// No description provided for @cdIconHidden.
  ///
  /// In en, this message translates to:
  /// **'Locker icon hidden on the phone'**
  String get cdIconHidden;

  /// No description provided for @cdIconVisible.
  ///
  /// In en, this message translates to:
  /// **'Locker icon visible'**
  String get cdIconVisible;

  /// No description provided for @cdIconHiddenSnack.
  ///
  /// In en, this message translates to:
  /// **'App icon hidden'**
  String get cdIconHiddenSnack;

  /// No description provided for @cdIconVisibleSnack.
  ///
  /// In en, this message translates to:
  /// **'App icon visible'**
  String get cdIconVisibleSnack;

  /// No description provided for @cdTileTextReminder.
  ///
  /// In en, this message translates to:
  /// **'Text Reminder'**
  String get cdTileTextReminder;

  /// No description provided for @cdTileTextReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Notification on the phone'**
  String get cdTileTextReminderSub;

  /// No description provided for @cdTileSiren.
  ///
  /// In en, this message translates to:
  /// **'Siren'**
  String get cdTileSiren;

  /// No description provided for @cdTileSirenSub.
  ///
  /// In en, this message translates to:
  /// **'Loud sound, even on silent'**
  String get cdTileSirenSub;

  /// No description provided for @cdTileLocation.
  ///
  /// In en, this message translates to:
  /// **'Live Location'**
  String get cdTileLocation;

  /// No description provided for @cdTileLocationSub.
  ///
  /// In en, this message translates to:
  /// **'Track device location'**
  String get cdTileLocationSub;

  /// No description provided for @cdTileOfflineUnlock.
  ///
  /// In en, this message translates to:
  /// **'Offline Unlock'**
  String get cdTileOfflineUnlock;

  /// No description provided for @cdOfflineUnlockSub1.
  ///
  /// In en, this message translates to:
  /// **'Code for a phone with no internet'**
  String get cdOfflineUnlockSub1;

  /// No description provided for @cdOfflineUnlockSub2.
  ///
  /// In en, this message translates to:
  /// **'Unlock by code, no internet'**
  String get cdOfflineUnlockSub2;

  /// No description provided for @cdOfflineUnlockSub3.
  ///
  /// In en, this message translates to:
  /// **'Unlock device without internet'**
  String get cdOfflineUnlockSub3;

  /// No description provided for @cdTileUninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall Device'**
  String get cdTileUninstall;

  /// No description provided for @cdTileUninstallSub.
  ///
  /// In en, this message translates to:
  /// **'Remove the lock & unenroll the phone'**
  String get cdTileUninstallSub;

  /// No description provided for @cdTileFullReminder.
  ///
  /// In en, this message translates to:
  /// **'Full-screen Reminder'**
  String get cdTileFullReminder;

  /// No description provided for @cdTileFullReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Covers the screen'**
  String get cdTileFullReminderSub;

  /// No description provided for @cdTileSocialUnlock.
  ///
  /// In en, this message translates to:
  /// **'Social Media Unlock'**
  String get cdTileSocialUnlock;

  /// No description provided for @cdSocialAllowApps.
  ///
  /// In en, this message translates to:
  /// **'Allow social media apps'**
  String get cdSocialAllowApps;

  /// No description provided for @cdTileHideApps.
  ///
  /// In en, this message translates to:
  /// **'Hide Apps'**
  String get cdTileHideApps;

  /// No description provided for @cdHideSelected.
  ///
  /// In en, this message translates to:
  /// **'Hide selected apps'**
  String get cdHideSelected;

  /// No description provided for @cdNHidden.
  ///
  /// In en, this message translates to:
  /// **'%n% hidden'**
  String get cdNHidden;

  /// No description provided for @cdTileShowApps.
  ///
  /// In en, this message translates to:
  /// **'Show Apps'**
  String get cdTileShowApps;

  /// No description provided for @cdShowAppsSub2.
  ///
  /// In en, this message translates to:
  /// **'Make hidden apps visible'**
  String get cdShowAppsSub2;

  /// No description provided for @cdTileSimDetails.
  ///
  /// In en, this message translates to:
  /// **'SIM Details'**
  String get cdTileSimDetails;

  /// No description provided for @cdSimInfoSub.
  ///
  /// In en, this message translates to:
  /// **'View SIM info and status'**
  String get cdSimInfoSub;

  /// No description provided for @cdTileWallRemove.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper (Remove)'**
  String get cdTileWallRemove;

  /// No description provided for @cdWallRemoveSub.
  ///
  /// In en, this message translates to:
  /// **'Remove current wallpaper'**
  String get cdWallRemoveSub;

  /// No description provided for @cdWallRemoved.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper removed'**
  String get cdWallRemoved;

  /// No description provided for @cdTileWallSet.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper Set'**
  String get cdTileWallSet;

  /// No description provided for @cdWallSetSub.
  ///
  /// In en, this message translates to:
  /// **'Set custom wallpaper'**
  String get cdWallSetSub;

  /// No description provided for @cdTileOfflineLock.
  ///
  /// In en, this message translates to:
  /// **'Offline Lock'**
  String get cdTileOfflineLock;

  /// No description provided for @cdOfflineLockSub.
  ///
  /// In en, this message translates to:
  /// **'Lock device without internet'**
  String get cdOfflineLockSub;

  /// No description provided for @cdSimChanged.
  ///
  /// In en, this message translates to:
  /// **'SIM card changed'**
  String get cdSimChanged;

  /// No description provided for @cdPrevLabel.
  ///
  /// In en, this message translates to:
  /// **'Previous:  '**
  String get cdPrevLabel;

  /// No description provided for @cdCurrLabel.
  ///
  /// In en, this message translates to:
  /// **'Current:  '**
  String get cdCurrLabel;

  /// No description provided for @cdAckClear.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge / Clear alert'**
  String get cdAckClear;

  /// No description provided for @cdSimSlot.
  ///
  /// In en, this message translates to:
  /// **'SIM '**
  String get cdSimSlot;

  /// No description provided for @cdNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get cdNumber;

  /// No description provided for @cdStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get cdStatus;

  /// No description provided for @cdApplyToPhone.
  ///
  /// In en, this message translates to:
  /// **'Apply to phone'**
  String get cdApplyToPhone;

  /// No description provided for @cdNoEmiYet.
  ///
  /// In en, this message translates to:
  /// **'No EMI set up yet'**
  String get cdNoEmiYet;

  /// No description provided for @cdEmiIntro.
  ///
  /// In en, this message translates to:
  /// **'Add the price, down payment and months. Missed EMIs then lock the phone automatically after the grace period.'**
  String get cdEmiIntro;

  /// No description provided for @cdSetupEmi.
  ///
  /// In en, this message translates to:
  /// **'Set up EMI'**
  String get cdSetupEmi;

  /// No description provided for @cdProductPrice.
  ///
  /// In en, this message translates to:
  /// **'Product price'**
  String get cdProductPrice;

  /// No description provided for @cdDownPayment.
  ///
  /// In en, this message translates to:
  /// **'Down payment'**
  String get cdDownPayment;

  /// No description provided for @cdFinanced.
  ///
  /// In en, this message translates to:
  /// **'Financed'**
  String get cdFinanced;

  /// No description provided for @cdMonthlyEmi.
  ///
  /// In en, this message translates to:
  /// **'Monthly EMI'**
  String get cdMonthlyEmi;

  /// No description provided for @cdPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get cdPaid;

  /// No description provided for @cdOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get cdOf;

  /// No description provided for @cdOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get cdOutstanding;

  /// No description provided for @cdNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get cdNextDue;

  /// No description provided for @cdFullyPaid.
  ///
  /// In en, this message translates to:
  /// **'Fully paid'**
  String get cdFullyPaid;

  /// No description provided for @cdOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get cdOverdue;

  /// No description provided for @cdDaysLate.
  ///
  /// In en, this message translates to:
  /// **'days late'**
  String get cdDaysLate;

  /// No description provided for @cdPaidInFull.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get cdPaidInFull;

  /// No description provided for @cdPaymentOverdue.
  ///
  /// In en, this message translates to:
  /// **'Payment overdue'**
  String get cdPaymentOverdue;

  /// No description provided for @cdOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get cdOnTrack;

  /// No description provided for @cdClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get cdClosed;

  /// No description provided for @cdRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get cdRecordPayment;

  /// No description provided for @cdSendReminder.
  ///
  /// In en, this message translates to:
  /// **'Send reminder'**
  String get cdSendReminder;

  /// No description provided for @cdViewAgreement.
  ///
  /// In en, this message translates to:
  /// **'View customer agreement'**
  String get cdViewAgreement;

  /// No description provided for @cdAgreementOpened.
  ///
  /// In en, this message translates to:
  /// **'Agreement opened'**
  String get cdAgreementOpened;

  /// No description provided for @cdOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get cdOn;

  /// No description provided for @cdWaitingCustomer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for customer'**
  String get cdWaitingCustomer;

  /// No description provided for @cdFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get cdFailed;

  /// No description provided for @cdCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cdCancelled;

  /// No description provided for @cdOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get cdOff;

  /// No description provided for @cdUpiAutopay.
  ///
  /// In en, this message translates to:
  /// **'UPI AutoPay'**
  String get cdUpiAutopay;

  /// No description provided for @cdAutopayActive.
  ///
  /// In en, this message translates to:
  /// **'Each EMI of %amount% is collected from the customer’s UPI automatically.'**
  String get cdAutopayActive;

  /// No description provided for @cdUmrnPrefix.
  ///
  /// In en, this message translates to:
  /// **'\nUMRN '**
  String get cdUmrnPrefix;

  /// No description provided for @cdAutopayPending.
  ///
  /// In en, this message translates to:
  /// **'Ask the customer to open the link or scan the QR and approve it in their UPI app.'**
  String get cdAutopayPending;

  /// No description provided for @cdAutopayOff.
  ///
  /// In en, this message translates to:
  /// **'The customer approves once in their UPI app; each EMI is then collected automatically.'**
  String get cdAutopayOff;

  /// No description provided for @cdShowQrLink.
  ///
  /// In en, this message translates to:
  /// **'Show QR / link'**
  String get cdShowQrLink;

  /// No description provided for @cdNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Not approved yet. Ask the customer to approve it in their UPI app.'**
  String get cdNotApproved;

  /// No description provided for @cdAutopayOn.
  ///
  /// In en, this message translates to:
  /// **'UPI AutoPay is on'**
  String get cdAutopayOn;

  /// No description provided for @cdCheckStatus.
  ///
  /// In en, this message translates to:
  /// **'Check status'**
  String get cdCheckStatus;

  /// No description provided for @cdSetupAutopay.
  ///
  /// In en, this message translates to:
  /// **'Set up UPI AutoPay'**
  String get cdSetupAutopay;

  /// No description provided for @cdAutopayReady.
  ///
  /// In en, this message translates to:
  /// **'AutoPay link ready'**
  String get cdAutopayReady;

  /// No description provided for @cdApproveAutopay.
  ///
  /// In en, this message translates to:
  /// **'Approve UPI AutoPay'**
  String get cdApproveAutopay;

  /// No description provided for @cdApproveAutopaySub.
  ///
  /// In en, this message translates to:
  /// **'Customer scans this, or open the link on their phone'**
  String get cdApproveAutopaySub;

  /// No description provided for @cdLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get cdLinkCopied;

  /// No description provided for @cdCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get cdCopyLink;

  /// No description provided for @cdSetupEmiForPrefix.
  ///
  /// In en, this message translates to:
  /// **'For '**
  String get cdSetupEmiForPrefix;

  /// No description provided for @cdMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get cdMonths;

  /// No description provided for @cdMonthsWord.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get cdMonthsWord;

  /// No description provided for @cdFirstEmiOnPrefix.
  ///
  /// In en, this message translates to:
  /// **'First EMI on '**
  String get cdFirstEmiOnPrefix;

  /// No description provided for @cdMonthlyAboutPrefix.
  ///
  /// In en, this message translates to:
  /// **'Monthly EMI about '**
  String get cdMonthlyAboutPrefix;

  /// No description provided for @cdEnterPriceDown.
  ///
  /// In en, this message translates to:
  /// **'Enter the price and down payment'**
  String get cdEnterPriceDown;

  /// No description provided for @cdEnterProductPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter the product price'**
  String get cdEnterProductPrice;

  /// No description provided for @cdDownLessThanPrice.
  ///
  /// In en, this message translates to:
  /// **'Down payment must be less than the price'**
  String get cdDownLessThanPrice;

  /// No description provided for @cdSaveEmi.
  ///
  /// In en, this message translates to:
  /// **'Save EMI'**
  String get cdSaveEmi;

  /// No description provided for @cdEmiSetup.
  ///
  /// In en, this message translates to:
  /// **'EMI set up'**
  String get cdEmiSetup;

  /// No description provided for @cdNoEmiSchedule.
  ///
  /// In en, this message translates to:
  /// **'No EMI yet. Set it up in EMI Details.'**
  String get cdNoEmiSchedule;

  /// No description provided for @cdPaidWord.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get cdPaidWord;

  /// No description provided for @cdPaidPrefix.
  ///
  /// In en, this message translates to:
  /// **'Paid '**
  String get cdPaidPrefix;

  /// No description provided for @cdInclPrefix.
  ///
  /// In en, this message translates to:
  /// **'incl. '**
  String get cdInclPrefix;

  /// No description provided for @cdLateFeeSuffix.
  ///
  /// In en, this message translates to:
  /// **' late fee'**
  String get cdLateFeeSuffix;

  /// No description provided for @cdDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get cdDue;

  /// No description provided for @cdStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get cdStatusPaid;

  /// No description provided for @cdPaidLate.
  ///
  /// In en, this message translates to:
  /// **'Paid late'**
  String get cdPaidLate;

  /// No description provided for @cdUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get cdUpcoming;

  /// No description provided for @cdMessageOnScreen.
  ///
  /// In en, this message translates to:
  /// **'Message on screen'**
  String get cdMessageOnScreen;

  /// No description provided for @cdMessageOnScreenSub.
  ///
  /// In en, this message translates to:
  /// **'Shows on %name%’s phone.'**
  String get cdMessageOnScreenSub;

  /// No description provided for @cdMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Please pay your EMI today'**
  String get cdMessageHint;

  /// No description provided for @cdMessageSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent to the phone'**
  String get cdMessageSent;

  /// No description provided for @cdCallCustomer.
  ///
  /// In en, this message translates to:
  /// **'Call customer'**
  String get cdCallCustomer;

  /// No description provided for @cdShowMessage.
  ///
  /// In en, this message translates to:
  /// **'Show a message on the phone'**
  String get cdShowMessage;

  /// No description provided for @cdAudioReminder.
  ///
  /// In en, this message translates to:
  /// **'Audio reminder'**
  String get cdAudioReminder;

  /// No description provided for @cdAudioReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Plays a payment reminder on the phone'**
  String get cdAudioReminderSub;

  /// No description provided for @cdPaymentsReceipts.
  ///
  /// In en, this message translates to:
  /// **'Payments & receipts'**
  String get cdPaymentsReceipts;

  /// No description provided for @cdRecorded.
  ///
  /// In en, this message translates to:
  /// **'recorded'**
  String get cdRecorded;

  /// No description provided for @cdSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get cdSignature;

  /// No description provided for @cdNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'Not uploaded'**
  String get cdNotUploaded;

  /// No description provided for @cdViewSignature.
  ///
  /// In en, this message translates to:
  /// **'View signature'**
  String get cdViewSignature;

  /// No description provided for @cdLockType.
  ///
  /// In en, this message translates to:
  /// **'Lock type'**
  String get cdLockType;

  /// No description provided for @cdMoreSub.
  ///
  /// In en, this message translates to:
  /// **'Contact, messages and records'**
  String get cdMoreSub;

  /// No description provided for @cdImgLoadFail2.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the image.'**
  String get cdImgLoadFail2;

  /// No description provided for @cdLockMsgDefault.
  ///
  /// In en, this message translates to:
  /// **'Your EMI of %amount% is overdue. Please pay at %store% to unlock this phone.'**
  String get cdLockMsgDefault;

  /// No description provided for @cdLockMsgContact.
  ///
  /// In en, this message translates to:
  /// **'Please contact %store% to unlock this phone.'**
  String get cdLockMsgContact;

  /// No description provided for @cdLockMsgSheetSub.
  ///
  /// In en, this message translates to:
  /// **'The %model% shows this message on the lock screen. Only calls and emergency features keep working.'**
  String get cdLockMsgSheetSub;

  /// No description provided for @cdLockScreenMsgLabel.
  ///
  /// In en, this message translates to:
  /// **'Message on the lock screen'**
  String get cdLockScreenMsgLabel;

  /// No description provided for @cdPleaseContact.
  ///
  /// In en, this message translates to:
  /// **'Please contact %store%.'**
  String get cdPleaseContact;

  /// No description provided for @cdOfflineUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline unlock'**
  String get cdOfflineUnlockTitle;

  /// No description provided for @cdOfflineUnlockSheetSub.
  ///
  /// In en, this message translates to:
  /// **'For a locked phone with no internet. Ask %name% for the code shown on the lock screen (Prime Locker / Google DLC app), type it here, and read back the unlock code.'**
  String get cdOfflineUnlockSheetSub;

  /// No description provided for @cdCodeOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Code shown on the phone'**
  String get cdCodeOnPhone;

  /// No description provided for @cdGetUnlockCode.
  ///
  /// In en, this message translates to:
  /// **'Get unlock code'**
  String get cdGetUnlockCode;

  /// No description provided for @cdUnlockCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Unlock code'**
  String get cdUnlockCodeLabel;

  /// No description provided for @cdUnlockCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the customer to type this on the phone. Each code works once.'**
  String get cdUnlockCodeHint;

  /// No description provided for @cdDetailsReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Customer details (read-only)'**
  String get cdDetailsReadOnly;

  /// No description provided for @cdCustomerId.
  ///
  /// In en, this message translates to:
  /// **'Customer ID'**
  String get cdCustomerId;

  /// No description provided for @cdMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get cdMobile;

  /// No description provided for @cdAlternate.
  ///
  /// In en, this message translates to:
  /// **'Alternate'**
  String get cdAlternate;

  /// No description provided for @cdModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get cdModel;

  /// No description provided for @cdLoanBy.
  ///
  /// In en, this message translates to:
  /// **'Loan By'**
  String get cdLoanBy;

  /// No description provided for @cdDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Customer details saved'**
  String get cdDetailsSaved;

  /// No description provided for @cdEditUntilActive.
  ///
  /// In en, this message translates to:
  /// **'You can edit until the phone is activated.'**
  String get cdEditUntilActive;

  /// No description provided for @cdCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get cdCustomerName;

  /// No description provided for @cdMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get cdMobileNumber;

  /// No description provided for @cdAlternativeNumber.
  ///
  /// In en, this message translates to:
  /// **'Alternative number'**
  String get cdAlternativeNumber;

  /// No description provided for @cdLoanByField.
  ///
  /// In en, this message translates to:
  /// **'Loan by'**
  String get cdLoanByField;

  /// No description provided for @cdSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get cdSaveChanges;

  /// No description provided for @authBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get authBack;

  /// No description provided for @authPoweredBy.
  ///
  /// In en, this message translates to:
  /// **'Powered by'**
  String get authPoweredBy;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get authOr;

  /// No description provided for @authPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait…'**
  String get authPleaseWait;

  /// No description provided for @authShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get authShow;

  /// No description provided for @authHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get authHide;

  /// No description provided for @authWelcome.
  ///
  /// In en, this message translates to:
  /// **'WELCOME'**
  String get authWelcome;

  /// No description provided for @authRetailerLogin.
  ///
  /// In en, this message translates to:
  /// **'Retailer login'**
  String get authRetailerLogin;

  /// No description provided for @authChooseSignin.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to sign in'**
  String get authChooseSignin;

  /// No description provided for @authMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get authMobileNumber;

  /// No description provided for @authOtpBySms.
  ///
  /// In en, this message translates to:
  /// **'Get a one-time code by SMS'**
  String get authOtpBySms;

  /// No description provided for @authUserPass.
  ///
  /// In en, this message translates to:
  /// **'Username & password'**
  String get authUserPass;

  /// No description provided for @authUseStoreCreds.
  ///
  /// In en, this message translates to:
  /// **'Use your store credentials'**
  String get authUseStoreCreds;

  /// No description provided for @authMobileError.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number starting with 6, 7, 8 or 9'**
  String get authMobileError;

  /// No description provided for @authEnterMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter mobile number'**
  String get authEnterMobile;

  /// No description provided for @authSend6Code.
  ///
  /// In en, this message translates to:
  /// **'We’ll send a 6-digit code to verify it’s you'**
  String get authSend6Code;

  /// No description provided for @authGetOtp.
  ///
  /// In en, this message translates to:
  /// **'Get OTP'**
  String get authGetOtp;

  /// No description provided for @authLoginUserPass.
  ///
  /// In en, this message translates to:
  /// **'Login with username & password'**
  String get authLoginUserPass;

  /// No description provided for @authNewCodeSent.
  ///
  /// In en, this message translates to:
  /// **'New code sent to %m%'**
  String get authNewCodeSent;

  /// No description provided for @authVerifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get authVerifyOtp;

  /// No description provided for @authCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Code sent to %m%'**
  String get authCodeSentTo;

  /// No description provided for @authEnter6Code.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get authEnter6Code;

  /// No description provided for @authResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP in '**
  String get authResendIn;

  /// No description provided for @authAskNewCode.
  ///
  /// In en, this message translates to:
  /// **'You can ask for a new code'**
  String get authAskNewCode;

  /// No description provided for @authChangeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get authChangeNumber;

  /// No description provided for @authVerifySignin.
  ///
  /// In en, this message translates to:
  /// **'Verify & sign in'**
  String get authVerifySignin;

  /// No description provided for @authDidntReceive.
  ///
  /// In en, this message translates to:
  /// **'Didn’t receive it?'**
  String get authDidntReceive;

  /// No description provided for @authResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get authResend;

  /// No description provided for @authDemoOtp.
  ///
  /// In en, this message translates to:
  /// **'Demo: any 6 digits sign in (000000 shows the error).'**
  String get authDemoOtp;

  /// No description provided for @authLoginAccount.
  ///
  /// In en, this message translates to:
  /// **'Login to Your Account'**
  String get authLoginAccount;

  /// No description provided for @authAccessDashboard.
  ///
  /// In en, this message translates to:
  /// **'Access your Prime Locker Pro dashboard'**
  String get authAccessDashboard;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authLoginMobile.
  ///
  /// In en, this message translates to:
  /// **'Login with mobile number'**
  String get authLoginMobile;

  /// No description provided for @authLoginUsername.
  ///
  /// In en, this message translates to:
  /// **'Login with username'**
  String get authLoginUsername;

  /// No description provided for @authDemoPass.
  ///
  /// In en, this message translates to:
  /// **'Demo password: primelocker'**
  String get authDemoPass;

  /// No description provided for @authUsernameLogin.
  ///
  /// In en, this message translates to:
  /// **'Username Login'**
  String get authUsernameLogin;

  /// No description provided for @authMobileLoginSeg.
  ///
  /// In en, this message translates to:
  /// **'Mobile Login'**
  String get authMobileLoginSeg;

  /// No description provided for @authUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsername;

  /// No description provided for @authUserHint.
  ///
  /// In en, this message translates to:
  /// **'Enter username or email'**
  String get authUserHint;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authPassHint.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get authPassHint;

  /// No description provided for @authRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get authRememberMe;

  /// No description provided for @authForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgot;

  /// No description provided for @authMobileHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 10-digit mobile number'**
  String get authMobileHint;

  /// No description provided for @authSendOtpThisNum.
  ///
  /// In en, this message translates to:
  /// **'We’ll send a one-time code to this number.'**
  String get authSendOtpThisNum;

  /// No description provided for @authTagline.
  ///
  /// In en, this message translates to:
  /// **'SECURE   •   MANAGE   •   CONTROL'**
  String get authTagline;

  /// No description provided for @authFeatDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get authFeatDevice;

  /// No description provided for @authFeatLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Lock & Unlock'**
  String get authFeatLockUnlock;

  /// No description provided for @authFeatLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get authFeatLive;

  /// No description provided for @authFeatLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get authFeatLocation;

  /// No description provided for @authFeatApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get authFeatApp;

  /// No description provided for @authFeatProtection.
  ///
  /// In en, this message translates to:
  /// **'Protection'**
  String get authFeatProtection;

  /// No description provided for @authFeatEmi.
  ///
  /// In en, this message translates to:
  /// **'EMI'**
  String get authFeatEmi;

  /// No description provided for @authFeatSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get authFeatSecurity;

  /// No description provided for @authWelcomeWhite.
  ///
  /// In en, this message translates to:
  /// **'Welcome '**
  String get authWelcomeWhite;

  /// No description provided for @authWelcomeGold.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get authWelcomeGold;

  /// No description provided for @authEnterMpin.
  ///
  /// In en, this message translates to:
  /// **'Enter your MPIN to continue'**
  String get authEnterMpin;

  /// No description provided for @authEnterMpinFor.
  ///
  /// In en, this message translates to:
  /// **'Enter your MPIN for %m%'**
  String get authEnterMpinFor;

  /// No description provided for @authMpinLabel.
  ///
  /// In en, this message translates to:
  /// **'MPIN'**
  String get authMpinLabel;

  /// No description provided for @authForgotMpin.
  ///
  /// In en, this message translates to:
  /// **'Forgot MPIN?'**
  String get authForgotMpin;

  /// No description provided for @authUsePassword.
  ///
  /// In en, this message translates to:
  /// **'Use Password Instead'**
  String get authUsePassword;

  /// No description provided for @authSignInElse.
  ///
  /// In en, this message translates to:
  /// **'Sign in as someone else'**
  String get authSignInElse;

  /// No description provided for @authMpinSaved.
  ///
  /// In en, this message translates to:
  /// **'MPIN saved — use it to sign in next time'**
  String get authMpinSaved;

  /// No description provided for @authSetQuickPrefix.
  ///
  /// In en, this message translates to:
  /// **'Set a Quick '**
  String get authSetQuickPrefix;

  /// No description provided for @authMpinIntro.
  ///
  /// In en, this message translates to:
  /// **'Use a 4-digit MPIN to sign in faster next time, instead of your password.'**
  String get authMpinIntro;

  /// No description provided for @authNewMpin.
  ///
  /// In en, this message translates to:
  /// **'New MPIN'**
  String get authNewMpin;

  /// No description provided for @authConfirmMpin.
  ///
  /// In en, this message translates to:
  /// **'Confirm MPIN'**
  String get authConfirmMpin;

  /// No description provided for @authSaveMpin.
  ///
  /// In en, this message translates to:
  /// **'Save MPIN'**
  String get authSaveMpin;

  /// No description provided for @authSkipNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get authSkipNow;

  /// No description provided for @authResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetPassword;

  /// No description provided for @authEnterCodeNewPass.
  ///
  /// In en, this message translates to:
  /// **'Enter the code and your new password'**
  String get authEnterCodeNewPass;

  /// No description provided for @authSmsCodeRegistered.
  ///
  /// In en, this message translates to:
  /// **'We’ll SMS a 6-digit code to your registered mobile'**
  String get authSmsCodeRegistered;

  /// No description provided for @authSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get authSendCode;

  /// No description provided for @authOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get authOtp;

  /// No description provided for @auth6DigitCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get auth6DigitCode;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPassword;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendCode;

  /// No description provided for @authPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed — sign in with your new password'**
  String get authPasswordChanged;

  /// No description provided for @authResetMpin.
  ///
  /// In en, this message translates to:
  /// **'Reset MPIN'**
  String get authResetMpin;

  /// No description provided for @authEnterCodeNewMpin.
  ///
  /// In en, this message translates to:
  /// **'Enter the code and your new MPIN'**
  String get authEnterCodeNewMpin;

  /// No description provided for @auth4Digits.
  ///
  /// In en, this message translates to:
  /// **'4 digits'**
  String get auth4Digits;

  /// No description provided for @authMpinChanged.
  ///
  /// In en, this message translates to:
  /// **'MPIN changed — sign in with your new MPIN'**
  String get authMpinChanged;

  /// No description provided for @authRetailerApp.
  ///
  /// In en, this message translates to:
  /// **'RETAILER APP'**
  String get authRetailerApp;

  /// No description provided for @authSecureToday.
  ///
  /// In en, this message translates to:
  /// **'Secure Today  |  Safer Tomorrow'**
  String get authSecureToday;

  /// No description provided for @signOutQ.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutQ;

  /// No description provided for @signOutMsg.
  ///
  /// In en, this message translates to:
  /// **'You’ll need your mobile number or username to sign in again.'**
  String get signOutMsg;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @roleRetailer.
  ///
  /// In en, this message translates to:
  /// **'Retailer'**
  String get roleRetailer;

  /// No description provided for @keysLeftSuffix.
  ///
  /// In en, this message translates to:
  /// **'keys left'**
  String get keysLeftSuffix;

  /// No description provided for @acctKeysForActivation.
  ///
  /// In en, this message translates to:
  /// **'Keys for activation'**
  String get acctKeysForActivation;

  /// No description provided for @acctWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet & earnings'**
  String get acctWallet;

  /// No description provided for @acctWalletSub.
  ///
  /// In en, this message translates to:
  /// **'Commission, balance and payouts'**
  String get acctWalletSub;

  /// No description provided for @acctPendingDues.
  ///
  /// In en, this message translates to:
  /// **'Pending dues'**
  String get acctPendingDues;

  /// No description provided for @acctControls.
  ///
  /// In en, this message translates to:
  /// **'Account controls'**
  String get acctControls;

  /// No description provided for @acctStoreDetails.
  ///
  /// In en, this message translates to:
  /// **'Store details'**
  String get acctStoreDetails;

  /// No description provided for @acctStoreDetailsSub.
  ///
  /// In en, this message translates to:
  /// **'Shop name, owner and address'**
  String get acctStoreDetailsSub;

  /// No description provided for @acctBankDetails.
  ///
  /// In en, this message translates to:
  /// **'Bank Details'**
  String get acctBankDetails;

  /// No description provided for @acctBankDetailsSub.
  ///
  /// In en, this message translates to:
  /// **'Your payout bank account'**
  String get acctBankDetailsSub;

  /// No description provided for @acctCollections.
  ///
  /// In en, this message translates to:
  /// **'My collections'**
  String get acctCollections;

  /// No description provided for @acctCollectionsSub.
  ///
  /// In en, this message translates to:
  /// **'EMI dues and payments'**
  String get acctCollectionsSub;

  /// No description provided for @acctMpin.
  ///
  /// In en, this message translates to:
  /// **'MPIN / quick login'**
  String get acctMpin;

  /// No description provided for @acctMpinSub.
  ///
  /// In en, this message translates to:
  /// **'Set or change your MPIN'**
  String get acctMpinSub;

  /// No description provided for @acctSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Language, alerts and security'**
  String get acctSettingsSub;

  /// No description provided for @acctAgreement.
  ///
  /// In en, this message translates to:
  /// **'Retailer agreement'**
  String get acctAgreement;

  /// No description provided for @acctAgreementSub.
  ///
  /// In en, this message translates to:
  /// **'Your agreement with Prime Locker'**
  String get acctAgreementSub;

  /// No description provided for @acctTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & conditions'**
  String get acctTerms;

  /// No description provided for @acctTermsSub.
  ///
  /// In en, this message translates to:
  /// **'Rules for using Prime Locker'**
  String get acctTermsSub;

  /// No description provided for @setNotifyAbout.
  ///
  /// In en, this message translates to:
  /// **'Notify me about'**
  String get setNotifyAbout;

  /// No description provided for @setPaymentsReceived.
  ///
  /// In en, this message translates to:
  /// **'Payments received'**
  String get setPaymentsReceived;

  /// No description provided for @setPhonesLocked.
  ///
  /// In en, this message translates to:
  /// **'Phones locked or unlocked'**
  String get setPhonesLocked;

  /// No description provided for @setSimAlerts.
  ///
  /// In en, this message translates to:
  /// **'SIM change and tamper alerts'**
  String get setSimAlerts;

  /// No description provided for @setFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint to open app'**
  String get setFingerprint;

  /// No description provided for @setFingerprintSub.
  ///
  /// In en, this message translates to:
  /// **'Asked each time the app opens'**
  String get setFingerprintSub;

  /// No description provided for @fieldStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get fieldStore;

  /// No description provided for @fieldOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get fieldOwner;

  /// No description provided for @fieldMobileLogin.
  ///
  /// In en, this message translates to:
  /// **'Mobile (login)'**
  String get fieldMobileLogin;

  /// No description provided for @fieldCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get fieldCity;

  /// No description provided for @fieldKeysComeFrom.
  ///
  /// In en, this message translates to:
  /// **'Keys come from'**
  String get fieldKeysComeFrom;

  /// No description provided for @storeDetailsNote.
  ///
  /// In en, this message translates to:
  /// **'To change these details, ask your sub distributor or Prime Locker support. Changes are made from the admin panel.'**
  String get storeDetailsNote;

  /// No description provided for @bankFillRequired.
  ///
  /// In en, this message translates to:
  /// **'Fill in account holder, bank, account number, IFSC and mobile.'**
  String get bankFillRequired;

  /// No description provided for @bankNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Account number and confirm number don’t match.'**
  String get bankNoMatch;

  /// No description provided for @bankSaved.
  ///
  /// In en, this message translates to:
  /// **'Bank details saved.'**
  String get bankSaved;

  /// No description provided for @bankVerifyRequested.
  ///
  /// In en, this message translates to:
  /// **'Verification requested.'**
  String get bankVerifyRequested;

  /// No description provided for @bankVerification.
  ///
  /// In en, this message translates to:
  /// **'Bank verification'**
  String get bankVerification;

  /// No description provided for @bankVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get bankVerified;

  /// No description provided for @bankPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get bankPending;

  /// No description provided for @bankLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get bankLabel;

  /// No description provided for @bankAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get bankAccount;

  /// No description provided for @bankUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get bankUpi;

  /// No description provided for @bankVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get bankVerifying;

  /// No description provided for @bankRerunVerification.
  ///
  /// In en, this message translates to:
  /// **'Re-run verification'**
  String get bankRerunVerification;

  /// No description provided for @bankUpdateDetails.
  ///
  /// In en, this message translates to:
  /// **'Update bank details'**
  String get bankUpdateDetails;

  /// No description provided for @bankAddDetails.
  ///
  /// In en, this message translates to:
  /// **'Add your bank details'**
  String get bankAddDetails;

  /// No description provided for @bankFormSub.
  ///
  /// In en, this message translates to:
  /// **'Used to pay you and to set up UPI AutoPay.'**
  String get bankFormSub;

  /// No description provided for @bankHolderName.
  ///
  /// In en, this message translates to:
  /// **'Account holder name'**
  String get bankHolderName;

  /// No description provided for @bankNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get bankNameLabel;

  /// No description provided for @bankAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get bankAccountNumber;

  /// No description provided for @bankReenterToChange.
  ///
  /// In en, this message translates to:
  /// **'Re-enter to change'**
  String get bankReenterToChange;

  /// No description provided for @bankConfirmAccount.
  ///
  /// In en, this message translates to:
  /// **'Confirm account number'**
  String get bankConfirmAccount;

  /// No description provided for @bankIfsc.
  ///
  /// In en, this message translates to:
  /// **'IFSC code'**
  String get bankIfsc;

  /// No description provided for @bankIfscHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. HDFC0001234'**
  String get bankIfscHint;

  /// No description provided for @bankUpiOptional.
  ///
  /// In en, this message translates to:
  /// **'UPI ID (optional)'**
  String get bankUpiOptional;

  /// No description provided for @bankUpiHint.
  ///
  /// In en, this message translates to:
  /// **'name@bank'**
  String get bankUpiHint;

  /// No description provided for @bankSaveDetails.
  ///
  /// In en, this message translates to:
  /// **'Save bank details'**
  String get bankSaveDetails;

  /// No description provided for @kwTitle.
  ///
  /// In en, this message translates to:
  /// **'Enrolment keys'**
  String get kwTitle;

  /// No description provided for @kwRequestMore.
  ///
  /// In en, this message translates to:
  /// **'Request more keys'**
  String get kwRequestMore;

  /// No description provided for @kwKeysLeftCaps.
  ///
  /// In en, this message translates to:
  /// **'KEYS LEFT'**
  String get kwKeysLeftCaps;

  /// No description provided for @kwUsedThisMonthSuffix.
  ///
  /// In en, this message translates to:
  /// **' used this month'**
  String get kwUsedThisMonthSuffix;

  /// No description provided for @kwRunningLow.
  ///
  /// In en, this message translates to:
  /// **'Running low'**
  String get kwRunningLow;

  /// No description provided for @kwOlderKeys.
  ///
  /// In en, this message translates to:
  /// **'%n% older keys can be used for any phone.'**
  String get kwOlderKeys;

  /// No description provided for @kwKeysExplain.
  ///
  /// In en, this message translates to:
  /// **'1 key is used each time you add a customer: an Android key for MDM phones, an iOS key for iPhones and a DLC key for Google DLC phones. You get keys from %parent%.'**
  String get kwKeysExplain;

  /// No description provided for @kwPendingReq.
  ///
  /// In en, this message translates to:
  /// **'Request for %qty% keys sent on %date%. Waiting for %parent%.'**
  String get kwPendingReq;

  /// No description provided for @kwHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get kwHistory;

  /// No description provided for @kwKeysLeftSmall.
  ///
  /// In en, this message translates to:
  /// **'keys left'**
  String get kwKeysLeftSmall;

  /// No description provided for @kwRequestKeys.
  ///
  /// In en, this message translates to:
  /// **'Request keys'**
  String get kwRequestKeys;

  /// No description provided for @kwReqSent.
  ///
  /// In en, this message translates to:
  /// **'Request for %qty% keys sent to %parent%'**
  String get kwReqSent;

  /// No description provided for @kwFromParent.
  ///
  /// In en, this message translates to:
  /// **'From %parent% · you have %keys%'**
  String get kwFromParent;

  /// No description provided for @kwAlreadyAsked.
  ///
  /// In en, this message translates to:
  /// **'You already asked for %qty% keys on %date%. You can send a new request once %parent% answers.'**
  String get kwAlreadyAsked;

  /// No description provided for @kwFewerKeys.
  ///
  /// In en, this message translates to:
  /// **'Fewer keys'**
  String get kwFewerKeys;

  /// No description provided for @kwMoreKeys.
  ///
  /// In en, this message translates to:
  /// **'More keys'**
  String get kwMoreKeys;

  /// No description provided for @kwKeysWord.
  ///
  /// In en, this message translates to:
  /// **'keys'**
  String get kwKeysWord;

  /// No description provided for @kwNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get kwNote;

  /// No description provided for @kwNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Dasara rush — 5–6 phones a day'**
  String get kwNoteHint;

  /// No description provided for @walTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet & Earnings'**
  String get walTitle;

  /// No description provided for @walAvailBalance.
  ///
  /// In en, this message translates to:
  /// **'Available balance'**
  String get walAvailBalance;

  /// No description provided for @walRequestPayout.
  ///
  /// In en, this message translates to:
  /// **'Request payout'**
  String get walRequestPayout;

  /// No description provided for @walTotalCollected.
  ///
  /// In en, this message translates to:
  /// **'Total collected'**
  String get walTotalCollected;

  /// No description provided for @walWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get walWithdrawn;

  /// No description provided for @walPlatformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform fee paid (commission)'**
  String get walPlatformFee;

  /// No description provided for @walRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get walRecentActivity;

  /// No description provided for @walNoTxns.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet.'**
  String get walNoTxns;

  /// No description provided for @walTransaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get walTransaction;

  /// No description provided for @walBalPrefix.
  ///
  /// In en, this message translates to:
  /// **'Bal '**
  String get walBalPrefix;

  /// No description provided for @walAvailablePrefix.
  ///
  /// In en, this message translates to:
  /// **'Available '**
  String get walAvailablePrefix;

  /// No description provided for @walAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get walAmount;

  /// No description provided for @walBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get walBankTransfer;

  /// No description provided for @walEnterValid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get walEnterValid;

  /// No description provided for @walExceeds.
  ///
  /// In en, this message translates to:
  /// **'Amount exceeds your balance'**
  String get walExceeds;

  /// No description provided for @walPayoutRequested.
  ///
  /// In en, this message translates to:
  /// **'Payout requested'**
  String get walPayoutRequested;

  /// No description provided for @walCouldNotPayout.
  ///
  /// In en, this message translates to:
  /// **'Could not request payout'**
  String get walCouldNotPayout;

  /// No description provided for @walLoadFail.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your wallet'**
  String get walLoadFail;

  /// No description provided for @ncChooserTitle.
  ///
  /// In en, this message translates to:
  /// **'What is the customer buying on EMI?'**
  String get ncChooserTitle;

  /// No description provided for @ncOptDlcTitle.
  ///
  /// In en, this message translates to:
  /// **'Android · Google DLC'**
  String get ncOptDlcTitle;

  /// No description provided for @ncOptDlcDesc.
  ///
  /// In en, this message translates to:
  /// **'Vivo, Infinix, Tecno, Samsung and other approved models. No reset needed.'**
  String get ncOptDlcDesc;

  /// No description provided for @ncOptMdmTitle.
  ///
  /// In en, this message translates to:
  /// **'Android · MDM (QR setup)'**
  String get ncOptMdmTitle;

  /// No description provided for @ncOptMdmDesc.
  ///
  /// In en, this message translates to:
  /// **'Redmi, Realme, Oppo, OnePlus, Motorola, POCO and others. The phone must be new or factory reset.'**
  String get ncOptMdmDesc;

  /// No description provided for @ncOptIosTitle.
  ///
  /// In en, this message translates to:
  /// **'iPhone (iOS)'**
  String get ncOptIosTitle;

  /// No description provided for @ncOptIosDesc.
  ///
  /// In en, this message translates to:
  /// **'Customer and EMI are saved now. Lock controls work once Apple MDM is connected.'**
  String get ncOptIosDesc;

  /// No description provided for @ncNoKeysChooser.
  ///
  /// In en, this message translates to:
  /// **'You have no enrolment keys left. Request keys before adding a customer.'**
  String get ncNoKeysChooser;

  /// No description provided for @ncNoKeysSave.
  ///
  /// In en, this message translates to:
  /// **'You have no enrolment keys left. Request keys before saving.'**
  String get ncNoKeysSave;

  /// No description provided for @ncKeysLeftOne.
  ///
  /// In en, this message translates to:
  /// **'%n% enrolment key left.'**
  String get ncKeysLeftOne;

  /// No description provided for @ncKeysLeftMany.
  ///
  /// In en, this message translates to:
  /// **'%n% enrolment keys left.'**
  String get ncKeysLeftMany;

  /// No description provided for @ncLabelName.
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get ncLabelName;

  /// No description provided for @ncHintName.
  ///
  /// In en, this message translates to:
  /// **'Enter customer name'**
  String get ncHintName;

  /// No description provided for @ncLabelMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get ncLabelMobile;

  /// No description provided for @ncHintMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter mobile number'**
  String get ncHintMobile;

  /// No description provided for @ncLabelAlt.
  ///
  /// In en, this message translates to:
  /// **'Alternative Number'**
  String get ncLabelAlt;

  /// No description provided for @ncHintAlt.
  ///
  /// In en, this message translates to:
  /// **'Enter alternative number'**
  String get ncHintAlt;

  /// No description provided for @ncLabelLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan By'**
  String get ncLabelLoan;

  /// No description provided for @ncLabelSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial Number'**
  String get ncLabelSerial;

  /// No description provided for @ncNoteSerial.
  ///
  /// In en, this message translates to:
  /// **'On the iPhone: Settings → General → About → Serial Number.'**
  String get ncNoteSerial;

  /// No description provided for @ncHintSerial.
  ///
  /// In en, this message translates to:
  /// **'Enter iPhone serial number'**
  String get ncHintSerial;

  /// No description provided for @ncLabelImei1.
  ///
  /// In en, this message translates to:
  /// **'IMEI 1'**
  String get ncLabelImei1;

  /// No description provided for @ncLabelImei2.
  ///
  /// In en, this message translates to:
  /// **'IMEI 2'**
  String get ncLabelImei2;

  /// No description provided for @ncHintImei1.
  ///
  /// In en, this message translates to:
  /// **'Enter IMEI 1'**
  String get ncHintImei1;

  /// No description provided for @ncHintImei2.
  ///
  /// In en, this message translates to:
  /// **'Enter IMEI 2'**
  String get ncHintImei2;

  /// No description provided for @ncScanImei1.
  ///
  /// In en, this message translates to:
  /// **'Scan IMEI 1'**
  String get ncScanImei1;

  /// No description provided for @ncScanImei2.
  ///
  /// In en, this message translates to:
  /// **'Scan IMEI 2'**
  String get ncScanImei2;

  /// No description provided for @ncCheckingDlc.
  ///
  /// In en, this message translates to:
  /// **'Checking Google DLC’s approved models…'**
  String get ncCheckingDlc;

  /// No description provided for @ncLabelDeviceSetup.
  ///
  /// In en, this message translates to:
  /// **'Device Setup'**
  String get ncLabelDeviceSetup;

  /// No description provided for @ncDevNewNote.
  ///
  /// In en, this message translates to:
  /// **'New / factory-reset phone — 7-tap QR setup next.'**
  String get ncDevNewNote;

  /// No description provided for @ncDevRunningNote.
  ///
  /// In en, this message translates to:
  /// **'Phone already in use — QR or wireless setup.'**
  String get ncDevRunningNote;

  /// No description provided for @ncDevNew.
  ///
  /// In en, this message translates to:
  /// **'New device'**
  String get ncDevNew;

  /// No description provided for @ncDevRunning.
  ///
  /// In en, this message translates to:
  /// **'Running device'**
  String get ncDevRunning;

  /// No description provided for @ncEmiLaterNote.
  ///
  /// In en, this message translates to:
  /// **'Set up the EMI plan after the phone is activated, in Customer Details → EMI Details.'**
  String get ncEmiLaterNote;

  /// No description provided for @ncLabelSign.
  ///
  /// In en, this message translates to:
  /// **'Customer Signature'**
  String get ncLabelSign;

  /// No description provided for @ncLabelPhoto.
  ///
  /// In en, this message translates to:
  /// **'Customer Photo'**
  String get ncLabelPhoto;

  /// No description provided for @ncSave.
  ///
  /// In en, this message translates to:
  /// **'Save Customer'**
  String get ncSave;

  /// No description provided for @ncSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get ncSelect;

  /// No description provided for @ncCapturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Customer Photo'**
  String get ncCapturePhoto;

  /// No description provided for @ncPhotoCaptured.
  ///
  /// In en, this message translates to:
  /// **'Photo captured'**
  String get ncPhotoCaptured;

  /// No description provided for @ncTapRetake.
  ///
  /// In en, this message translates to:
  /// **'Tap to retake'**
  String get ncTapRetake;

  /// No description provided for @ncCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the camera. Allow camera access in Settings.'**
  String get ncCameraDenied;

  /// No description provided for @ncErrName.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer’s name'**
  String get ncErrName;

  /// No description provided for @ncErrMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number'**
  String get ncErrMobile;

  /// No description provided for @ncErrAlt.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit number, or leave it empty'**
  String get ncErrAlt;

  /// No description provided for @ncErrAltDup.
  ///
  /// In en, this message translates to:
  /// **'Use a different number from the mobile number'**
  String get ncErrAltDup;

  /// No description provided for @ncErrSerial.
  ///
  /// In en, this message translates to:
  /// **'Enter the iPhone serial number'**
  String get ncErrSerial;

  /// No description provided for @ncErrImei1.
  ///
  /// In en, this message translates to:
  /// **'IMEI is 15 digits. Scan it or dial *#06#'**
  String get ncErrImei1;

  /// No description provided for @ncErrImei2.
  ///
  /// In en, this message translates to:
  /// **'IMEI 2 is 15 digits, or leave it empty'**
  String get ncErrImei2;

  /// No description provided for @ncErrImei2Dup.
  ///
  /// In en, this message translates to:
  /// **'IMEI 2 must be different from IMEI 1'**
  String get ncErrImei2Dup;

  /// No description provided for @ncErrSign.
  ///
  /// In en, this message translates to:
  /// **'Ask the customer to sign'**
  String get ncErrSign;

  /// No description provided for @ncErrPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take the customer’s photo'**
  String get ncErrPhoto;

  /// No description provided for @ncDlcRejected.
  ///
  /// In en, this message translates to:
  /// **'This phone model can’t be locked with DLC.'**
  String get ncDlcRejected;

  /// No description provided for @ncConfirmSerialTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the serial number before saving'**
  String get ncConfirmSerialTitle;

  /// No description provided for @ncConfirmImeiTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the IMEI before saving'**
  String get ncConfirmImeiTitle;

  /// No description provided for @ncConfirmSerialMsg.
  ///
  /// In en, this message translates to:
  /// **'Serial number:  %serial%\n\nOn the iPhone, open Settings → General → About → Serial Number and match every character.'**
  String get ncConfirmSerialMsg;

  /// No description provided for @ncConfirmImeiMsg.
  ///
  /// In en, this message translates to:
  /// **'IMEI 1:  %i1%\nIMEI 2:  %i2%\n\n%tail%'**
  String get ncConfirmImeiMsg;

  /// No description provided for @ncSingleSim.
  ///
  /// In en, this message translates to:
  /// **'— (single-SIM phone)'**
  String get ncSingleSim;

  /// No description provided for @ncImeiTailMdm.
  ///
  /// In en, this message translates to:
  /// **'Dial *#06# on the phone and match every digit. Next you’ll get a setup QR: the phone must be new or factory reset to scan it.'**
  String get ncImeiTailMdm;

  /// No description provided for @ncImeiTailDlc.
  ///
  /// In en, this message translates to:
  /// **'Dial *#06# on the phone and match every digit. Once the phone connects to the internet, Google DLC locks it to this IMEI and it can’t be changed or deleted.'**
  String get ncImeiTailDlc;

  /// No description provided for @ncSerialOk.
  ///
  /// In en, this message translates to:
  /// **'Serial is correct'**
  String get ncSerialOk;

  /// No description provided for @ncImeiOk.
  ///
  /// In en, this message translates to:
  /// **'IMEI is correct'**
  String get ncImeiOk;

  /// No description provided for @ncAddedMdm.
  ///
  /// In en, this message translates to:
  /// **'%name% added. Now set up the phone with the QR code.'**
  String get ncAddedMdm;

  /// No description provided for @ncAddedIos.
  ///
  /// In en, this message translates to:
  /// **'%name% added. iPhone lock controls will work once Apple MDM is connected.'**
  String get ncAddedIos;

  /// No description provided for @ncAddedAndroid.
  ///
  /// In en, this message translates to:
  /// **'%name% added. Phone enrolled%dlc%.'**
  String get ncAddedAndroid;

  /// No description provided for @ncWithDlc.
  ///
  /// In en, this message translates to:
  /// **' with Google DLC'**
  String get ncWithDlc;

  /// No description provided for @ncZeroTitle.
  ///
  /// In en, this message translates to:
  /// **'No keys available'**
  String get ncZeroTitle;

  /// No description provided for @ncZeroBadge.
  ///
  /// In en, this message translates to:
  /// **'%service%  ·  %balance% keys left'**
  String get ncZeroBadge;

  /// No description provided for @ncRequestKeys.
  ///
  /// In en, this message translates to:
  /// **'Request Keys'**
  String get ncRequestKeys;

  /// No description provided for @ncClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get ncClose;

  /// No description provided for @mdmFsHint.
  ///
  /// In en, this message translates to:
  /// **'Hold the other phone’s scanner over this code.\nRotate your phone sideways for a bigger code.'**
  String get mdmFsHint;

  /// No description provided for @mdmFsClose.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to close'**
  String get mdmFsClose;

  /// No description provided for @mdmPhoneReady.
  ///
  /// In en, this message translates to:
  /// **'%name%’s phone is set up. Controls are ready.'**
  String get mdmPhoneReady;

  /// No description provided for @mdmNotReady.
  ///
  /// In en, this message translates to:
  /// **'The phone isn’t set up yet. Finish the steps, keep it on Wi-Fi, then check again.'**
  String get mdmNotReady;

  /// No description provided for @mdmTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone Setup QR'**
  String get mdmTitle;

  /// No description provided for @mdmCustomerNotFound.
  ///
  /// In en, this message translates to:
  /// **'Customer not found'**
  String get mdmCustomerNotFound;

  /// No description provided for @mdmImeiLine.
  ///
  /// In en, this message translates to:
  /// **'IMEI %imei%'**
  String get mdmImeiLine;

  /// No description provided for @mdmHdrNew.
  ///
  /// In en, this message translates to:
  /// **'STEP 1 · SCAN TO SET UP THE PHONE'**
  String get mdmHdrNew;

  /// No description provided for @mdmHdrWifi.
  ///
  /// In en, this message translates to:
  /// **'WIFI ACTIVATION · SCAN IN DEVELOPER OPTIONS'**
  String get mdmHdrWifi;

  /// No description provided for @mdmHdrOld.
  ///
  /// In en, this message translates to:
  /// **'OLD METHOD · SCAN TO INSTALL'**
  String get mdmHdrOld;

  /// No description provided for @mdmNoQrNew.
  ///
  /// In en, this message translates to:
  /// **'No setup QR from the server yet. Pull down on Customer details to refresh, or contact support.'**
  String get mdmNoQrNew;

  /// No description provided for @mdmNoQrRunning.
  ///
  /// In en, this message translates to:
  /// **'No running-device QR from the server yet. Pull down on Customer details to refresh, or contact support.'**
  String get mdmNoQrRunning;

  /// No description provided for @mdmTapEnlarge.
  ///
  /// In en, this message translates to:
  /// **'Tap the QR to enlarge — rotate your phone sideways for easy scanning.'**
  String get mdmTapEnlarge;

  /// No description provided for @mdmSubNew.
  ///
  /// In en, this message translates to:
  /// **'New phone — 7-tap setup'**
  String get mdmSubNew;

  /// No description provided for @mdmSubWifi.
  ///
  /// In en, this message translates to:
  /// **'WiFi Activation — developer options'**
  String get mdmSubWifi;

  /// No description provided for @mdmSubOld.
  ///
  /// In en, this message translates to:
  /// **'Old Method — scan & install'**
  String get mdmSubOld;

  /// No description provided for @mdmNoteNew.
  ///
  /// In en, this message translates to:
  /// **'Don’t sign in with a Google account before scanning: the 7-tap scanner only appears on a fresh Welcome screen.'**
  String get mdmNoteNew;

  /// No description provided for @mdmNoteWifi.
  ///
  /// In en, this message translates to:
  /// **'WiFi Activation uses the phone’s Developer Options QR activation. Keep the phone on Wi-Fi, then tap Check setup.'**
  String get mdmNoteWifi;

  /// No description provided for @mdmNoteOld.
  ///
  /// In en, this message translates to:
  /// **'Running device: scan the QR to download the Prime Locker DPC, install and open it, then allow Device Administrator permission and tap Check setup.'**
  String get mdmNoteOld;

  /// No description provided for @mdmStep2Hdr.
  ///
  /// In en, this message translates to:
  /// **'STEP 2 · CUSTOMER APP QR'**
  String get mdmStep2Hdr;

  /// No description provided for @mdmStep2Body.
  ///
  /// In en, this message translates to:
  /// **'After the phone is set up, give the customer the app download QR. No Customer ID is needed — the app detects the device by its IMEI.'**
  String get mdmStep2Body;

  /// No description provided for @mdmShowAppQr.
  ///
  /// In en, this message translates to:
  /// **'Show customer app QR'**
  String get mdmShowAppQr;

  /// No description provided for @mdmCheckSetup.
  ///
  /// In en, this message translates to:
  /// **'Check setup'**
  String get mdmCheckSetup;

  /// No description provided for @mdmSetupLater.
  ///
  /// In en, this message translates to:
  /// **'Set up later'**
  String get mdmSetupLater;

  /// No description provided for @mdmLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'QR link copied'**
  String get mdmLinkCopied;

  /// No description provided for @mdmCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy QR link'**
  String get mdmCopyLink;

  /// No description provided for @mdmOldMethod.
  ///
  /// In en, this message translates to:
  /// **'OLD METHOD'**
  String get mdmOldMethod;

  /// No description provided for @mdmWifiActivation.
  ///
  /// In en, this message translates to:
  /// **'WIFI ACTIVATION'**
  String get mdmWifiActivation;

  /// No description provided for @mdmNew1.
  ///
  /// In en, this message translates to:
  /// **'Use a new phone, or factory reset it (Settings → Reset). Back up the customer’s data first.'**
  String get mdmNew1;

  /// No description provided for @mdmNew2.
  ///
  /// In en, this message translates to:
  /// **'Switch it on. On the first Welcome screen, tap the same blank spot 7 times quickly.'**
  String get mdmNew2;

  /// No description provided for @mdmNew3.
  ///
  /// In en, this message translates to:
  /// **'A QR scanner opens. Connect to Wi-Fi if it asks.'**
  String get mdmNew3;

  /// No description provided for @mdmNew4.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR above. The phone installs the app and finishes setup by itself.'**
  String get mdmNew4;

  /// No description provided for @mdmNew5.
  ///
  /// In en, this message translates to:
  /// **'Keep the phone on Wi-Fi until setup ends, then tap Check setup.'**
  String get mdmNew5;

  /// No description provided for @mdmOld1.
  ///
  /// In en, this message translates to:
  /// **'On the phone, open the camera or any QR scanner and scan the QR above.'**
  String get mdmOld1;

  /// No description provided for @mdmOld2.
  ///
  /// In en, this message translates to:
  /// **'Download the Prime Locker DPC (running-dpc.apk), tap Install, and allow installs from this source if asked.'**
  String get mdmOld2;

  /// No description provided for @mdmOld3.
  ///
  /// In en, this message translates to:
  /// **'Grant Device Administrator permission when the phone asks for it.'**
  String get mdmOld3;

  /// No description provided for @mdmOld4.
  ///
  /// In en, this message translates to:
  /// **'Keep the phone on Wi-Fi/data, then tap Check setup.'**
  String get mdmOld4;

  /// No description provided for @mdmWifi1.
  ///
  /// In en, this message translates to:
  /// **'On the phone, enable Developer Options (Settings → About phone → tap Build number 7 times).'**
  String get mdmWifi1;

  /// No description provided for @mdmWifi2.
  ///
  /// In en, this message translates to:
  /// **'Open Developer Options and start the QR / wireless activation option.'**
  String get mdmWifi2;

  /// No description provided for @mdmWifi3.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR above to activate the lock over Wi-Fi.'**
  String get mdmWifi3;

  /// No description provided for @mdmWifi4.
  ///
  /// In en, this message translates to:
  /// **'Keep the phone on Wi-Fi, then tap Check setup.'**
  String get mdmWifi4;

  /// No description provided for @devNounPhone.
  ///
  /// In en, this message translates to:
  /// **'phone'**
  String get devNounPhone;

  /// No description provided for @devNounTv.
  ///
  /// In en, this message translates to:
  /// **'TV'**
  String get devNounTv;

  /// No description provided for @dvEnrol.
  ///
  /// In en, this message translates to:
  /// **'Enrol'**
  String get dvEnrol;

  /// No description provided for @dvTapFilter.
  ///
  /// In en, this message translates to:
  /// **'Tap a platform to filter'**
  String get dvTapFilter;

  /// No description provided for @dvShowingOnly.
  ///
  /// In en, this message translates to:
  /// **'Showing %platform% only · tap again for all'**
  String get dvShowingOnly;

  /// No description provided for @dvTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get dvTotal;

  /// No description provided for @dvSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search model, customer or IMEI'**
  String get dvSearchHint;

  /// No description provided for @dvFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All %n%'**
  String get dvFilterAll;

  /// No description provided for @dvFilterLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked %n%'**
  String get dvFilterLocked;

  /// No description provided for @dvFilterOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline %n%'**
  String get dvFilterOffline;

  /// No description provided for @dvFilterAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts %n%'**
  String get dvFilterAlerts;

  /// No description provided for @dvEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No devices here'**
  String get dvEmptyTitle;

  /// No description provided for @dvEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Try another filter, or search by IMEI.'**
  String get dvEmptySub;

  /// No description provided for @dvImeiLine.
  ///
  /// In en, this message translates to:
  /// **'IMEI  %imei%'**
  String get dvImeiLine;

  /// No description provided for @ddLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock %name%’s %noun%?'**
  String get ddLockTitle;

  /// No description provided for @ddUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock %name%’s %noun%?'**
  String get ddUnlockTitle;

  /// No description provided for @ddLockMsg.
  ///
  /// In en, this message translates to:
  /// **'The %model% will show the payment screen and allow only emergency calls until the payment is recorded.'**
  String get ddLockMsg;

  /// No description provided for @ddUnlockOverdue.
  ///
  /// In en, this message translates to:
  /// **'%amount% is still overdue. Without a payment, the %noun% locks again after the grace period. To unlock after payment, use Collect instead.'**
  String get ddUnlockOverdue;

  /// No description provided for @ddUnlockNormal.
  ///
  /// In en, this message translates to:
  /// **'The payment screen is removed and the %noun% works normally.'**
  String get ddUnlockNormal;

  /// No description provided for @ddLockBtn.
  ///
  /// In en, this message translates to:
  /// **'Lock %noun%'**
  String get ddLockBtn;

  /// No description provided for @ddUnlockBtn.
  ///
  /// In en, this message translates to:
  /// **'Unlock %noun%'**
  String get ddUnlockBtn;

  /// No description provided for @ddModelLocked.
  ///
  /// In en, this message translates to:
  /// **'%model% locked'**
  String get ddModelLocked;

  /// No description provided for @ddModelUnlocked.
  ///
  /// In en, this message translates to:
  /// **'%model% unlocked'**
  String get ddModelUnlocked;

  /// No description provided for @ddAppsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Apps updated on the %noun%'**
  String get ddAppsUpdated;

  /// No description provided for @ddMsgTitle.
  ///
  /// In en, this message translates to:
  /// **'Message on screen'**
  String get ddMsgTitle;

  /// No description provided for @ddMsgSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shown on %name%’s %noun% until they tap OK.'**
  String get ddMsgSubtitle;

  /// No description provided for @ddMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get ddMessage;

  /// No description provided for @ddMsgHint.
  ///
  /// In en, this message translates to:
  /// **'Your EMI is due on 12 Oct. Please visit the store or pay online.'**
  String get ddMsgHint;

  /// No description provided for @ddSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get ddSend;

  /// No description provided for @ddMsgSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent to the %noun%'**
  String get ddMsgSent;

  /// No description provided for @ddCopyId.
  ///
  /// In en, this message translates to:
  /// **'Copy %id%'**
  String get ddCopyId;

  /// No description provided for @ddIdCopied.
  ///
  /// In en, this message translates to:
  /// **'%id% copied'**
  String get ddIdCopied;

  /// No description provided for @ddOpenCustomer.
  ///
  /// In en, this message translates to:
  /// **'Open customer'**
  String get ddOpenCustomer;

  /// No description provided for @ddReportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get ddReportProblem;

  /// No description provided for @ddMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get ddMoreOptions;

  /// No description provided for @ddReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get ddReleased;

  /// No description provided for @ddLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get ddLocked;

  /// No description provided for @ddUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get ddUnlocked;

  /// No description provided for @ddOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get ddOnline;

  /// No description provided for @ddOfflineSeen.
  ///
  /// In en, this message translates to:
  /// **'Offline · %time%'**
  String get ddOfflineSeen;

  /// No description provided for @ddOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'%amount% overdue'**
  String get ddOverdueTitle;

  /// No description provided for @ddDueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Due %date% · %paid% of %total% paid'**
  String get ddDueSubtitle;

  /// No description provided for @ddNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Next %amount% on %date%'**
  String get ddNextTitle;

  /// No description provided for @ddPaidCount.
  ///
  /// In en, this message translates to:
  /// **'%paid% of %total% paid'**
  String get ddPaidCount;

  /// No description provided for @ddFullyPaid.
  ///
  /// In en, this message translates to:
  /// **'EMI fully paid. Controls have been removed from this device.'**
  String get ddFullyPaid;

  /// No description provided for @ddAlertCall.
  ///
  /// In en, this message translates to:
  /// **'Call %name% to confirm they still have the %noun%.'**
  String get ddAlertCall;

  /// No description provided for @ddControls.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get ddControls;

  /// No description provided for @ddAppsLock.
  ///
  /// In en, this message translates to:
  /// **'Apps lock'**
  String get ddAppsLock;

  /// No description provided for @ddMobileLock.
  ///
  /// In en, this message translates to:
  /// **'Mobile lock'**
  String get ddMobileLock;

  /// No description provided for @ddLocksApps.
  ///
  /// In en, this message translates to:
  /// **'Locks %apps%'**
  String get ddLocksApps;

  /// No description provided for @ddChosenApps.
  ///
  /// In en, this message translates to:
  /// **'chosen apps'**
  String get ddChosenApps;

  /// No description provided for @ddLocksWhole.
  ///
  /// In en, this message translates to:
  /// **'Locks the whole %noun%'**
  String get ddLocksWhole;

  /// No description provided for @ddScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Screen lock'**
  String get ddScreenLock;

  /// No description provided for @ddBlockCamera.
  ///
  /// In en, this message translates to:
  /// **'Block camera'**
  String get ddBlockCamera;

  /// No description provided for @ddCameraBlocked.
  ///
  /// In en, this message translates to:
  /// **'Camera blocked'**
  String get ddCameraBlocked;

  /// No description provided for @ddCameraAllowed.
  ///
  /// In en, this message translates to:
  /// **'Camera allowed'**
  String get ddCameraAllowed;

  /// No description provided for @ddAppLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get ddAppLock;

  /// No description provided for @ddNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get ddNone;

  /// No description provided for @ddAppsCountOne.
  ///
  /// In en, this message translates to:
  /// **'%n% app'**
  String get ddAppsCountOne;

  /// No description provided for @ddAppsCountMany.
  ///
  /// In en, this message translates to:
  /// **'%n% apps'**
  String get ddAppsCountMany;

  /// No description provided for @ddUninstallProtection.
  ///
  /// In en, this message translates to:
  /// **'Uninstall protection'**
  String get ddUninstallProtection;

  /// No description provided for @ddProtectOn.
  ///
  /// In en, this message translates to:
  /// **'Uninstall protection on'**
  String get ddProtectOn;

  /// No description provided for @ddProtectOff.
  ///
  /// In en, this message translates to:
  /// **'Uninstall protection off'**
  String get ddProtectOff;

  /// No description provided for @ddOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'The device is offline. Changes are sent as soon as it reconnects.'**
  String get ddOfflineNote;

  /// No description provided for @ddLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get ddLocation;

  /// No description provided for @ddReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get ddReminder;

  /// No description provided for @ddUnlockCode.
  ///
  /// In en, this message translates to:
  /// **'Unlock code'**
  String get ddUnlockCode;

  /// No description provided for @ddCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get ddCollect;

  /// No description provided for @dtLocUpdated.
  ///
  /// In en, this message translates to:
  /// **'Location updated'**
  String get dtLocUpdated;

  /// No description provided for @dtLocTitle.
  ///
  /// In en, this message translates to:
  /// **'Live location'**
  String get dtLocTitle;

  /// No description provided for @dtRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get dtRefresh;

  /// No description provided for @dtLocAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Updated %time% · accurate to 18 m'**
  String get dtLocAccuracy;

  /// No description provided for @dtHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get dtHistory;

  /// No description provided for @dtLocHistoryToast.
  ///
  /// In en, this message translates to:
  /// **'Location history opens here once the API is connected'**
  String get dtLocHistoryToast;

  /// No description provided for @dtDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get dtDirections;

  /// No description provided for @dtUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline unlock code'**
  String get dtUnlockTitle;

  /// No description provided for @dtCreateCode.
  ///
  /// In en, this message translates to:
  /// **'Create code'**
  String get dtCreateCode;

  /// No description provided for @dtCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get dtCopy;

  /// No description provided for @dtCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get dtCodeCopied;

  /// No description provided for @dtSendWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get dtSendWhatsApp;

  /// No description provided for @dtUnlockIntro.
  ///
  /// In en, this message translates to:
  /// **'Use this when %name%’s %model% has no SIM or internet. %name% types the code on the lock screen.'**
  String get dtUnlockIntro;

  /// No description provided for @dtUnlockFor.
  ///
  /// In en, this message translates to:
  /// **'Unlock for'**
  String get dtUnlockFor;

  /// No description provided for @dtUntilNextDue.
  ///
  /// In en, this message translates to:
  /// **'Until next due date'**
  String get dtUntilNextDue;

  /// No description provided for @dtStaysUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Stays unlocked'**
  String get dtStaysUnlocked;

  /// No description provided for @dtLocksAgain.
  ///
  /// In en, this message translates to:
  /// **'Locks again on %date% if unpaid'**
  String get dtLocksAgain;

  /// No description provided for @dtTwentyFourH.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get dtTwentyFourH;

  /// No description provided for @dtTimeToArrange.
  ///
  /// In en, this message translates to:
  /// **'Time to arrange payment'**
  String get dtTimeToArrange;

  /// No description provided for @dtOneTimeCode.
  ///
  /// In en, this message translates to:
  /// **'ONE-TIME CODE'**
  String get dtOneTimeCode;

  /// No description provided for @dtWorksOnce.
  ///
  /// In en, this message translates to:
  /// **'Works once · expires %when%'**
  String get dtWorksOnce;

  /// No description provided for @dtExpiresNextDue.
  ///
  /// In en, this message translates to:
  /// **'on the next due date'**
  String get dtExpiresNextDue;

  /// No description provided for @dtExpires24h.
  ///
  /// In en, this message translates to:
  /// **'in 24 hours'**
  String get dtExpires24h;

  /// No description provided for @dtCreateDifferent.
  ///
  /// In en, this message translates to:
  /// **'Create a different code'**
  String get dtCreateDifferent;

  /// No description provided for @dtReminderSent.
  ///
  /// In en, this message translates to:
  /// **'Reminder sent on WhatsApp to %phone%'**
  String get dtReminderSent;

  /// No description provided for @dtReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Send reminder'**
  String get dtReminderTitle;

  /// No description provided for @dtSentSoFar.
  ///
  /// In en, this message translates to:
  /// **'%phone% · %n% sent so far'**
  String get dtSentSoFar;

  /// No description provided for @dtMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get dtMessage;

  /// No description provided for @dtTplReminder.
  ///
  /// In en, this message translates to:
  /// **'Payment reminder'**
  String get dtTplReminder;

  /// No description provided for @dtTplReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Friendly note before or on the due date'**
  String get dtTplReminderSub;

  /// No description provided for @dtTplOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue — pay to unlock'**
  String get dtTplOverdue;

  /// No description provided for @dtTplOverdueSub1.
  ///
  /// In en, this message translates to:
  /// **'For customers who missed the due date'**
  String get dtTplOverdueSub1;

  /// No description provided for @dtTplOverdueSub2.
  ///
  /// In en, this message translates to:
  /// **'Only for overdue customers'**
  String get dtTplOverdueSub2;

  /// No description provided for @dtAudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Play audio reminder on phone'**
  String get dtAudioTitle;

  /// No description provided for @dtAudioSub.
  ///
  /// In en, this message translates to:
  /// **'Plays once at full volume'**
  String get dtAudioSub;

  /// No description provided for @dtLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get dtLanguage;

  /// No description provided for @dtPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview (%lang%)'**
  String get dtPreview;

  /// No description provided for @dtTemplateNote.
  ///
  /// In en, this message translates to:
  /// **'Sent in the selected language using the approved WhatsApp template.'**
  String get dtTemplateNote;

  /// No description provided for @emiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dues and collections'**
  String get emiSubtitle;

  /// No description provided for @emiCollections.
  ///
  /// In en, this message translates to:
  /// **'EMI Collections'**
  String get emiCollections;

  /// No description provided for @emiTapBox.
  ///
  /// In en, this message translates to:
  /// **'Tap a box to see those customers'**
  String get emiTapBox;

  /// No description provided for @emiOverdueN.
  ///
  /// In en, this message translates to:
  /// **'Overdue · %n%'**
  String get emiOverdueN;

  /// No description provided for @emiThisWeekN.
  ///
  /// In en, this message translates to:
  /// **'This week · %n%'**
  String get emiThisWeekN;

  /// No description provided for @emiLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get emiLater;

  /// No description provided for @emiNothingOverdue.
  ///
  /// In en, this message translates to:
  /// **'Nothing overdue'**
  String get emiNothingOverdue;

  /// No description provided for @emiNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due'**
  String get emiNothingDue;

  /// No description provided for @emiPaidUp.
  ///
  /// In en, this message translates to:
  /// **'Every customer is paid up.'**
  String get emiPaidUp;

  /// No description provided for @emiNoInstall.
  ///
  /// In en, this message translates to:
  /// **'No installments fall in this period.'**
  String get emiNoInstall;

  /// No description provided for @emiDaysLateOne.
  ///
  /// In en, this message translates to:
  /// **'%n% day late'**
  String get emiDaysLateOne;

  /// No description provided for @emiDaysLateMany.
  ///
  /// In en, this message translates to:
  /// **'%n% days late'**
  String get emiDaysLateMany;

  /// No description provided for @emiLockedSuffix.
  ///
  /// In en, this message translates to:
  /// **' · locked'**
  String get emiLockedSuffix;

  /// No description provided for @emiDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get emiDueToday;

  /// No description provided for @emiDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get emiDueTomorrow;

  /// No description provided for @emiDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due %date%'**
  String get emiDueOn;

  /// No description provided for @payErrAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount received'**
  String get payErrAmount;

  /// No description provided for @payErrUtr.
  ///
  /// In en, this message translates to:
  /// **'UPI reference (UTR) is 12 digits'**
  String get payErrUtr;

  /// No description provided for @payErrCard.
  ///
  /// In en, this message translates to:
  /// **'Enter the card slip or transaction number'**
  String get payErrCard;

  /// No description provided for @payInstallOne.
  ///
  /// In en, this message translates to:
  /// **'Installment %n% of %total%'**
  String get payInstallOne;

  /// No description provided for @payInstallRange.
  ///
  /// In en, this message translates to:
  /// **'Installments %a%–%b% of %total%'**
  String get payInstallRange;

  /// No description provided for @payHintFee.
  ///
  /// In en, this message translates to:
  /// **'%emi% EMI + %fee% late fee'**
  String get payHintFee;

  /// No description provided for @payHintEmi.
  ///
  /// In en, this message translates to:
  /// **'%emi% EMI'**
  String get payHintEmi;

  /// No description provided for @payTitle.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get payTitle;

  /// No description provided for @paySave.
  ///
  /// In en, this message translates to:
  /// **'Save %amount%'**
  String get paySave;

  /// No description provided for @payUnlockSuffix.
  ///
  /// In en, this message translates to:
  /// **' & unlock'**
  String get payUnlockSuffix;

  /// No description provided for @payNounLocked.
  ///
  /// In en, this message translates to:
  /// **' · %noun% locked'**
  String get payNounLocked;

  /// No description provided for @payHelper.
  ///
  /// In en, this message translates to:
  /// **'%hint% · must cover whole installments'**
  String get payHelper;

  /// No description provided for @payPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get payPaidBy;

  /// No description provided for @payCardSlip.
  ///
  /// In en, this message translates to:
  /// **'Card slip number'**
  String get payCardSlip;

  /// No description provided for @payUpiRef.
  ///
  /// In en, this message translates to:
  /// **'UPI reference'**
  String get payUpiRef;

  /// No description provided for @payNotForCash.
  ///
  /// In en, this message translates to:
  /// **'(not needed for cash)'**
  String get payNotForCash;

  /// No description provided for @payUtrHint.
  ///
  /// In en, this message translates to:
  /// **'12-digit UTR'**
  String get payUtrHint;

  /// No description provided for @payUnlockNoun.
  ///
  /// In en, this message translates to:
  /// **'Unlock the %noun%'**
  String get payUnlockNoun;

  /// No description provided for @payUnlockWhenClear.
  ///
  /// In en, this message translates to:
  /// **'Only when nothing else is overdue'**
  String get payUnlockWhenClear;

  /// No description provided for @payUnlockAfter.
  ///
  /// In en, this message translates to:
  /// **'Right after saving'**
  String get payUnlockAfter;

  /// No description provided for @payUnlockToggle.
  ///
  /// In en, this message translates to:
  /// **'Unlock after saving'**
  String get payUnlockToggle;

  /// No description provided for @paySendReceipt.
  ///
  /// In en, this message translates to:
  /// **'Send receipt on WhatsApp'**
  String get paySendReceipt;

  /// No description provided for @rcTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment saved'**
  String get rcTitle;

  /// No description provided for @rcModelUnlocked.
  ///
  /// In en, this message translates to:
  /// **'%model% unlocked'**
  String get rcModelUnlocked;

  /// No description provided for @rcStillLocked.
  ///
  /// In en, this message translates to:
  /// **'Still locked — other EMIs overdue'**
  String get rcStillLocked;

  /// No description provided for @rcReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get rcReceipt;

  /// No description provided for @rcCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get rcCustomer;

  /// No description provided for @rcFor.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get rcFor;

  /// No description provided for @rcReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get rcReference;

  /// No description provided for @rcNextDueVal.
  ///
  /// In en, this message translates to:
  /// **'%amount% on %date%'**
  String get rcNextDueVal;

  /// No description provided for @rcSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get rcSending;

  /// No description provided for @rcResend.
  ///
  /// In en, this message translates to:
  /// **'Resend receipt'**
  String get rcResend;

  /// No description provided for @rcReceiptSent.
  ///
  /// In en, this message translates to:
  /// **'Receipt sent on WhatsApp to %phone%'**
  String get rcReceiptSent;

  /// No description provided for @schTitle.
  ///
  /// In en, this message translates to:
  /// **'EMI schedule'**
  String get schTitle;

  /// No description provided for @schLeft.
  ///
  /// In en, this message translates to:
  /// **'%amount% left'**
  String get schLeft;

  /// No description provided for @schPaidMonthly.
  ///
  /// In en, this message translates to:
  /// **'%paid% of %total% paid · %amount% a month'**
  String get schPaidMonthly;

  /// No description provided for @schPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid %date%'**
  String get schPaidOn;

  /// No description provided for @schLateFee.
  ///
  /// In en, this message translates to:
  /// **'+ %amount% late fee'**
  String get schLateFee;

  /// No description provided for @schLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get schLate;

  /// No description provided for @schUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get schUpcoming;

  /// No description provided for @notifMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notifMarkAllRead;

  /// No description provided for @notifEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notifEmpty;

  /// No description provided for @notifEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Payments, locks and alerts show up here.'**
  String get notifEmptySub;

  /// No description provided for @notifToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notifToday;

  /// No description provided for @notifEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notifEarlier;

  /// No description provided for @repCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get repCollections;

  /// No description provided for @repCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get repCollected;

  /// No description provided for @repOfDue.
  ///
  /// In en, this message translates to:
  /// **'of %amount% due · %pct%%'**
  String get repOfDue;

  /// No description provided for @repCustomersOne.
  ///
  /// In en, this message translates to:
  /// **'%n% customer'**
  String get repCustomersOne;

  /// No description provided for @repCustomersMany.
  ///
  /// In en, this message translates to:
  /// **'%n% customers'**
  String get repCustomersMany;

  /// No description provided for @repPaymentsRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payments recorded'**
  String get repPaymentsRecorded;

  /// No description provided for @repEmiReceived.
  ///
  /// In en, this message translates to:
  /// **'EMI received'**
  String get repEmiReceived;

  /// No description provided for @repDownPayments.
  ///
  /// In en, this message translates to:
  /// **'Down payments'**
  String get repDownPayments;

  /// No description provided for @repLateFees.
  ///
  /// In en, this message translates to:
  /// **'Late fees'**
  String get repLateFees;

  /// No description provided for @repOnline.
  ///
  /// In en, this message translates to:
  /// **'%n% online'**
  String get repOnline;

  /// No description provided for @repWithAlerts.
  ///
  /// In en, this message translates to:
  /// **'%n% with alerts'**
  String get repWithAlerts;

  /// No description provided for @repEnrolKeys.
  ///
  /// In en, this message translates to:
  /// **'Enrolments and keys'**
  String get repEnrolKeys;

  /// No description provided for @repNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'New customers this month'**
  String get repNewCustomers;

  /// No description provided for @repKeysUsed.
  ///
  /// In en, this message translates to:
  /// **'Keys used this month'**
  String get repKeysUsed;

  /// No description provided for @legalLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: %date%'**
  String get legalLastUpdated;

  /// No description provided for @ivTitle.
  ///
  /// In en, this message translates to:
  /// **'Installation Video'**
  String get ivTitle;

  /// No description provided for @ivSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watch how to set up a phone for each case.'**
  String get ivSubtitle;

  /// No description provided for @ivNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Device Enrollment'**
  String get ivNewTitle;

  /// No description provided for @ivNewSub.
  ///
  /// In en, this message translates to:
  /// **'Factory-reset phone · 6-tap setup'**
  String get ivNewSub;

  /// No description provided for @ivRunningTitle.
  ///
  /// In en, this message translates to:
  /// **'Running Device Enrollment'**
  String get ivRunningTitle;

  /// No description provided for @ivRunningSub.
  ///
  /// In en, this message translates to:
  /// **'Phone already in use'**
  String get ivRunningSub;

  /// No description provided for @ivWifiTitle.
  ///
  /// In en, this message translates to:
  /// **'WiFi Activation Enrollment'**
  String get ivWifiTitle;

  /// No description provided for @ivWifiSub.
  ///
  /// In en, this message translates to:
  /// **'Activate over WiFi'**
  String get ivWifiSub;

  /// No description provided for @ivNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Video not added yet'**
  String get ivNotAdded;

  /// No description provided for @cdDeleteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Delete customer'**
  String get cdDeleteCustomer;

  /// No description provided for @cdDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete %name%?'**
  String get cdDeleteTitle;

  /// No description provided for @cdDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes %name% and refunds 1 key to your account. Only inactive customers (phone not yet activated) can be deleted. This can’t be undone.'**
  String get cdDeleteMsg;

  /// No description provided for @cdDeleteDone.
  ///
  /// In en, this message translates to:
  /// **'%name% deleted — 1 key refunded'**
  String get cdDeleteDone;

  /// No description provided for @ncImeiTailIos.
  ///
  /// In en, this message translates to:
  /// **'Dial *#06# on the iPhone and match every digit. Apple MDM locks to this IMEI, so it must be exact.'**
  String get ncImeiTailIos;

  /// No description provided for @ncSerialOptional.
  ///
  /// In en, this message translates to:
  /// **'Serial Number (optional)'**
  String get ncSerialOptional;

  /// No description provided for @ncLabelExtra.
  ///
  /// In en, this message translates to:
  /// **'Additional Number'**
  String get ncLabelExtra;

  /// No description provided for @ncHintExtra.
  ///
  /// In en, this message translates to:
  /// **'Enter another number'**
  String get ncHintExtra;

  /// No description provided for @ncAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add another number'**
  String get ncAddContact;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'en',
        'gu',
        'hi',
        'kn',
        'mr',
        'ta',
        'te',
        'ur'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'mr':
      return AppLocalizationsMr();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
