import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../app/routes/app_routes.dart';

import 'ads_config.dart';
import 'ads_service.dart';

/// Wraps the whole app (via GetMaterialApp.builder) so a banner sits at the
/// bottom of every screen. Shows nothing when banners are off.
class BannerAdShell extends StatelessWidget {
  const BannerAdShell({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final ads = AdsService.maybe;
    final content = child ?? const SizedBox.shrink();
    if (ads == null || !ads.sdkAllowed) return content;
    return Obx(() {
      final on = ads.allOn.value && ads.bannerOn.value;
      final onSplash =
          ads.currentRoute.value.isEmpty ||
          ads.currentRoute.value == Routes.splash;
      if (!ads.sdkStarted.value || !on || onSplash) return content;
      return Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: content,
            ),
          ),
          const _BannerAdBox(),
        ],
      );
    });
  }
}

class _BannerAdBox extends StatefulWidget {
  const _BannerAdBox();

  @override
  State<_BannerAdBox> createState() => _BannerAdBoxState();
}

class _BannerAdBoxState extends State<_BannerAdBox> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_requested) {
      _requested = true;
      _load();
    }
  }

  Future<void> _load() async {
    final width = MediaQuery.sizeOf(context).width.truncate();
    final size =
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width) ??
        AdSize.banner;
    if (!mounted) return;
    final ad = BannerAd(
      adUnitId: AdsConfig.bannerId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    );
    setState(() => _ad = ad);
    await ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    final bottom = MediaQuery.paddingOf(context).bottom;
    if (ad == null || !_loaded) return SizedBox(height: bottom);
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: AdWidget(ad: ad),
        ),
      ),
    );
  }
}
