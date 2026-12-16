import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/models.dart';
import '../../widgets/fields.dart';
import '../../widgets/ui.dart';
import 'enrol_start_screen.dart';

/// R-03 · New customer (step 1 of 3)
class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({super.key, required this.draft});

  final EnrolDraft draft;

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  late final draft = widget.draft;
  final name = TextEditingController();
  final phone = TextEditingController();
  final alt = TextEditingController();
  final address = TextEditingController();
  bool showAlt = false;
  Map<String, String> errors = {};

  @override
  void dispose() {
    for (final c in [name, phone, alt, address]) {
      c.dispose();
    }
    super.dispose();
  }

  void _continue() {
    final e = <String, String>{};
    if (name.text.trim().length < 3) e['name'] = 'Enter the customer’s full name';
    if (!isIndianMobile(phone.text)) e['phone'] = 'Enter a 10-digit WhatsApp number';
    if (showAlt && alt.text.trim().isNotEmpty && !isIndianMobile(alt.text)) e['alt'] = 'Enter a 10-digit number, or leave it empty';
    if (address.text.trim().length < 5) e['address'] = 'Enter the address';
    if (!draft.idFront) e['idFront'] = 'Add the front photo';
    if (!draft.idBack) e['idBack'] = 'Add the back photo';
    if (!draft.consent) e['consent'] = 'The customer must agree before the device can be enrolled';
    setState(() => errors = e);
    if (e.isNotEmpty) return;

    draft
      ..name = name.text.trim()
      ..phone = phone.text.trim()
      ..altPhone = alt.text.trim()
      ..address = address.text.trim();
    Navigator.of(context).pushNamed(Routes.enrolDevice, arguments: draft);
  }

  // TODO(api): open the camera with image_picker and upload the photo.
  void _photo(bool front) => setState(() {
        if (front) {
          draft.idFront = true;
          errors.remove('idFront');
        } else {
          draft.idBack = true;
          errors.remove('idBack');
        }
      });

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'New customer',
      trailing: const StepLabel(1),
      below: const StepBar(step: 1),
      bottom: PrimaryButton(label: 'Continue to device', onPressed: _continue),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          ModeChip(mode: draft.mode, onChange: () => Navigator.of(context).maybePop()),
          const SizedBox(height: 16),
          const Text('Customer details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          const Text('Reminders are sent to this number on WhatsApp.', style: TextStyle(fontSize: 14, color: AppColors.muted)),
          const SizedBox(height: 18),
          AppField(label: 'Full name', controller: name, error: errors['name'], textCapitalization: TextCapitalization.words),
          const SizedBox(height: 16),
          AppField(label: 'Mobile number (WhatsApp)', controller: phone, keyboardType: TextInputType.phone, prefixText: '+91 ', inputFormatters: digitsOnly(10), error: errors['phone']),
          if (!showAlt)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => showAlt = true),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 36)),
                child: const Text('+ Add alternate number', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.blue)),
              ),
            ),
          if (showAlt) ...[
            const SizedBox(height: 16),
            AppField(label: 'Alternate number', labelSuffix: '(optional)', controller: alt, keyboardType: TextInputType.phone, prefixText: '+91 ', inputFormatters: digitsOnly(10), error: errors['alt']),
          ],
          const SizedBox(height: 16),
          AppField(label: 'Address', controller: address, hint: 'House no., street, village or town', error: errors['address'], textCapitalization: TextCapitalization.sentences),
          const SizedBox(height: 16),
          const Text('ID proof · Aadhaar or Voter ID', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink2)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: UploadTile(label: 'Front photo', done: draft.idFront, error: errors.containsKey('idFront'), onTap: () => _photo(true))),
              const SizedBox(width: 10),
              Expanded(child: UploadTile(label: 'Back photo', done: draft.idBack, error: errors.containsKey('idBack'), onTap: () => _photo(false))),
            ],
          ),
          if (errors.containsKey('idFront') || errors.containsKey('idBack'))
            const Padding(padding: EdgeInsets.only(top: 6), child: Text('Add both photos of the ID', style: TextStyle(fontSize: 12, color: AppColors.bad))),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => setState(() {
              draft.consent = !draft.consent;
              errors.remove('consent');
            }),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.field,
                borderRadius: BorderRadius.circular(12),
                border: errors.containsKey('consent') ? Border.all(color: AppColors.bad) : null,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: draft.consent,
                      activeColor: AppColors.navy,
                      onChanged: (v) => setState(() {
                        draft.consent = v ?? false;
                        errors.remove('consent');
                      }),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      draft.mode == EnrolMode.tv
                          ? 'Customer agrees that the TV can be locked and managed until the EMI is fully paid.'
                          : 'Customer agrees that the phone can be locked, tracked and managed until the EMI is fully paid.',
                      style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.ink2),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (errors['consent'] != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(errors['consent']!, style: const TextStyle(fontSize: 12, color: AppColors.bad))),
        ],
      ),
    );
  }
}
