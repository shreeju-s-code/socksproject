import 'package:flutter/material.dart';
import 'package:socksproject/constants/size_config.dart';

class AnimateSplash extends StatefulWidget {
  const AnimateSplash({super.key});

  @override
  State<AnimateSplash> createState() => _AnimateSplashState();
}

class _AnimateSplashState extends State<AnimateSplash> {
  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    double height = SizeConfig.screenHeight;
    double width = SizeConfig.screenWidth;
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Column(
          children: [
            Image.asset(
              "assets/logo/logo.png",
              height: height * 0.3,
              width: width * 0.59,
              fit: BoxFit.fill,
            ),
            SizedBox(height: height * 0.02),
            Text(
              "NeuroSocks",
              style: TextStyle(
                color: const Color.fromARGB(255, 4, 235, 42),
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: height * 0.044),
            Text(
              "Developed By",
              style: TextStyle(
                color: const Color.fromARGB(255, 16, 121, 25),
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: height * 0.04),
            Padding(
              padding: const EdgeInsets.only(left: 45),
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "Pavithra K",
                      style: TextStyle(
                        color: const Color.fromARGB(255, 3, 169, 26),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.05),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "USN: 4VP22CS079",
                      style: TextStyle(
                        color: const Color.fromARGB(255, 3, 169, 26),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: height * 0.03),
            Padding(
              padding: const EdgeInsets.only(left: 45),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "Jeevajith M M",
                      style: TextStyle(
                        color: const Color.fromARGB(255, 3, 169, 26),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.05),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "USN: 4VP22CS098",
                      style: TextStyle(
                        color: const Color.fromARGB(255, 3, 169, 26),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: height * 0.03),
            Padding(
              padding: const EdgeInsets.only(left: 45),
              child: Row(
                // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "Sudharsan N",
                      style: TextStyle(
                        color: const Color.fromARGB(255, 3, 169, 26),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.05),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "USN: 4VP22CS106",
                      style: TextStyle(
                        color: const Color.fromARGB(255, 3, 169, 26),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: height * 0.03),
            Padding(
              padding: const EdgeInsets.only(left: 45),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 1,
                    child: Text(
                      "Vamshi",
                      style: TextStyle(
                        color: const Color.fromARGB(255, 3, 169, 26),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.05),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "USN: 4VP22CS115",
                      style: TextStyle(
                        color: const Color.fromARGB(255, 3, 169, 26),
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
