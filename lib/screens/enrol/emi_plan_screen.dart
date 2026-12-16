import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/fields.dart';
import '../../widgets/lock_mode.dart';
import '../../widgets/ui.dart';

/// R-08 · EMI plan (step 3 of 3)
class EmiPlanScreen extends StatefulWidget {
  const EmiPlanScreen({super.key, required this.draft});

  final EnrolDraft draft;

  @override
  State<EmiPlanScreen> createState() => _EmiPlanScreenState();
}

class _EmiPlanScreenState extends State<EmiPlanScreen> {
  static const tenures = [6, 9, 12, 18];
  static const minDownPct = 15; // TODO(api): from the EMI plan template (A-19)

  late final down = TextEditingController(text: '${widget.draft.down > 0 ? widget.draft.down : (widget.draft.price * 0.2).ceil()}');
  late int months = widget.draft.months;
  late DateTime firstDue = widget.draft.firstDue ?? DateTime(store.now.year, store.now.month + 1, store.now.day);
  late bool autoLock = widget.draft.autoLock;
  late LockMode lockMode = widget.draft.lockMode;
  late List<String> lockedApps = List.of(widget.draft.lockedApps);
  String? downError;

  EnrolDraft get d => widget.draft;
  int get downValue => parseAmount(down.text) ?? 0;
  int get financed => d.price - downValue;
  int get monthly => months > 0 && financed > 0 ? (financed / months).ceil() : 0;

  @override
  void dispose() {
    down.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = store.now;
    final picked = await showDatePicker(
      context: context,
      initialDate: firstDue,
      firstDate: now.add(const Duration(days: 1)),
      lastDate: DateTime(now.year, now.month + 3, now.day),
      helpText: 'First due date',
    );
    if (picked != null) setState(() => firstDue = picked);
  }

  void _continue() {
    final min = (d.price * minDownPct / 100).ceil();
    String? e;
    if (downValue >= d.price) {
      e = 'Down payment must be less than the device price';
    } else if (downValue < min) {
      e = 'At least $minDownPct% (${inr(min)}) is needed';
    }
    setState(() => downError = e);
    if (e != null) return;
    if (lockMode == LockMode.apps && lockedApps.isEmpty) {
      showToast(context, 'Choose the apps to lock, or pick Mobile lock.', error: true);
      return;
    }
    if (store.keysLeft <= 0) {
      showToast(context, 'You have no enrolment keys left. Request more from ${store.profile.parentName}.', error: true);
      return;
    }
    d
      ..down = downValue
      ..months = months
      ..firstDue = firstDue
      ..autoLock = autoLock
      ..lockMode = lockMode
      ..lockedApps = lockedApps;
    Navigator.of(context).pushNamed(Routes.enrolQr, arguments: d);
  }

  Future<void> _chooseApps() async {
    final apps = await pickLockApps(context, options: lockableAppsFor(d.type), current: lockedApps, noun: d.type.noun);
    if (apps != null && mounted) setState(() => lockedApps = apps);
  }

  @override
  Widget build(BuildContext context) {
    final keys = store.keysLeft;
    return AppScreen(
      title: 'EMI plan',
      trailing: const StepLabel(3),
      below: const StepBar(step: 3),
      bottom: PrimaryButton(label: 'Collect ${inr(downValue)} & enrol ${d.type.noun}', onPressed: keys > 0 ? _continue : null),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            decoration: BoxDecoration(gradient: AppGradients.collection, borderRadius: BorderRadius.circular(20), boxShadow: AppShadows.strong),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Monthly EMI', style: TextStyle(fontSize: 13, color: Color(0xFFB9C6DA))),
                const SizedBox(height: 2),
                Text(monthly > 0 ? inr(monthly) : '—', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: AppColors.white)),
                Text('× $months months · ${inr(financed > 0 ? financed : 0)} financed', style: const TextStyle(fontSize: 13, color: Color(0xFFB9C6DA))),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: ValueField(label: 'Device price', value: inr(d.price), muted: true)),
              const SizedBox(width: 10),
              Expanded(
                child: AppField(
                  label: 'Down payment',
                  controller: down,
                  prefixText: '₹ ',
                  keyboardType: TextInputType.number,
                  inputFormatters: digitsOnly(7),
                  error: downError,
                  onChanged: (_) => setState(() => downError = null),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Tenure', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink2)),
          const SizedBox(height: 6),
          Segmented<int>(options: tenures, value: months, labelOf: (m) => '$m mo', onChanged: (m) => setState(() => months = m)),
          const SizedBox(height: 16),
          ValueField(
            label: 'First due date',
            value: '${shortDate(firstDue)} · then every ${ordinal(firstDue.day)}',
            onTap: _pickDate,
            suffix: const Icon(Icons.calendar_month_outlined, color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Row(
              children: [
                const SoftIcon(Icons.lock_outline_rounded, SoftTone.red),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Auto-lock if unpaid', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      Text('After a 3-day grace period', style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
                    ],
                  ),
                ),
                AppToggle(value: autoLock, label: 'Auto-lock if unpaid', onChanged: (v) => setState(() => autoLock = v)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Lock type', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink2)),
          const SizedBox(height: 6),
          LockModePicker(
            mode: lockMode,
            apps: lockedApps,
            noun: d.type.noun,
            onMode: (m) async {
              setState(() => lockMode = m);
              if (m == LockMode.apps && lockedApps.isEmpty) await _chooseApps();
            },
            onChooseApps: _chooseApps,
          ),
          const SizedBox(height: 16),
          NoteBox(
            tone: keys > 5 ? Tone.info : (keys > 0 ? Tone.warn : Tone.bad),
            icon: Icons.key_outlined,
            text: keys > 0
                ? 'Uses 1 enrolment key · $keys left'
                : 'No enrolment keys left. Request keys from ${store.profile.parentName} before enrolling.',
          ),
        ],
      ),
    );
  }
}
