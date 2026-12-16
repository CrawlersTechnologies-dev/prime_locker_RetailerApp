import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/app_languages.dart';
import '../../data/app_store.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/brand.dart';
import '../../widgets/ui.dart';

/// App language picker — one card per language in its own script, gold highlight on
/// the selected one, and a "Set Language" button that applies it (#10, client design).
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late String _picked = store.languageCode;

  Future<void> _apply() async {
    await store.setLanguageCode(_picked);
    if (!mounted) return;
    showToast(context, AppLocalizations.of(context).languageUpdated);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppScreen(
      title: l.appLanguage,
      subtitle: l.chooseLanguage,
      bottom: GoldButton(label: l.setLanguageButton, icon: Icons.check_rounded, onPressed: _apply),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(l.languageSubtitle, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
          ),
          for (final lang in kAppLanguages) ...[
            _LanguageCard(
              lang: lang,
              selected: lang.code == _picked,
              onTap: () => setState(() => _picked = lang.code),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.lang, required this.selected, required this.onTap});

  final AppLanguage lang;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: selected ? const Color(0x1AD8AA36) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? AppColors.gold : const Color(0xFFE2E7EF), width: selected ? 2 : 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang.native,
                      textDirection: lang.code == 'ur' ? TextDirection.rtl : TextDirection.ltr,
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: selected ? AppColors.goldText : AppColors.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(lang.english, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                color: selected ? AppColors.gold : const Color(0xFFC3CBD8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
