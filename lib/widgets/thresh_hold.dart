import 'dart:async';
import 'package:neo_beep/neo_beep.dart';

/// current limits;  empty key  ->  channel disabled
final Map<String, double> thresholds = <String, double>{};

/// call this from anywhere you receive new sensor data
void checkValues(
  double f1,
  double f2,
  double f3,
  double f4,
  double t1,
  double t2,
  double t3,
) {
  bool over(String key, double value) =>
      value > (thresholds[key] ?? double.infinity);

  final bool anyOver =
      over('f1', f1) ||
      over('f2', f2) ||
      over('f3', f3) ||
      over('f4', f4) ||
      over('t1', t1) ||
      over('t2', t2) ||
      over('t3', t3);

  if (anyOver && _beepTimer == null) {
    _beepTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      NeoBeep.beep(); // 200 ms tone
    });
  } else if (!anyOver && _beepTimer != null) {
    _beepTimer!.cancel();
    _beepTimer = null;
  }
}

/* ---------- private ---------- */
Timer? _beepTimer;

/// thin wrapper around platform tone
// class NeoBeep {
//   static const _ch = MethodChannel('neo.beep');
//   static void beep() => _ch.invokeMethod('beep');
// }
