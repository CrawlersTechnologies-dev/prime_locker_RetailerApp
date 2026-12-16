import 'package:flutter/material.dart';

import '../core/format.dart';
import 'models.dart';

/// Turns Prime Locker backend JSON into the app's models.
/// Field names follow the Django serializers (accounts, devices, emi, keys).
class LiveMapper {
  // ---------------- Primitive helpers ----------------

  static int toInt(dynamic v) {
    if (v is num) return v.round();
    return (double.tryParse('${v ?? ''}') ?? 0).round();
  }

  static double? toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse('$v');
  }

  static DateTime? toDate(dynamic v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();

  static String str(dynamic v) => v == null ? '' : '$v';

  static String? strOrNull(dynamic v) {
    final s = str(v).trim();
    return s.isEmpty ? null : s;
  }

  static String ago(dynamic v, DateTime now) {
    final d = toDate(v);
    if (d == null) return 'Never';
    final m = now.difference(d).inMinutes;
    if (m < 1) return 'Just now';
    if (m < 60) return '$m min ago';
    if (m < 1440) return '${(m / 60).round()} h ago';
    return '${(m / 1440).round()} days ago';
  }

  // ---------------- Look-up tables ----------------

  /// devices.models.LoanProvider
  static const loanProviders = <String, String>{
    'BAJAJ_FINANCE': 'Bajaj Finance',
    'TVS_CREDIT': 'TVS Credit',
    'HDB_FINANCIAL': 'HDB Financial Services',
    'IDFC_FIRST_BANK': 'IDFC FIRST Bank',
    'HOME_CREDIT': 'Home Credit',
    'DMI_FINANCE': 'DMI Finance',
    'POONAWALLA_FINCORP': 'Poonawalla Fincorp',
    'HDFC_BANK': 'HDFC Bank',
    'ICICI_BANK': 'ICICI Bank',
    'TATA_CAPITAL': 'Tata Capital',
    'AXIS_BANK': 'Axis Bank',
    'KOTAK_MAHINDRA_BANK': 'Kotak Mahindra Bank',
    'SBI': 'SBI',
    'CANARA_BANK': 'Canara Bank',
    'FEDERAL_BANK': 'Federal Bank',
    'INDUSIND_BANK': 'IndusInd Bank',
    'RETAILER_FINANCE': 'Retailer Finance',
    'OTHER_BANK_NBFC': 'Other Bank / NBFC',
    'NO_LOAN_CASH': 'No loan (cash)',
  };

  static String loanLabel(dynamic code, [dynamic other]) {
    final c = str(code);
    if (c == 'OTHER_BANK_NBFC' && strOrNull(other) != null) return str(other);
    return loanProviders[c] ?? (c.isEmpty ? '—' : c);
  }

  static const _modeLabel = {'CASH': 'Cash', 'UPI': 'UPI', 'CARD': 'Card', 'ONLINE_GATEWAY': 'Online'};
  static const modeCode = {'Cash': 'CASH', 'UPI': 'UPI', 'Card': 'CARD', 'Online': 'ONLINE_GATEWAY'};
  static String modeLabel(dynamic m) => _modeLabel[str(m)] ?? (str(m).isEmpty ? 'Cash' : str(m));

  /// App name in the app → Android package the device agent locks.
  static const appPackages = <String, String>{
    'WhatsApp': 'com.whatsapp',
    'Instagram': 'com.instagram.android',
    'YouTube': 'com.google.android.youtube',
    'Facebook': 'com.facebook.katana',
    'Snapchat': 'com.snapchat.android',
    'Telegram': 'org.telegram.messenger',
    'ShareChat': 'in.mohalla.sharechat',
    'Free Fire': 'com.dts.freefireth',
    'Chrome': 'com.android.chrome',
    'Play Store': 'com.android.vending',
    'Netflix': 'com.netflix.ninja',
    'Prime Video': 'com.amazon.amazonvideo.livingroom',
    'JioHotstar': 'in.startv.hotstar',
  };

  static String appNameOf(String pkg) {
    for (final e in appPackages.entries) {
      if (e.value == pkg) return e.key;
    }
    return pkg;
  }

  // ---------------- Models ----------------

  static DeviceType deviceType(Map<String, dynamic> d) {
    final cat = str(d['device_category']).toUpperCase();
    final os = str(d['os_type']).toUpperCase();
    if (cat == 'TV' || os == 'SMART_TV' || os == 'ANDROID_TV') return DeviceType.tv;
    if (os == 'IOS') return DeviceType.iphone;
    return DeviceType.android;
  }

  static Device device(Map<String, dynamic>? d, DateTime now) {
    if (d == null) {
      return Device(id: '', type: DeviceType.android, model: 'No device yet', imei1: '', released: true, online: false, lastSeen: 'Never', location: 'No location yet', uninstallProtection: false);
    }
    final status = str(d['status']).toUpperCase();
    final locked = status == 'LOCKED';
    final lat = toDouble(d['current_latitude']);
    final lng = toDouble(d['current_longitude']);
    var name = strOrNull(d['device_name']) ?? [str(d['brand']), str(d['model'])].where((s) => s.isNotEmpty).join(' ');
    // The server guesses the brand from the IMEI when it can't look the model up
    // ("Xiaomi / OnePlus / Realme Mobile"); that guess isn't a model name, so don't show it.
    if (name.contains('/')) name = 'Android phone';
    return Device(
      id: str(d['id']),
      type: deviceType(d),
      model: name.isEmpty ? 'Device' : name,
      imei1: str(d['imei']),
      imei2: strOrNull(d['secondary_imei']),
      locked: locked,
      online: d['is_online'] == true,
      released: status == 'UNENROLLED' || str(d['provider_status']).toUpperCase() == 'UNREGISTERED',
      cameraBlocked: d['camera_disabled'] == true,
      uninstallProtection: d['block_factory_reset'] == true,
      lockedApps: [for (final p in (d['locked_packages'] as List? ?? const [])) appNameOf('$p')],
      lastSeen: ago(d['last_online_at'], now),
      location: strOrNull(d['current_address']) ?? (lat != null && lng != null ? '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}' : 'No location yet'),
      lockedAt: locked ? toDate(d['updated_at']) : null,
      lockMode: (d['locked_packages'] as List? ?? const []).isNotEmpty || d['social_media_disabled'] == true ? LockMode.apps : LockMode.mobile,
      brand: str(d['brand']),
      lockProvider: strOrNull(d['lock_provider']) ?? 'OWN_AGENT',
      providerStatus: strOrNull(d['provider_status']),
      providerError: strOrNull(d['provider_error']),
      socialBlocked: d['social_media_disabled'] == true,
      offlineCode: strOrNull(d['offline_unlock_code']),
      offlineCodeExpires: toDate(d['offline_code_expires_at']),
      latitude: lat,
      longitude: lng,
      wallpaperUrl: strOrNull(d['custom_wallpaper_url']),
      lockMessage: strOrNull(d['lock_message']),
      battery: d['battery_level'] == null ? null : toInt(d['battery_level']),
      qrCodeUrl: strOrNull(d['qr_code_url']) ?? strOrNull(d['qr_code_data']),
      dpcQr: strOrNull(d['qr_test_dpc']) ?? strOrNull((d['qr_codes'] as Map?)?['qr_test_dpc']),
      serviceAppQr: strOrNull(d['qr_service_app']) ?? strOrNull((d['qr_codes'] as Map?)?['qr_service_app']),
      runningDeviceQr: strOrNull(d['qr_running_device']) ?? strOrNull((d['qr_codes'] as Map?)?['qr_running_device']),
      appHidden: d['hide_application'] == true,
      serverActivated: d.containsKey('is_activated') ? (d['is_activated'] == true || status == 'ACTIVE' || status == 'LOCKED') : null,
      simDetails: _simDetails(d['sim_details']),
    );
  }

  /// Public parser for the dedicated GET /devices/{id}/sim-details/ endpoint, whose body is the
  /// same shape as the embedded sim_details block.
  static SimDetails? parseSimDetails(dynamic raw) => _simDetails(raw);

  /// Parses the backend's structured sim_details block (null when the phone hasn't reported SIM).
  static SimDetails? _simDetails(dynamic raw) {
    if (raw is! Map) return null;
    SimSlot? slot(dynamic s) {
      if (s is! Map) return null;
      return SimSlot(
        slot: toInt(s['slot']),
        carrier: strOrNull(s['carrier']),
        phoneNumber: strOrNull(s['phone_number']),
        iccid: strOrNull(s['iccid']),
        status: strOrNull(s['status']),
      );
    }

    final hist = <SimChange>[];
    for (final h in (raw['sim_history'] as List? ?? const [])) {
      if (h is! Map) continue;
      final prev = (h['previous_sim'] as Map?) ?? const {};
      final nw = (h['new_sim'] as Map?) ?? const {};
      hist.add(SimChange(
        timestamp: strOrNull(h['timestamp']),
        previousOperator: strOrNull(prev['operator']),
        previousNumber: strOrNull(prev['number']),
        newOperator: strOrNull(nw['operator']),
        newNumber: strOrNull(nw['number']),
        reason: strOrNull(h['reason']),
      ));
    }

    return SimDetails(
      hasSim: raw['has_sim'] == true,
      isDualSim: raw['is_dual_sim'] == true,
      simChanged: raw['sim_changed'] == true,
      changedAt: strOrNull(raw['sim_change_detected_at']),
      totalChanges: toInt(raw['total_sim_changes']),
      slot1: slot(raw['slot_1']),
      slot2: slot(raw['slot_2']),
      history: hist,
    );
  }

  static Installment installment(Map<String, dynamic> i, DateTime now) {
    final due = toDate(i['due_date']) ?? now;
    final paidOn = toDate(i['collection_date']);
    final s = str(i['status']).toUpperCase();
    InstallmentStatus status;
    if (s == 'PAID') {
      status = paidOn != null && paidOn.isAfter(DateTime(due.year, due.month, due.day, 23, 59, 59)) ? InstallmentStatus.paidLate : InstallmentStatus.paid;
    } else if (s == 'OVERDUE' || daysBetween(due, now) > 0) {
      status = InstallmentStatus.overdue;
    } else {
      status = InstallmentStatus.upcoming;
    }
    return Installment(
      n: toInt(i['installment_number']),
      due: due,
      amount: toInt(i['amount']),
      status: status,
      paidOn: s == 'PAID' ? paidOn : null,
      id: i['id'] is int ? i['id'] as int : int.tryParse(str(i['id'])),
      serverLateFee: toInt(i['late_fee']),
      mode: strOrNull(i['payment_mode']),
      paidAmount: i['paid_amount'] == null ? null : toInt(i['paid_amount']),
    );
  }

  static Emi emi(Map<String, dynamic>? k, List<Installment>? schedule, DateTime now) {
    if (k == null) return Emi.none();
    final first = toDate(k['first_emi_date']) ?? (schedule != null && schedule.isNotEmpty ? schedule.first.due : now);
    final months = toInt(k['tenure_months']) > 0 ? toInt(k['tenure_months']) : (schedule?.length ?? 0);
    // Fast path: when the full schedule isn't fetched (startup / list loads), rebuild which
    // installments are paid from paid_installments_count. This keeps Home totals and customer
    // status correct without one /schedule/ API call per contract. The exact paid dates are
    // filled in lazily (emi.server) when the EMI schedule screen is opened.
    Map<int, DateTime>? paidOn;
    if (schedule == null) {
      final paidCount = toInt(k['paid_installments_count']);
      if (paidCount > 0 && months > 0) {
        paidOn = {
          for (var n = 1; n <= paidCount && n <= months; n++)
            n: DateTime(first.year, first.month + n - 1, first.day),
        };
      }
    }
    return Emi(
      price: toInt(k['total_amount']),
      down: toInt(k['down_payment']),
      months: months,
      firstDue: first,
      contractId: str(k['id']),
      serverAmount: k['monthly_emi_amount'] == null ? null : toInt(k['monthly_emi_amount']),
      server: schedule,
      paidOn: paidOn,
      status: strOrNull(k['status']),
      mandateStatus: strOrNull(k['mandate_status']),
      mandateUrl: strOrNull(k['mandate_auth_url']),
      mandateUmrn: strOrNull(k['mandate_umrn']),
      agreementUrl: strOrNull(k['agreement_url']),
    );
  }

  static Customer customer(Map<String, dynamic> c, {Map<String, dynamic>? device, Map<String, dynamic>? contract, List<Installment>? schedule, required DateTime now, int index = 0}) {
    final name = strOrNull(c['name']) ?? strOrNull(c['full_name']) ?? [str(c['first_name']), str(c['last_name'])].where((s) => s.isNotEmpty).join(' ');
    final dev = LiveMapper.device(device, now);
    return Customer(
      id: str(c['id']),
      name: name.isEmpty ? 'Customer' : name,
      phone: str(c['mobile_number']).isEmpty ? '—' : formatMobile(str(c['mobile_number'])),
      altPhone: strOrNull(c['alternate_mobile_number']) == null ? null : formatMobile(str(c['alternate_mobile_number'])),
      address: [str(c['address']), str(c['city'])].where((s) => s.isNotEmpty).join(', '),
      device: dev,
      emi: emi(contract, schedule, now),
      since: toDate(device?['created_at']) ?? toDate(c['date_joined']) ?? now,
      avatar: index % 4,
      photoUrl: strOrNull(c['customer_photo']),
      signatureUrl: strOrNull(c['customer_signature']),
      loanBy: device == null ? '—' : loanLabel(device['loan_provider'], device['loan_provider_other']),
      customerCode: strOrNull(c['customer_code']) ?? (str(c['id']).isEmpty ? '' : 'PR-${str(c['id']).padLeft(4, '0')}'),
      canEditServer: c.containsKey('can_edit') ? c['can_edit'] == true : null,
    );
  }

  /// Paid installments → receipts (REC-000123 = installment id, as in the admin panel).
  static List<Payment> payments(Customer c) {
    final list = <Payment>[];
    for (final i in c.emi.server ?? const <Installment>[]) {
      if (!i.isPaid || i.id == null) continue;
      final paid = i.paidAmount ?? i.amount;
      list.add(Payment(
        id: 'REC-${i.id.toString().padLeft(6, '0')}',
        customerId: c.id,
        installments: [i.n],
        amount: paid,
        lateFee: paid > i.amount ? paid - i.amount : 0,
        mode: modeLabel(i.mode),
        at: i.paidOn ?? i.due,
      ));
    }
    return list;
  }

  static StoreProfile profile(Map<String, dynamic> me) {
    final parent = (me['parent'] as Map?)?.cast<String, dynamic>();
    final owner = strOrNull(me['name']) ?? [str(me['first_name']), str(me['last_name'])].where((s) => s.isNotEmpty).join(' ');
    return StoreProfile(
      name: strOrNull(me['business_name']) ?? (owner.isEmpty ? 'My store' : owner),
      owner: owner,
      mobile: str(me['mobile_number']).isEmpty ? '' : formatMobile(str(me['mobile_number'])),
      city: str(me['city']),
      parentName: strOrNull(parent?['business_name']) ?? strOrNull(parent?['name']) ?? 'your distributor',
    );
  }

  static AppNotification notification(Map<String, dynamic> n, DateTime now) {
    final type = str(n['notification_type']).toUpperCase();
    final at = toDate(n['created_at']) ?? now;
    final (IconData icon, Tone tone) = switch (type) {
      'DEVICE_LOCK' => (Icons.lock_outline_rounded, Tone.bad),
      'DEVICE_UNLOCK' => (Icons.lock_open_rounded, Tone.ok),
      'PAYMENT_RECEIVED' => (Icons.payments_outlined, Tone.ok),
      'OVERDUE_ALERT' => (Icons.warning_amber_rounded, Tone.warn),
      'KEY_REQUEST' || 'KEY_REQUEST_APPROVED' || 'KEY_REQUEST_REJECTED' => (Icons.vpn_key_outlined, Tone.info),
      _ => (Icons.notifications_none_rounded, Tone.info),
    };
    return AppNotification(
      id: str(n['id']),
      title: str(n['title']),
      body: str(n['message']),
      time: daysBetween(at, now) == 0 ? clock(at) : dayMonth(at),
      icon: icon,
      tone: tone,
      today: daysBetween(at, now) == 0,
      unread: n['is_read'] != true,
    );
  }
}
