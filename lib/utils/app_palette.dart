import 'package:flutter/material.dart';

abstract final class AppPalette {
  static const background = Color(0xFFF4F7FB);
  static const ink = Color(0xFF24324A);
  static const softBlue = Color(0xFF66A3FF);
  static const mint = Color(0xFF78D6BA);
  static const peach = Color(0xFFFFC266);
  static const lilac = Color(0xFFC7B8FF);
  static const rose = Color(0xFFFFB8C2);

  static const categoryColors = <Color>[
    softBlue,
    mint,
    peach,
    lilac,
    rose,
    Color(0xFF9BD0F5),
    Color(0xFFFFD9A0),
    Color(0xFFA2E4CF),
  ];
}
