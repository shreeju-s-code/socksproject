import 'dart:async';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

// ignore: must_be_immutable
class ForceGraph extends StatefulWidget {
  double force1, force2, force3, force4;
  final Stream<List<double>>? forceStream;

  ForceGraph({
    super.key,
    required this.force1,
    required this.force2,
    required this.force3,
    required this.force4,
    required this.forceStream,
  });

  @override
  State<ForceGraph> createState() => _ForceGraphState();
}

class _ForceGraphState extends State<ForceGraph> {
  /* ------------- state ------------- */
  late List<ChartSampleData> _s1, _s2, _s3, _s4;
  int _t = 0;
  Timer? _timer;
  StreamSubscription<List<double>>? _sub;
  List<double> _last = [];

  /* targets we are ramping towards */
  double _target1 = 0, _target2 = 0, _target3 = 0, _target4 = 0;

  /* current value shown on screen */
  double _current1 = 0, _current2 = 0, _current3 = 0, _current4 = 0;

  /* ------------- life-cycle ------------- */
  @override
  void initState() {
    super.initState();
    /* always start from 0 visually */
    _current1 = 0;
    _current2 = 0;
    _current3 = 0;
    _current4 = 0;

    /* real forces we want to reach */
    _target1 = widget.force1;
    _target2 = widget.force2;
    _target3 = widget.force3;
    _target4 = widget.force4;

    _reset();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _add());

    final s = widget.forceStream;
    if (s != null) {
      _sub = s.listen((v) {
        if (!_eq(_last, v)) {
          _last = List.of(v);
          /* new target – restart from zero */
          _target1 = v[0];
          _target2 = v[1];
          _target3 = v[2];
          _target4 = v[3];
          _current1 = 0;
          _current2 = 0;
          _current3 = 0;
          _current4 = 0;
          _reset();
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  /* ------------- helpers ------------- */
  void _reset() {
    _t = 0;
    _s1 = [ChartSampleData(0, _current1)];
    _s2 = [ChartSampleData(0, _current2)];
    _s3 = [ChartSampleData(0, _current3)];
    _s4 = [ChartSampleData(0, _current4)];
  }

  /* ------------- animation helpers ------------- */
  static const int steps = 5; // 5-second transition

  double _stepToward(double current, double target) {
    if ((target - current).abs() < 0.01) return target;
    return current + (target - current) / steps;
  }

  void _add() {
    _t++;
    _current1 = _stepToward(_current1, _target1);
    _current2 = _stepToward(_current2, _target2);
    _current3 = _stepToward(_current3, _target3);
    _current4 = _stepToward(_current4, _target4);

    setState(() {
      _s1.add(ChartSampleData(_t.toDouble(), _current1));
      _s2.add(ChartSampleData(_t.toDouble(), _current2));
      _s3.add(ChartSampleData(_t.toDouble(), _current3));
      _s4.add(ChartSampleData(_t.toDouble(), _current4));

      if (_s1.length > 30) _s1.removeAt(0);
      if (_s2.length > 30) _s2.removeAt(0);
      if (_s3.length > 30) _s3.removeAt(0);
      if (_s4.length > 30) _s4.removeAt(0);
    });
  }

  bool _eq(List<double> a, List<double> b) =>
      a.length == b.length &&
      a.asMap().entries.every((e) => e.value == b[e.key]);

  /* ------------- UI ------------- */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Forces')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SfCartesianChart(
          plotAreaBorderWidth: 0,
          legend: Legend(isVisible: true, position: LegendPosition.bottom),
          tooltipBehavior: TooltipBehavior(enable: true),
          primaryXAxis: NumericAxis(
            title: AxisTitle(text: 'Time (s)'),
            majorGridLines: const MajorGridLines(width: 0),
          ),
          primaryYAxis: NumericAxis(
            minimum: 0,
            maximum: 100,
            interval: 10,
            title: AxisTitle(text: 'Forces'),
          ),
          series: <LineSeries<ChartSampleData, double>>[
            _line('Force 1', _s1, const Color(0xFFF61E0E)),
            _line('Force 2', _s2, const Color(0xFFEE8A08)),
            _line('Force 3', _s3, const Color(0xFFEFD807)),
            _line('Force 4', _s4, const Color(0xFF07EF1E)),
          ],
        ),
      ),
    );
  }

  LineSeries<ChartSampleData, double> _line(
    String name,
    List<ChartSampleData> src,
    Color color,
  ) {
    return LineSeries<ChartSampleData, double>(
      name: name,
      dataSource: src,
      xValueMapper: (d, _) => d.x,
      yValueMapper: (d, _) => d.y,
      width: 2,
      color: color,
    );
  }
}

class ChartSampleData {
  ChartSampleData(this.x, this.y);
  final double x, y;
}
