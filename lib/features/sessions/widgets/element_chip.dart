import 'package:flutter/material.dart';

import '../../../widgets/molecule_view.dart';

/// The element colour palette and the atom sphere now live beside
/// [MoleculeView], the component that draws molecules. They are re-exported
/// here so every existing session import keeps resolving them unchanged.
export '../../../widgets/molecule_view.dart'
    show AtomSphere, elementColor, elementTextColor;

/// Coloured element badge used across every chemistry screen.
class ElementChip extends StatelessWidget {
  final String symbol;

  const ElementChip({super.key, required this.symbol});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: elementColor(symbol),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        symbol,
        style: TextStyle(
          color: elementTextColor(symbol),
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }
}
