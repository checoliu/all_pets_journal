import 'package:flutter/animation.dart';

abstract final class AppMotion {
  static const fastPress = Duration(milliseconds: 150);
  static const normalTransition = Duration(milliseconds: 240);
  static const gentleAmbient = Duration(milliseconds: 3000);

  static const pressedScale = 0.985;
  static const standardCurve = Curves.easeOutCubic;
}
