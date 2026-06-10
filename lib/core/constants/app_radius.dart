import 'package:flutter/material.dart';

abstract final class AppRadius {
  static const double sm = 4;
  static const double input = 8;
  static const double button = 12;
  static const double card = 16;
  static const double xl = 24;

  static BorderRadius get cardBorder => BorderRadius.circular(card);
  static BorderRadius get buttonBorder => BorderRadius.circular(button);
  static BorderRadius get inputBorder => BorderRadius.circular(input);
  static BorderRadius get badgeBorder => BorderRadius.circular(9999);
}
