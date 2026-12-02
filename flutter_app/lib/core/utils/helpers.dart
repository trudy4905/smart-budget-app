import 'package:flutter/material.dart';

// Number formatting helpers
String formatNumber(int n) {
  final s = n.abs().toString();
  final buf = StringBuffer();
  if (n < 0) buf.write('-');
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}

String formatCompactNumber(int n) {
  final sign = n < 0 ? '-' : '';
  final absN = n.abs();
  if (absN >= 10000) {
    final man = absN ~/ 10000;
    final rem = (absN % 10000) ~/ 1000;
    return rem > 0 ? '$sign$man만$rem천' : '$sign$man만';
  } else if (absN >= 1000) {
    return '$sign${absN ~/ 1000}천';
  }
  return n.toString();
}

Color hexToColor(String hex) {
  final h = hex.replaceAll('#', '');
  return Color(int.parse('FF$h', radix: 16));
}
