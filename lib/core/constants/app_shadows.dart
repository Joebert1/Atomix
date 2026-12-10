import 'package:flutter/material.dart';

class AppShadows {
  static const List<BoxShadow> softCard = [
    BoxShadow(
      color: Color(0x1A000000),
      offset: Offset(0, 4),
      blurRadius: 12,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> buttonElevation = [
    BoxShadow(
      color: Color(0x33005CB2),
      offset: Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];

  /// Subtle shadow for inner badges, chips, and compact card containers.
  static const List<BoxShadow> micro = [
    BoxShadow(
      color: Color(0x0A000000),
      offset: Offset(0, 2),
      blurRadius: 6,
      spreadRadius: 0,
    ),
  ];

  /// Very light shadow used for feedback/verdict containers inside activity cards.
  static const List<BoxShadow> subtle = [
    BoxShadow(
      color: Color(0x0D000000),
      offset: Offset(0, 2),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];
}
