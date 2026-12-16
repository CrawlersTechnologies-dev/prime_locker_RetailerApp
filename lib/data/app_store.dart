import 'dart:convert';
import 'dart:math';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_languages.dart';
import '../core/format.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'errors.dart';
import 'live_mapper.dart';
import 'mock_seed.dart';
import 'models.dart';

export 'errors.dart';

/// The app's single data source. Screens listen to it (ListenableBuilder) and call its methods.
///
/// Live mode (default) talks to the Prime Locker backend through [ApiClient]; the backend in turn
/// talks to RocketPay DLC for Android locking, so the app never holds RocketPay keys.
/// Demo mode (`--dart-define=USE_MOCK=true`) keeps everything in memory.
class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore instance = AppStore._();

  static bool get live => !ApiConfig.useMock;

  final _rand = Random();

  // ---------------- Session ----------------
  bool signedIn = false;
  StoreProfile profile = live ? StoreProfile(name: 'My store', owner: '', mobile: '', city: '', parentName: 'your distributor') : mockStore;

  /// Backend user id of the signed-in retailer.
  String? userId;

  // ---------------- Data ----------------
  final List<Customer> customers = live ? <Customer>[] : seedCustomers();
  late final List<Payment> payments = live ? <Payment>[] : seedPayments(customers);
  final List<AppNotification> notifications = live ? <AppNotification>[] : seedNotifications();
  final List<SupportRequest> supportRequests = live ? <SupportRequest>[] : seedSupport();
  final List<KeyEntry> keyLedger = live ? <KeyEntry>[] : seedKeyLedger();
  int keysLeft = live ? 0 : 28;

  /// Available keys by prefix: 'AND-', 'IOS-', 'DLC-' (other prefixes under '').
  Map<String, int> keysByPrefix = live ? {} : {'AND-': 14, 'IOS-': 6, 'DLC-': 8};
  int keysFor(String prefix) => keysByPrefix[prefix] ?? 0;
  int keysUsedThisMonth = live ? 0 : 31;
  KeyRequest? pendingKeyRequest = live ? null : KeyRequest(qty: 50, at: DateTime(2026, 9, 27, 9, 40), note: 'Dasara rush');

  /// Banners set in the panel (App banners), shown on Home under the cards.
  final List<AppBanner> banners = <AppBanner>[];

  /// The offer banner to show as a popup when the app opens: the one the admin flagged
  /// "Show as popup", or — until any is flagged — the first active banner. Null if none.
  AppBanner? get offerBanner {
    if (banners.isEmpty) return null;
    for (final b in banners) {
      if (b.isPopup) return b;
    }
    return banners.first;
  }

  /// Set once the offer popup has been shown this app session, so it shows only on open.
  bool offerPopupShown = false;

  /// True while [refresh] runs (pull-to-refresh spinners).
  bool loading = false;

  /// Last load error, shown on Home with a retry button.
  String? loadError;

  // ---------------- Settings (R-25) ----------------
  bool notifyPayments = true;
  bool notifyLocks = true;
  bool notifyAlerts = true;
  bool fingerprint = false;

  // ---------------- App language (i18n) ----------------
  static const _langKey = 'app_language_code';

  /// ISO code that drives the Locale and the ARB file (en, hi, kn, te, ta, ur, mr, gu).
  String languageCode = 'en';

  /// Locale for MaterialApp. Rebuilds the whole app when it changes.
  Locale get locale => Locale(languageCode);

  /// Native name of the current language (for display, e.g. in the Account screen).
  String get language => AppLanguages.nativeName(languageCode);

  /// Load the saved language at start-up (call before runApp).
  Future<void> loadLanguage() async {
    try {
      final p = await SharedPreferences.getInstance();
      final saved = p.getString(_langKey);
      if (saved != null && kAppLanguages.any((l) => l.code == saved)) {
        languageCode = saved;
      }
    } catch (_) {/* first run / no prefs — keep English */}
  }

  /// Switch language, persist it, and rebuild the app in the new locale.
  Future<void> setLanguageCode(String code) async {
    if (code == languageCode) return;
    languageCode = code;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_langKey, code);
    } catch (_) {/* best-effort persistence */}
  }

  DateTime get now => AppClock.now();

  Future<T> _delay<T>(T value, [int ms = 450]) => Future.delayed(Duration(milliseconds: ms), () => value);

  // =============== Auth (R-01, R-07, R-28, R-29) ===============

  /// Login-OTP sign-in is live: the backend sends an OTP to the registered mobile
  /// (POST /auth/login-otp/send/) and returns a JWT session on verify.
  bool get otpAvailable => true;

  Future<void> sendOtp(String mobile) async {
    if (!isIndianMobile(mobile)) throw AppError('Enter a 10-digit mobile number');
    if (!live) {
      await _delay(null, 600);
      return;
    }
    await api.loginOtpSend(mobile);
  }

  Future<void> verifyOtp(String mobile, String code) async {
    if (code.length != 6) throw AppError('Enter all 6 digits');
    if (!live) {
      await _delay(null, 600);
      if (code == '000000') throw AppError('That code is wrong. Check the SMS and try again.');
      signedIn = true;
      notifyListeners();
      return;
    }
    final user = await api.loginOtpVerify(mobile, code);
    // Same restriction as password login: this app is for retailers only.
    final role = LiveMapper.str(user['role']).toUpperCase();
    if (role.isNotEmpty && role != 'RETAILER') {
      await api.clear();
      throw AppError(role == 'CUSTOMER'
          ? 'This is a customer account. Customers use the Prime Locker customer app.'
          : 'This account is for the Prime Locker web panel. Retailer accounts only in this app.');
    }
    signedIn = true;
    notifyListeners();
    _bgRefresh(); // load data in the background so the app opens right away
  }

  /// POST /auth/login/ — username, email or mobile number + password. Retailers only.
  Future<void> loginWithPassword(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) throw AppError('Enter your username and password');
    if (!live) {
      await _delay(null, 600);
      if (password != 'primelocker') throw AppError('Username or password is wrong. Demo password: primelocker');
      signedIn = true;
      notifyListeners();
      return;
    }
    Map<String, dynamic> user;
    try {
      user = await api.login(username, password);
    } on SessionExpired {
      throw AppError('That username or password is wrong. Check both and try again.');
    }
    final role = LiveMapper.str(user['role']).toUpperCase();
    if (role.isNotEmpty && role != 'RETAILER') {
      await api.clear();
      throw AppError(role == 'CUSTOMER'
          ? 'This is a customer account. Customers use the Prime Locker customer app.'
          : 'This account is for the Prime Locker web panel. Retailer accounts only in this app.');
    }
    signedIn = true;
    notifyListeners();
    _bgRefresh(); // load data in the background so the app opens right away
  }

  /// MPIN quick-login: verify the MPIN on-device, then reuse the saved JWT session.
  /// No backend MPIN endpoint is needed — the MPIN is an app-lock over the stored session.
  Future<void> mpinLogin(String mobile, String mpin) async {
    if (mpin.trim().length < 4) throw AppError('Enter your MPIN');
    final ok = await api.verifyMpinLocal(mpin);
    if (!ok) throw AppError('That MPIN is wrong. Try again.');
    if (!live) {
      await _delay(null, 300);
      signedIn = true;
      notifyListeners();
      return;
    }
    // The access/refresh tokens were saved at the last password login.
    await api.restore();
    if (!api.hasSession) {
      throw AppError('Your session has ended. Please sign in with your password once.');
    }
    // Open the app immediately; data loads in the background (Home shows a loading strip
    // and fills in). This is what made MPIN unlock feel slow before.
    signedIn = true;
    notifyListeners();
    _bgRefresh();
  }

  /// Create or replace the MPIN, stored only on this device.
  Future<void> setupMpin(String mpin, String confirmMpin) async {
    if (mpin.trim().length < 4) throw AppError('Enter a 4-digit MPIN');
    if (mpin.trim() != confirmMpin.trim()) throw AppError('The two MPINs don’t match');
    await api.setMpinLocal(mpin);
    notifyListeners();
  }

  /// (savedMobile, hasMpin) for the MPIN-login screen. hasMpin is true only when an MPIN
  /// has actually been set on this device.
  Future<(String?, bool)> loginHint() => api.loginHint();

  /// Forget the remembered mobile so the next launch starts from the full login.
  Future<void> forgetLoginHint() => api.clearLoginHint();

  // --- Forgot password (OTP over SMS) ---
  Future<void> passwordResetRequest(String mobile) async {
    if (!isIndianMobile(mobile)) throw AppError('Enter a 10-digit mobile number');
    if (!live) {
      await _delay(null, 500);
      return;
    }
    await api.post('/auth/password-reset-request/', {'mobile_number': mobile.trim()});
  }

  Future<void> passwordResetConfirm(String mobile, String otp, String newPassword, String confirmPassword) async {
    if (otp.length != 6) throw AppError('Enter the 6-digit code');
    if (newPassword.length < 6) throw AppError('Password must be at least 6 characters');
    if (newPassword != confirmPassword) throw AppError('The two passwords don’t match');
    if (!live) {
      await _delay(null, 500);
      return;
    }
    await api.post('/auth/password-reset-confirm/',
        {'mobile_number': mobile.trim(), 'otp': otp, 'new_password': newPassword, 'confirm_password': confirmPassword});
  }

  // --- Forgot MPIN (OTP over SMS) ---
  Future<void> mpinForgot(String mobile) async {
    if (!isIndianMobile(mobile)) throw AppError('Enter a 10-digit mobile number');
    if (!live) {
      await _delay(null, 500);
      return;
    }
    await api.post('/auth/mpin/forgot/', {'mobile_number': mobile.trim()});
  }

  Future<void> mpinReset(String mobile, String otp, String newMpin, String confirmMpin) async {
    if (otp.length != 6) throw AppError('Enter the 6-digit code');
    if (newMpin.length < 4) throw AppError('Enter a 4-digit MPIN');
    if (newMpin != confirmMpin) throw AppError('The two MPINs don’t match');
    if (!live) {
      await _delay(null, 500);
      return;
    }
    await api.post('/auth/mpin/reset/',
        {'mobile_number': mobile.trim(), 'otp': otp, 'new_mpin': newMpin, 'confirm_mpin': confirmMpin});
  }

  /// GET /devices/:id/sim-details/ — pull the live SIM block for a device (slots, carrier,
  /// numbers, change history). Populates c.device.simDetails for the SIM sheet (#3).
  Future<void> loadSimDetails(Customer c) async {
    if (!live || c.device.id.isEmpty) return;
    final r = await api.get('/devices/${c.device.id}/sim-details/');
    if (r is Map) {
      c.device.simDetails = LiveMapper.parseSimDetails(r.cast<String, dynamic>());
      notifyListeners();
    }
  }

  /// POST /devices/:id/acknowledge-sim-change/ — clear the SIM-changed warning after the
  /// retailer/admin has verified the swap was authorised by the customer.
  Future<void> acknowledgeSimChange(Customer c) async {
    if (live && c.device.id.isNotEmpty) {
      await api.post('/devices/${c.device.id}/acknowledge-sim-change/', {});
    } else {
      await _delay(null, 300);
    }
    c.device.simDetails?.simChanged = false;
    notifyListeners();
  }

  /// Splash: reuse a saved session. Returns true when the user is signed in.
  Future<bool> restoreSession() async {
    if (!live) return signedIn;
    await api.restore();
    if (!api.hasSession) return false;
    // Session is valid — let the splash proceed to MPIN/Home at once and load data in the
    // background. Blocking the splash on the full data load was the main cause of the slow open.
    signedIn = true;
    _bgRefresh();
    notifyListeners();
    return true;
  }

  void signOut() {
    signedIn = false;
    if (live) {
      api.logout();
      customers.clear();
      payments.clear();
      notifications.clear();
      keyLedger.clear();
    }
    notifyListeners();
  }

  // =============== Loading from the backend ===============

  /// Loads everything the app shows. Called after sign-in and on pull-to-refresh.
  /// Fire a data load WITHOUT blocking the caller, so sign-in / app-open returns instantly
  /// and Home fills in as the data arrives. Any error is surfaced on Home via loadError.
  void _bgRefresh() {
    if (!live) return;
    refresh().catchError((e) {
      // refresh() rethrows SessionExpired (and otherwise sets loadError itself). Swallow it
      // here so it doesn't become an unhandled async error; show a message on Home instead.
      if (e is SessionExpired) {
        loadError = 'Your session has ended. Pull down to refresh, or sign in again.';
      }
      loading = false;
      notifyListeners();
    });
  }

  Future<void> refresh() async {
    if (!live) return;
    loading = true;
    loadError = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        api.get('/auth/me/'),
        api.all('/customers/'),
        api.all('/devices/'),
        api.all('/emi-contracts/'),
      ]);
      final me = (results[0] as Map).cast<String, dynamic>();
      final custs = results[1] as List<Map<String, dynamic>>;
      final devs = results[2] as List<Map<String, dynamic>>;
      final contracts = results[3] as List<Map<String, dynamic>>;

      userId = LiveMapper.str(me['id']);
      profile = LiveMapper.profile(me);
      // Remember the signed-in mobile for MPIN quick-login next launch. Whether an MPIN
      // exists is derived from the on-device MPIN, not from the backend.
      await api.saveLoginHint(mobile: LiveMapper.strOrNull(me['mobile_number']));

      // NOTE: we no longer fetch GET /emi-contracts/:id/schedule/ for every contract here — that
      // was one HTTP round-trip per contract on every login/refresh and was the main cause of the
      // app feeling heavy at startup. The schedule is rebuilt locally from the contract summary
      // fields (first_emi_date, tenure_months, monthly_emi_amount, paid_installments_count) in
      // LiveMapper.emi, and the exact paid dates load lazily when the EMI schedule screen opens.

      // Newest device / contract per customer.
      final deviceOf = <String, Map<String, dynamic>>{};
      for (final d in devs) {
        final cid = LiveMapper.str(d['customer']);
        final prev = deviceOf[cid];
        if (prev == null || LiveMapper.toInt(d['id']) > LiveMapper.toInt(prev['id'])) deviceOf[cid] = d;
      }
      final contractOf = <String, Map<String, dynamic>>{};
      for (final k in contracts) {
        final cid = LiveMapper.str(k['customer']);
        final prev = contractOf[cid];
        if (prev == null || LiveMapper.toInt(k['id']) > LiveMapper.toInt(prev['id'])) contractOf[cid] = k;
      }

      final list = <Customer>[];
      for (var i = 0; i < custs.length; i++) {
        final c = custs[i];
        final cid = LiveMapper.str(c['id']);
        final k = contractOf[cid];
        list.add(LiveMapper.customer(c, device: deviceOf[cid], contract: k, schedule: null, now: now, index: i));
      }
      list.sort((a, b) => b.since.compareTo(a.since));
      customers
        ..clear()
        ..addAll(list);
      payments
        ..clear()
        ..addAll(list.expand(LiveMapper.payments))
        ..sort((a, b) => b.at.compareTo(a.at));

      keysUsedThisMonth = list.where((c) => c.since.year == now.year && c.since.month == now.month).length;
      await Future.wait([_loadKeys(), _loadNotifications(), _loadBanners()]);
    } catch (e) {
      loadError = e.toString();
      if (e is SessionExpired) rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Lazily fetch the exact installment schedule for one contract (precise paid dates and
  /// late flags) and attach it to the customer's EMI. Called when the EMI schedule screen opens,
  /// so login/refresh stays fast. No-op in demo mode, with no contract, or if already loaded.
  Future<void> ensureSchedule(String customerId) async {
    if (!live) return;
    final c = tryCustomer(customerId);
    final cid = c?.emi.contractId;
    if (c == null || cid == null || c.emi.server != null) return;
    try {
      final d = (await api.get('/emi-contracts/$cid/schedule/') as Map).cast<String, dynamic>();
      final rows = [for (final r in (d['installments'] as List? ?? const [])) LiveMapper.installment((r as Map).cast<String, dynamic>(), now)]
        ..sort((a, b) => a.n.compareTo(b.n));
      if (rows.isNotEmpty) {
        c.emi.server = rows;
        notifyListeners();
      }
    } catch (_) {/* keep the locally-computed schedule */}
  }

  /// Re-reads one customer's device and EMI after an action.
  Future<void> _reload(Customer c) async {
    if (!live) return;
    try {
      final cid = c.id;
      final cust = (await api.get('/customers/$cid/') as Map).cast<String, dynamic>();
      final devs = await api.all('/devices/', {'customer': cid});
      Map<String, dynamic>? dev;
      for (final d in devs) {
        if (LiveMapper.str(d['customer']) == cid && (dev == null || LiveMapper.toInt(d['id']) > LiveMapper.toInt(dev['id']))) dev = d;
      }
      dev ??= c.device.id.isEmpty ? null : (await api.get('/devices/${c.device.id}/') as Map).cast<String, dynamic>();
      Map<String, dynamic>? k;
      List<Installment>? sched;
      final kid = c.emi.contractId ?? LiveMapper.strOrNull(dev?['emi_contract']);
      if (kid != null && kid.isNotEmpty) {
        k = (await api.get('/emi-contracts/$kid/') as Map).cast<String, dynamic>();
        final d = (await api.get('/emi-contracts/$kid/schedule/') as Map).cast<String, dynamic>();
        sched = [for (final r in (d['installments'] as List? ?? const [])) LiveMapper.installment((r as Map).cast<String, dynamic>(), now)]..sort((a, b) => a.n.compareTo(b.n));
      }
      final fresh = LiveMapper.customer(cust, device: dev, contract: k, schedule: sched, now: now, index: c.avatar);
      final i = customers.indexWhere((x) => x.id == cid);
      if (i >= 0) {
        customers[i] = fresh;
      } else {
        customers.insert(0, fresh);
      }
      payments
        ..removeWhere((p) => p.customerId == cid)
        ..addAll(LiveMapper.payments(fresh))
        ..sort((a, b) => b.at.compareTo(a.at));
      notifyListeners();
    } catch (_) {
      // Keep what we have; the next refresh fixes it.
    }
  }

  Future<void> _loadKeys() async {
    var gotBreakdown = false;
    try {
      final d = (await api.get('/keys/dashboard/') as Map).cast<String, dynamic>();
      var left = 0;
      for (final r in (d['inventory'] as List? ?? const [])) {
        final m = (r as Map).cast<String, dynamic>();
        if (LiveMapper.str(m['status']).toUpperCase() == 'AVAILABLE') left += LiveMapper.toInt(m['count']);
      }
      keysLeft = left;
      // Newer server: keys left per platform, counted the same way the panel counts them.
      final kl = d['keys_left'];
      if (kl is Map) {
        keysByPrefix = {
          'AND-': LiveMapper.toInt(kl['android_keys_left']),
          'IOS-': LiveMapper.toInt(kl['ios_keys_left']),
          'DLC-': LiveMapper.toInt(kl['dlc_keys_left']),
        };
        keysLeft = LiveMapper.toInt(kl['total_keys_left']);
        gotBreakdown = true;
      }
    } catch (_) {}
    if (!gotBreakdown) {
      try {
        final avail = await api.all('/keys/', {'status': 'AVAILABLE'});
        final by = <String, int>{};
        for (final k in avail) {
          if (LiveMapper.str(k['status']).toUpperCase() != 'AVAILABLE') continue;
          final s = LiveMapper.str(k['key_string']).toUpperCase();
          final p = const ['AND-', 'IOS-', 'DLC-'].firstWhere(s.startsWith, orElse: () => '');
          by[p] = (by[p] ?? 0) + 1;
        }
        keysByPrefix = by;
      } catch (_) {}
    }
    try {
      final t = await api.get('/keys/transactions/', {'page': 1});
      final rows = t is Map ? (t['results'] as List? ?? const []) : (t as List? ?? const []);
      keyLedger
        ..clear()
        ..addAll(rows.take(40).map((r) {
          final m = (r as Map).cast<String, dynamic>();
          final action = LiveMapper.str(m['action']).toUpperCase();
          final at = LiveMapper.toDate(m['timestamp']) ?? now;
          final from = (m['from_user_details'] as Map?)?['business_name'] ?? (m['from_user_details'] as Map?)?['name'];
          final to = (m['to_user_details'] as Map?)?['name'] ?? (m['to_user_details'] as Map?)?['business_name'];
          final used = action == 'ACTIVATED';
          final incoming = !used && LiveMapper.str((m['to_user_details'] as Map?)?['id']) == userId;
          return KeyEntry(
            title: used ? 'Used · ${to ?? 'customer device'}' : incoming ? 'Received from ${from ?? 'your distributor'}' : 'Sent to ${to ?? '—'}',
            subtitle: '${LiveMapper.str(m['key_string'])} · ${relativeDay(at, now)}',
            qty: used || !incoming ? -1 : 1,
          );
        }));
    } catch (_) {}
    try {
      final r = await api.get('/key-requests/');
      final rows = r is Map ? (r['results'] as List? ?? const []) : (r as List? ?? const []);
      pendingKeyRequest = null;
      for (final x in rows) {
        final m = (x as Map).cast<String, dynamic>();
        final mine = LiveMapper.str(m['requester']) == userId || LiveMapper.str((m['requester_details'] as Map?)?['id']) == userId;
        if (mine && LiveMapper.str(m['status']).toUpperCase() == 'PENDING') {
          pendingKeyRequest = KeyRequest(qty: LiveMapper.toInt(m['quantity']), at: LiveMapper.toDate(m['created_at']) ?? now, note: LiveMapper.str(m['notes']));
          break;
        }
      }
    } catch (_) {}
  }

  /// GET /banners/ — the server already returns only active banners for this role.
  Future<void> _loadBanners() async {
    try {
      final list = await api.all('/banners/');
      final out = <AppBanner>[];
      for (final b in list) {
        final img = api.mediaUrl(LiveMapper.strOrNull(b['image']));
        if (img == null || b['is_active'] == false) continue;
        out.add(AppBanner(
          id: LiveMapper.str(b['id']),
          title: LiveMapper.str(b['title']),
          imageUrl: img,
          link: LiveMapper.strOrNull(b['link']),
          isPopup: b['is_popup'] == true,
        ));
      }
      banners
        ..clear()
        ..addAll(out);
    } catch (_) {}
  }

  /// Download link of the Prime Locker app customers install (panel → App versions, ANDROID_LOCKER).
  Future<String> customerAppLink() async {
    if (!live) {
      await _delay(null, 300);
      return 'https://primelocker.pro/app';
    }
    // Only CUSTOMER_APP: ANDROID_LOCKER is the MDM locker and must never be given to customers.
    try {
      final r = (await api.get('/app-versions/latest/', {'app_type': 'CUSTOMER_APP'}) as Map).cast<String, dynamic>();
      final link = LiveMapper.strOrNull(r['public_link']) ?? LiveMapper.strOrNull(r['external_download_url']) ?? LiveMapper.strOrNull(r['download_url']);
      if (link != null) return link;
    } on AppError catch (_) {}
    throw AppError('The customer app isn’t uploaded yet. Ask the admin to upload it under App downloads & QR (Customer app).');
  }

  Future<void> _loadNotifications() async {
    try {
      final r = await api.get('/notifications/', {'page': 1});
      final rows = r is Map ? (r['results'] as List? ?? const []) : (r as List? ?? const []);
      notifications
        ..clear()
        ..addAll(rows.map((x) => LiveMapper.notification((x as Map).cast<String, dynamic>(), now)));
    } catch (_) {}
  }

  // =============== Look-ups ===============

  Customer customer(String id) => customers.firstWhere((c) => c.id == id);

  Customer? tryCustomer(String id) {
    for (final c in customers) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Customer> get active => customers.where((c) => !c.emi.closed).toList();

  /// Retailer wallet + commission summary: GET /wallet/my-wallet/.
  /// Amounts arrive as strings (DRF Decimal); the screen parses them.
  Future<Map<String, dynamic>> fetchWallet() async {
    if (!live) {
      return {
        'balance': '0.00',
        'total_collected': '0.00',
        'total_withdrawn': '0.00',
        'total_admin_fee_paid': '0.00',
        'recent_transactions': <dynamic>[],
      };
    }
    final r = await api.get('/wallet/my-wallet/');
    return (r as Map).cast<String, dynamic>();
  }

  /// Request a payout from the wallet balance: POST /wallet/withdraw/.
  Future<void> requestPayout(num amount, String method) async {
    if (amount <= 0) throw AppError('Enter an amount to withdraw');
    if (!live) {
      await _delay(null, 400);
      return;
    }
    await api.post('/wallet/withdraw/', {'amount': amount, 'payout_method': method});
  }

  /// The retailer's generic MDM enrollment QRs. The partner MDM uses the SAME New and Running
  /// QR for every device, so we read them from any enrolled MDM device until a retailer-level
  /// endpoint exists. Returns (newDeviceQr, runningDeviceQr); either may be null.
  (String?, String?) get enrollmentQrs {
    String? newQr, runQr;
    for (final c in customers) {
      if (!c.device.viaPartnerMdm) continue;
      final s = c.device.serviceAppQr ?? c.device.qrCodeUrl;
      final r = c.device.runningDeviceQr;
      if (newQr == null && s != null && s.isNotEmpty) newQr = s;
      if (runQr == null && r != null && r.isNotEmpty) runQr = r;
      if (newQr != null && runQr != null) break;
    }
    return (newQr, runQr);
  }

  ({String? dpc, String? appDownload, String? appUrl, String? serviceApp, String? running, String? wireless})? _enrollQrCache;

  /// Retailer-level generic enrollment QRs from GET /mdm/enrollment-qrs/ — works even when the
  /// retailer has no MDM customers yet. Falls back to scraping an enrolled device if the call fails.
  ///
  /// Field meaning (from the backend's own note):
  ///  - dpc         (qr_test_dpc)      → the REAL device-owner enrolment QR. Scan it on a
  ///                                      factory-reset welcome screen (tap 6–7 times on blank area).
  ///                                      This is the "MDM QR" for a NEW device — Step 1.
  ///  - appDownload (camera_download_qr)→ scan with the normal camera to DOWNLOAD & install the
  ///                                      same Prime Locker app (used for the WiFi / running flow).
  ///  - running     (qr_running_device)→ configure the MDM profile on an already-running device.
  ///  - serviceApp  (qr_service_app)   → legacy service-app QR (kept for fallback only).
  Future<({String? dpc, String? appDownload, String? appUrl, String? serviceApp, String? running, String? wireless})> fetchEnrollmentQrs() async {
    if (_enrollQrCache != null) return _enrollQrCache!;
    if (!live) {
      final (n, r) = enrollmentQrs;
      return _enrollQrCache = (dpc: n, appDownload: null, appUrl: null, serviceApp: n, running: r, wireless: null);
    }
    try {
      final r = (await api.get('/mdm/enrollment-qrs/') as Map).cast<String, dynamic>();
      return _enrollQrCache = (
        dpc: LiveMapper.strOrNull(r['qr_test_dpc']),
        appDownload: LiveMapper.strOrNull(r['camera_download_qr']) ?? LiveMapper.strOrNull(r['step1_connect_app']),
        appUrl: LiveMapper.strOrNull(r['app_download_url']),
        serviceApp: LiveMapper.strOrNull(r['qr_service_app']),
        running: LiveMapper.strOrNull(r['qr_running_device']),
        wireless: LiveMapper.strOrNull(r['qr_wireless']),
      );
    } catch (_) {
      final (n, r) = enrollmentQrs; // fallback: read from an enrolled device
      return (dpc: n, appDownload: null, appUrl: null, serviceApp: n, running: r, wireless: null);
    }
  }

  List<Customer> get overdueCustomers {
    final list = customers.where((c) => c.status(now) == CustomerStatus.overdue).toList();
    list.sort((a, b) => b.daysLate(now).compareTo(a.daysLate(now)));
    return list;
  }

  /// Unpaid installments due in the next 7 days (not overdue yet).
  List<Customer> get dueThisWeek {
    final list = customers.where((c) => c.status(now) == CustomerStatus.dueSoon).toList();
    list.sort((a, b) => a.nextUnpaid(now)!.due.compareTo(b.nextUnpaid(now)!.due));
    return list;
  }

  List<Customer> get dueLater {
    final list = customers.where((c) => c.status(now) == CustomerStatus.onTrack).toList();
    list.sort((a, b) => a.nextUnpaid(now)!.due.compareTo(b.nextUnpaid(now)!.due));
    return list;
  }

  List<Payment> paymentsOf(String customerId) => payments.where((p) => p.customerId == customerId && !p.isDownPayment).toList();

  bool get hasUnread => notifications.any((n) => n.unread);

  /// This month's collection for the Home card.
  ({int collected, int due, int percent}) get monthCollection {
    var collected = 0;
    var due = 0;
    for (final c in customers) {
      for (final i in c.emi.schedule(now)) {
        if (i.due.year == now.year && i.due.month == now.month) {
          due += i.amount;
          if (i.isPaid) collected += i.amount;
        }
      }
    }
    // Demo only: adds the store's older customers so the card looks like the design (₹3.2L of ₹3.6L).
    if (!live) {
      collected += 308000;
      due += 346000;
    }
    return (collected: collected, due: due, percent: due == 0 ? 0 : (collected * 100 / due).round());
  }

  // =============== Enrolment ===============

  /// GET /tac-list/check/?imei= — is this phone model on RocketPay's approved list?
  /// Returns (approved, message). Demo mode approves every 15-digit IMEI.
  Future<(bool, String)> checkImei(String imei) async {
    final d = digitsOf(imei);
    if (d.length < 8) return (false, 'Enter the 15-digit IMEI');
    if (!live) {
      await _delay(null, 300);
      return (true, 'Approved for locking');
    }
    final r = (await api.get('/tac-list/check/', {'imei': d}) as Map).cast<String, dynamic>();
    final ok = r['eligible'] == true;
    final name = [LiveMapper.str(r['brand']), LiveMapper.strOrNull(r['marketing_name']) ?? LiveMapper.str(r['model_number'] ?? r['model'])].where((s) => s.isNotEmpty).join(' ');
    // RocketPay device catalogue states: APPROVED · UNDER_REVIEW · REJECTED (passed through by the server).
    final state = LiveMapper.str(r['state']).toUpperCase();
    if (ok) return (true, name.isEmpty ? 'Approved for DLC locking' : '$name · approved for DLC locking');
    if (state == 'UNDER_REVIEW') return (false, '${name.isEmpty ? 'This model' : name} is still under review by Google DLC. Try again in a few days.');
    if (state == 'REJECTED') return (false, '${name.isEmpty ? 'This model' : name} can’t be locked with DLC (rejected by Google DLC).');
    return (false, LiveMapper.strOrNull(r['message']) ?? 'This phone model isn’t approved for DLC locking');
  }

  /// First available Android key the retailer owns (GET /keys/?status=AVAILABLE).
  Future<String?> _nextKey({String prefix = 'AND-'}) async {
    final keys = await api.all('/keys/', {'status': 'AVAILABLE'});
    for (final k in keys) {
      final s = LiveMapper.str(k['key_string']);
      if (LiveMapper.str(k['status']).toUpperCase() == 'AVAILABLE' && s.toUpperCase().startsWith(prefix)) return s;
    }
    // Older keys without a platform prefix can be used for any phone.
    for (final k in keys) {
      final s = LiveMapper.str(k['key_string']).toUpperCase();
      final platformKey = s.startsWith('AND-') || s.startsWith('IOS-') || s.startsWith('DLC-') || s.startsWith('TV-');
      if (LiveMapper.str(k['status']).toUpperCase() == 'AVAILABLE' && !platformKey) return LiveMapper.str(k['key_string']);
    }
    return null;
  }

  /// Add Customer (new design): customer + phone, enrolled through the backend.
  /// POST /customers/enroll/ (multipart: photo + signature). Uses one enrolment key.
  ///
  /// [mdmType]: DLC = RocketPay (approved models, no reset); DPC = Partner MDM (Android
  /// Enterprise 6-tap QR on a new or factory-reset phone); IOS = iPhone (Apple MDM, saved now,
  /// controls once Apple MDM is connected). Partner MDM needs the EMI plan at
  /// enrolment ([emiPrice] …), and the same plan is then attached to the device.
  Future<Customer> addCustomer({
    required String name,
    required String mobile,
    String altMobile = '',
    List<String> additionalContacts = const [],
    required String imei1,
    String imei2 = '',
    String serialNumber = '',
    String loanProvider = 'NO_LOAN_CASH',
    String? photoPath,
    String? signaturePath,
    String mdmType = 'DLC',
    int? emiPrice,
    int emiDown = 0,
    int? emiMonths,
    DateTime? emiFirstDue,
  }) async {
    if (name.trim().length < 2) throw AppError('Enter the customer’s name');
    if (!isIndianMobile(mobile)) throw AppError('Enter a 10-digit mobile number');
    if (altMobile.trim().isNotEmpty && !isIndianMobile(altMobile)) throw AppError('Alternative number must be 10 digits');
    // Allow manual entry: require 15 digits, but don't reject on the Luhn checksum.
    // Apple MDM now validates the iPhone IMEI too, so IMEI 1 is required for every type; serial is optional.
    if (digitsOf(imei1).length != 15) throw AppError('IMEI 1 must be 15 digits. Scan it or dial *#06#.');
    if (imei2.trim().isNotEmpty && digitsOf(imei2).length != 15) throw AppError('IMEI 2 must be 15 digits, or leave it empty.');
    if (keysLeft <= 0 && !live) throw AppError('You have no enrolment keys left. Request more keys first.');
    final mdm = mdmType == 'DPC';
    final ios = mdmType == 'IOS';
    // EMI is optional at enrollment now — the retailer sets it up later in
    // Customer Details → EMI Details. Only validate EMI figures if a price was entered.
    final hasEmi = emiPrice != null && emiPrice > 0;
    if (hasEmi && (emiDown < 0 || emiDown >= emiPrice!)) {
      throw AppError('Down payment must be less than the price');
    }
    String two(int n) => n.toString().padLeft(2, '0');
    final price = emiPrice ?? 0, months = emiMonths ?? 1, firstDue = emiFirstDue ?? now;

    if (!live) {
      final draft = EnrolDraft(mode: EnrolMode.newMobile)
        ..name = name
        ..phone = mobile
        ..altPhone = altMobile
        ..model = 'Android phone'
        ..imei1 = imei1
        ..imei2 = imei2
        ..price = 0
        ..down = 0
        ..months = 0
        ..firstDue = now;
      return enrol(draft, withEmi: false);
    }

    final prefix = ios ? 'IOS-' : mdm ? 'AND-' : 'DLC-';
    final key = await _nextKey(prefix: prefix);
    if (key == null) {
      final kind = ios ? 'iOS' : mdm ? 'Android' : 'DLC';
      throw AppError('You have no $kind keys left. Request $kind keys from ${profile.parentName} first.');
    }
    final fields = <String, String>{
      'full_name': name.trim(),
      'mobile_number': digitsOf(mobile).length == 12 ? digitsOf(mobile).substring(2) : digitsOf(mobile),
      if (altMobile.trim().isNotEmpty) 'alternate_mobile_number': digitsOf(altMobile),
      if (additionalContacts.any((n) => n.trim().isNotEmpty))
        'additional_contacts': jsonEncode(additionalContacts.map(digitsOf).where((n) => n.isNotEmpty).toList()),
      if (digitsOf(imei1).isNotEmpty) 'imei': digitsOf(imei1),
      if (imei2.trim().isNotEmpty) 'secondary_imei': digitsOf(imei2),
      if (ios && serialNumber.trim().isNotEmpty) 'serial_number': serialNumber.trim(),
      'os_type': ios ? 'IOS' : 'ANDROID',
      'device_category': 'MOBILE',
      'loan_provider': loanProvider,
      'activation_key_string': key,
      'lock_provider': ios ? 'APPLE_MDM' : mdm ? 'PARTNER_MDM' : 'ROCKETPAY',
      if (!ios) 'mdm_type': mdmType,
      if (mdm && hasEmi) ...{
        'device_price': '$price',
        'price': '$price',
        'down_payment': '$emiDown',
        'number_of_emi': '$months',
        'emi_months': '$months',
        'monthly_emi': '${((price - emiDown) / months).ceil()}',
        'first_emi_date': '${firstDue.year}-${two(firstDue.month)}-${two(firstDue.day)}',
      },
    };
    final files = <String, String>{
      if (photoPath != null) 'customer_photo': photoPath,
      if (signaturePath != null) 'customer_signature': signaturePath,
    };
    final r = (await api.multipart('POST', '/customers/enroll/', fields: fields, files: files) as Map).cast<String, dynamic>();
    final cust = (r['customer'] as Map?)?.cast<String, dynamic>() ?? const {};
    final cid = LiveMapper.str(cust['id']);
    keysLeft = max(0, keysLeft - 1);
    keysUsedThisMonth += 1;
    final placeholder = LiveMapper.customer({...cust, 'id': cid, 'mobile_number': fields['mobile_number']}, device: (r['device'] as Map?)?.cast<String, dynamic>(), now: now, index: customers.length);
    customers.insert(0, placeholder);
    notifyListeners();
    await _reload(placeholder);
    final added = tryCustomer(cid) ?? placeholder;
    // Partner MDM: the same EMI plan goes on the device, so the retailer doesn't type it twice.
    if (mdm && hasEmi && added.device.id.isNotEmpty) {
      try {
        await attachEmi(added, price: price, down: emiDown, months: months, firstDue: firstDue);
      } on AppError {
        // Enrolled; the EMI can still be set up from Customer details.
      }
    }
    final fresh = tryCustomer(cid) ?? added;
    final qr = LiveMapper.strOrNull((r['device'] as Map?)?['qr_code_data']);
    if (qr != null && (fresh.device.qrCodeUrl ?? '').isEmpty) fresh.device.qrCodeUrl = qr;
    return fresh;
  }

  /// POST /devices/:id/attach-emi/ — EMI on an enrolled device.
  Future<void> attachEmi(Customer c, {required int price, required int down, required int months, required DateTime firstDue, int fee = 0}) async {
    if (price <= 0) throw AppError('Enter the product price');
    if (down < 0 || down >= price) throw AppError('Down payment must be less than the price');
    if (months < 1) throw AppError('Pick the number of months');
    if (!live) {
      final i = customers.indexOf(c);
      final fresh = Customer(
        id: c.id, name: c.name, phone: c.phone, altPhone: c.altPhone, address: c.address, device: c.device, since: c.since, avatar: c.avatar,
        loanBy: c.loanBy, photoUrl: c.photoUrl, signatureUrl: c.signatureUrl,
        emi: Emi(price: price, down: down, months: months, firstDue: firstDue),
      );
      if (i >= 0) customers[i] = fresh;
      notifyListeners();
      return;
    }
    if (c.device.id.isEmpty) throw AppError('This customer has no enrolled device yet.');
    String two(int n) => n.toString().padLeft(2, '0');
    await api.post('/devices/${c.device.id}/attach-emi/', {
      'total_amount': price,
      'down_payment': down,
      'processing_fee': fee,
      'tenure_months': months,
      'first_emi_date': '${firstDue.year}-${two(firstDue.month)}-${two(firstDue.day)}',
    });
    await _reload(c);
  }

  /// TODO(api): POST /retailer/devices/check-model { type, model }
  Future<bool> checkModel(DeviceType type, String model) async {
    await _delay(null, 300);
    return model.trim().length > 2;
  }

  /// Older 3-step enrol flow (R-03 → R-10): customer, device and EMI together.
  Future<Customer> enrol(EnrolDraft d, {bool withEmi = true}) async {
    if (live) {
      final c = await addCustomer(name: d.name, mobile: d.phone, altMobile: d.altPhone, imei1: d.imei1, imei2: d.imei2);
      if (withEmi && d.price > 0 && d.firstDue != null) {
        await attachEmi(customer(c.id), price: d.price, down: d.down, months: d.months, firstDue: d.firstDue!);
      }
      return tryCustomer(c.id) ?? c;
    }
    if (keysLeft <= 0) throw AppError('You have no enrolment keys left. Request more keys first.');
    await _delay(null, 600);
    final id = 'c${DateTime.now().millisecondsSinceEpoch}';
    final c = Customer(
      id: id,
      name: d.name.trim(),
      phone: formatMobile(d.phone),
      altPhone: d.altPhone.trim().isEmpty ? null : formatMobile(d.altPhone),
      address: d.address.trim(),
      since: now,
      avatar: customers.length % 4,
      device: Device(
        id: 'dv$id',
        type: d.type,
        model: d.model.trim(),
        imei1: d.type == DeviceType.android ? digitsOf(d.imei1) : d.imei1.trim().toUpperCase(),
        imei2: digitsOf(d.imei2).isEmpty ? null : digitsOf(d.imei2),
        lastSeen: 'Just now',
        lockMode: d.lockMode,
        lockedApps: List.of(d.lockedApps),
        lockProvider: 'ROCKETPAY',
        providerStatus: 'ENROLLED',
      ),
      emi: withEmi && d.months > 0 ? Emi(price: d.price, down: d.down, months: d.months, firstDue: d.firstDue!, autoLock: d.autoLock) : Emi.none(),
    );
    customers.insert(0, c);
    if (withEmi && d.down > 0) {
      payments.insert(0, Payment(id: _receiptId(), customerId: id, installments: const [], amount: d.down, lateFee: 0, mode: 'Cash', at: now, isDownPayment: true));
    }
    keysLeft -= 1;
    keysUsedThisMonth += 1;
    keyLedger.insert(0, KeyEntry(title: '${c.name} · ${c.device.model}', subtitle: 'Used · ${relativeDay(now, now)}', qty: -1));
    notifyListeners();
    return c;
  }

  // =============== Payments (R-18, R-19) ===============

  /// What the customer owes now: overdue installments (+ late fees), or the next one.
  ({List<Installment> installments, int amount, int fees}) dueNow(Customer c) {
    final overdue = c.overdue(now);
    final list = overdue.isNotEmpty ? overdue : [if (c.nextUnpaid(now) != null) c.nextUnpaid(now)!];
    final fees = list.fold<int>(0, (s, i) => s + i.lateFee);
    final amount = list.fold<int>(0, (s, i) => s + i.total);
    return (installments: list, amount: amount, fees: fees);
  }

  /// The amount must cover whole installments, oldest first, including late fees.
  /// Live: POST /emi-installments/:id/record-payment/ per installment. The server unlocks the
  /// device itself (and tells RocketPay) once nothing is overdue.
  Future<Payment> recordPayment(Customer c, {required int amount, required String mode, String? reference, bool unlock = true, bool sendReceipt = true}) async {
    final unpaid = c.emi.schedule(now).where((i) => !i.isPaid).toList();
    if (unpaid.isEmpty) throw AppError('${c.firstName} has already paid every installment.');
    var left = amount;
    final covered = <Installment>[];
    for (final i in unpaid) {
      if (left < i.total) break;
      left -= i.total;
      covered.add(i);
    }
    if (covered.isEmpty) throw AppError('Enter at least ${inr(unpaid.first.total)} to cover installment ${unpaid.first.n}.');
    if (left > 0) throw AppError('${inr(left)} is left over. Enter an amount that covers whole installments.');

    if (live) {
      final wasLocked = c.device.locked;
      for (final i in covered) {
        if (i.id == null) throw AppError('This EMI schedule isn’t loaded. Pull down to refresh and try again.');
        await api.post('/emi-installments/${i.id}/record-payment/', {
          'amount': i.total,
          'payment_mode': LiveMapper.modeCode[mode] ?? 'CASH',
          'transaction_ref': reference ?? '',
          'notes': i.lateFee > 0 ? 'Includes ₹${i.lateFee} late fee · Retailer app' : 'Retailer app',
        });
      }
      await _reload(c);
      final fresh = tryCustomer(c.id) ?? c;
      final last = covered.last;
      return Payment(
        id: 'REC-${last.id.toString().padLeft(6, '0')}',
        customerId: c.id,
        installments: covered.map((i) => i.n).toList(),
        amount: amount,
        lateFee: covered.fold(0, (s, i) => s + i.lateFee),
        mode: mode,
        at: now,
        reference: reference,
        unlocked: wasLocked && !fresh.device.locked,
      );
    }

    await _delay(null, 600);
    for (final i in covered) {
      c.emi.paidOn[i.n] = now;
    }
    var unlocked = false;
    if (c.device.locked && unlock && c.overdue(now).isEmpty) {
      c.device.locked = false;
      c.device.lockedAt = null;
      unlocked = true;
    }
    final p = Payment(
      id: _receiptId(),
      customerId: c.id,
      installments: covered.map((i) => i.n).toList(),
      amount: amount,
      lateFee: covered.fold(0, (s, i) => s + i.lateFee),
      mode: mode,
      at: now,
      reference: reference,
      unlocked: unlocked,
    );
    payments.insert(0, p);
    if (c.emi.closed) c.device.released = true;
    notifyListeners();
    return p;
  }

  Payment payment(String id) => payments.firstWhere((p) => p.id == id);

  /// Receipts go out on WhatsApp automatically when a payment is recorded (backend).
  Future<void> resendReceipt(Payment p) => _delay(null, 500);

  String _receiptId() {
    final max = payments.fold<int>(10482, (m, p) => max2(m, int.tryParse(p.id.substring(3)) ?? 0));
    return 'PL-${max + 1}';
  }

  static int max2(int a, int b) => a > b ? a : b;

  // =============== Device controls ===============

  String _deviceId(Customer c) {
    if (c.device.id.isEmpty) throw AppError('${c.firstName} has no enrolled device yet.');
    return c.device.id;
  }

  /// POST /devices/:id/lock/ | unlock/ { reason, title, message } — RocketPay phones lock through
  /// RocketPay DLC, which shows [title] and [message] on the lock screen.
  Future<void> setLock(Customer c, bool locked, {String? reason, String? title, String? message}) async {
    if (live) {
      final id = _deviceId(c);
      await api.post('/devices/$id/${locked ? 'lock' : 'unlock'}/', {
        'reason': message ?? reason ?? (locked ? 'Locked from the retailer app' : 'Unlocked from the retailer app'),
        if (title != null) 'title': title,
        if (message != null) 'message': message,
      });
      await _reload(c);
      final fresh = tryCustomer(c.id);
      if (fresh != null && fresh.device.providerFailed) {
        throw AppError('${fresh.device.viaPartnerMdm ? 'MDM' : 'Google DLC'} didn’t confirm the ${locked ? 'lock' : 'unlock'}${fresh.device.providerError != null ? ': ${fresh.device.providerError}' : ''}. Try again in a minute.');
      }
      return;
    }
    await _delay(null);
    c.device.locked = locked;
    c.device.lockedAt = locked ? now : null;
    notifyListeners();
  }

  /// POST /devices/:id/retry-provider-command/ — after a failed RocketPay lock/unlock.
  Future<void> retryProvider(Customer c) async {
    if (!live) return _delay(null);
    await api.post('/devices/${_deviceId(c)}/retry-provider-command/');
    await _reload(c);
  }

  Future<void> _controls(Customer c, Map<String, dynamic> body) async {
    await api.post('/devices/${_deviceId(c)}/controls/', body);
    await _reload(c);
  }

  Future<void> setLockMode(Customer c, LockMode mode) async {
    if (!live) await _delay(null, 300);
    c.device.lockMode = mode;
    notifyListeners();
  }

  /// Partner MDM: only the toggle endpoints reach the MDM, so flip when the state differs.
  Future<void> _toggle(Customer c, String path) async {
    await api.post('/devices/${_deviceId(c)}/$path/');
    await _reload(c);
  }

  Future<void> setCamera(Customer c, bool blocked) async {
    if (live && c.device.viaPartnerMdm) {
      if (c.device.cameraBlocked != blocked) await _toggle(c, 'toggle-camera');
      return;
    }
    if (live) return _controls(c, {'camera_disabled': blocked});
    await _delay(null, 300);
    c.device.cameraBlocked = blocked;
    notifyListeners();
  }

  Future<void> setUninstallProtection(Customer c, bool on) async {
    if (live) return _controls(c, {'block_factory_reset': on});
    await _delay(null, 300);
    c.device.uninstallProtection = on;
    notifyListeners();
  }

  /// Social media lock (WhatsApp, Instagram, Facebook…). The server refuses it on RocketPay
  /// phones until RocketPay app controls are connected; its message is shown as-is.
  Future<void> setSocialMedia(Customer c, bool blocked) async {
    if (live && c.device.viaPartnerMdm) {
      if (c.device.socialBlocked != blocked) await _toggle(c, 'toggle-social-media');
      return;
    }
    if (live) return _controls(c, {'social_media_disabled': blocked});
    await _delay(null, 300);
    c.device.socialBlocked = blocked;
    notifyListeners();
  }

  /// DELETE /customers/:id/ — remove an INACTIVE customer; the backend refunds 1 key to the
  /// original key owner (parent). Returns the server's confirmation message, if any.
  Future<String?> deleteCustomer(Customer c) async {
    if (c.device.activated || c.device.released) {
      throw AppError('Only inactive customers can be deleted. This phone is already active.');
    }
    if (!live) {
      customers.removeWhere((x) => x.id == c.id);
      notifyListeners();
      return null;
    }
    final r = await api.delete('/customers/${c.id}/');
    customers.removeWhere((x) => x.id == c.id);
    notifyListeners();
    if (r is Map) {
      final m = r.cast<String, dynamic>();
      return LiveMapper.strOrNull(m['message']) ?? LiveMapper.strOrNull(m['detail']);
    }
    return null;
  }

  /// Edit a customer while the phone is still Inactive (client rule: no edits after activation).
  /// PATCH /customers/:id/ (name, mobile, alternate number) and PATCH /devices/:id/ (loan by).
  Future<void> updateCustomer(Customer c, {required String name, required String mobile, String altMobile = '', String? loanProvider, String? imei1, String? imei2}) async {
    if (c.device.activated || c.device.released) throw AppError('This phone is active. Customer details can’t be changed now.');
    if (name.trim().length < 2) throw AppError('Enter the customer’s name');
    final m = digitsOf(mobile);
    final ten = m.length == 12 && m.startsWith('91') ? m.substring(2) : m;
    if (ten.length != 10) throw AppError('Enter a 10-digit mobile number');
    final i1 = imei1 == null ? null : digitsOf(imei1);
    final i2 = imei2 == null ? null : digitsOf(imei2);
    if (i1 != null && i1.isNotEmpty && i1.length != 15) throw AppError('IMEI 1 is 15 digits');
    if (i2 != null && i2.isNotEmpty && i2.length != 15) throw AppError('IMEI 2 is 15 digits, or leave it empty');
    if (i1 != null && i1.isNotEmpty && i2 != null && i2.isNotEmpty && i1 == i2) throw AppError('IMEI 2 must be different from IMEI 1');
    if (live) {
      final parts = name.trim().split(RegExp(r'\s+'));
      await api.patch('/customers/${c.id}/', {
        'first_name': parts.first,
        'last_name': parts.skip(1).join(' '),
        'mobile_number': ten,
        'alternate_mobile_number': digitsOf(altMobile),
      });
      // Device-level fields (finance + IMEI) — editable only while the phone isn't active yet.
      final devicePatch = <String, dynamic>{};
      if (loanProvider != null) devicePatch['loan_provider'] = loanProvider;
      if (i1 != null && i1.isNotEmpty) devicePatch['imei'] = i1;
      // IMEI 2 maps to the device's secondary_imei. Send it whenever provided (even empty, to
      // allow clearing) using the real backend field name so edits actually persist.
      if (i2 != null) devicePatch['secondary_imei'] = i2;
      if (devicePatch.isNotEmpty && c.device.id.isNotEmpty) {
        await api.patch('/devices/${_deviceId(c)}/', devicePatch);
      }
      await _reload(c);
      return;
    }
    await _delay(null, 400); // demo data isn't edited
    notifyListeners();
  }

  /// Partner MDM: hide or show the locker app's icon on the customer's phone
  /// (POST /devices/:id/toggle-hide-app/).
  Future<void> setAppHidden(Customer c, bool hidden) async {
    if (live) {
      if (c.device.appHidden != hidden) await _toggle(c, 'toggle-hide-app');
      return;
    }
    await _delay(null, 300);
    c.device.appHidden = hidden;
    notifyListeners();
  }

  /// Loud warning sound on the phone, even when it's on silent (POST /devices/:id/audio-reminder/).
  Future<void> playSiren(Customer c, {String? message}) async {
    if (live) {
      await api.post('/devices/${_deviceId(c)}/audio-reminder/', {
        'message': message ?? 'Your EMI is overdue. Please pay at ${profile.name}.',
      });
      return;
    }
    await _delay(null, 400);
  }

  /// Marks the phone as set up (POST /devices/:id/activate/). The customer becomes Active and
  /// their details can no longer be edited.
  Future<void> activateDevice(Customer c) async {
    if (live) {
      await api.post('/devices/${_deviceId(c)}/activate/', const {});
      await _reload(c);
      return;
    }
    await _delay(null, 400);
    c.device.serverActivated = true;
    notifyListeners();
  }

  /// After the last EMI: removes the lock from the phone for good (POST /devices/:id/uninstall/).
  /// The customer then shows as Uninstalled.
  Future<void> uninstallDevice(Customer c, {bool force = false}) async {
    // Normal uninstall is only after the EMIs are paid. [force] removes/unenrolls the device
    // regardless (returns, disputes, or re-testing a phone) — the server still enforces who may.
    if (!force && c.emi.exists && !c.emi.closed) {
      throw AppError('${c.firstName} still has ${inr(c.emi.outstanding)} to pay. Uninstall only after the last EMI.');
    }
    if (live) {
      await api.post('/devices/${_deviceId(c)}/uninstall/', {'reason': force ? 'Removed by retailer' : 'EMI completed', if (force) 'force': true});
      await _reload(c);
      return;
    }
    await _delay(null, 500);
    c.device.released = true;
    c.device.locked = false;
    notifyListeners();
  }

  /// Cashfree UPI AutoPay: creates the mandate (POST /emi-contracts/:id/create-mandate/) and
  /// returns the approval link for the customer.
  /// The customer's signed EMI agreement PDF URL (GET /emi-contracts/:id/agreement/).
  /// Uses the already-loaded contract URL when present, else asks the backend to produce it.
  Future<String> fetchAgreementUrl(Customer c) async {
    final kid = c.emi.contractId;
    if (kid == null) throw AppError('No EMI contract for this customer yet.');
    if ((c.emi.agreementUrl ?? '').isNotEmpty) return c.emi.agreementUrl!;
    if (!live) throw AppError('The agreement is available on the live server.');
    final r = (await api.get('/emi-contracts/$kid/agreement/') as Map).cast<String, dynamic>();
    final url = LiveMapper.strOrNull(r['agreement_url']) ?? LiveMapper.strOrNull(r['url']) ?? LiveMapper.strOrNull(r['pdf_url']) ?? '';
    if (url.isEmpty) throw AppError('The agreement isn’t ready yet. Try again shortly.');
    return url;
  }

  Future<String> createMandate(Customer c) async {
    final kid = c.emi.contractId;
    if (!live || kid == null || kid.isEmpty) throw AppError('Set up the EMI first.');
    final r = (await api.post('/emi-contracts/$kid/create-mandate/', {'auth_mode': 'UPI'}) as Map).cast<String, dynamic>();
    final url = LiveMapper.str(r['mandate_auth_url']);
    c.emi.mandateStatus = LiveMapper.strOrNull(r['mandate_status']) ?? 'PENDING_AUTH';
    c.emi.mandateUrl = url.isEmpty ? null : url;
    notifyListeners();
    if (url.isEmpty) throw AppError('Cashfree didn’t send an approval link. Please contact support.');
    return url;
  }

  /// GET /emi-contracts/:id/mandate-status/ → NOT_CREATED, PENDING_AUTH, ACTIVE, FAILED, CANCELLED.
  Future<String> checkMandate(Customer c) async {
    final kid = c.emi.contractId;
    if (!live || kid == null || kid.isEmpty) return c.emi.mandateStatus ?? 'NOT_CREATED';
    final r = (await api.get('/emi-contracts/$kid/mandate-status/') as Map).cast<String, dynamic>();
    c.emi.mandateStatus = LiveMapper.strOrNull(r['mandate_status']) ?? c.emi.mandateStatus;
    c.emi.mandateUmrn = LiveMapper.strOrNull(r['mandate_umrn']) ?? c.emi.mandateUmrn;
    c.emi.mandateUrl = LiveMapper.strOrNull(r['mandate_auth_url']) ?? c.emi.mandateUrl;
    notifyListeners();
    return c.emi.mandateStatus ?? 'NOT_CREATED';
  }

  /// Retailer terms set by the admin (GET /settings/terms-and-conditions/). Null when not set.
  // ---- Retailer bank details & UPI e-Mandate ----

  /// GET /retailer/bank-details/ → {has_bank_details, account_holder_name, …, verification_status,
  /// mandate_status, mandate_auth_url, …}. Returns {} offline.
  Future<Map<String, dynamic>> getBankDetails() async {
    if (!live) return {'has_bank_details': false};
    final r = await api.get('/retailer/bank-details/');
    return (r as Map).cast<String, dynamic>();
  }

  /// POST /retailer/bank-details/ — submit or update. [verifyNow] runs Cashfree verification.
  Future<Map<String, dynamic>> submitBankDetails({
    required String holder,
    required String bankName,
    required String accountNumber,
    required String confirmAccountNumber,
    required String ifsc,
    String? upiId,
    required String mobile,
    bool verifyNow = true,
  }) async {
    final r = await api.post('/retailer/bank-details/', {
      'account_holder_name': holder.trim(),
      'bank_name': bankName.trim(),
      'account_number': accountNumber.trim(),
      'confirm_account_number': confirmAccountNumber.trim(),
      'ifsc_code': ifsc.trim().toUpperCase(),
      if ((upiId ?? '').trim().isNotEmpty) 'upi_id': upiId!.trim(),
      'mobile_number': mobile.trim(),
      'verify_now': verifyNow,
    });
    return (r as Map).cast<String, dynamic>();
  }

  /// POST /retailer/bank-details/verify/ — re-run bank verification.
  Future<Map<String, dynamic>> verifyBank() async {
    final r = await api.post('/retailer/bank-details/verify/', const {});
    return (r as Map).cast<String, dynamic>();
  }

  /// POST /retailer/upi-mandate/register/ → starts the e-Mandate, returns the approval link.
  Future<String?> registerMandate() async {
    final r = (await api.post('/retailer/upi-mandate/register/', const {}) as Map).cast<String, dynamic>();
    final bank = (r['bank_details'] as Map?)?.cast<String, dynamic>();
    final url = LiveMapper.strOrNull(r['mandate_auth_url']) ?? LiveMapper.strOrNull(bank?['mandate_auth_url']);
    return (url ?? '').isEmpty ? null : url;
  }

  /// GET/POST /retailer/upi-mandate/status/ — sync and return the mandate status map.
  Future<Map<String, dynamic>> checkMandateStatus() async {
    final r = await api.post('/retailer/upi-mandate/status/', const {});
    return (r as Map).cast<String, dynamic>();
  }

  Future<(String, DateTime?)?> retailerTerms() async {
    if (!live) return null;
    final r = (await api.get('/settings/terms-and-conditions/') as Map).cast<String, dynamic>();
    final text = LiveMapper.str(r['terms_and_conditions']).trim();
    // The server's built-in placeholder isn't real terms; keep the app's draft until the admin sets them.
    if (text.isEmpty || text.startsWith('Prime Locker Retailer Agreement: Terms & Conditions apply.')) return null;
    return (text, LiveMapper.toDate(r['updated_at']));
  }

  /// Installation videos for enrolment (GET /installation-videos/enrollment-options/).
  /// Returns [{category, label, title, youtube_url}] in the fixed New / Running / WiFi order.
  Future<List<Map<String, dynamic>>> enrollmentVideos() async {
    if (!live) {
      return const [
        {'category': 'NEW_DEVICE', 'label': 'New Device Enrollment', 'title': 'New Device Enrollment', 'youtube_url': ''},
        {'category': 'RUNNING_DEVICE', 'label': 'Running Device Enrollment', 'title': 'Running Device Enrollment', 'youtube_url': ''},
        {'category': 'WIFI_ACTIVATION', 'label': 'WiFi Activation Enrollment', 'title': 'WiFi Activation Enrollment', 'youtube_url': ''},
      ];
    }
    final r = await api.get('/installation-videos/enrollment-options/');
    final opts = (r is Map ? r['options'] : r) as List? ?? const [];
    return [for (final o in opts) (o as Map).cast<String, dynamic>()];
  }

  /// Available key balance for a service (GET /keys/check-balance/?service=…).
  /// service: 'ANDROID_MDM' | 'ANDROID_DLC' | 'IOS_LOCKER'. Returns the balance info map.
  Future<Map<String, dynamic>> checkKeyBalance(String service) async {
    if (!live) {
      return {'service': service, 'service_code': service, 'available_balance': keysLeft, 'can_enroll': keysLeft > 0, 'message': keysLeft > 0 ? null : zeroKeyMessage};
    }
    final r = await api.get('/keys/check-balance/', {'service': service});
    return (r as Map).cast<String, dynamic>();
  }

  static const zeroKeyMessage = 'You don’t have any available keys for this service. Please contact your distributor to request additional keys.';

  /// Re-reads one customer's device (Partner MDM setup screen: has the phone scanned the QR?).
  Future<Customer?> reloadCustomer(String id) async {
    final c = tryCustomer(id);
    if (c == null) return null;
    if (live) await _reload(c);
    return tryCustomer(id);
  }

  /// Asks the server to pull the phone's live status from the MDM provider
  /// (POST /devices/:id/sync-status/), then re-reads the customer. Used by "Check setup":
  /// the phone only accepts commands once the provider reports it enrolled.
  Future<Customer?> syncDeviceStatus(String id) async {
    final c = tryCustomer(id);
    if (c == null || !live) return c;
    try {
      await api.post('/devices/${_deviceId(c)}/sync-status/', const {});
    } catch (_) {
      // Older server without the sync endpoint: fall back to a plain reload below.
    }
    await _reload(c);
    return tryCustomer(id);
  }

  /// POST /devices/:id/apps/lock | apps/unlock { package_name } for each changed app.
  Future<void> setLockedApps(Customer c, List<String> apps) async {
    if (live) {
      final id = _deviceId(c);
      final before = c.device.lockedApps.toSet();
      final after = apps.toSet();
      for (final a in after.difference(before)) {
        await api.post('/devices/$id/apps/lock/', {'package_name': LiveMapper.appPackages[a] ?? a});
      }
      for (final a in before.difference(after)) {
        await api.post('/devices/$id/apps/unlock/', {'package_name': LiveMapper.appPackages[a] ?? a});
      }
      await _reload(c);
      return;
    }
    await _delay(null, 400);
    c.device.lockedApps = apps;
    notifyListeners();
  }

  /// POST /devices/:id/generate-offline-code/ { expiry_option } → code.
  Future<String> issueOfflineCode(Customer c, {required bool untilNextDue, bool permanent = false}) async {
    if (live) {
      final r = (await api.post('/devices/${_deviceId(c)}/generate-offline-code/', {
        'expiry_option': permanent ? 'PERMANENT' : untilNextDue ? 'UNTIL_NEXT_DUE_DATE' : '24_HOURS',
      }) as Map).cast<String, dynamic>();
      final code = LiveMapper.str(r['offline_unlock_code']);
      c.device.offlineCode = code;
      c.device.offlineCodeExpires = LiveMapper.toDate(r['expires_at']);
      notifyListeners();
      return code;
    }
    await _delay(null, 500);
    return (100000 + _rand.nextInt(900000)).toString();
  }

  /// RocketPay DLC "unlock by code": the locked phone shows a challenge; RocketPay returns the
  /// code to type on the phone. POST /devices/:id/generate-offline-code/ { challenge_code }.
  Future<String> unlockCodeForChallenge(Customer c, String challenge) async {
    final ch = challenge.trim();
    if (ch.isEmpty) throw AppError('Type the code shown on the customer’s locked phone');
    if (live) {
      final r = (await api.post('/devices/${_deviceId(c)}/generate-offline-code/', {'challenge_code': ch}) as Map).cast<String, dynamic>();
      final code = LiveMapper.strOrNull(r['offline_unlock_code']) ?? LiveMapper.strOrNull(r['code']);
      if (code == null) throw AppError('Google DLC didn’t return a code. Check the challenge and try again.');
      return code;
    }
    await _delay(null, 500);
    return (100000 + _rand.nextInt(900000)).toString();
  }

  /// RocketPay DLC reminders: a notification (TEXT_REMINDER) or a full-screen notice
  /// (FULL_SCREEN_REMINDER). POST /devices/:id/push-reminder/ { title, message, full_screen }.
  Future<void> sendDeviceReminder(Customer c, {required String message, String? title, bool fullScreen = false}) async {
    if (message.trim().isEmpty) throw AppError('Type the reminder message');
    if (live) {
      await api.post('/devices/${_deviceId(c)}/push-reminder/', {
        'message': message.trim(),
        if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
        'full_screen': fullScreen,
      });
      c.remindersSent += 1;
      notifyListeners();
      return;
    }
    await _delay(null, 500);
    c.remindersSent += 1;
    notifyListeners();
  }

  /// POST /devices/:id/push-reminder/ { message } — message on the device screen.
  Future<void> sendScreenMessage(Customer c, String text) async {
    if (live) {
      await api.post('/devices/${_deviceId(c)}/push-reminder/', {'message': text});
      c.device.lockMessage = text;
      notifyListeners();
      return;
    }
    await _delay(null, 500);
  }

  /// POST /devices/:id/refresh-location/ — asks the device for a new GPS fix.
  Future<void> refreshLocation(Customer c) async {
    if (live) {
      await api.post('/devices/${_deviceId(c)}/refresh-location/');
      await Future.delayed(const Duration(seconds: 3));
      await _reload(c);
      return;
    }
    await _delay(null, 700);
    c.device.lastSeen = 'Just now';
    notifyListeners();
  }

  /// POST /devices/:id/set-wallpaper/ (multipart wallpaper_file).
  Future<void> setWallpaper(Customer c, String imagePath) async {
    if (!live) return _delay(null, 600);
    await api.multipart('POST', '/devices/${_deviceId(c)}/set-wallpaper/', fields: {'lock_wallpaper': 'true'}, files: {'wallpaper_file': imagePath});
    await _reload(c);
  }

  /// Unlocks the wallpaper so the customer can change it back.
  Future<void> removeWallpaper(Customer c) async {
    if (!live) return _delay(null, 400);
    await _controls(c, {'wallpaper_locked': false});
  }

  /// WhatsApp reminder (campaign, CUSTOM segment) + message on the device + optional audio.
  Future<void> sendReminder(Customer c, {required String template, required String language, required bool playAudio}) async {
    if (live) {
      final late = c.overdue(now);
      final amount = late.isNotEmpty ? c.overdueAmount(now) : (c.nextUnpaid(now)?.total ?? c.emi.amount);
      final rupees = num0(amount);
      final next = c.nextUnpaid(now);
      // The server allows WhatsApp campaigns for admin staff only; for retailers it answers 403,
      // so WhatsApp is best-effort and the reminder still goes to the phone.
      await api.post('/whatsapp/campaigns/', {
        'template_name': late.isNotEmpty ? 'emi_overdue_warning' : 'emi_due_reminder',
        'segment': 'CUSTOM',
        'phone_numbers': [digitsOf(c.phone).length == 12 ? digitsOf(c.phone).substring(2) : digitsOf(c.phone)],
        'parameters': {
          'customer_name': c.name,
          'amount': rupees,
          'device_name': c.device.model,
          'due_date': next == null ? '' : shortDate(next.due),
          'payment_link': '',
        },
      }).catchError((_) => null);
      if (c.device.id.isNotEmpty) {
        final msg = late.isNotEmpty ? 'Your EMI of ₹$rupees is overdue. Please pay at ${profile.name} to avoid your phone being locked.' : 'Your EMI of ₹$rupees is due soon. Please pay at ${profile.name}.';
        await api.post('/devices/${c.device.id}/push-reminder/', {'message': msg}).catchError((_) => null);
        if (playAudio) await api.post('/devices/${c.device.id}/audio-reminder/', {'message': msg}).catchError((_) => null);
      }
      c.remindersSent += 1;
      notifyListeners();
      return;
    }
    await _delay(null, 600);
    c.remindersSent += 1;
    notifyListeners();
  }

  // =============== Keys (R-26, R-27) ===============

  /// POST /key-requests/ { device_type, os_type, quantity, notes } — to the retailer's parent.
  Future<void> requestKeys(int qty, String note) async {
    if (pendingKeyRequest != null) throw AppError('You already asked ${profile.parentName} for ${pendingKeyRequest!.qty} keys. Wait for an answer first.');
    if (qty <= 0) throw AppError('Enter how many keys you need');
    if (live) {
      await api.post('/key-requests/', {'device_type': 'MOBILE', 'os_type': 'ANDROID', 'quantity': qty, 'notes': note});
    } else {
      await _delay(null, 600);
    }
    pendingKeyRequest = KeyRequest(qty: qty, at: now, note: note);
    notifyListeners();
  }

  // =============== Notifications & support (R-21 → R-23) ===============

  void markAllRead() {
    for (final n in notifications) {
      n.unread = false;
    }
    if (live) api.post('/notifications/mark-all-read/').catchError((_) => null);
    notifyListeners();
  }

  /// No support-ticket API on the backend yet: requests stay on this phone for now.
  Future<SupportRequest> createSupportRequest({required String category, Customer? customer, required String description}) async {
    if (description.trim().length < 10) throw AppError('Describe the problem in a few words so support can help');
    await _delay(null, 600);
    final r = SupportRequest(
      id: 'SR-${2292 + supportRequests.length}',
      title: category == 'Other' ? description.trim().split('\n').first : category,
      subtitle: '${customer != null ? '${customer.name} · ${customer.device.model} · ' : ''}just now',
      status: RequestStatus.open,
      category: category,
      description: description.trim(),
    );
    supportRequests.insert(0, r);
    notifyListeners();
    return r;
  }

  void updateSettings(void Function(AppStore s) change) {
    change(this);
    notifyListeners();
  }
}

/// Short alias used across screens.
AppStore get store => AppStore.instance;
