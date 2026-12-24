import 'package:material_ui/material_ui.dart';

class AppColors {
  static const Color yellow = Color.fromARGB(255, 245, 216, 41);
  static const Color yellowPastel = Color.fromARGB(255, 255, 247, 203);
  static const Color red = Color.fromARGB(255, 203, 53, 56);
  static const Color gray = Color.fromARGB(255, 51, 48, 47);
  static const Color white = Color.fromARGB(255, 255, 255, 255);
}

List<Color> backgroundColors = [
  const Color.fromARGB(255, 224, 238, 241),
  const Color.fromARGB(255, 245, 224, 185),
  const Color.fromARGB(255, 255, 196, 152),
  const Color.fromARGB(255, 203, 220, 168),
  const Color.fromARGB(255, 245, 199, 199),
  const Color.fromARGB(255, 244, 226, 124),
  const Color.fromARGB(255, 234, 245, 211),
];

Color getSequentialColor(int index) {
  return backgroundColors[index % backgroundColors.length];
}
