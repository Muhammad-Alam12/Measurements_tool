import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: controller.finish,
                child: const Text('Skip'),
              ),
            ),
            Expanded(
              child: PageView(
                controller: controller.pageController,
                onPageChanged: (i) => controller.page.value = i,
                children: [
                  for (final p in controller.pages)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 160,
                            height: 160,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  scheme.primaryContainer,
                                  scheme.tertiaryContainer,
                                ],
                              ),
                            ),
                            child: Icon(
                              p.icon,
                              size: 72,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 40),
                          Text(
                            p.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            p.body,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  _PermissionsPage(controller: controller),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Obx(() {
                final last =
                    controller.page.value == controller.permissionsPage;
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
                    FilledButton(
                      onPressed: controller.next,
                      child: Text(last ? 'Get started' : 'Next'),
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
            subtitle: 'Camera angle, plumb bob and height finder',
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
        Obx(
          () => PermissionTile(
            icon: Icons.location_on_rounded,
            title: 'Location',
            subtitle: 'GPS speedometer and altimeter',
            state: controller.location.value,
            onTap: controller.requestLocation,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Motion, compass and light sensors need no permission.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
