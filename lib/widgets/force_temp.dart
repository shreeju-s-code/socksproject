import 'package:flutter/material.dart';

class ForceTemp extends StatefulWidget {
  final String force1;
  final String force2;
  final String force3;
  final String force4;
  const ForceTemp({
    super.key,
    required this.force1,
    required this.force2,
    required this.force3,
    required this.force4,
  });

  @override
  State<ForceTemp> createState() => _ForceTempState();
}

class _ForceTempState extends State<ForceTemp> {
  // Add these variables to receive data from parent or Bluetooth connection

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Temperature & Pressure Information",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Background Image
            Image.asset(
              'assets/images/force.png',
              height: double.infinity,
              width: double.infinity,
              fit: BoxFit.cover,
            ),

            // Container 1 - Top (Temperature 1)
            Positioned(
              top: screenHeight * 0.09,
              left: screenWidth * 0.8,
              //right: screenWidth * 0.1,
              child: Container(
                decoration: BoxDecoration(
                  color: Color.fromRGBO(250, 210, 176, 1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [Text("ON"), Text("${widget.force1}°C")],
                ),
              ),
            ),

            // Container 2 - Middle Left (Force 1)
            Positioned(
              top: screenHeight * 0.35,
              left: screenWidth * 0.2,
              child: Container(
                decoration: BoxDecoration(
                  color: Color.fromRGBO(250, 210, 176, 1),
                ),
                child: Column(
                  children: [Text("ON"), Text("${widget.force2}°C")],
                ),
              ),
            ),

            // Container 3 - Middle Right (Force 2)
            Positioned(
              top: screenHeight * 0.25,
              right: screenWidth * 0.3,
              child: Container(
                decoration: BoxDecoration(
                  color: Color.fromRGBO(250, 210, 176, 1),
                ),
                child: Column(
                  children: [Text("ON"), Text("${widget.force3}°C")],
                ),
              ),
            ),

            // Container 4 - Bottom (Temperature 2)
            Positioned(
              bottom: screenHeight * 0.06,
              left: screenWidth * 0.43,
              child: Container(
                decoration: BoxDecoration(
                  color: Color.fromRGBO(250, 210, 176, 1),
                ),
                child: Column(
                  children: [Text("ON"), Text("${widget.force4}°C")],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
