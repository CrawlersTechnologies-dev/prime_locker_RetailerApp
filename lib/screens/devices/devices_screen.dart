import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../l10n/app_localizations.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/brand.dart';
import '../../widgets/eco.dart';
import '../../widgets/ui.dart';
import '../customers/customers_screen.dart' show cardStatus;
import '../customers/customer_details_screen.dart' show editCustomer;

enum _Filter { all, locked, offline, alerts }

/// R-13 · Devices
class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key, this.asTab = false, this.initialPlatform});

  /// Shown as a bottom tab (no back button).
  final bool asTab;

  /// Opened from a Home ecosystem tile: show that platform only.
  final EcoPlatform? initialPlatform;

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  _Filter filter = _Filter.all;
  late EcoPlatform? platform = widget.initialPlatform; // null = all platforms
  String q = '';
  // A stable controller keeps the text + keyboard focus when the store refreshes mid-typing;
  // without it the search field lost focus on every background refresh and felt broken.
  final _searchCtl = TextEditingController();

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final all = store.customers;
        bool locked(Customer c) => c.device.locked && !c.device.released;
        bool offline(Customer c) => !c.device.online && !c.device.released;
        bool alert(Customer c) => c.device.alert != null && !c.device.released;
        final live = all.where((c) => !c.device.released).toList();
        int ofType(EcoPlatform t) => live.where((c) => c.device.eco == t).length;
        final list = all.where((c) {
          if (platform != null && c.device.eco != platform) return false;
          final ok = switch (filter) {
            _Filter.all => true,
            _Filter.locked => locked(c),
            _Filter.offline => offline(c),
            _Filter.alerts => alert(c),
          };
          final hay = '${c.name} ${c.phone} ${c.device.model} ${c.device.imei1} ${c.device.imei2 ?? ''} ${c.loanBy}'.toLowerCase();
          return ok && (q.isEmpty || hay.contains(q.toLowerCase()));
        }).toList();

        return BrandScaffold(
          title: l.navDevices,
          showBack: !widget.asTab,
          inShell: widget.asTab,
          trailing: GestureDetector(
            onTap: () => Navigator.of(context).pushNamed(Routes.addCustomer),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(gradient: Brand.goldGradient, borderRadius: BorderRadius.circular(999)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.add_rounded, size: 18, color: Color(0xFF071735)),
                const SizedBox(width: 5),
                Text(l.dvEnrol, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF071735))),
              ]),
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                child: GoldCard(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const GoldIconBox(Icons.layers_rounded, size: 46),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.homeDeviceEcosystem, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Colors.white)),
                                const SizedBox(height: 2),
                                Text(platform == null ? l.dvTapFilter : l.dvShowingOnly.replaceAll('%platform%', EcoStyle.name(platform!)),
                                    style: const TextStyle(fontSize: 12.5, color: Brand.sub)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setState(() => platform = null),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(12), border: Border.all(color: Brand.borderSoft)),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l.dvTotal, style: const TextStyle(fontSize: 11.5, color: Brand.sub)),
                                  Text('${live.length}', style: const TextStyle(fontSize: 22, height: 1.15, fontWeight: FontWeight.w800, color: Brand.gold)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (final t in EcoPlatform.values) ...[
                            Expanded(child: _PlatformTile(platform: t, count: ofType(t), selected: platform == t, onTap: () => setState(() => platform = platform == t ? null : t))),
                            if (t != EcoPlatform.values.last) const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: TextField(
                  controller: _searchCtl,
                  onChanged: (v) => setState(() => q = v.trim()),
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  cursorColor: Brand.gold,
                  decoration: InputDecoration(
                    hintText: l.dvSearchHint,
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
                        child: _DeviceChip(
                          label: switch (f) {
                            _Filter.all => l.dvFilterAll.replaceAll('%n%', '${all.length}'),
                            _Filter.locked => l.dvFilterLocked.replaceAll('%n%', '${all.where(locked).length}'),
                            _Filter.offline => l.dvFilterOffline.replaceAll('%n%', '${all.where(offline).length}'),
                            _Filter.alerts => l.dvFilterAlerts.replaceAll('%n%', '${all.where(alert).length}'),
                          },
                          selected: filter == f,
                          onTap: () => setState(() => filter = f),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: list.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
                        children: [
                          const Icon(Icons.phone_android_rounded, size: 54, color: Brand.gold),
                          const SizedBox(height: 14),
                          Text(l.dvEmptyTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                          const SizedBox(height: 6),
                          Text(l.dvEmptySub, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Brand.sub)),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final c = list[i];
                          final d = c.device;
                          final (label, color) = cardStatus(context, c);
                          return GestureDetector(
                            // Inactive (not-yet-activated) devices have no telemetry to show — open
                            // the edit-customer sheet directly instead of the full detail page.
                            onTap: () {
                              if (c.device.inactive) {
                                editCustomer(context, c);
                              } else {
                                Navigator.of(context).pushNamed(Routes.customer, arguments: c.id);
                              }
                            },
                            child: GoldCard(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      ColorChip(EcoStyle.icon(d.eco), EcoStyle.color(d.eco), size: 42),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Colors.white)),
                                      ),
                                      const SizedBox(width: 8),
                                      StatusPill(label: label, color: color),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  _DeviceLine(icon: Icons.call_rounded, text: c.phone.replaceFirst('+91 ', '').replaceAll(' ', '')),
                                  _DeviceLine(icon: Icons.smartphone_rounded, text: l.dvImeiLine.replaceAll('%imei%', d.imei1.isEmpty ? '—' : d.imei1)),
                                  _DeviceLine(icon: Icons.devices_other_rounded, text: '${d.model} · ${d.ref}'),
                                  _DeviceLine(icon: Icons.account_balance_rounded, text: c.loanBy.isEmpty ? l.custNoFinance : c.loanBy),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Platform summary tile inside the Device Ecosystem card.
class _PlatformTile extends StatelessWidget {
  const _PlatformTile({required this.platform, required this.count, required this.selected, required this.onTap});
  final EcoPlatform platform;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = EcoStyle.color(platform);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? c.withOpacity(0.16) : const Color(0x0DFFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? c.withOpacity(0.7) : Brand.borderSoft, width: selected ? 1.4 : 1),
        ),
        child: Column(
          children: [
            Icon(EcoStyle.icon(platform), size: 20, color: c),
            const SizedBox(height: 6),
            Text('$count', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 1),
            Text(EcoStyle.name(platform), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Brand.sub)),
          ],
        ),
      ),
    );
  }
}

/// One icon + text detail line inside a device card (mobile, IMEI, model, finance).
class _DeviceLine extends StatelessWidget {
  const _DeviceLine({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Brand.sub),
          const SizedBox(width: 8),
          Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.8, color: Brand.sub))),
        ],
      ),
    );
  }
}

/// Dark gold filter chip (All / Locked / Offline / Alerts).
class _DeviceChip extends StatelessWidget {
  const _DeviceChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: selected ? Brand.goldGradient : null,
          color: selected ? null : Brand.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? Colors.transparent : Brand.borderSoft),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? const Color(0xFF071735) : Brand.sub,
          ),
        ),
      ),
    );
  }
}
