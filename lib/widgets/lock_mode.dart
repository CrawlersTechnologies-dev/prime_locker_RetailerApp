import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/models.dart';
import 'app_icons.dart';
import 'sheets.dart';
import 'ui.dart';

/// Two cards: Mobile lock / Apps lock (client requirement: the retailer picks per customer).
/// With Apps lock, shows the chosen apps and a "Choose apps" button.
class LockModePicker extends StatelessWidget {
  const LockModePicker({
    super.key,
    required this.mode,
    required this.apps,
    required this.noun,
    required this.onMode,
    required this.onChooseApps,
    this.enabled = true,
  });

  final LockMode mode;
  final List<String> apps;

  /// "phone" / "TV"
  final String noun;
  final ValueChanged<LockMode> onMode;
  final VoidCallback onChooseApps;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _ModeCard(
                  icon: Icons.phonelink_lock_rounded,
                  title: LockMode.mobile.label,
                  text: LockMode.mobile.description(noun),
                  selected: mode == LockMode.mobile,
                  onTap: enabled ? () => onMode(LockMode.mobile) : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ModeCard(
                  icon: Icons.app_blocking_rounded,
                  title: LockMode.apps.label,
                  text: LockMode.apps.description(noun),
                  selected: mode == LockMode.apps,
                  onTap: enabled ? () => onMode(LockMode.apps) : null,
                ),
              ),
            ],
          ),
        ),
        if (mode == LockMode.apps) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line)),
            child: Row(
              children: [
                Expanded(
                  child: apps.isEmpty
                      ? const Text('No apps chosen yet', style: TextStyle(fontSize: 13, color: AppColors.bad, fontWeight: FontWeight.w500))
                      : Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final a in apps)
                              Container(
                                padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
                                decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(999), border: Border.all(color: AppColors.line2)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppBrandIcon(a, size: 22),
                                    const SizedBox(width: 6),
                                    Text(a, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ink)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                ),
                TextButton(
                  onPressed: enabled ? onChooseApps : null,
                  style: TextButton.styleFrom(foregroundColor: AppColors.blue, minimumSize: const Size(0, 36)),
                  child: Text(apps.isEmpty ? 'Choose apps' : 'Edit', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.icon, required this.title, required this.text, required this.selected, this.onTap});

  final IconData icon;
  final String title;
  final String text;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: '$title. $text',
      child: Material(
        color: selected ? AppColors.navy : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? AppColors.gold : AppColors.line2, width: selected ? 1.5 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: selected ? const Color(0x22D8AA36) : AppColors.navy,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 20, color: selected ? AppColors.gold : AppColors.white),
                    ),
                    const Spacer(),
                    Icon(
                      selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: selected ? AppColors.gold : AppColors.faint,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: selected ? AppColors.white : AppColors.ink)),
                const SizedBox(height: 2),
                Text(text, style: TextStyle(fontSize: 11.5, height: 1.35, color: selected ? const Color(0xFFB9C6DA) : AppColors.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sheet to choose which apps Apps lock blocks. Returns null when closed.
Future<List<String>?> pickLockApps(BuildContext context, {required List<String> options, required List<String> current, required String noun}) async {
  final chosen = Set<String>.from(current);
  final result = await showAppSheet<Set<String>>(
    context,
    title: 'Apps to lock',
    subtitle: 'These apps show the payment screen until the EMI is paid. Phone, Messages and Settings always work.',
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: GroupCard(
                children: [
                  for (final a in options)
                    ListRow(
                      title: a,
                      leading: AppBrandIcon(a, size: 34),
                      trailing: AppToggle(
                        value: chosen.contains(a),
                        label: 'Lock $a',
                        onChanged: (v) => setSheet(() => v ? chosen.add(a) : chosen.remove(a)),
                      ),
                      onTap: () => setSheet(() => chosen.contains(a) ? chosen.remove(a) : chosen.add(a)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: chosen.isEmpty ? 'Choose at least one app' : 'Save ${chosen.length} ${chosen.length == 1 ? 'app' : 'apps'}',
            onPressed: chosen.isEmpty ? null : () => Navigator.pop(ctx, chosen),
          ),
        ],
      ),
    ),
  );
  if (result == null) return null;
  // Keep the order of [options].
  return [for (final a in options) if (result.contains(a)) a];
}
