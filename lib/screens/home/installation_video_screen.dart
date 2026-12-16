import 'package:flutter/material.dart';

import '../../core/launch.dart';
import '../../l10n/app_localizations.dart';
import '../../data/app_store.dart';
import '../../widgets/brand.dart';

/// Installation Video (replaces Assign License on the dashboard). Shows the three enrolment
/// videos — New Device, Running Device, WiFi Activation — from the server; each opens on tap.
class InstallationVideoScreen extends StatefulWidget {
  const InstallationVideoScreen({super.key});

  @override
  State<InstallationVideoScreen> createState() => _InstallationVideoScreenState();
}

class _InstallationVideoScreenState extends State<InstallationVideoScreen> {
  late Future<List<Map<String, dynamic>>> _videos = store.enrollmentVideos();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final meta = {
      'NEW_DEVICE': (l.ivNewTitle, l.ivNewSub, Icons.phone_android_rounded),
      'RUNNING_DEVICE': (l.ivRunningTitle, l.ivRunningSub, Icons.smartphone_rounded),
      'WIFI_ACTIVATION': (l.ivWifiTitle, l.ivWifiSub, Icons.wifi_rounded),
    };
    return BrandScaffold(
      title: l.ivTitle,
      body: RefreshIndicator(
        color: Brand.gold,
        onRefresh: () async => setState(() => _videos = store.enrollmentVideos()),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _videos,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator(color: Brand.gold));
            }
            final videos = snap.data ?? const [];
            return ListView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
              children: [
                Text(l.ivSubtitle, style: const TextStyle(fontSize: 14, color: Brand.sub)),
                const SizedBox(height: 14),
                for (final cat in const ['NEW_DEVICE', 'RUNNING_DEVICE', 'WIFI_ACTIVATION'])
                  _VideoTile(
                    meta: meta[cat]!,
                    url: _urlFor(videos, cat),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Temporary placeholder video so every entry is playable in the demo. The admin can set the
  /// real tutorial per category from the panel; when they do, that URL replaces this.
  static const _placeholder = 'https://www.youtube.com/watch?v=jNQXAC9IVRw';

  String _urlFor(List<Map<String, dynamic>> videos, String cat) {
    for (final v in videos) {
      if (v['category'] == cat) {
        final u = (v['youtube_url'] ?? v['video_url'] ?? '').toString();
        if (u.isNotEmpty) return u;
      }
    }
    return _placeholder;
  }
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.meta, required this.url});

  final (String, String, IconData) meta;
  final String url;

  @override
  Widget build(BuildContext context) {
    final ready = url.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: ready ? () => openLink(context, url) : null,
        child: GoldCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ready ? null : const Color(0x14FFFFFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ready
                    // YouTube-style red play badge for videos that are linked.
                    ? Container(
                        width: 46,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: const Color(0xFFFF0000), borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
                      )
                    : Icon(meta.$3, color: Brand.sub, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meta.$1, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 3),
                    Text(ready ? meta.$2 : AppLocalizations.of(context).ivNotAdded, style: const TextStyle(fontSize: 12.5, color: Brand.sub)),
                  ],
                ),
              ),
              Icon(ready ? Icons.open_in_new_rounded : Icons.hourglass_empty_rounded, color: Brand.sub, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
