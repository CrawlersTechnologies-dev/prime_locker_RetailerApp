import 'package:flutter/material.dart';

import '../core/format.dart';

enum DeviceType { android, iphone, tv }

extension DeviceTypeX on DeviceType {
  String get label => switch (this) {
        DeviceType.android => 'Android',
        DeviceType.iphone => 'iPhone',
        DeviceType.tv => 'Smart TV',
      };

  /// "phone" / "TV" — used in sentences.
  String get noun => this == DeviceType.tv ? 'TV' : 'phone';

  IconData get icon => this == DeviceType.tv ? Icons.tv_rounded : Icons.phone_android_rounded;
}

/// How the device is enrolled. Picked before adding the customer.
///
/// * [newMobile]: a sealed or factory-reset phone. The phone scans the Prime QR
///   on its welcome screen (Android Enterprise / Apple Business Manager).
/// * [runningMobile]: a phone already in use, so no reset. The customer installs the
///   Prime Locker app, it shows a pairing QR, and the retailer scans that.
/// * [tv]: smart TVs always use the running-device scan.
enum EnrolMode { newMobile, runningMobile, tv }

extension EnrolModeX on EnrolMode {
  String get label => switch (this) {
        EnrolMode.newMobile => 'New mobile',
        EnrolMode.runningMobile => 'Running mobile',
        EnrolMode.tv => 'Smart TV',
      };

  String get subtitle => switch (this) {
        EnrolMode.newMobile => 'Sealed box or factory reset. The phone scans the Prime QR.',
        EnrolMode.runningMobile => 'Already in use, no reset. You scan the QR in the app.',
        EnrolMode.tv => 'Android TV or Google TV. You scan the QR on the TV.',
      };

  IconData get icon => switch (this) {
        EnrolMode.newMobile => Icons.add_to_home_screen_rounded,
        EnrolMode.runningMobile => Icons.phonelink_setup_rounded,
        EnrolMode.tv => Icons.connected_tv_rounded,
      };

  /// true: the retailer's app opens the camera and scans the device.
  /// false: the device scans the QR shown in the retailer's app.
  bool get retailerScans => this != EnrolMode.newMobile;

  DeviceType get defaultType => this == EnrolMode.tv ? DeviceType.tv : DeviceType.android;
}

/// What gets locked when the EMI is late or the retailer locks the device.
/// The retailer picks it per customer (client requirement).
enum LockMode { mobile, apps }

extension LockModeX on LockMode {
  String get label => this == LockMode.mobile ? 'Mobile lock' : 'Apps lock';

  String description(String noun) => this == LockMode.mobile
      ? 'Locks the whole $noun. Only emergency calls work.'
      : 'Locks only the apps you choose. Calls and everything else keep working.';
}

/// Apps the retailer can lock with Apps lock, by device type.
// TODO(api): the device agent reports the installed apps; use that list instead.
List<String> lockableAppsFor(DeviceType t) => t == DeviceType.tv
    ? const ['YouTube', 'Netflix', 'Prime Video', 'JioHotstar', 'Play Store']
    : const ['WhatsApp', 'Instagram', 'YouTube', 'Facebook', 'Snapchat', 'Telegram', 'ShareChat', 'Free Fire', 'Chrome', 'Play Store'];

/// Badge colour family.
enum Tone { ok, bad, warn, mute, info }

class Device {
  Device({
    required this.id,
    required this.type,
    required this.model,
    required this.imei1,
    this.imei2,
    this.locked = false,
    this.online = true,
    this.alert,
    this.released = false,
    this.cameraBlocked = false,
    this.uninstallProtection = true,
    List<String>? lockedApps,
    this.lastSeen = 'Just now',
    this.location = 'Main Road, Talikota',
    this.lockedAt,
    this.lockMode = LockMode.mobile,
    this.brand = '',
    this.lockProvider = 'OWN_AGENT',
    this.providerStatus,
    this.providerError,
    this.socialBlocked = false,
    this.offlineCode,
    this.offlineCodeExpires,
    this.latitude,
    this.longitude,
    this.wallpaperUrl,
    this.lockMessage,
    this.battery,
    this.qrCodeUrl,
    this.dpcQr,
    this.serviceAppQr,
    this.runningDeviceQr,
    this.appHidden = false,
    this.serverActivated,
    this.simDetails,
  }) : lockedApps = lockedApps ?? [];

  final String id;
  final DeviceType type;
  final String model;
  final String imei1;
  final String? imei2;
  bool locked;
  bool online;
  String? alert; // e.g. "SIM changed", "Tamper attempt"
  bool released; // EMI closed and controls removed
  bool cameraBlocked;
  bool uninstallProtection;
  List<String> lockedApps;
  String lastSeen;
  String location;
  DateTime? lockedAt;

  /// Mobile lock (whole device) or Apps lock (only [lockedApps]).
  LockMode lockMode;

  // ---- From the backend (GET /devices/:id/) ----
  String brand;

  /// ROCKETPAY (DLC), PARTNER_MDM (6-tap QR), OWN_AGENT, APPLE_MDM or NONE.
  String lockProvider;

  /// RocketPay's last status: ENROLLED, LOCKED, UNLOCKED, FAILED, TAMPERED.
  String? providerStatus;
  String? providerError;
  bool socialBlocked;
  String? offlineCode;
  DateTime? offlineCodeExpires;
  double? latitude;
  double? longitude;
  String? wallpaperUrl;
  String? lockMessage;
  int? battery;

  /// Partner MDM: the Android Enterprise setup QR (6 taps on the welcome screen, then scan).
  String? qrCodeUrl;

  /// The REAL device-owner DPC enrolment QR (qr_test_dpc) — scanned on the factory-reset
  /// welcome screen after the 6–7 tap. This is the correct Step-1 QR for a new device.
  String? dpcQr;

  /// Service App setup QR (new device) and running-device QR, from the MDM provider.
  String? serviceAppQr;
  String? runningDeviceQr;

  /// Partner MDM: the locker app's icon is hidden on the customer's phone.
  bool appHidden;

  /// The server's own answer (device.is_activated / status ACTIVE or LOCKED). Null on an older
  /// server that doesn't send it; then the app works it out from the provider status.
  bool? serverActivated;

  /// Structured SIM info + change history (backend sim_details). Null until the phone reports it.
  SimDetails? simDetails;

  /// Client status rule: Inactive until the phone is set up with its lock provider (the retailer
  /// can still edit the customer); Active after that (no edits); Uninstalled once released after
  /// the last EMI.
  bool get activated => released
      ? false
      : serverActivated ?? (!waitingForPhone && lockProvider != 'APPLE_MDM' && lockProvider != 'NONE');
  bool get inactive => !released && !activated;

  bool get viaRocketPay => lockProvider == 'ROCKETPAY';
  bool get viaPartnerMdm => lockProvider == 'PARTNER_MDM';
  bool get providerFailed => providerStatus == 'FAILED';

  /// RocketPay key created but the phone hasn't connected yet (DLC installs itself once online).
  /// Partner MDM: registered, but the phone hasn't scanned the setup QR yet.
  bool get waitingForPhone => (viaRocketPay || viaPartnerMdm) && (providerStatus == 'PENDING' || providerStatus == 'CREATED');

  /// Apps the retailer can lock, by device type.
  List<String> get lockableApps => lockableAppsFor(type);

  /// "…448210" for phones with IMEI, "SN …Q7KD" otherwise.
  String get ref => type == DeviceType.android ? lastDigits(imei1) : 'SN ${lastDigits(imei1, 4)}';

  String get idLabel => type == DeviceType.android ? 'IMEI' : 'Serial';

  /// One status for lists: released → alert → locked → online/offline.
  (String, Tone) get status {
    if (released) return ('Released', Tone.mute);
    if (alert != null) return (alert!, Tone.warn);
    if (locked) return ('Locked', Tone.bad);
    return online ? ('Online', Tone.ok) : ('Offline', Tone.mute);
  }
}

enum InstallmentStatus { paid, paidLate, overdue, upcoming }

class Installment {
  const Installment({required this.n, required this.due, required this.amount, required this.status, this.paidOn, this.id, this.serverLateFee, this.mode, this.paidAmount});

  final int n;
  final DateTime due;
  final int amount;
  final InstallmentStatus status;
  final DateTime? paidOn;

  /// Backend installment id (POST /emi-installments/:id/record-payment/). Null in demo mode.
  final int? id;

  /// Late fee worked out by the server (late_fee). Null in demo mode.
  final int? serverLateFee;
  final String? mode;
  final int? paidAmount;

  bool get isPaid => status == InstallmentStatus.paid || status == InstallmentStatus.paidLate;
  int get lateFee => serverLateFee ?? (status == InstallmentStatus.overdue || status == InstallmentStatus.paidLate ? Emi.lateFeePerInstallment : 0);
  int get total => amount + lateFee;
}

class Emi {
  Emi({
    required this.price,
    required this.down,
    required this.months,
    required this.firstDue,
    this.graceDays = 3,
    this.autoLock = true,
    Map<int, DateTime>? paidOn,
    this.contractId,
    this.serverAmount,
    this.server,
    this.status,
    this.mandateStatus,
    this.mandateUrl,
    this.mandateUmrn,
    this.agreementUrl,
  }) : paidOn = paidOn ?? {};

  /// No EMI set up yet (customer and device enrolled only).
  factory Emi.none() => Emi(price: 0, down: 0, months: 0, firstDue: DateTime(2000));

  // ---- From the backend ----
  /// CustomerEMIContract id.
  final String? contractId;

  /// monthly_emi_amount from the server.
  final int? serverAmount;

  /// The schedule from GET /emi-contracts/:id/schedule/. When set it replaces the local maths.
  List<Installment>? server;

  /// ACTIVE, LOCKED, COMPLETED, DRAFT…
  final String? status;

  /// Cashfree UPI AutoPay: NOT_CREATED, PENDING_AUTH, ACTIVE, FAILED, CANCELLED.
  String? mandateStatus;

  /// Link the customer opens (or scans) to approve UPI AutoPay.
  String? mandateUrl;
  String? mandateUmrn;

  /// Hosted PDF of the signed customer EMI agreement (from the contract).
  String? agreementUrl;

  bool get exists => months > 0;

  /// TODO(api): comes from Settings on the server. ₹50 per late installment (A-21).
  static const lateFeePerInstallment = 50;

  final int price;
  final int down;
  final int months;
  final DateTime firstDue;
  final int graceDays;
  final bool autoLock;

  /// Installment number → date it was paid.
  final Map<int, DateTime> paidOn;

  int get financed => price - down;

  /// Rounded up to the rupee, so the last one can be a few rupees over.
  int get amount => serverAmount ?? (months > 0 ? (financed / months).ceil() : 0);

  int get paidCount => server != null ? server!.where((i) => i.isPaid).length : paidOn.length;
  bool get closed => status == 'COMPLETED' || paidCount >= months;
  int get outstanding {
    if (closed) return 0;
    if (server != null) return server!.where((i) => !i.isPaid).fold(0, (s, i) => s + i.amount);
    final left = financed - paidCount * amount;
    return left < 0 ? 0 : left;
  }

  DateTime dueDate(int n) => DateTime(firstDue.year, firstDue.month + n - 1, firstDue.day);

  List<Installment> schedule(DateTime today) {
    if (server != null) return server!;
    return List.generate(months, (i) {
      final n = i + 1;
      final due = dueDate(n);
      final paid = paidOn[n];
      InstallmentStatus status;
      if (paid != null) {
        status = paid.isAfter(due.add(const Duration(days: 1))) ? InstallmentStatus.paidLate : InstallmentStatus.paid;
      } else if (daysBetween(due, today) > 0) {
        status = InstallmentStatus.overdue;
      } else {
        status = InstallmentStatus.upcoming;
      }
      return Installment(n: n, due: due, amount: amount, status: status, paidOn: paid);
    });
  }
}

enum CustomerStatus { overdue, dueSoon, onTrack, closed }

extension CustomerStatusX on CustomerStatus {
  String get label => switch (this) {
        CustomerStatus.overdue => 'Overdue',
        CustomerStatus.dueSoon => 'Due soon',
        CustomerStatus.onTrack => 'On track',
        CustomerStatus.closed => 'Closed',
      };

  Tone get tone => switch (this) {
        CustomerStatus.overdue => Tone.bad,
        CustomerStatus.dueSoon => Tone.warn,
        CustomerStatus.onTrack => Tone.ok,
        CustomerStatus.closed => Tone.mute,
      };
}

class Customer {
  Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.altPhone,
    this.address = '',
    required this.device,
    required this.emi,
    required this.since,
    this.avatar = 0,
    this.remindersSent = 0,
    this.photoUrl,
    this.signatureUrl,
    this.loanBy = '',
    this.customerCode = '',
    this.canEditServer,
  });

  final String id;
  final String name;
  final String phone;
  final String? altPhone;
  final String address;
  final Device device;
  final Emi emi;
  final DateTime since;
  final int avatar; // index into SoftTone.avatars
  int remindersSent;

  /// Protected media URLs (load with ApiClient.authHeader).
  final String? photoUrl;
  final String? signatureUrl;

  /// Finance company, e.g. "Bajaj Finance" (device.loan_provider).
  final String loanBy;

  /// Short Customer ID the customer types into the customer app (e.g. PR-6327).
  final String customerCode;

  /// Server's can_edit flag: retailer may edit details until the phone is activated. Null on an
  /// older server; then the app falls back to [inactive].
  final bool? canEditServer;

  /// Whether the retailer can still edit this customer's details.
  bool get canEdit => canEditServer ?? device.inactive;

  bool get hasEmi => emi.exists;

  String get initials => initialsOf(name);
  String get firstName => name.split(' ').first;

  CustomerStatus status(DateTime today) {
    if (!emi.exists || emi.closed) return CustomerStatus.closed;
    final s = emi.schedule(today);
    if (s.any((i) => i.status == InstallmentStatus.overdue)) return CustomerStatus.overdue;
    final next = s.firstWhere((i) => !i.isPaid);
    return daysBetween(today, next.due) <= 7 ? CustomerStatus.dueSoon : CustomerStatus.onTrack;
  }

  List<Installment> overdue(DateTime today) =>
      emi.schedule(today).where((i) => i.status == InstallmentStatus.overdue).toList();

  /// Next unpaid installment, or null when fully paid.
  Installment? nextUnpaid(DateTime today) {
    for (final i in emi.schedule(today)) {
      if (!i.isPaid) return i;
    }
    return null;
  }

  int daysLate(DateTime today) {
    final o = overdue(today);
    return o.isEmpty ? 0 : daysBetween(o.first.due, today);
  }

  /// Overdue installments + their late fees.
  int overdueAmount(DateTime today) => overdue(today).fold(0, (sum, i) => sum + i.total);

  /// Short line under the name in lists: "Galaxy A15 · 15 days late".
  String summary(DateTime today) {
    final s = status(today);
    final model = device.model;
    if (!hasEmi) return '$model · no EMI yet';
    switch (s) {
      case CustomerStatus.closed:
        return '$model · paid in full';
      case CustomerStatus.overdue:
        final d = daysLate(today);
        return '$model · $d ${d == 1 ? 'day' : 'days'} late';
      case CustomerStatus.dueSoon:
      case CustomerStatus.onTrack:
        final next = nextUnpaid(today)!;
        return '$model · ${emi.paidCount == 0 ? 'first due' : 'due'} ${dayMonth(next.due)}';
    }
    // ignore: dead_code
    return model;
  }
}

class Payment {
  Payment({
    required this.id,
    required this.customerId,
    required this.installments,
    required this.amount,
    required this.lateFee,
    required this.mode,
    required this.at,
    this.reference,
    this.unlocked = false,
    this.isDownPayment = false,
  });

  final String id; // receipt number, e.g. PL-10483
  final String customerId;
  final List<int> installments;
  final int amount;
  final int lateFee;
  final String mode; // Cash, UPI, Card, Online
  final DateTime at;
  final String? reference;
  final bool unlocked;
  final bool isDownPayment;

  String get forLabel {
    if (isDownPayment) return 'Down payment';
    final base = installments.length == 1
        ? 'Installment ${installments.first}'
        : 'Installments ${installments.first}–${installments.last}';
    return lateFee > 0 ? '$base + late fee' : base;
  }
}

class AppNotification {
  AppNotification({required this.title, required this.body, required this.time, required this.icon, required this.tone, this.today = true, this.unread = false, this.id});

  /// Backend notification id (null in demo mode).
  final String? id;

  final String title;
  final String body;
  final String time;
  final IconData icon;
  final Tone tone;
  final bool today;
  bool unread;
}

enum RequestStatus { open, inProgress, resolved }

class SupportRequest {
  SupportRequest({required this.id, required this.title, required this.subtitle, required this.status, this.category = 'Other', this.description = ''});

  final String id;
  final String title;
  final String subtitle;
  RequestStatus status;
  final String category;
  final String description;
}

class KeyEntry {
  KeyEntry({required this.title, required this.subtitle, required this.qty});

  final String title;
  final String subtitle;
  final int qty; // +50 received, -1 used
}

class KeyRequest {
  KeyRequest({required this.qty, required this.at, this.note = ''});

  final int qty;
  final DateTime at;
  final String note;
}

/// App banner from the panel (GET /banners/ — active ones for retailers).
/// One physical SIM slot, from the backend's sim_details.slot_1 / slot_2.
class SimSlot {
  const SimSlot({required this.slot, this.carrier, this.phoneNumber, this.iccid, this.status});

  final int slot;
  final String? carrier;
  final String? phoneNumber;
  final String? iccid;
  final String? status; // INSERTED, ABSENT, …

  bool get present => (carrier != null && carrier!.trim().isNotEmpty) || (status != null && status!.toUpperCase() == 'INSERTED');
}

/// One entry in the SIM change history.
class SimChange {
  const SimChange({this.timestamp, this.previousOperator, this.previousNumber, this.newOperator, this.newNumber, this.reason});

  final String? timestamp;
  final String? previousOperator;
  final String? previousNumber;
  final String? newOperator;
  final String? newNumber;
  final String? reason;
}

/// Structured SIM info + anti-fraud change tracking (backend sim_details).
class SimDetails {
  SimDetails({
    required this.hasSim,
    required this.isDualSim,
    required this.simChanged,
    this.changedAt,
    this.totalChanges = 0,
    this.slot1,
    this.slot2,
    this.history = const [],
  });

  final bool hasSim;
  final bool isDualSim;
  bool simChanged; // mutable so the badge can clear after acknowledge
  final String? changedAt;
  final int totalChanges;
  final SimSlot? slot1;
  final SimSlot? slot2;
  final List<SimChange> history;
}

class AppBanner {
  const AppBanner({required this.id, required this.title, required this.imageUrl, this.link, this.isPopup = false});

  final String id;
  final String title;
  final String imageUrl;
  final String? link;

  /// When true, the admin wants this banner shown as an offer popup when the app opens
  /// (panel → App banners → "Show as popup"). Backed by `is_popup` from GET /banners/.
  final bool isPopup;
}

class PromoBanner {
  const PromoBanner({required this.tag, required this.title, required this.body, required this.cta, required this.colors});

  final String tag;
  final String title;
  final String body;
  final String cta;
  final List<Color> colors;
}

class StoreProfile {
  StoreProfile({required this.name, required this.owner, required this.mobile, required this.city, required this.parentName});

  final String name;
  final String owner;
  final String mobile;
  final String city;
  final String parentName; // sub distributor that sends keys
}

/// Everything collected across the 3-step "New customer" flow (R-03 → R-04 → R-08 → R-09).
class EnrolDraft {
  EnrolDraft({this.mode = EnrolMode.newMobile}) : type = mode.defaultType;

  EnrolMode mode;
  String name = '';
  String phone = '';
  String altPhone = '';
  String address = '';
  bool idFront = false;
  bool idBack = false;
  bool consent = true;

  DeviceType type;
  String model = '';
  String imei1 = '';
  String imei2 = '';
  int price = 0;

  int down = 0;
  int months = 12;
  DateTime? firstDue;
  bool autoLock = true;
  LockMode lockMode = LockMode.mobile;
  List<String> lockedApps = [];

  int get financed => price - down;
  int get monthly => months > 0 ? (financed / months).ceil() : 0;
}
