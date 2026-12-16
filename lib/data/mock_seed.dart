import 'package:flutter/material.dart';

import 'models.dart';

/// Mock data matching the retailer app designs (Sri Mobiles, Talikota).
DateTime _d(int y, int m, int d, [int h = 11, int min = 0]) => DateTime(y, m, d, h, min);

/// Paid-on dates for installments 1..[count], each paid on its due date (one day early for variety).
Map<int, DateTime> _paid(DateTime firstDue, int count, {Map<int, DateTime> overrides = const {}}) {
  final map = <int, DateTime>{};
  for (var n = 1; n <= count; n++) {
    final due = DateTime(firstDue.year, firstDue.month + n - 1, firstDue.day, 12);
    map[n] = overrides[n] ?? (n.isOdd ? due.subtract(const Duration(days: 1)) : due);
  }
  return map;
}

final mockStore = StoreProfile(
  name: 'Sri Mobiles',
  owner: 'Mahesh Patil',
  mobile: '+91 94481 20334',
  city: 'Talikota',
  parentName: 'Talikota Traders',
);

List<Customer> seedCustomers() {
  final raviFirst = _d(2026, 4, 12);
  return [
    Customer(
      id: 'c1', name: 'Ravi Kulkarni', phone: '+91 98450 12345', altPhone: '+91 94490 22811', address: 'Ward 3, Talikota',
      since: _d(2026, 3, 14), avatar: 0, remindersSent: 5,
      device: Device(id: 'dv1', type: DeviceType.android, model: 'Galaxy A15', imei1: '358829103448210', imei2: '358829103448228',
          locked: true, online: true, cameraBlocked: true, lockedApps: ['WhatsApp', 'Instagram'], lastSeen: '4 min ago',
          location: 'Main Road, Talikota', lockedAt: _d(2026, 9, 15, 0, 5)),
      emi: Emi(price: 17999, down: 3299, months: 12, firstDue: raviFirst,
          paidOn: _paid(raviFirst, 5, overrides: {3: _d(2026, 6, 15, 10, 20)})),
    ),
    Customer(
      id: 'c2', name: 'Imran Shaikh', phone: '+91 90080 44120', address: 'Station Road, Talikota',
      since: _d(2026, 3, 15), avatar: 1, remindersSent: 4,
      device: Device(id: 'dv2', type: DeviceType.iphone, model: 'iPhone 13', imei1: 'F2LXQ7KD', lastSeen: '12 min ago', location: 'Station Road, Talikota'),
      emi: Emi(price: 49999, down: 8599, months: 12, firstDue: _d(2026, 4, 15), paidOn: _paid(_d(2026, 4, 15), 5)),
    ),
    Customer(
      id: 'c3', name: 'Mahadev Koti', phone: '+91 99860 11873', address: 'Bus Stand Road, Talikota',
      since: _d(2026, 2, 17), avatar: 2, remindersSent: 4,
      device: Device(id: 'dv3', type: DeviceType.android, model: 'Vivo T3', imei1: '862310045110934', locked: true, lastSeen: '1 h ago', lockedAt: _d(2026, 9, 20, 0, 5)),
      emi: Emi(price: 15990, down: 1000, months: 10, firstDue: _d(2026, 3, 17), paidOn: _paid(_d(2026, 3, 17), 6)),
    ),
    Customer(
      id: 'c4', name: 'Sunita Biradar', phone: '+91 97411 62209', address: 'Ward 6, Talikota',
      since: _d(2026, 1, 19), avatar: 3, remindersSent: 3,
      device: Device(id: 'dv4', type: DeviceType.android, model: 'Oppo A79', imei1: '861774020384120', lastSeen: '20 min ago'),
      emi: Emi(price: 24588, down: 3000, months: 12, firstDue: _d(2026, 2, 19), paidOn: _paid(_d(2026, 2, 19), 7)),
    ),
    Customer(
      id: 'c5', name: 'Yallappa Pujar', phone: '+91 96112 70385', address: 'Bilebhavi, Talikota',
      since: _d(2025, 12, 21), avatar: 0, remindersSent: 3,
      device: Device(id: 'dv5', type: DeviceType.android, model: 'Redmi 13C', imei1: '868120443770215', locked: true, lockMode: LockMode.apps, lockedApps: ['WhatsApp', 'Instagram', 'YouTube'], lastSeen: '35 min ago', lockedAt: _d(2026, 9, 25, 0, 5)),
      emi: Emi(price: 21900, down: 3000, months: 9, firstDue: _d(2026, 1, 21), paidOn: _paid(_d(2026, 1, 21), 8)),
    ),
    Customer(
      id: 'c6', name: 'Nandini K.', phone: '+91 88840 72311', address: 'Ward 1, Talikota',
      since: _d(2026, 3, 23), avatar: 1, remindersSent: 2,
      device: Device(id: 'dv6', type: DeviceType.android, model: 'Galaxy M15', imei1: '357721096551908', lastSeen: '2 h ago'),
      emi: Emi(price: 9999, down: 1899, months: 6, firstDue: _d(2026, 4, 23), paidOn: _paid(_d(2026, 4, 23), 5)),
    ),
    Customer(
      id: 'c7', name: 'Anil Jadhav', phone: '+91 97411 50912', address: 'Ward 9, Talikota',
      since: _d(2026, 3, 2), avatar: 2,
      device: Device(id: 'dv7', type: DeviceType.android, model: 'Redmi Note 13', imei1: '869001237662017', lastSeen: 'Just now'),
      emi: Emi(price: 20999, down: 2399, months: 12, firstDue: _d(2026, 4, 2), paidOn: _paid(_d(2026, 4, 2), 6)),
    ),
    Customer(
      id: 'c8', name: 'Girish Desai', phone: '+91 99012 44810', address: 'Market Road, Talikota',
      since: _d(2026, 5, 30), avatar: 3,
      device: Device(id: 'dv8', type: DeviceType.android, model: 'Vivo Y18', imei1: '864400902902990', lastSeen: '6 min ago'),
      emi: Emi(price: 12990, down: 1300, months: 9, firstDue: _d(2026, 6, 30), paidOn: _paid(_d(2026, 6, 30), 3)),
    ),
    Customer(
      id: 'c9', name: 'Pooja Angadi', phone: '+91 96860 33018', address: 'Ward 7, Near Bus Stand, Talikota 586214',
      since: _d(2026, 9, 26), avatar: 3,
      device: Device(id: 'dv9', type: DeviceType.android, model: 'Redmi Note 13', imei1: '864400902902214', lastSeen: 'Just now'),
      emi: Emi(price: 16499, down: 2549, months: 9, firstDue: _d(2026, 10, 26)),
    ),
    Customer(
      id: 'c10', name: 'Basavaraj Hugar', phone: '+91 94812 30766', address: 'Ward 4, Talikota',
      since: _d(2026, 9, 24), avatar: 1,
      device: Device(id: 'dv10', type: DeviceType.android, model: 'Vivo Y28', imei1: '862203551551308', online: false, lastSeen: '3 days ago'),
      emi: Emi(price: 13999, down: 2999, months: 10, firstDue: _d(2026, 10, 24)),
    ),
    Customer(
      id: 'c11', name: 'Shabana Nadaf', phone: '+91 99012 66340', address: 'Ward 5, Talikota',
      since: _d(2026, 9, 21), avatar: 0,
      device: Device(id: 'dv11', type: DeviceType.android, model: 'Galaxy M15', imei1: '357721096117406', alert: 'SIM changed', lastSeen: '26 min ago'),
      emi: Emi(price: 15499, down: 1111, months: 12, firstDue: _d(2026, 10, 21)),
    ),
    Customer(
      id: 'c12', name: 'Anita Kulkarni', phone: '+91 98443 02281', address: 'Talikota',
      since: _d(2025, 9, 9), avatar: 2,
      device: Device(id: 'tv1', type: DeviceType.tv, model: 'LG 43″ TV', imei1: '43UR75X019', released: true, uninstallProtection: false, lastSeen: '3 h ago'),
      emi: Emi(price: 29990, down: 5990, months: 12, firstDue: _d(2025, 10, 9), paidOn: _paid(_d(2025, 10, 9), 12)),
    ),
  ];
}

List<Payment> seedPayments(List<Customer> customers) {
  final out = <Payment>[];
  var receipt = 10200;
  for (final c in customers) {
    final entries = c.emi.paidOn.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    for (final e in entries) {
      final due = c.emi.dueDate(e.key);
      final late = e.value.isAfter(due.add(const Duration(days: 1)));
      out.add(Payment(
        id: 'PL-${receipt++}', customerId: c.id, installments: [e.key],
        amount: c.emi.amount + (late ? Emi.lateFeePerInstallment : 0), lateFee: late ? Emi.lateFeePerInstallment : 0,
        mode: e.key.isEven ? 'Cash' : 'UPI', at: e.value,
      ));
    }
  }
  out.sort((a, b) => b.at.compareTo(a.at));
  return out;
}

List<AppNotification> seedNotifications() => [
      AppNotification(title: 'SIM card changed', body: 'Shabana Nadaf · Galaxy M15. Call to confirm she still has the phone.', time: '1 h ago', icon: Icons.sim_card_alert_outlined, tone: Tone.warn, unread: true),
      AppNotification(title: 'Payment received · ₹1,550', body: 'Anil Jadhav paid online for installment 6.', time: '10:14', icon: Icons.currency_rupee_rounded, tone: Tone.ok, unread: true),
      AppNotification(title: 'Phone locked automatically', body: 'Yallappa Pujar · Redmi 13C — 3-day grace period ended.', time: '00:05', icon: Icons.lock_outline_rounded, tone: Tone.bad),
      AppNotification(title: '6 EMIs due this week', body: 'Collect before Sunday to avoid automatic locks.', time: 'Monday', icon: Icons.calendar_month_outlined, tone: Tone.info, today: false),
      AppNotification(title: 'Phone offline for 3 days', body: 'Basavaraj Hugar · Vivo Y28.', time: 'Saturday', icon: Icons.wifi_off_rounded, tone: Tone.mute, today: false),
      AppNotification(title: 'Support request resolved', body: '"Customer phone not locking" — agent reinstalled.', time: 'Friday', icon: Icons.check_circle_outline_rounded, tone: Tone.ok, today: false),
    ];

List<SupportRequest> seedSupport() => [
      SupportRequest(id: 'SR-2291', title: 'Offline code not working', subtitle: 'Ravi Kulkarni · Galaxy A15 · today', status: RequestStatus.open, category: 'Unlock code'),
      SupportRequest(id: 'SR-2274', title: 'Wrong EMI amount on receipt', subtitle: 'Pooja Angadi · 2 days ago', status: RequestStatus.inProgress, category: 'Payment'),
      SupportRequest(id: 'SR-2240', title: 'Customer phone not locking', subtitle: 'Imran Shaikh · iPhone 13 · last week', status: RequestStatus.resolved, category: 'Phone not locking'),
    ];

List<KeyEntry> seedKeyLedger() => [
      KeyEntry(title: 'Pooja Angadi · Redmi Note 13', subtitle: 'Used · 26 Sep', qty: -1),
      KeyEntry(title: 'Received from Talikota Traders', subtitle: '26 Sep · KR-0418', qty: 50),
      KeyEntry(title: 'Basavaraj Hugar · Vivo Y28', subtitle: 'Used · 24 Sep', qty: -1),
      KeyEntry(title: 'Shabana Nadaf · Galaxy M15', subtitle: 'Used · 21 Sep', qty: -1),
      KeyEntry(title: 'Received from Talikota Traders', subtitle: '02 Sep · KR-0350', qty: 40),
    ];

const mockBanners = [
  PromoBanner(tag: 'DASARA OFFER', title: 'Zero down payment', body: 'On select Samsung phones · till 24 Oct', cta: 'View offer',
      colors: [Color(0xFF4630C9), Color(0xFF2049B8), Color(0xFF0B6FD6)]),
  PromoBanner(tag: 'RETAILER BONUS', title: 'Earn ₹50 per enrolment', body: 'Enrol 20 devices this month', cta: 'Know more',
      colors: [Color(0xFF0A7468), Color(0xFF0D8656)]),
  PromoBanner(tag: 'NEW', title: 'Smart TV locking', body: 'Android TV and Google TV supported', cta: 'Learn more',
      colors: [Color(0xFF0E2D55), Color(0xFF06152B)]),
];
