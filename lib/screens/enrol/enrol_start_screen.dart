import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/ui.dart';

/// Prime QR · Choose device. Shown before "New customer" (R-03).
/// The retailer picks a new mobile, a running mobile or a smart TV. That picks the scan flow:
///   new mobile → the phone scans our QR, running mobile / TV → we scan the device's QR.
class EnrolStartScreen extends StatefulWidget {
  const EnrolStartScreen({super.key, this.initial});

  final EnrolMode? initial;

  @override
  State<EnrolStartScreen> createState() => _EnrolStartScreenState();
}

class _EnrolStartScreenState extends State<EnrolStartScreen> {
  late EnrolMode? mode = widget.initial;

  void _continue() {
    final m = mode;
    if (m == null) return;
    if (store.keysLeft <= 0) {
      showToast(context, 'You have no enrolment keys left. Request more keys first.', error: true);
      return;
    }
    Navigator.of(context).pushNamed(Routes.enrolCustomer, arguments: EnrolDraft(mode: m));
  }

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Prime QR',
      bottom: PrimaryButton(
        label: mode == null ? 'Choose a device' : 'Continue with ${mode!.label.toLowerCase()}',
        onPressed: mode == null ? null : _continue,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Text('What are you selling?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          const Text('This decides how the device is scanned and locked.', style: TextStyle(fontSize: 14, color: AppColors.muted)),
          const SizedBox(height: 18),
          _KeysStrip(keys: store.keysLeft),
          const SizedBox(height: 22),
          const SectionLabel('Mobile'),
          ModeCard(
            mode: EnrolMode.newMobile,
            selected: mode == EnrolMode.newMobile,
            tag: 'Phone scans',
            onTap: () => setState(() => mode = EnrolMode.newMobile),
          ),
          const SizedBox(height: 10),
          ModeCard(
            mode: EnrolMode.runningMobile,
            selected: mode == EnrolMode.runningMobile,
            tag: 'You scan',
            onTap: () => setState(() => mode = EnrolMode.runningMobile),
          ),
          const SizedBox(height: 22),
          const SectionLabel('Television'),
          ModeCard(
            mode: EnrolMode.tv,
            selected: mode == EnrolMode.tv,
            tag: 'You scan',
            onTap: () => setState(() => mode = EnrolMode.tv),
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: mode == null ? const SizedBox.shrink() : _HowItWorks(key: ValueKey(mode), mode: mode!),
          ),
        ],
      ),
    );
  }
}

class _KeysStrip extends StatelessWidget {
  const _KeysStrip({required this.keys});

  final int keys;

  @override
  Widget build(BuildContext context) {
    final low = keys <= 5;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: low ? AppColors.warnBg : AppColors.field,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.vpn_key_rounded, size: 20, color: low ? AppColors.warn : AppColors.goldText),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '$keys keys left', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
                const TextSpan(text: ' · 1 key is used when the device connects'),
              ]),
              style: const TextStyle(fontSize: 13, color: AppColors.ink2),
            ),
          ),
          if (low)
            GestureDetector(
              onTap: () => Navigator.of(context).pushNamed(Routes.requestKeys),
              child: const Text('Get keys', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.blue)),
            ),
        ],
      ),
    );
  }
}

/// Big selectable card for an [EnrolMode]. Also used on Home.
class ModeCard extends StatelessWidget {
  const ModeCard({super.key, required this.mode, required this.selected, required this.onTap, this.tag});

  final EnrolMode mode;
  final bool selected;
  final VoidCallback onTap;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final tone = switch (mode) {
      EnrolMode.newMobile => TileTone.blue,
      EnrolMode.runningMobile => TileTone.purple,
      EnrolMode.tv => TileTone.gold,
    };
    return Semantics(
      selected: selected,
      button: true,
      label: '${mode.label}. ${mode.subtitle}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.tabTint : AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? AppColors.navy : AppColors.line, width: selected ? 2 : 1),
            boxShadow: selected ? AppShadows.raised : AppShadows.card,
          ),
          child: Row(
            children: [
              GradientIcon(mode.icon, tone, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text(mode.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                        if (tag != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(color: mode.retailerScans ? AppColors.purpleBg : AppColors.blueTint, borderRadius: BorderRadius.circular(999)),
                            child: Text(
                              tag!,
                              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: mode.retailerScans ? AppColors.purple : AppColors.blue),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(mode.subtitle, style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.navy : AppColors.white,
                  border: Border.all(color: selected ? AppColors.navy : AppColors.line2, width: 2),
                ),
                child: selected ? const Icon(Icons.check_rounded, size: 14, color: AppColors.white) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks({super.key, required this.mode});

  final EnrolMode mode;

  @override
  Widget build(BuildContext context) {
    final steps = switch (mode) {
      EnrolMode.newMobile => const [
          'Add the customer and phone details',
          'Pick the EMI plan',
          'Phone scans the Prime QR on its welcome screen',
        ],
      EnrolMode.runningMobile => const [
          'Add the customer and phone details',
          'Pick the EMI plan',
          'Install the Prime Locker app on the phone',
          'Scan the QR the app shows',
        ],
      EnrolMode.tv => const [
          'Add the customer and TV details',
          'Pick the EMI plan',
          'Install Prime Locker TV on the TV',
          'Scan the QR on the TV screen',
        ],
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(color: AppColors.field, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('HOW IT WORKS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8, color: AppColors.muted)),
          const SizedBox(height: 10),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: AppColors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.line2)),
                    child: Text('${i + 1}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.navy)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(steps[i], style: const TextStyle(fontSize: 13, color: AppColors.ink2))),
                ],
              ),
            ),
          if (mode == EnrolMode.newMobile)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text('Phone already set up? Pick “Running mobile” so the customer’s data isn’t erased.', style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.warn)),
            ),
        ],
      ),
    );
  }
}

/// Small strip on the enrolment steps showing which flow was picked.
/// [onChange] (usually a pop back to the picker) shows a "Change" link.
class ModeChip extends StatelessWidget {
  const ModeChip({super.key, required this.mode, this.onChange});

  final EnrolMode mode;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final change = onChange;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
      decoration: BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          SoftIcon(mode.icon, mode == EnrolMode.tv ? SoftTone.gold : (mode == EnrolMode.newMobile ? SoftTone.blue : SoftTone.purple), size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: mode.label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
                TextSpan(text: mode.retailerScans ? ' · you scan' : ' · phone scans'),
              ]),
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (change != null)
            GestureDetector(
              onTap: change,
              child: const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Text('Change', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.blue)),
              ),
            ),
        ],
      ),
    );
  }
}
