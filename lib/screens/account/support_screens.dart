import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/launch.dart';
import '../../data/app_store.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/fields.dart';
import '../../widgets/sheets.dart';
import '../../widgets/ui.dart';

// Support team numbers (provided by the client).
const _supportPhone = '+91 76761 46074';
const _supportPhone2 = '+91 63662 26074';
const _salesPhone = '+91 63662 26749';

// =====================================================================
// R-22 · Help & support
// =====================================================================

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key, this.asTab = false});

  /// Shown as a bottom tab (no back button).
  final bool asTab;

  static (String, Tone) _status(AppLocalizations l, RequestStatus s) => switch (s) {
        RequestStatus.open => (l.reqOpen, Tone.warn),
        RequestStatus.inProgress => (l.reqInProgress, Tone.info),
        RequestStatus.resolved => (l.reqResolved, Tone.ok),
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = AppLocalizations.of(context);
        final list = store.supportRequests;
        return AppScreen(
          title: l.supTitle,
          subtitle: l.supSubtitle,
          showBack: !asTab,
          bottom: PrimaryButton(label: l.supNewRequest, icon: Icons.add_rounded, onPressed: () => Navigator.of(context).pushNamed(Routes.newRequest)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
            children: [
              DarkCard(
                icon: Icons.headset_mic_rounded,
                title: l.supNeedHelp,
                subtitle: l.supNeedHelpSub,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _GoldChip(icon: Icons.call_rounded, label: l.actionCall, onTap: () => callNumber(context, _supportPhone)),
                    _GoldChip(icon: Icons.chat_rounded, label: l.actionWhatsApp, onTap: () => openWhatsApp(context, _supportPhone, text: '${l.supWaIntro}${store.profile.name}${l.supWaIntro2}')),
                    _GoldChip(icon: Icons.schedule_rounded, label: l.supHours1),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SectionHeader(l.supContact),
              const SizedBox(height: 8),
              _NumberCard(title: l.supCustomerSupport, phone: _supportPhone, languages: [l.langKannada, l.langHindi, l.langEnglish]),
              const SizedBox(height: 10),
              _NumberCard(title: l.supSalesKeys, phone: _salesPhone, languages: [l.langKannada, l.langEnglish]),
              const SizedBox(height: 18),
              SectionHeader(l.supTeam),
              const SizedBox(height: 8),
              _NumberCard(title: l.supTeam, phone: _supportPhone, languages: [l.langKannada, l.langHindi, l.langEnglish]),
              const SizedBox(height: 10),
              _NumberCard(title: l.supTeam, phone: _supportPhone2, languages: [l.langKannada, l.langHindi, l.langEnglish]),
              const SizedBox(height: 10),
              _NumberCard(title: l.supSalesExec, phone: _salesPhone, languages: [l.langKannada, l.langEnglish]),
              const SizedBox(height: 18),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    KeyValueRow(l.supPhoneSupport, l.supPhoneHours),
                    KeyValueRow(l.actionWhatsApp, l.supWhatsReply),
                    KeyValueRow(l.supRequests, l.supRequestsAns, last: true),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SectionHeader(l.supYourRequests),
              const SizedBox(height: 8),
              if (list.isEmpty)
                Text(l.supNoRequests, style: const TextStyle(color: AppColors.muted))
              else
                for (final r in list) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('#${r.id}', style: kMono.copyWith(fontSize: 12.5, color: AppColors.muted)),
                            const Spacer(),
                            StatusBadge(_status(l, r.status).$1, _status(l, r.status).$2),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(r.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        Text(r.subtitle, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        );
      },
    );
  }
}

/// Gold pill on the dark "Need help?" card.
class _GoldChip extends StatelessWidget {
  const _GoldChip({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.gold,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppColors.navy),
              const SizedBox(width: 5),
              Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.navy)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Support number with language chips and Call / WhatsApp buttons (client reference).
class _NumberCard extends StatelessWidget {
  const _NumberCard({required this.title, required this.phone, required this.languages});

  final String title;
  final String phone;
  final List<String> languages;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    Widget button(String label, IconData icon, Color bg, VoidCallback onTap) => Expanded(
          child: Material(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onTap,
              child: SizedBox(
                height: 44,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 18, color: AppColors.white),
                    const SizedBox(width: 6),
                    Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.white)),
                  ],
                ),
              ),
            ),
          ),
        );
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SoftIcon(Icons.support_agent_rounded, SoftTone.gold, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                    Text(ltr(phone), textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final l in languages)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.warnBg, borderRadius: BorderRadius.circular(999)),
                  child: Text(l, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.goldText)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              button(t.actionCall, Icons.call_rounded, AppColors.navy, () => callNumber(context, phone)),
              const SizedBox(width: 10),
              button(t.actionWhatsApp, Icons.chat_rounded, const Color(0xFF1FB955), () => openWhatsApp(context, phone, text: '${t.supWaIntro}${store.profile.name}${t.supWaIntro2}')),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// R-23 · New support request
// =====================================================================

class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen({super.key});

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  // Stable English IDs (sent to backend); labels are localized for display only.
  static const categories = ['Unlock code', 'Phone not locking', 'Payment', 'App issue', 'Other'];
  String category = 'Unlock code';

  String _catLabel(AppLocalizations l, String c) => switch (c) {
        'Unlock code' => l.catUnlockCode,
        'Phone not locking' => l.catNotLocking,
        'Payment' => l.catPayment,
        'App issue' => l.catAppIssue,
        _ => l.catOther,
      };
  Customer? customer;
  final description = TextEditingController();
  String? shotPath;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    description.dispose();
    super.dispose();
  }

  Future<void> _pickCustomer() async {
    final c = await pickCustomer(context, title: AppLocalizations.of(context).supWhichCustomer);
    if (c != null) setState(() => customer = c);
  }

  /// Real screenshot picker — camera or gallery (was a dummy toggle before).
  Future<void> _pickShot() async {
    final l = AppLocalizations.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.photo_camera_rounded, color: AppColors.navy), title: Text(l.takePhoto), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
            ListTile(leading: const Icon(Icons.photo_library_rounded, color: AppColors.navy), title: Text(l.chooseGallery), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final x = await ImagePicker().pickImage(source: source, imageQuality: 80, maxWidth: 1400);
      if (x != null && mounted) setState(() => shotPath = x.path);
    } catch (_) {
      if (mounted) showToast(context, source == ImageSource.camera ? l.supCantOpenCamera : l.supCantOpenPhotos, error: true);
    }
  }

  Future<void> _send() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final r = await store.createSupportRequest(category: category, customer: customer, description: description.text);
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      showToast(context, '${l.supReqSentPrefix}#${r.id}${l.supReqSentSuffix}');
      Navigator.of(context).pop();
    } on AppError catch (e) {
      setState(() {
        error = e.message;
        busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppScreen(
      title: l.supNewRequest,
      bottom: PrimaryButton(label: l.supSendRequest, busy: busy, onPressed: _send),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(l.supWhatProblem, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink2)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in categories)
                ChoiceChip(
                  label: Text(_catLabel(l, c)),
                  selected: category == c,
                  onSelected: (_) => setState(() => category = c),
                  showCheckmark: false,
                  selectedColor: AppColors.navy,
                  backgroundColor: AppColors.white,
                  side: BorderSide(color: category == c ? AppColors.navy : AppColors.line2),
                  labelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: category == c ? AppColors.white : AppColors.ink2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
            ],
          ),
          const SizedBox(height: 18),
          ValueField(
            label: l.supCustomerOrDevice,
            value: customer == null ? l.supOptionalTap : '${customer!.name} · ${customer!.device.model}',
            onTap: _pickCustomer,
            suffix: const Icon(Icons.expand_more_rounded, color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          AppField(
            label: l.supDescribe,
            controller: description,
            maxLines: 5,
            maxLength: 500,
            hint: l.supDescribeHint,
            error: error,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) {
              if (error != null) setState(() => error = null);
            },
          ),
          const SizedBox(height: 16),
          if (shotPath == null)
            UploadTile(label: l.supAddScreenshot, done: false, onTap: _pickShot)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  Image.file(File(shotPath!), width: double.infinity, height: 190, fit: BoxFit.cover),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.black54,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => setState(() => shotPath = null),
                        child: const Padding(padding: EdgeInsets.all(6), child: Icon(Icons.close_rounded, color: Colors.white, size: 20)),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Material(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: _pickShot,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.refresh_rounded, color: Colors.white, size: 16),
                            const SizedBox(width: 5),
                            Text(l.actionReplace, style: const TextStyle(color: Colors.white, fontSize: 13)),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
