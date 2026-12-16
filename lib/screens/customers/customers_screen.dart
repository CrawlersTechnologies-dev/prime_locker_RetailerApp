import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/brand.dart';
import '../../widgets/ui.dart';
import '../shell.dart' show shellTab, ShellTabs;
import 'customer_details_screen.dart' show editCustomer;

enum _Filter { all, inactive, active, locked, overdue, uninstalled }

/// Lets Home open Customers on one filter (e.g. 'uninstalled').
final customersFilterRequest = ValueNotifier<String?>(null);

/// Customers tab — client reference design: navy page, photo cards with IMEI, activation date
/// and finance company, "View more details" to the customer screen.
class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  _Filter filter = _Filter.all;
  String q = '';
  bool searching = false;
  final search = TextEditingController();

  @override
  void initState() {
    super.initState();
    customersFilterRequest.addListener(_fromHome);
    shellTab.addListener(_onTabChange);
  }

  void _fromHome() {
    final want = customersFilterRequest.value;
    if (want == null) return;
    final f = _Filter.values.where((x) => x.name == want).firstOrNull;
    if (f != null && mounted) setState(() => filter = f);
    customersFilterRequest.value = null;
  }

  /// The tabs live in an IndexedStack (kept alive), so clear the search when the user leaves the
  /// Customers tab — it shouldn't stay stuck on the next visit.
  void _onTabChange() {
    // Leaving the Customers tab → reset search and filter so it opens fresh on "All" next time.
    if (shellTab.value != ShellTabs.customers && (searching || q.isNotEmpty || filter != _Filter.all)) {
      search.clear();
      if (mounted) {
        setState(() {
          q = '';
          searching = false;
          filter = _Filter.all;
        });
      }
    }
  }

  @override
  void dispose() {
    customersFilterRequest.removeListener(_fromHome);
    shellTab.removeListener(_onTabChange);
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final now = store.now;
        final l = AppLocalizations.of(context);
        final all = store.customers;
        bool match(Customer c, _Filter f) => switch (f) {
              _Filter.all => true,
              _Filter.inactive => c.device.inactive,
              _Filter.active => c.device.activated && !c.device.locked,
              _Filter.locked => c.device.locked && !c.device.released,
              _Filter.overdue => c.status(now) == CustomerStatus.overdue,
              _Filter.uninstalled => c.device.released,
            };
        int count(_Filter f) => all.where((c) => match(c, f)).length;

        final list = all.where((c) {
          final hay = '${c.name} ${c.phone} ${c.device.model} ${c.device.imei1} ${c.device.imei2 ?? ''}'.toLowerCase();
          return match(c, filter) && (q.isEmpty || hay.contains(q.toLowerCase()) || digitsOf(hay).contains(digitsOf(q)) && digitsOf(q).length >= 4);
        }).toList();

        return BrandScaffold(
          inShell: true,
          showBack: false,
          title: l.custTitle,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CircleButton(
                icon: searching ? Icons.close_rounded : Icons.search_rounded,
                label: searching ? l.actionCloseSearch : l.actionSearch,
                onTap: () => setState(() {
                  searching = !searching;
                  if (!searching) {
                    q = '';
                    search.clear();
                  }
                }),
              ),
            ],
          ),
          body: Column(
            children: [
              if (searching)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: TextField(
                    controller: search,
                    autofocus: true,
                    onChanged: (v) => setState(() => q = v.trim()),
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    cursorColor: Brand.gold,
                    decoration: InputDecoration(
                      hintText: l.custSearchHint,
                      hintStyle: const TextStyle(color: Brand.sub),
                      prefixIcon: const Icon(Icons.search_rounded, color: Brand.gold),
                      filled: true,
                      fillColor: Brand.card,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Brand.borderSoft)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Brand.gold, width: 1.4)),
                    ),
                  ),
                ),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  children: [
                    for (final f in _Filter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _Chip(
                          label: '${switch (f) { _Filter.all => l.filterAll, _Filter.inactive => l.statusInactive, _Filter.active => l.statusActive, _Filter.locked => l.statusLocked, _Filter.overdue => l.statusOverdue, _Filter.uninstalled => l.statusUninstalled }} ${count(f)}',
                          selected: filter == f,
                          onTap: () => setState(() => filter = f),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.navy,
                  onRefresh: store.refresh,
                  child: list.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
                          children: [
                            const Icon(Icons.people_alt_outlined, size: 54, color: Brand.gold),
                            const SizedBox(height: 14),
                            Text(store.loading ? l.custLoading : q.isEmpty ? l.custNoneYet : l.custNoMatch,
                                textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                            const SizedBox(height: 6),
                            Text(q.isEmpty ? l.custEmptyHint : l.custNoMatchHint,
                                textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Brand.sub)),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                          itemCount: list.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 14),
                          itemBuilder: (_, i) {
                            final cust = list[i];
                            return CustomerCard(
                              customer: cust,
                              // Inactive: open the edit sheet (no detail screen yet). Active: full details.
                              onMore: cust.device.inactive
                                  ? () async {
                                      await editCustomer(context, cust);
                                      if (mounted) setState(() {});
                                    }
                                  // Keep the search + list position so returning from a
                                  // customer's details lands back on the same spot (client request).
                                  : () => Navigator.of(context).pushNamed(Routes.customer, arguments: cust.id),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Status shown on the card: Locked · Released · Active.
(String, Color) cardStatus(BuildContext context, Customer c) {
  final l = AppLocalizations.of(context);
  // Client rule: Inactive (just added, editable) → Active (phone set up) → Uninstalled (released).
  if (c.device.released) return (l.statusUninstalled, const Color(0xFF9AA6BA));
  if (c.device.locked) return (l.statusLocked, Brand.red);
  if (c.device.inactive) return (l.statusInactive, Brand.gold);
  return (l.statusActive, Brand.green);
}

/// Photo card from the reference list: photo · name + status · mobile · IMEI 1/2 · activation · loan by.
class CustomerCard extends StatelessWidget {
  const CustomerCard({super.key, required this.customer, this.onMore, this.expanded, this.extra = const []});

  final Customer customer;
  final VoidCallback? onMore;

  /// Detail screen: null = list card ("VIEW MORE DETAILS"), true/false = expanded toggle.
  final bool? expanded;

  /// More rows shown when [expanded] is true.
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final c = customer;
    final l = AppLocalizations.of(context);
    final (label, color) = cardStatus(context, c);
    final wide = MediaQuery.of(context).size.width >= 600;

    // List card (expanded == null). Inactive → edit icon (opens edit, no detail);
    // active/other → chevron (opens details). Shows name, mobile, IMEI (full) and finance company.
    if (expanded == null) {
      final isInactive = c.device.inactive;
      return GestureDetector(
        onTap: onMore,
        child: GoldCard(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomerPhoto(url: c.photoUrl, name: c.name, width: 58, height: 74),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Colors.white))),
                        const SizedBox(width: 6),
                        StatusPill(label: label, color: color),
                      ],
                    ),
                    const SizedBox(height: 5),
                    _MiniLine(icon: Icons.call_rounded, text: c.phone.replaceFirst('+91 ', '').replaceAll(' ', '')),
                    const SizedBox(height: 3),
                    _MiniLine(icon: Icons.smartphone_rounded, text: '${l.fieldImeiShort}  ${c.device.imei1.isEmpty ? '—' : ltr(c.device.imei1)}'),
                    const SizedBox(height: 3),
                    _MiniLine(icon: Icons.account_balance_rounded, text: c.loanBy.isEmpty ? l.custNoFinance : c.loanBy),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(isInactive ? Icons.edit_rounded : Icons.chevron_right_rounded, color: isInactive ? Brand.gold : Brand.sub, size: isInactive ? 22 : 24),
            ],
          ),
        ),
      );
    }

    final info = <Widget>[
      InfoLine(icon: Icons.call_rounded, label: l.fieldMobile, value: c.phone.replaceFirst('+91 ', '').replaceAll(' ', '')),
      InfoLine(icon: Icons.smartphone_rounded, label: l.fieldImei1, value: c.device.imei1.isEmpty ? '—' : c.device.imei1, mono: true),
      InfoLine(icon: Icons.smartphone_rounded, label: l.fieldImei2, value: c.device.imei2 ?? '—', mono: true),
      InfoLine(icon: Icons.calendar_month_rounded, label: l.fieldActivated, value: stamp(c.since)),
      InfoLine(icon: Icons.account_balance_rounded, label: l.fieldLoanBy, value: c.loanBy.isEmpty ? '—' : c.loanBy, last: expanded != true),
      if (expanded == true) ...extra,
    ];
    final nameBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.fieldCustomerName, style: const TextStyle(fontSize: 12.5, color: Brand.sub)),
        const SizedBox(height: 2),
        Text(c.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
        const SizedBox(height: 4),
        Text(c.device.model, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Brand.sub)),
        const SizedBox(height: 10),
        StatusPill(label: label, color: color),
      ],
    );
    final photoW = wide ? 190.0 : 96.0;
    return GoldCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomerPhoto(url: c.photoUrl, name: c.name, width: photoW, height: photoW * 1.38),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [nameBlock, const SizedBox(height: 8), const Divider(color: Brand.line, height: 1), ...info])),
              ],
            )
          else ...[
            // Phone: photo + name on top, details full width below so nothing is cut off.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomerPhoto(url: c.photoUrl, name: c.name, width: photoW, height: photoW * 1.25),
                const SizedBox(width: 14),
                Expanded(child: nameBlock),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(color: Brand.line, height: 1),
            ...info,
          ],
          if (onMore != null) ...[
            const SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.only(left: wide ? photoW + 14 : 0),
              child: OutlinedButton(
                onPressed: onMore,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  side: const BorderSide(color: Brand.gold, width: 1.3),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  foregroundColor: Brand.gold,
                ),
                child: Row(
                  children: [
                    const Spacer(),
                    const Icon(Icons.remove_red_eye_outlined, size: 20),
                    const SizedBox(width: 10),
                    Text(expanded == true ? l.actionViewLess : l.actionViewMore, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, letterSpacing: 0.4)),
                    const Spacer(),
                    Icon(expanded == true ? Icons.keyboard_arrow_up_rounded : Icons.chevron_right_rounded, size: 22),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.label, required this.onTap, this.gold = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: gold ? Brand.goldGradient : null,
            color: gold ? null : Brand.card,
            border: Border.all(color: gold ? Brand.gold : Brand.borderSoft, width: 1.3),
          ),
          child: Icon(icon, color: gold ? const Color(0xFF071735) : Colors.white, size: 24),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? Brand.goldGradient : null,
          color: selected ? null : Brand.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? Brand.gold : Brand.borderSoft),
        ),
        child: Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: selected ? const Color(0xFF071735) : Colors.white)),
      ),
    );
  }
}

/// Small icon + value line used on the compact customer card.
class _MiniLine extends StatelessWidget {
  const _MiniLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: Brand.sub),
        const SizedBox(width: 6),
        Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: isNumericText(text) ? TextDirection.ltr : null, style: const TextStyle(fontSize: 12.5, color: Brand.sub))),
      ],
    );
  }
}

/// One customer in a list: avatar, name, short status line, badge.
class CustomerRow extends StatelessWidget {
  const CustomerRow({super.key, required this.customer, required this.now, this.trailing});

  final Customer customer;
  final DateTime now;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = customer;
    final s = c.status(now);
    final top = Row(
      children: [
        InitialsAvatar(initials: c.initials, index: c.avatar, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 1),
              Row(
                children: [
                  const Icon(Icons.call_outlined, size: 13, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Flexible(child: Text(c.phone, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: AppColors.muted))),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        trailing ?? StatusBadge(s.label, s.tone),
      ],
    );
    if (trailing != null) {
      return AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => Navigator.of(context).pushNamed(Routes.customer, arguments: c.id),
        child: top,
      );
    }
    final hasEmi = c.emi.exists;
    final overdue = hasEmi ? c.overdueAmount(now) : 0;
    final next = hasEmi ? c.nextUnpaid(now) : null;
    final (String money, Color moneyColor) = !hasEmi
        ? ('No EMI', AppColors.muted)
        : overdue > 0
            ? ('Due ${inr(overdue)}', AppColors.bad)
            : next != null
                ? ('Next ${inr(next.amount)} · ${dayMonth(next.due)}', AppColors.ink)
                : ('Fully paid', AppColors.ok);
    final type = c.device.type;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      onTap: () => Navigator.of(context).pushNamed(Routes.customer, arguments: c.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          top,
          const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1, color: AppColors.divider)),
          Row(
            children: [
              ColorChip(PlatformStyle.icon(type), PlatformStyle.color(type), size: 26),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${c.device.model}${c.device.locked ? ' · Locked' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: c.device.locked ? AppColors.bad : AppColors.ink2),
                ),
              ),
              const SizedBox(width: 8),
              Text(money, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: moneyColor)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Search field above lists (also used by Devices).
class SearchBox extends StatelessWidget {
  const SearchBox({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.white,
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.faint, fontSize: 14),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted, size: 20),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.navy, width: 2)),
      ),
    );
  }
}
