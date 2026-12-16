import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../widgets/fields.dart';
import '../../widgets/ui.dart';
import 'enrol_start_screen.dart';

/// R-04 · Prime QR · Register device (step 2 of 3)
class RegisterDeviceScreen extends StatefulWidget {
  const RegisterDeviceScreen({super.key, required this.draft});

  final EnrolDraft draft;

  @override
  State<RegisterDeviceScreen> createState() => _RegisterDeviceScreenState();
}

class _RegisterDeviceScreenState extends State<RegisterDeviceScreen> {
  late final model = TextEditingController(text: widget.draft.model);
  late final imei1 = TextEditingController(text: widget.draft.imei1);
  late final imei2 = TextEditingController(text: widget.draft.imei2);
  late final price = TextEditingController(text: widget.draft.price > 0 ? '${widget.draft.price}' : '');
  late DeviceType type = widget.draft.type;
  Map<String, String> errors = {};
  bool? supported; // null = not checked yet
  Timer? debounce;

  @override
  void initState() {
    super.initState();
    model.addListener(_scheduleCheck);
    if (model.text.isNotEmpty) _scheduleCheck();
  }

  @override
  void dispose() {
    debounce?.cancel();
    for (final c in [model, imei1, imei2, price]) {
      c.dispose();
    }
    super.dispose();
  }

  void _scheduleCheck() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 500), () async {
      final ok = await store.checkModel(type, model.text);
      if (mounted) setState(() => supported = model.text.trim().isEmpty ? null : ok);
    });
  }

  EnrolMode get mode => widget.draft.mode;

  // TODO(api): scan with the camera (mobile_scanner package) and fill IMEI 1 / IMEI 2.
  void _scan() {
    showToast(context, 'Barcode scanning is added with the camera package. Type the IMEI for now.');
  }

  void _continue() {
    final e = <String, String>{};
    if (model.text.trim().isEmpty) e['model'] = 'Enter the brand and model';
    // Simple checks for now. TODO(api): the backend checks the IMEI (15 digits + Luhn via
    // isValidImei in core/format.dart), duplicates across all retailers, and model support.
    if (type == DeviceType.android) {
      final i1 = digitsOf(imei1.text);
      final i2 = digitsOf(imei2.text);
      if (i1.isEmpty) {
        e['imei1'] = 'Enter the IMEI. Dial *#06# on the phone to see it.';
      } else if (store.customers.any((c) => c.device.imei1 == i1)) {
        e['imei1'] = 'This IMEI is already enrolled';
      }
      if (i2.isNotEmpty && i2 == i1) e['imei2'] = 'IMEI 2 can’t be the same as IMEI 1';
    } else if (imei1.text.trim().isEmpty) {
      e['imei1'] = 'Enter the serial number';
    }
    final p = parseAmount(price.text);
    if (p == null || p <= 0) e['price'] = 'Enter the device price in rupees';
    setState(() => errors = e);
    if (e.isNotEmpty) return;

    widget.draft
      ..type = type
      ..model = model.text.trim()
      ..imei1 = imei1.text.trim()
      ..imei2 = type == DeviceType.android ? imei2.text.trim() : ''
      ..price = p!;
    Navigator.of(context).pushNamed(Routes.enrolEmi, arguments: widget.draft);
  }

  @override
  Widget build(BuildContext context) {
    final isAndroid = type == DeviceType.android;
    return AppScreen(
      title: mode == EnrolMode.tv ? 'Register TV' : 'Register ${mode.label.toLowerCase()}',
      trailing: const StepLabel(2),
      below: const StepBar(step: 2),
      bottom: PrimaryButton(label: 'Continue to EMI plan', onPressed: _continue),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          ModeChip(mode: mode),
          const SizedBox(height: 16),
          // Only a new (resettable) phone can be an iPhone: iPhones need a fresh setup to be supervised.
          // Running mobiles are Android only, and TVs are always TVs.
          if (mode == EnrolMode.newMobile) ...[
            Segmented<DeviceType>(
              options: const [DeviceType.android, DeviceType.iphone],
              value: type,
              labelOf: (t) => t.label,
              onChanged: (t) => setState(() {
                type = t;
                errors = {};
                _scheduleCheck();
              }),
            ),
            const SizedBox(height: 16),
          ],
          if (mode == EnrolMode.runningMobile) ...[
            const NoteBox(
              tone: Tone.info,
              icon: Icons.info_outline_rounded,
              text: 'Android phones only. The customer’s apps, photos and contacts stay as they are.',
            ),
            const SizedBox(height: 16),
          ],
          if (isAndroid) ...[
            AppCard(
              onTap: _scan,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              radius: 14,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(gradient: AppGradients.navy, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.white),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Scan IMEI barcode', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        Text('On the box, or dial *#06# on the phone', style: TextStyle(fontSize: 13, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.faint),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          AppField(
            label: 'Brand and model',
            controller: model,
            hint: type == DeviceType.tv ? 'TCL 55″ P7K' : type == DeviceType.iphone ? 'iPhone 15' : 'Samsung Galaxy A15',
            error: errors['model'],
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),
          AppField(
            label: isAndroid ? 'IMEI 1' : 'Serial number',
            controller: imei1,
            mono: true,
            keyboardType: isAndroid ? TextInputType.number : TextInputType.text,
            inputFormatters: isAndroid ? digitsOnly(15) : null,
            textCapitalization: TextCapitalization.characters,
            error: errors['imei1'],
            helper: isAndroid ? null : (type == DeviceType.tv ? 'On the sticker on the back of the TV' : 'Settings → General → About'),
          ),
          if (isAndroid) ...[
            const SizedBox(height: 16),
            AppField(label: 'IMEI 2', labelSuffix: '(dual-SIM phones)', controller: imei2, mono: true, keyboardType: TextInputType.number, inputFormatters: digitsOnly(15), error: errors['imei2']),
          ],
          const SizedBox(height: 16),
          AppField(label: 'Device price', controller: price, prefixText: '₹ ', keyboardType: TextInputType.number, inputFormatters: digitsOnly(7), error: errors['price']),
          const SizedBox(height: 16),
          if (supported == true)
            NoteBox(
              tone: Tone.ok,
              icon: Icons.check_circle_rounded,
              title: 'Model supported',
              text: switch (type) {
                DeviceType.android => 'Lock, camera, apps, location and offline code all available.',
                DeviceType.iphone => 'Lock, apps and location work once the iPhone is supervised by Prime Locker.',
                DeviceType.tv => 'Screen lock and messages available. Other controls depend on the TV model.',
              },
            ),
        ],
      ),
    );
  }
}
