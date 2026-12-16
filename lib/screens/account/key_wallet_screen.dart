import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/eco.dart';
import '../../widgets/fields.dart';
import '../../widgets/ui.dart';

const _lowKeys = 30;

// =====================================================================
// R-26 · Enrolment keys
// =====================================================================

class KeyWalletScreen extends StatelessWidget {
  const KeyWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final keys = store.keysLeft;
        final pending = store.pendingKeyRequest;
        final parent = store.profile.parentName;
        return AppScreen(
          title: l.kwTitle,
          bottom: PrimaryButton(
            label: l.kwRequestMore,
            icon: Icons.add_rounded,
            onPressed: () => Navigator.of(context).pushNamed(Routes.requestKeys),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppGradients.collection,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0x80D4A537)),
                  boxShadow: AppShadows.strong,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.kwKeysLeftCaps, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1, color: AppColors.gold)),
                          Text('$keys', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700, color: AppColors.white, height: 1.2)),
                          Text('${store.keysUsedThisMonth}${l.kwUsedThisMonthSuffix}', style: const TextStyle(fontSize: 13, color: Color(0xFFB9C6DA))),
                        ],
                      ),
                    ),
                    if (keys < _lowKeys)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(gradient: AppGradients.gold, borderRadius: BorderRadius.circular(999)),
                        child: Text(l.kwRunningLow, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Keys left per platform (client request, same groups as Device Ecosystem).
              Row(
                children: [
                  for (final p in EcoPlatform.values) ...[
                    if (p != EcoPlatform.values.first) const SizedBox(width: 8),
                    Expanded(child: _PlatformKeys(platform: p, count: store.keysFor(EcoStyle.keyPrefix(p)))),
                  ],
                ],
              ),
              if (store.keysFor('') > 0) ...[
                const SizedBox(height: 8),
                Text(l.kwOlderKeys.replaceAll('%n%', '${store.keysFor('')}'), style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
              ],
              const SizedBox(height: 14),
              Text(l.kwKeysExplain.replaceAll('%parent%', parent), style: const TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.ink2)),
              if (pending != null) ...[
                const SizedBox(height: 12),
                NoteBox(
                  tone: Tone.warn,
                  icon: Icons.schedule_rounded,
                  text: l.kwPendingReq.replaceAll('%qty%', '${pending.qty}').replaceAll('%date%', dayMonth(pending.at)).replaceAll('%parent%', parent),
                ),
              ],
              const SizedBox(height: 20),
              SectionLabel(l.kwHistory),
              GroupCard(
                children: [
                  for (final k in store.keyLedger)
                    ListRow(
                      leading: SoftIcon(k.qty > 0 ? Icons.south_rounded : Icons.phone_android_rounded, k.qty > 0 ? SoftTone.green : SoftTone.purple),
                      title: k.title,
                      subtitle: k.subtitle,
                      trailing: Text(
                        k.qty > 0 ? '+${k.qty}' : '−${-k.qty}',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.qty > 0 ? AppColors.ok : AppColors.ink),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlatformKeys extends StatelessWidget {
  const _PlatformKeys({required this.platform, required this.count});

  final EcoPlatform platform;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = EcoStyle.color(platform);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(0x66)),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(9)),
                child: Icon(EcoStyle.icon(platform), color: AppColors.white, size: 30 * EcoStyle.iconScale(platform)),
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(EcoStyle.name(platform), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.ink))),
            ],
          ),
          const SizedBox(height: 8),
          Text('$count', style: const TextStyle(fontSize: 24, height: 1, fontWeight: FontWeight.w800, color: AppColors.ink)),
          Text(AppLocalizations.of(context).kwKeysLeftSmall, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
        ],
      ),
    );
  }
}

// =====================================================================
// R-27 · Request keys
// =====================================================================

class RequestKeysScreen extends StatefulWidget {
  const RequestKeysScreen({super.key});

  @override
  State<RequestKeysScreen> createState() => _RequestKeysScreenState();
}

class _RequestKeysScreenState extends State<RequestKeysScreen> {
  int qty = 50;
  final note = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => busy = true);
    try {
      await store.requestKeys(qty, note.text.trim());
      if (!mounted) return;
      showToast(context, AppLocalizations.of(context).kwReqSent.replaceAll('%qty%', '$qty').replaceAll('%parent%', store.profile.parentName));
      Navigator.of(context).pop();
    } on AppError catch (e) {
      if (mounted) {
        showToast(context, e.message, error: true);
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pending = store.pendingKeyRequest;
    final parent = store.profile.parentName;
    return AppScreen(
      title: l.kwRequestKeys,
      bottom: PrimaryButton(label: l.supSendRequest, busy: busy, onPressed: pending == null && qty > 0 ? _send : null),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(l.kwFromParent.replaceAll('%parent%', parent).replaceAll('%keys%', '${store.keysLeft}'), style: const TextStyle(fontSize: 14, color: AppColors.muted)),
          if (pending != null) ...[
            const SizedBox(height: 12),
            NoteBox(
              tone: Tone.warn,
              icon: Icons.schedule_rounded,
              text: l.kwAlreadyAsked.replaceAll('%qty%', '${pending.qty}').replaceAll('%date%', dayMonth(pending.at)).replaceAll('%parent%', parent),
            ),
          ],
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _StepButton(icon: Icons.remove_rounded, label: l.kwFewerKeys, onTap: qty > 5 ? () => setState(() => qty -= 5) : null),
              const SizedBox(width: 18),
              Column(
                children: [
                  Text('$qty', style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w700, height: 1.1)),
                  Text(l.kwKeysWord, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                ],
              ),
              const SizedBox(width: 18),
              _StepButton(icon: Icons.add_rounded, label: l.kwMoreKeys, onTap: qty < 500 ? () => setState(() => qty += 5) : null),
            ],
          ),
          const SizedBox(height: 18),
          Segmented<int>(options: const [25, 50, 100], value: [25, 50, 100].contains(qty) ? qty : -1, labelOf: (v) => '$v', onChanged: (v) => setState(() => qty = v)),
          const SizedBox(height: 20),
          AppField(label: l.kwNote, labelSuffix: '(optional)', controller: note, hint: l.kwNoteHint, maxLength: 140, textCapitalization: TextCapitalization.sentences),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.field,
      shape: const CircleBorder(side: BorderSide(color: AppColors.line2)),
      child: IconButton(tooltip: label, onPressed: onTap, icon: Icon(icon, color: AppColors.ink), iconSize: 24, padding: const EdgeInsets.all(12)),
    );
  }
}
