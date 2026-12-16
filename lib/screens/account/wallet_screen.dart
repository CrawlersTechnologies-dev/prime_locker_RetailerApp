import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/brand.dart';

/// Retailer wallet & commission earnings — GET /wallet/my-wallet/.
/// Shows the withdrawable balance, totals (collected / platform fee / withdrawn),
/// a recent-activity ledger, and a payout request.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  late Future<Map<String, dynamic>> _future = store.fetchWallet();

  void _reload() => setState(() => _future = store.fetchWallet());

  num _n(dynamic v) => v == null ? 0 : (v is num ? v : num.tryParse(v.toString()) ?? 0);

  String _when(dynamic iso) {
    final d = DateTime.tryParse(iso?.toString() ?? '');
    if (d == null) return '';
    final l = d.toLocal();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final h = l.hour == 0 ? 12 : (l.hour > 12 ? l.hour - 12 : l.hour);
    final ap = l.hour >= 12 ? 'PM' : 'AM';
    return '${l.day} ${months[l.month - 1]}, $h:${l.minute.toString().padLeft(2, '0')} $ap';
  }

  bool _isOut(String t) {
    final s = t.toLowerCase();
    return s.contains('withdraw') || s.contains('payout') || s.contains('debit') || s.contains('fee') || s.contains('buy') || s.contains('purchase');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BrandScaffold(
      title: l.walTitle,
      showBack: true,
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: Brand.gold));
          }
          if (snap.hasError) {
            return _ErrorRetry(message: snap.error.toString(), onRetry: _reload);
          }
          final w = snap.data ?? const {};
          final txns = (w['recent_transactions'] as List?) ?? const [];
          final balance = _n(w['balance']);
          return RefreshIndicator(
            color: Brand.gold,
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 28),
              children: [
                GoldCard(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.walAvailBalance, style: const TextStyle(fontSize: 13.5, color: Brand.sub)),
                      const SizedBox(height: 6),
                      Text(inr(balance), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Brand.gold)),
                      const SizedBox(height: 14),
                      GoldButton(
                        label: l.walRequestPayout,
                        icon: Icons.account_balance_wallet_rounded,
                        height: 50,
                        fontSize: 16,
                        onPressed: balance <= 0 ? null : () => _withdrawSheet(balance),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _stat(l.walTotalCollected, inr(_n(w['total_collected'])), Icons.south_west_rounded, Brand.green)),
                    const SizedBox(width: 10),
                    Expanded(child: _stat(l.walWithdrawn, inr(_n(w['total_withdrawn'])), Icons.north_east_rounded, Brand.amber)),
                  ],
                ),
                const SizedBox(height: 10),
                _stat(l.walPlatformFee, inr(_n(w['total_admin_fee_paid'])), Icons.percent_rounded, Brand.sub),
                const SizedBox(height: 18),
                Text(l.walRecentActivity, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 8),
                if (txns.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Center(child: Text(l.walNoTxns, style: const TextStyle(color: Brand.sub))),
                  )
                else
                  ...txns.map((t) => _txnRow((t as Map).cast<String, dynamic>())),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) {
    return GoldCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Brand.sub)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _txnRow(Map<String, dynamic> t) {
    final l = AppLocalizations.of(context);
    final type = (t['transaction_type_display'] ?? t['transaction_type'] ?? '').toString();
    final desc = (t['description'] ?? '').toString();
    final out = _isOut(type.isNotEmpty ? type : desc);
    final amt = _n(t['amount']);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Brand.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: Brand.borderSoft)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(type.isNotEmpty ? type : l.walTransaction, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Brand.sub)),
                ],
                const SizedBox(height: 2),
                Text(_when(t['created_at']), style: const TextStyle(fontSize: 11.5, color: Brand.sub)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${out ? '−' : '+'}${inr(amt)}', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: out ? Brand.red : Brand.green)),
              if (t['balance_after'] != null) ...[
                const SizedBox(height: 2),
                Text('${l.walBalPrefix}${inr(_n(t['balance_after']))}', style: const TextStyle(fontSize: 11, color: Brand.sub)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _withdrawSheet(num balance) async {
    final l = AppLocalizations.of(context);
    final amount = TextEditingController();
    String method = 'BANK_TRANSFER';
    var busy = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Brand.cardDeep,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 18, MediaQuery.of(ctx).viewInsets.bottom + 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.walRequestPayout, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 4),
              Text('${l.walAvailablePrefix}${inr(balance)}', style: const TextStyle(fontSize: 13, color: Brand.sub)),
              const SizedBox(height: 14),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                cursorColor: Brand.gold,
                decoration: InputDecoration(
                  prefixText: '₹ ',
                  prefixStyle: const TextStyle(color: Brand.gold, fontSize: 16),
                  hintText: l.walAmount,
                  hintStyle: const TextStyle(color: Brand.sub),
                  filled: true,
                  fillColor: Brand.card,
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Brand.borderSoft)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Brand.gold)),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _methodSeg(l.walBankTransfer, 'BANK_TRANSFER', method, () => setSheet(() => method = 'BANK_TRANSFER'))),
                  const SizedBox(width: 8),
                  Expanded(child: _methodSeg('UPI', 'UPI', method, () => setSheet(() => method = 'UPI'))),
                ],
              ),
              const SizedBox(height: 16),
              GoldButton(
                label: l.walRequestPayout,
                busy: busy,
                height: 52,
                fontSize: 16,
                onPressed: busy
                    ? null
                    : () async {
                        final amt = num.tryParse(amount.text.trim().replaceAll(',', ''));
                        if (amt == null || amt <= 0) {
                          brandSnack(ctx, l.walEnterValid, error: true);
                          return;
                        }
                        if (amt > balance) {
                          brandSnack(ctx, l.walExceeds, error: true);
                          return;
                        }
                        setSheet(() => busy = true);
                        try {
                          await store.requestPayout(amt, method);
                          if (ctx.mounted) Navigator.pop(ctx);
                          _reload();
                          if (mounted) brandSnack(context, l.walPayoutRequested);
                        } on AppError catch (e) {
                          setSheet(() => busy = false);
                          brandSnack(ctx, e.message, error: true);
                        } catch (_) {
                          setSheet(() => busy = false);
                          brandSnack(ctx, l.walCouldNotPayout, error: true);
                        }
                      },
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _methodSeg(String label, String value, String current, VoidCallback onTap) {
    final on = current == value;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: on ? Brand.goldGradient : null,
          color: on ? null : Brand.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: on ? Colors.transparent : Brand.borderSoft),
        ),
        child: Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: on ? const Color(0xFF071735) : Brand.sub)),
      ),
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  const _ErrorRetry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
      children: [
        const Icon(Icons.account_balance_wallet_outlined, size: 48, color: Brand.gold),
        const SizedBox(height: 14),
        Text(AppLocalizations.of(context).walLoadFail, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
        const SizedBox(height: 6),
        Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Brand.sub)),
        const SizedBox(height: 16),
        Center(child: GoldButton(label: AppLocalizations.of(context).actionRetry, height: 48, fontSize: 15, onPressed: onRetry)),
      ],
    );
  }
}
