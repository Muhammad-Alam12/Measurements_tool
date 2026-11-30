import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/tool_scaffold.dart';
import '../controller/arc_controller.dart';
import '../widgets/arc_painter.dart';

class ArcView extends GetView<ArcController> {
  const ArcView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ToolScaffold(
      title: 'Arc Measure',
      onSave: controller.save,
      info:
          'Pick the two values you know and enter them in the same unit. '
          'Everything else is worked out instantly.\n\n'
          '• Chord + Height is handy on site: measure straight across the '
          'arc (c) and how far it bulges at the middle (h).\n'
          '  r = (c²/4 + h²) ÷ 2h\n'
          '  L = r × θ  (θ in radians)\n'
          '  c = 2r·sin(θ/2),  h = r(1 − cos(θ/2))\n'
          '  Sector area = r²θ/2,  Segment area = r²(θ − sin θ)/2',
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final m in ArcMode.values)
                    ChoiceChip(
                      label: Text(m.label),
                      selected: controller.mode.value == m,
                      onSelected: (_) => controller.setMode(m),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final m = controller.mode.value;
              final u = controller.unit.value;
              return Column(
                children: [
                  _field(controller.firstCtrl, m.firstLabel, u),
                  const SizedBox(height: 10),
                  _field(
                    controller.secondCtrl,
                    m.secondLabel,
                    m.secondIsAngle ? '°' : u,
                  ),
                ],
              );
            }),
            const SizedBox(height: 10),
            Row(
              children: [
                Text('Unit', style: theme.textTheme.bodyMedium),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(
                    () => SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: [
                        for (final u in ArcController.units)
                          ButtonSegment(value: u, label: Text(u)),
                      ],
                      selected: {controller.unit.value},
                      onSelectionChanged: (s) => controller.setUnit(s.first),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: SizedBox(
                height: 220,
                child: Obx(
                  () => CustomPaint(
                    painter: ArcPainter(
                      theta: controller.result.value?.theta,
                      arcColor: const Color(0xFFAB47BC),
                      lineColor: scheme.onSurface,
                      accentColor: scheme.primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final err = controller.error.value;
              if (err != null) {
                return Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    err,
                    style: TextStyle(color: scheme.error),
                    textAlign: TextAlign.center,
                  ),
                );
              }
              final r = controller.result.value;
              if (r == null) {
                return Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'Enter two values to see the arc.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              }
              final u = controller.unit.value;
              final f = controller.fmt;
              final rows = <(String, String)>[
                ('Arc length (L)', '${f(r.arcLength)} $u'),
                ('Radius (r)', '${f(r.radius)} $u'),
                ('Diameter', '${f(r.diameter)} $u'),
                ('Central angle (θ)', '${r.degrees.toStringAsFixed(2)}°'),
                ('Chord (c)', '${f(r.chord)} $u'),
                ('Height / rise (h)', '${f(r.height)} $u'),
                ('Sector area', '${f(r.sectorArea)} $u²'),
                ('Segment area', '${f(r.segmentArea)} $u²'),
                ('Full circumference', '${f(r.circumference)} $u'),
              ];
              return Card(
                child: Column(
                  children: [
                    for (var i = 0; i < rows.length; i++)
                      ListTile(
                        dense: true,
                        title: Text(rows[i].$1),
                        trailing: Text(
                          rows[i].$2,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: i == 0
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: i == 0 ? const Color(0xFFAB47BC) : null,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String suffix) {
    return TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
