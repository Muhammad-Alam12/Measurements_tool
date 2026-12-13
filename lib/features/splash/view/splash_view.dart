import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_info.dart';
import '../../../core/widgets/brand_mark.dart';
import '../controller/splash_controller.dart';

/// Animated splash: picks up from the native launch screen (same teal and
/// mark), draws the protractor arc, swings the needle and fades in the name.
class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: BrandColors.tealDark,
      ),
      child: Scaffold(
        backgroundColor: BrandColors.teal,
        body: SizedBox.expand(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [BrandColors.tealLight, BrandColors.tealDark],
              ),
            ),
            child: SafeArea(
              child: TweenAnimationBuilder<double>(
                key: const ValueKey('splash-anim'),
                tween: Tween(begin: 0, end: 1),
                duration: controller.duration * 0.75,
                curve: Curves.easeOutCubic,
                builder: (context, t, _) {
                  final arc = (t / 0.55).clamp(0.0, 1.0);
                  final needle = ((t - 0.35) / 0.65).clamp(0.0, 1.0);
                  final text = ((t - 0.5) / 0.5).clamp(0.0, 1.0);
                  return Column(
                    children: [
                      const Spacer(flex: 3),
                      BrandMark(
                        size: 150,
                        progress: arc,
                        needleDegrees: 40 * Curves.elasticOut.transform(needle),
                      ),
                      const SizedBox(height: 28),
                      Opacity(
                        opacity: text,
                        child: Transform.translate(
                          offset: Offset(0, 12 * (1 - text)),
                          child: Column(
                            children: [
                              Text(
                                AppInfo.name,
                                style: Theme.of(context).textTheme.headlineLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                AppInfo.tagline,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(flex: 4),
                      Opacity(
                        opacity: text,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Text(
                            'v${AppInfo.version}',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
