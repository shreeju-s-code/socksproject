import 'dart:async';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

/// usage:
/// Navigator.push(context, MaterialPageRoute(builder: (_) =>
///   TempGraphPage(temp1: 30, temp2: 28, temp3: 32, forceStream: myStream)));

class TempGraphPage extends StatefulWidget {
  final double temp1, temp2, temp3;
  final Stream<List<double>>? forceStream;

  const TempGraphPage({
    super.key,
    required this.temp1,
    required this.temp2,
    required this.temp3,
    required this.forceStream,
  });

  @override
  State<TempGraphPage> createState() => _TempGraphPageState();
}

class _TempGraphPageState extends State<TempGraphPage> {
  /* ------------- state ------------- */
  late List<ChartSampleData> _s1, _s2, _s3;
  int _t = 0;

  Timer? _timer;
  StreamSubscription<List<double>>? _sub;

  /* targets we are ramping towards */
  double _target1 = 0, _target2 = 0, _target3 = 0;

  /* current value shown on screen */
  double _current1 = 0, _current2 = 0, _current3 = 0;

  /* ------------- life-cycle ------------- */
  @override
  void initState() {
    super.initState();
    /* always start from 0 visually */
    _current1 = 0;
    _current2 = 0;
    _current3 = 0;

    /* real temperatures we want to reach */
    _target1 = widget.temp1;
    _target2 = widget.temp2;
    _target3 = widget.temp3;

    _reset();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _add());
    _sub = widget.forceStream?.listen(_onNewTarget);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  void _reset() {
    _t = 0;
    _s1 = [ChartSampleData(0, _current1)];
    _s2 = [ChartSampleData(0, _current2)];
    _s3 = [ChartSampleData(0, _current3)];
  }

  /* ------------- animation helpers ------------- */
  static const int steps = 5; // 5-second transition

  double _stepToward(double current, double target) {
    if ((target - current).abs() < 0.01) return target;
    return current + (target - current) / steps;
  }

  /* ------------- data update ------------- */
  void _add() {
    _t++;
    _current1 = _stepToward(_current1, _target1);
    _current2 = _stepToward(_current2, _target2);
    _current3 = _stepToward(_current3, _target3);

    setState(() {
      _s1.add(ChartSampleData(_t.toDouble(), _current1));
      _s2.add(ChartSampleData(_t.toDouble(), _current2));
      _s3.add(ChartSampleData(_t.toDouble(), _current3));

      if (_s1.length > 30) _s1.removeAt(0);
      if (_s2.length > 30) _s2.removeAt(0);
      if (_s3.length > 30) _s3.removeAt(0);
    });
  }

  /* ------------- new target from stream ------------- */
  void _onNewTarget(List<double> v) {
    _target1 = v[5];
    _target2 = v[6];
    _target3 = v[7];
  }

  /* ------------- UI ------------- */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live temperature')),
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
            title: AxisTitle(text: 'Temperature (°C)'),
          ),
          series: <LineSeries<ChartSampleData, double>>[
            _line('Temp 1', _s1, const Color(0xFF2404F7)),
            _line('Temp 2', _s2, const Color(0xFF4358CE)),
            _line('Temp 3', _s3, const Color(0xFFB0027C)),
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

/* ------------- data model ------------- */
class ChartSampleData {
  final double x;
  final double y;
  ChartSampleData(this.x, this.y);
}
