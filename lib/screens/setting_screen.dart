import 'package:flutter/material.dart';
import 'package:socksproject/constants/size_config.dart';
import 'package:socksproject/widgets/ip_page.dart';
import 'package:socksproject/widgets/thresh_hold.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final f1 = TextEditingController();
  final f2 = TextEditingController();
  final f3 = TextEditingController();
  final f4 = TextEditingController();
  final t1 = TextEditingController();
  final t2 = TextEditingController();
  final t3 = TextEditingController();
  /* ---------- in-memory thresholds ---------- */
  double? force1, force2, force3, force4;
  double? temp1, temp2, temp3;
  /* ---------- validate + store ---------- */
  @override
  void initState() {
    super.initState();
    /* pre-fill fields with current limits */
    f1.text = thresholds['f1']?.toStringAsFixed(1) ?? '';
    f2.text = thresholds['f2']?.toStringAsFixed(1) ?? '';
    f3.text = thresholds['f3']?.toStringAsFixed(1) ?? '';
    f4.text = thresholds['f4']?.toStringAsFixed(1) ?? '';
    t1.text = thresholds['t1']?.toStringAsFixed(1) ?? '';
    t2.text = thresholds['t2']?.toStringAsFixed(1) ?? '';
    t3.text = thresholds['t3']?.toStringAsFixed(1) ?? '';
  }

  void _save() {
    void _update(String key, TextEditingController c) {
      final raw = c.text.trim();
      if (raw.isEmpty) {
        thresholds.remove(key); // disable
      } else {
        final v = double.tryParse(raw);
        if (v != null) thresholds[key] = v;
      }
    }

    _update('f1', f1);
    _update('f2', f2);
    _update('f3', f3);
    _update('f4', f4);
    _update('t1', t1);
    _update('t2', t2);
    _update('t3', t3);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Thresholds saved')));
  }

  @override
  void dispose() {
    f1.dispose();
    f2.dispose();
    f3.dispose();
    f4.dispose();
    t1.dispose();
    t2.dispose();
    t3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    double height = SizeConfig.screenHeight;
    // double width = SizeConfig.screenWidth;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text(
            "Setting",
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(
              60,
            ), // increases AppBar bottom height
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.transparent, // hides the line
                    width: 0,
                  ),
                ),
              ),
              child: TabBar(
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(), // removes default underline
                labelColor: const Color.fromARGB(
                  255,
                  4,
                  244,
                  12,
                ), // selected tab text color
                unselectedLabelColor: Colors.grey, // unselected tab text color
                tabs: const [
                  Text(
                    "ThreshHold",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  Text(
                    "IP",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            Container(
              padding: EdgeInsets.all(13),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: height * 0.015),
                    Text("Force 1 Threshold"),
                    TextField(
                      keyboardType: TextInputType.number,
                      controller: f1,
                      cursorColor: Colors.black,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        focusedBorder: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    Text("Force 2 Threshold"),
                    TextField(
                      keyboardType: TextInputType.number,
                      controller: f2,
                      cursorColor: Colors.black,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        focusedBorder: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    Text("Force 3 Threshold"),
                    TextField(
                      keyboardType: TextInputType.number,
                      controller: f3,
                      cursorColor: Colors.black,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        focusedBorder: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    Text("Force 4 Threshold"),
                    TextField(
                      keyboardType: TextInputType.number,
                      controller: f4,
                      cursorColor: Colors.black,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        focusedBorder: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    Text("Temp 1 Threshold"),
                    TextField(
                      keyboardType: TextInputType.number,
                      controller: t1,
                      cursorColor: Colors.black,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        focusedBorder: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    Text("Temp 2 Threshold"),
                    TextField(
                      keyboardType: TextInputType.number,
                      controller: t2,
                      cursorColor: Colors.black,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        focusedBorder: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    Text("Temp 3 Threshold"),
                    TextField(
                      keyboardType: TextInputType.number,
                      controller: t3,
                      cursorColor: Colors.black,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        focusedBorder: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            32,
                            152,
                            36,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        child: Text(
                          "Save",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                  ],
                ),
              ),
            ),
            IpPage(),
          ],
        ),
      ),
    );
  }
}
