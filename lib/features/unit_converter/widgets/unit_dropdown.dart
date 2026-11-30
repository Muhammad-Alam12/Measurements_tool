import 'package:flutter/material.dart';

import '../controller/unit_definitions.dart';

class UnitDropdown extends StatelessWidget {
  const UnitDropdown({
    super.key,
    required this.label,
    required this.units,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<UnitDef> units;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      key: ValueKey('$label-${units.first.name}-$value'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        fillColor: Theme.of(context).colorScheme.surface,
      ),
      items: [
        for (var i = 0; i < units.length; i++)
          DropdownMenuItem(
            value: i,
            child: Text('${units[i].name} (${units[i].symbol})'),
          ),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
