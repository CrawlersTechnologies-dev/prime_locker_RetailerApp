import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/app_store.dart';
import '../data/models.dart';
import 'fields.dart';
import 'ui.dart';

/// Bottom sheet frame with a grab handle and title.
Future<T?> showAppSheet<T>(BuildContext context, {required String title, String? subtitle, required Widget Function(BuildContext) builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.line2, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.muted)),
              ],
              const SizedBox(height: 16),
              Flexible(child: builder(ctx)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Yes/no confirmation. Returns true when confirmed.
Future<bool> confirmSheet(BuildContext context, {required String title, required String message, required String confirmLabel, bool danger = false}) async {
  final result = await showAppSheet<bool>(
    context,
    title: title,
    subtitle: message,
    builder: (ctx) => Row(
      children: [
        Expanded(child: SecondaryButton(label: 'Cancel', height: 52, onPressed: () => Navigator.pop(ctx, false))),
        const SizedBox(width: 10),
        Expanded(child: PrimaryButton(label: confirmLabel, danger: danger, onPressed: () => Navigator.pop(ctx, true))),
      ],
    ),
  );
  return result ?? false;
}

/// Pick a customer (used by Home shortcuts that need one: Record payment, Unlock code).
Future<Customer?> pickCustomer(BuildContext context, {required String title, bool Function(Customer)? where}) {
  final list = store.customers.where(where ?? (Customer _) => true).toList();
  return showAppSheet<Customer>(
    context,
    title: title,
    builder: (ctx) => _CustomerPicker(customers: list),
  );
}

class _CustomerPicker extends StatefulWidget {
  const _CustomerPicker({required this.customers});
  final List<Customer> customers;

  @override
  State<_CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends State<_CustomerPicker> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    final now = store.now;
    final list = widget.customers
        .where((c) => q.isEmpty || '${c.name} ${c.phone} ${c.device.model} ${c.device.imei1}'.toLowerCase().contains(q.toLowerCase()))
        .toList();
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Column(
        children: [
          AppField(label: 'Search', hint: 'Name, phone or IMEI', onChanged: (v) => setState(() => q = v)),
          const SizedBox(height: 8),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No customers match', style: TextStyle(color: AppColors.muted)))
                : ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.divider),
                    itemBuilder: (_, i) {
                      final c = list[i];
                      final s = c.status(now);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: InitialsAvatar(initials: c.initials, index: c.avatar),
                        title: Text(c.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        subtitle: Text(c.summary(now), style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                        trailing: StatusBadge(s.label, s.tone),
                        onTap: () => Navigator.pop(context, c),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Single text input in a sheet (e.g. "Message on screen"). Returns the text.
Future<String?> inputSheet(BuildContext context, {required String title, String? subtitle, required String label, String? hint, required String action, int maxLength = 160}) {
  final controller = TextEditingController();
  return showAppSheet<String>(
    context,
    title: title,
    subtitle: subtitle,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppField(label: label, hint: hint, controller: controller, maxLines: 3, maxLength: maxLength, autofocus: true, onChanged: (_) => setState(() {})),
          const SizedBox(height: 16),
          PrimaryButton(
            label: action,
            onPressed: controller.text.trim().isEmpty ? null : () => Navigator.pop(ctx, controller.text.trim()),
          ),
        ],
      ),
    ),
  );
}
