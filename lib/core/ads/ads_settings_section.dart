import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'ads_service.dart';

/// Settings > Ads: one switch for every ad at once, then one per ad type.
/// The per-type switches keep their own setting while "All ads" is off and
/// are greyed out until it is back on.
class AdsSettingsSection extends StatelessWidget {
  const AdsSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ads = AdsService.maybe;
    if (ads == null) return const SizedBox.shrink();
    return Obx(() {
      final all = ads.allOn.value;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            key: const ValueKey('ads-all'),
            secondary: const Icon(Icons.campaign_rounded),
            title: const Text('All ads'),
            subtitle: Text(
              all ? 'Turn off to hide every ad' : 'Every ad is off',
            ),
            value: all,
            onChanged: ads.setAll,
          ),
          SwitchListTile(
            key: const ValueKey('ads-app-open'),
            secondary: const Icon(Icons.open_in_new_rounded),
            title: const Text('App-open ad'),
            subtitle: const Text('When the app comes back from the background'),
            value: ads.appOpenOn.value,
            onChanged: all ? ads.setAppOpen : null,
          ),
          SwitchListTile(
            key: const ValueKey('ads-banner'),
            secondary: const Icon(Icons.view_day_rounded),
            title: const Text('Banner ads'),
            subtitle: const Text('At the bottom of every screen'),
            value: ads.bannerOn.value,
            onChanged: all ? ads.setBanner : null,
          ),
          SwitchListTile(
            key: const ValueKey('ads-interstitial'),
            secondary: const Icon(Icons.fullscreen_rounded),
            title: const Text('Full-screen ads on actions'),
            subtitle: const Text('Opening a tool, saving, taking a photo'),
            value: ads.interstitialOn.value,
            onChanged: all ? ads.setInterstitial : null,
          ),
        ],
      );
    });
  }
}
