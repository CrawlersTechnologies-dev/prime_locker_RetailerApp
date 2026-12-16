import 'package:flutter/material.dart';

import '../data/models.dart';
import '../screens/account/bank_details_screen.dart';
import '../screens/account/key_wallet_screen.dart';
import '../screens/account/language_screen.dart';
import '../screens/account/more_screens.dart';
import '../screens/account/support_screens.dart';
import '../screens/account/wallet_screen.dart';
import '../screens/auth/login_screens.dart';
import '../screens/auth/mpin_screens.dart';
import '../screens/auth/forgot_screens.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/customers/customer_detail_screen.dart';
import '../screens/customers/customer_details_screen.dart';
import '../screens/customers/new_customer_screen.dart';
import '../screens/customers/emi_schedule_screen.dart';
import '../screens/customers/mdm_setup_screen.dart';
import '../screens/account/legal_screen.dart';
import '../screens/devices/device_detail_screen.dart';
import '../screens/devices/device_tools_screens.dart';
import '../screens/devices/devices_screen.dart';
import '../widgets/eco.dart';
import '../screens/emi/emi_screen.dart';
import '../screens/emi/payment_screens.dart';
import '../screens/enrol/add_customer_screen.dart';
import '../screens/enrol/emi_plan_screen.dart';
import '../screens/enrol/enrol_screens.dart';
import '../screens/enrol/enrol_start_screen.dart';
import '../screens/enrol/register_device_screen.dart';
import '../screens/home/installation_video_screen.dart';
import '../screens/home/notifications_screen.dart';
import '../screens/home/reports_screen.dart';
import '../screens/shell.dart';

/// Route names. Screen code from the design in brackets.
class Routes {
  static const splash = '/'; //                       R-06
  static const login = '/login'; //                   R-01
  static const loginMobile = '/login/mobile'; //      R-28
  static const loginOtp = '/login/otp'; //            R-07  arg: mobile (String)
  static const loginUsername = '/login/username'; //  R-29
  static const loginMpin = '/login/mpin'; //          MPIN quick login  arg: mobile (String)
  static const mpinSetup = '/mpin/setup'; //          Create MPIN  arg: firstTime (bool, optional)
  static const forgotPassword = '/forgot-password'; // Forgot password (OTP)  arg: mobile (String?, optional)
  static const forgotMpin = '/forgot-mpin'; //        Forgot MPIN (OTP)  arg: mobile (String?, optional)
  static const home = '/home'; //                     Shell: R-02 Home, R-11 Customers, R-13 Devices, R-22 Support, R-24 Account
  static const notifications = '/notifications'; //  R-21
  static const emi = '/emi'; //                       R-16 (was a tab; now opened from Home / menu)
  static const reports = '/reports'; //               (no design) retailer reports
  static const wallet = '/wallet'; //                 Account → Wallet & commission earnings

  static const enrolStart = '/enrol/start'; //        Choose device  arg: EnrolMode? (preselect)
  static const enrolCustomer = '/enrol/customer'; //  R-03  arg: EnrolDraft
  static const enrolDevice = '/enrol/device'; //      R-04  arg: EnrolDraft
  static const enrolEmi = '/enrol/emi'; //            R-08  arg: EnrolDraft
  static const enrolQr = '/enrol/qr'; //              R-09  arg: EnrolDraft (shows QR or scans, by mode)
  static const enrolDone = '/enrol/done'; //          R-10  arg: customer id

  static const customer = '/customer'; //             Customer details (client design)  arg: customer id
  static const addCustomer = '/customer/add'; //      Add Customer (client design)  arg: 'DLC' | 'DPC' | 'IOS' (optional)
  static const legal = '/legal'; //                  Account → Retailer agreement / Terms  arg: 'agreement' | 'terms'
  static const bankDetails = '/bank-details'; //      Account → Bank Details & UPI Mandate
  static const mdmSetup = '/customer/mdm-setup'; //  Partner MDM 6-tap setup QR  arg: customer id
  static const customerClassic = '/customer/classic'; // R-12 (older layout)  arg: customer id
  static const schedule = '/customer/schedule'; //    R-17  arg: customer id
  static const devices = '/devices'; //               R-13
  static const device = '/device'; //                 R-05  arg: customer id
  static const location = '/device/location'; //     R-14  arg: customer id
  static const unlockCode = '/device/unlock-code'; // R-15  arg: customer id
  static const reminder = '/reminder'; //             R-20  arg: customer id
  static const payment = '/payment'; //               R-18  arg: customer id
  static const receipt = '/receipt'; //               R-19  arg: payment id

  static const support = '/support'; //               R-22
  static const newRequest = '/support/new'; //        R-23
  static const settings = '/settings'; //             R-25
  static const language = '/settings/language'; //    App language picker (#10)
  static const keys = '/keys'; //                     R-26
  static const requestKeys = '/keys/request'; //      R-27
  static const installVideos = '/install-videos'; //  Installation Video (replaces Assign License)
  static const storeDetails = '/store'; //            (no design)
}

Route<dynamic> onGenerateRoute(RouteSettings s) {
  final arg = s.arguments;
  Widget page;
  switch (s.name) {
    case Routes.splash:
      page = const SplashScreen();
    case Routes.login:
      page = const UsernameLoginScreen();
    case Routes.loginMobile:
      page = const MobileNumberScreen();
    case Routes.loginOtp:
      page = VerifyOtpScreen(mobile: arg as String);
    case Routes.loginUsername:
      page = const UsernameLoginScreen();
    case Routes.loginMpin:
      page = MpinLoginScreen(mobile: arg as String);
    case Routes.mpinSetup:
      page = MpinSetupScreen(firstTime: arg is bool ? arg : false);
    case Routes.forgotPassword:
      page = ForgotPasswordScreen(mobile: arg is String ? arg : null);
    case Routes.forgotMpin:
      page = ForgotMpinScreen(mobile: arg is String ? arg : null);
    case Routes.home:
      page = const Shell();
    case Routes.notifications:
      page = const NotificationsScreen();
    case Routes.emi:
      page = const EmiScreen();
    case Routes.reports:
      page = const ReportsScreen();
    case Routes.wallet:
      page = const WalletScreen();
    case Routes.enrolStart:
      page = EnrolStartScreen(initial: arg is EnrolMode ? arg : null);
    case Routes.enrolCustomer:
      page = AddCustomerScreen(draft: arg is EnrolDraft ? arg : EnrolDraft());
    case Routes.enrolDevice:
      page = RegisterDeviceScreen(draft: arg as EnrolDraft);
    case Routes.enrolEmi:
      page = EmiPlanScreen(draft: arg as EnrolDraft);
    case Routes.enrolQr:
      page = EnrolQrScreen(draft: arg as EnrolDraft);
    case Routes.enrolDone:
      page = EnrolDoneScreen(customerId: arg as String);
    case Routes.customer:
      page = CustomerDetailsScreen(customerId: arg as String);
    case Routes.addCustomer:
      page = NewCustomerScreen(initialType: arg is String ? arg : null);
    case Routes.bankDetails:
      page = const BankDetailsScreen();
    case Routes.legal:
      page = LegalScreen(kind: arg is String ? arg : 'terms');
    case Routes.mdmSetup:
      if (arg is Map) {
        page = MdmSetupScreen(
          customerId: arg['id'] as String,
          initialMethod: arg['mode'] == 'RUNNING' ? SetupMethod.runningDevice : SetupMethod.newDevice,
        );
      } else {
        page = MdmSetupScreen(customerId: arg as String);
      }
    case Routes.customerClassic:
      page = CustomerDetailScreen(customerId: arg as String);
    case Routes.schedule:
      page = EmiScheduleScreen(customerId: arg as String);
    case Routes.devices:
      page = DevicesScreen(initialPlatform: arg is EcoPlatform ? arg : null);
    case Routes.device:
      page = DeviceDetailScreen(customerId: arg as String);
    case Routes.location:
      page = LocationScreen(customerId: arg as String);
    case Routes.unlockCode:
      page = UnlockCodeScreen(customerId: arg as String);
    case Routes.reminder:
      page = SendReminderScreen(customerId: arg as String);
    case Routes.payment:
      page = RecordPaymentScreen(customerId: arg as String);
    case Routes.receipt:
      page = ReceiptScreen(paymentId: arg as String);
    case Routes.support:
      page = const SupportScreen();
    case Routes.newRequest:
      page = const NewRequestScreen();
    case Routes.settings:
      page = const SettingsScreen();
    case Routes.language:
      page = const LanguageScreen();
    case Routes.installVideos:
      page = const InstallationVideoScreen();
    case Routes.keys:
      page = const KeyWalletScreen();
    case Routes.requestKeys:
      page = const RequestKeysScreen();
    case Routes.storeDetails:
      page = const StoreDetailsScreen();
    default:
      page = const Shell();
  }
  return MaterialPageRoute(builder: (_) => page, settings: s);
}
