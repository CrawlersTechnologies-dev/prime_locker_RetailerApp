// Replaces the default counter test from `flutter create`.
// Logic tests that don't need fonts or a device. The demo-data tests need demo mode:
//   flutter test --dart-define=USE_MOCK=true
import 'package:flutter_test/flutter_test.dart';
import 'package:prime_locker_retailer/core/format.dart';
import 'package:prime_locker_retailer/data/api_config.dart';
import 'package:prime_locker_retailer/data/app_store.dart';
import 'package:prime_locker_retailer/data/live_mapper.dart';
import 'package:prime_locker_retailer/data/models.dart';

void main() {
  group('format', () {
    test('Indian rupee grouping', () {
      expect(inr(1225), '₹1,225');
      expect(inr(145000), '₹1,45,000');
      expect(inr(12345678), '₹1,23,45,678');
      expect(inrShort(320000), '₹3.2L');
    });

    test('IMEI check digit', () {
      expect(isValidImei('358829103448213'), isTrue);
      expect(isValidImei('358829103448214'), isFalse); // one digit off
      expect(isValidImei('12345'), isFalse);
    });

    test('Indian mobile', () {
      expect(isIndianMobile('9845012345'), isTrue);
      expect(isIndianMobile('+91 98450 12345'), isTrue);
      expect(isIndianMobile('1234567890'), isFalse);
      expect(formatMobile('9845012345'), '+91 98450 12345');
    });
  });

  group('EMI', () {
    final today = DateTime(2026, 9, 27);

    test('monthly amount and schedule', () {
      final emi = Emi(price: 17999, down: 3299, months: 12, firstDue: DateTime(2026, 4, 12), paidOn: {
        for (var n = 1; n <= 5; n++) n: DateTime(2026, 3 + n, 11),
      });
      expect(emi.amount, 1225);
      final s = emi.schedule(today);
      expect(s[5].status, InstallmentStatus.overdue); // 12 Sep
      expect(s[5].lateFee, 50);
      expect(s[6].status, InstallmentStatus.upcoming); // 12 Oct
      expect(emi.outstanding, 14700 - 5 * 1225);
    });

    test('Ravi from the designs is 15 days late and locked', skip: !ApiConfig.useMock, () {
      final ravi = AppStore.instance.customer('c1');
      expect(ravi.status(today), CustomerStatus.overdue);
      expect(ravi.daysLate(today), 15);
      expect(ravi.overdueAmount(today), 1275);
      expect(ravi.device.locked, isTrue);
    });
  });

  group('payments', () {
    test('a payment must cover whole installments', skip: !ApiConfig.useMock, () async {
      final store = AppStore.instance;
      final imran = store.customer('c2');
      expect(() => store.recordPayment(imran, amount: 1000, mode: 'Cash'), throwsA(isA<AppError>()));
      final p = await store.recordPayment(imran, amount: 3500, mode: 'Cash'); // ₹3,450 + ₹50 late fee
      expect(p.installments, [6]);
      expect(imran.status(store.now), isNot(CustomerStatus.overdue));
    });
  });

  group('backend JSON', () {
    final now = DateTime(2026, 10, 26, 12);

    test('installments: paid, overdue with late fee, upcoming', () {
      final paid = LiveMapper.installment({'id': 41, 'installment_number': 1, 'due_date': '2026-09-01', 'amount': '1500.00', 'paid_amount': '1500.00', 'status': 'PAID', 'collection_date': '2026-08-31T10:00:00Z', 'late_fee': '0.00'}, now);
      final late = LiveMapper.installment({'id': 42, 'installment_number': 2, 'due_date': '2026-10-01', 'amount': '1500.00', 'status': 'OVERDUE', 'late_fee': '50.00'}, now);
      final next = LiveMapper.installment({'id': 43, 'installment_number': 3, 'due_date': '2026-11-01', 'amount': '1500.00', 'status': 'UPCOMING', 'late_fee': '0.00'}, now);
      expect(paid.status, InstallmentStatus.paid);
      expect(late.status, InstallmentStatus.overdue);
      expect(late.total, 1550);
      expect(next.status, InstallmentStatus.upcoming);
      expect(late.id, 42);
    });

    test('customer with RocketPay device and no EMI', () {
      final c = LiveMapper.customer(
        {'id': 7, 'name': 'Sunanda Hosmani', 'mobile_number': '6362771919', 'customer_photo': '/media/customers/s.jpg'},
        device: {'id': 3, 'customer': 7, 'imei': '358541182074055', 'secondary_imei': '358541182074063', 'brand': 'INFINIX', 'model': 'X6730', 'status': 'ACTIVE', 'lock_provider': 'ROCKETPAY', 'provider_status': 'ENROLLED', 'loan_provider': 'BAJAJ_FINANCE', 'created_at': '2026-07-26T14:10:34Z'},
        now: now,
      );
      expect(c.name, 'Sunanda Hosmani');
      expect(c.loanBy, 'Bajaj Finance');
      expect(c.device.viaRocketPay, isTrue);
      expect(c.device.imei2, '358541182074063');
      expect(c.hasEmi, isFalse);
      expect(c.status(now), CustomerStatus.closed);
    });
  });
}
