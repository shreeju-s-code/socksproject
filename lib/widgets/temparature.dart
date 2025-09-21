import 'package:flutter/material.dart';

class Temparature extends StatefulWidget {
  final String temp1;
  final String temp2;
  final String temp3;
  const Temparature({
    super.key,
    required this.temp1,
    required this.temp2,
    required this.temp3,
  });

  @override
  State<Temparature> createState() => _TemparatureState();
}

class _TemparatureState extends State<Temparature> {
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
                  children: [Text("ON"), Text("${widget.temp1}°C")],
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
                  children: [Text("ON"), Text("${widget.temp2}°C")],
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
                  children: [Text("ON"), Text("${widget.temp3}°C")],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
