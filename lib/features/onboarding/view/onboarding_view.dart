import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ads/ads_config.dart';
import '../../../core/constants/tools.dart';
import '../../../core/widgets/brand_mark.dart';
import '../controller/onboarding_controller.dart';
import '../widgets/permission_tile.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: Obx(
                () => Row(
                  children: [
                    if (controller.page.value > 0)
                      IconButton(
                        tooltip: 'Back',
                        onPressed: controller.back,
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    const Spacer(),
                    if (!controller.isLastPage)
                      TextButton(
                        onPressed: controller.finish,
                        child: const Text('Skip'),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: controller.pageController,
                onPageChanged: (i) => controller.page.value = i,
                children: [
                  for (final p in controller.pages) _InfoPage(page: p),
                  _PermissionsPage(controller: controller),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Obx(() {
                final last = controller.isLastPage;
                return Row(
                  children: [
                    for (var i = 0; i <= controller.permissionsPage; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(right: 6),
                        width: controller.page.value == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: controller.page.value == i
                              ? scheme.primary
                              : scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: controller.next,
                      iconAlignment: IconAlignment.end,
                      icon: Icon(
                        last
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(last ? 'Get started' : 'Next'),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({required this.page});

  final OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight - 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Art(page: page),
              const SizedBox(height: 36),
              Text(
                page.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                page.body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Art extends StatelessWidget {
  const _Art({required this.page});

  final OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    switch (page.art) {
      case OnboardingArt.brand:
        return Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(44),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [BrandColors.tealLight, BrandColors.tealDark],
            ),
            boxShadow: [
              BoxShadow(
                color: BrandColors.teal.withValues(alpha: 0.35),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: const Center(child: BrandMark(size: 130)),
        );
      case OnboardingArt.tools:
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final t in Tools.all)
              Tooltip(
                message: t.title,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: t.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(t.icon, color: t.color, size: 28),
                ),
              ),
          ],
        );
      case OnboardingArt.sensors:
      case OnboardingArt.history:
        return Container(
          width: 170,
          height: 170,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [scheme.primaryContainer, scheme.tertiaryContainer],
            ),
          ),
          child: Icon(page.icon, size: 76, color: scheme.onPrimaryContainer),
        );
    }
  }
}

class _PermissionsPage extends StatelessWidget {
  const _PermissionsPage({required this.controller});

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Permissions',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Grant only what you need. Each tool asks again when you open it, '
          'and tools that need nothing extra work right away.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Obx(
          () => PermissionTile(
            icon: Icons.photo_camera_rounded,
            title: 'Camera',
            subtitle: 'Camera measure, camera angle and plumb bob',
            state: controller.camera.value,
            onTap: controller.requestCamera,
          ),
        ),
        Obx(
          () => PermissionTile(
            icon: Icons.mic_rounded,
            title: 'Microphone',
            subtitle: 'Sound level meter (audio is never recorded or stored)',
            state: controller.microphone.value,
            onTap: controller.requestMicrophone,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Motion, compass and light sensors need no permission.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (AdsConfig.enabled) ...[
          const SizedBox(height: 12),
          Text(
            'MeasureKit is free and supported by ads. See Settings for the '
            'Privacy Policy and Terms & Conditions.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
