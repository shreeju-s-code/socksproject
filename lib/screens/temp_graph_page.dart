// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';

// /// Live temperature graph page.
// /// Pushed by HomeScreen → back button pops.
// class TempGraphPage extends StatefulWidget {
//   final double temp1;
//   final double temp2;
//   final double temp3;

//   // Constructor receives **current** values at push time
//   const TempGraphPage({
//     super.key,
//     required this.temp1,
//     required this.temp2,
//     required this.temp3,
//   });

//   @override
//   State<TempGraphPage> createState() => _TempGraphPageState();
// }

// class _TempGraphPageState extends State<TempGraphPage> {
//   /* ----------------------------------------------------------
//    *  Data buffers – one curve per sensor
//    * ---------------------------------------------------------- */
//   final List<FlSpot> _t1Spots = [];
//   final List<FlSpot> _t2Spots = [];
//   final List<FlSpot> _t3Spots = [];

//   Timer? _timer;
//   int _seconds = 0;

//   /* ----------------------------------------------------------
//    *  We store the **last** values so we can read them inside
//    *  the timer without calling setState every millisecond.
//    * ---------------------------------------------------------- */
//   double _t1 = 0;
//   double _t2 = 0;
//   double _t3 = 0;

//   @override
//   void initState() {
//     super.initState();
//     // seed with the first values we got
//     _t1 = widget.temp1;
//     _t2 = widget.temp2;
//     _t3 = widget.temp3;
//     _addSpot(); // point at t = 0

//     // update every second
//     _timer = Timer.periodic(const Duration(seconds: 1), (_) {
//       if (!mounted) return;
//       setState(() => _addSpot());
//     });
//   }

//   void _addSpot() {
//     _seconds++;
//     _t1Spots.add(FlSpot(_seconds.toDouble(), _t1));
//     _t2Spots.add(FlSpot(_seconds.toDouble(), _t2));
//     _t3Spots.add(FlSpot(_seconds.toDouble(), _t3));

//     // keep last 60 s (sliding window)
//     if (_t1Spots.length > 60) _t1Spots.removeAt(0);
//     if (_t2Spots.length > 60) _t2Spots.removeAt(0);
//     if (_t3Spots.length > 60) _t3Spots.removeAt(0);
//   }

//   /* ----------------------------------------------------------
//    *  Update values from outside (called by timer in HomeScreen)
//    * ---------------------------------------------------------- */
//   void updateValues(double t1, double t2, double t3) {
//     if (mounted) {
//       setState(() {
//         _t1 = t1;
//         _t2 = t2;
//         _t3 = t3;
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }

//   /* ----------------------------------------------------------
//    *  UI
//    * ---------------------------------------------------------- */
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Live Temperature Graph'),
//         backgroundColor: Colors.green,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             _legend(),
//             const SizedBox(height: 12),
//             Expanded(child: _chart()),
//             _currentValues(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _legend() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//       children: [
//         _legendItem(Colors.red, 'Temp 1'),
//         _legendItem(Colors.blue, 'Temp 2'),
//         _legendItem(Colors.orange, 'Temp 3'),
//       ],
//     );
//   }

//   Widget _legendItem(Color color, String text) {
//     return Row(
//       children: [
//         Container(width: 20, height: 4, color: color),
//         const SizedBox(width: 4),
//         Text(text, style: const TextStyle(fontSize: 14)),
//       ],
//     );
//   }

//   Widget _chart() {
//     return LineChart(
//       LineChartData(
//         gridData: FlGridData(show: true),
//         titlesData: FlTitlesData(
//           leftTitles: AxisTitles(
//             sideTitles: SideTitles(showTitles: true, reservedSize: 40),
//           ),
//           bottomTitles: AxisTitles(
//             sideTitles: SideTitles(
//               showTitles: true,
//               getTitlesWidget: (val, meta) =>
//                   Text('${val.toInt()}s', style: const TextStyle(fontSize: 10)),
//             )),
//             topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
//             rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),

//           borderData: FlBorderData(show: true),
//           lineBarsData: [
//             _line(_t1Spots, Colors.red),
//             _line(_t2Spots, Colors.blue),
//             _line(_t3Spots, Colors.orange),
//           ],
//         ),
//       ),
//     );
//   }

//   LineChartBarData _line(List<FlSpot> spots, Color color) {
//     return LineChartBarData(
//       spots: spots,
//       isCurved: true,
//       color: color,
//       barWidth: 3,
//       dotData: FlDotData(show: false),
//       belowBarData: BarAreaData(show: false),
//     );
//   }

//   Widget _currentValues() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//           children: [
//             Text(
//               'T1: ${_t1.toStringAsFixed(1)} °C',
//               style: const TextStyle(fontSize: 16, color: Colors.red),
//             ),
//             Text(
//               'T2: ${_t2.toStringAsFixed(1)} °C',
//               style: const TextStyle(fontSize: 16, color: Colors.blue),
//             ),
//             Text(
//               'T3: ${_t3.toStringAsFixed(1)} °C',
//               style: const TextStyle(fontSize: 16, color: Colors.orange),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
