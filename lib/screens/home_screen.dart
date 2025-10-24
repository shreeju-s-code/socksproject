import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_classic/flutter_blue_classic.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:socksproject/constants/bluetooth_popup.dart';
import 'package:socksproject/constants/size_config.dart';
import 'package:socksproject/screens/force_graph.dart';
import 'package:socksproject/screens/temp_graph_screen.dart';
import 'package:socksproject/widgets/force_temp.dart';
import 'package:socksproject/widgets/ip_repository.dart';
import 'package:socksproject/widgets/temparature.dart';
import 'package:socksproject/widgets/thresh_hold.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FlutterBlueClassic _blue = FlutterBlueClassic();
  bool _isConnecting = false;
  bool _isConnected = false;
  BluetoothDevice? _connectedDevice;
  bool isServerConnecting = false;
  bool isServerConnected = false;

  // 👇 ADD: Sensor data variables
  String force1 = "0";
  String force2 = "0";
  String force3 = "0";
  String force4 = "0";
  String temp1 = "0";
  String temp2 = "0";
  String temp3 = "0";
  String analysisResult = "0";

  // 👇 ADD: Connection and data stream variables
  BluetoothConnection? _connection;
  StreamSubscription<Uint8List>? _dataSubscription;
  Timer? _connectionCheckTimer;
  final _forceController = StreamController<List<double>>.broadcast();

  @override
  void initState() {
    super.initState();
    _checkExistingConnection();
  }

  @override
  void dispose() {
    _dataSubscription?.cancel();
    //  _beepTimer?.cancel();
    _connectionCheckTimer?.cancel();
    _connection?.dispose();
    _forceController.close();
    super.dispose();
  }

  // 👇 ADD: Check if there's already a connection when app starts
  Future<void> _checkExistingConnection() async {
    try {
      // Check if there are any connected devices
      final connectedDevices = await _blue.bondedDevices;
      // You might need to implement a way to check actual connection status
      // For now, we'll start fresh each time
    } catch (e) {
      debugPrint('Error checking existing connection: $e');
    }
  }

  Future<void> _startReadingData(BluetoothDevice device) async {
    try {
      debugPrint('🔄 Starting data connection to ${device.name}...');

      /* 1.  Ask the plug-in to create the RFCOMM socket.
           This Future completes when the native socket is open
           OR throws PlatformException if it fails.               */
      _connection = await _blue.connect(device.address);

      /* 2.  The plug-in already guarantees that input/output are
           non-null when the Future completes successfully, so we
           can safely listen.                                     */
      _dataSubscription = _connection!.input!.listen(
        (Uint8List data) {
          final received = String.fromCharCodes(data).trim();
          debugPrint('📥 $received');
          _parseIncomingData(received);
          /* after parsing, push the new set */
          _forceController.add([
            double.parse(force1),
            double.parse(force2),
            double.parse(force3),
            double.parse(force4),
          ]);
        },
        onError: (Object e) {
          debugPrint('❌ stream error: $e');
          _handleDisconnection();
        },
        onDone: _handleDisconnection,
        cancelOnError: true,
      );

      debugPrint('✅ Data listener attached');
      _startConnectionHealthCheck();
    } on PlatformException catch (e) {
      /* 3.  Native side could not open the socket (device gone,
           invalid UUID, already connected, etc.).                */
      debugPrint('❌ PlatformException while connecting: ${e.message}');
      _showSnackBar('Connection failed: ${e.message}', Colors.red);
      _connection?.dispose();
      _connection = null;
    } catch (e) {
      /* 4.  Any other error (Dart side).                          */
      debugPrint('❌ Unexpected error: $e');
      _showSnackBar('Failed to start reading data: $e', Colors.red);
      _connection?.dispose();
      _connection = null;
    }
  }

  // 👇 ADD: Monitor connection health
  void _startConnectionHealthCheck() {
    _connectionCheckTimer?.cancel();
    _connectionCheckTimer = Timer.periodic(Duration(seconds: 5), (timer) {
      if (_connection == null || !_isConnected) {
        timer.cancel();
      }
      // Connection is alive if we're still getting here
    });
  }

  // 👇 ADD: Parse incoming sensor data
  // 👇 UPDATED: Enhanced parsing for your data format
  void _parseIncomingData(String data) {
    try {
      debugPrint('🔍 Parsing data: $data');

      // Your ESP32 sends data like: "0.00,2.89,0.00,0.00,30,28,30"
      // Expected format: force1,force2,force3,force4,temp1,temp2,temp3

      if (data.contains(',')) {
        List<String> values = data.split(',');

        if (values.length >= 7) {
          setState(() {
            force1 = values[0].trim();
            force2 = values[1].trim();
            force3 = values[2].trim();
            force4 = values[3].trim();
            temp1 = values[4].trim();
            temp2 = values[5].trim();
            temp3 = values[6].trim();
          });

          final f1 = double.tryParse(force1) ?? 0;
          final f2 = double.tryParse(force2) ?? 0;
          final f3 = double.tryParse(force3) ?? 0;
          final f4 = double.tryParse(force4) ?? 0;
          final t1 = double.tryParse(temp1) ?? 0;
          final t2 = double.tryParse(temp2) ?? 0;
          final t3 = double.tryParse(temp3) ?? 0;

          checkValues(f1, f2, f3, f4, t1, t2, t3);

          debugPrint(
            '📊 Updated all values: F1:$force1, F2:$force2, F3:$force3, F4:$force4, T1:$temp1, T2:$temp2, T3:$temp3',
          );
          // _showSnackBar(
          //   'Updated all values: F1:$force1, F2:$force2, F3:$force3, F4:$force4, T1:$temp1, T2:$temp2, T3:$temp3',
          //   Colors.pink,
          // );
        } else {
          debugPrint('⚠️ Incomplete data received: ${values.length} values');
        }
      } else {
        // Handle single value or other formats
        _parseSingleValue(data);
      }
    } catch (e) {
      debugPrint('❌ Error parsing data: $e');
    }
  }

  // 👇 ADD: Parse single sensor value
  void _parseSingleValue(String value) {
    if (value.contains(':')) {
      List<String> parts = value.split(':');
      if (parts.length == 2) {
        String sensor = parts[0].toUpperCase().trim();
        String reading = parts[1].trim();

        setState(() {
          switch (sensor) {
            case 'F1':
            case 'FORCE1':
              force1 = reading;
              break;
            case 'F2':
            case 'FORCE2':
              force2 = reading;
              break;
            case 'F3':
            case 'FORCE3':
              force3 = reading;
              break;
            case 'F4':
            case 'FORCE4':
              force4 = reading;
              break;
            case 'T1':
            case 'TEMP1':
            case 'TEMPERATURE1':
              temp1 = reading;
              break;
            case 'T2':
            case 'TEMP2':
            case 'TEMPERATURE2':
              temp2 = reading;
              break;
            case 'T3':
            case 'TEMP3':
            case 'TEMPERATURE3':
              temp3 = reading;
              break;
            default:
              debugPrint('⚠️ Unknown sensor: $sensor');
          }
        });

        debugPrint('📊 Updated $sensor = $reading');
      }
    } else if (RegExp(r'^\d+\.?\d*$').hasMatch(value)) {
      // Simple numeric value - assume it's Force1
      setState(() {
        force1 = value;
      });
      debugPrint('📊 Updated Force1 = $value');
    }
  }

  // 👇 ADD: Handle disconnection
  void _handleDisconnection() {
    setState(() {
      _isConnected = false;
      _connectedDevice = null;
      // Reset all values to 0
      force1 = force2 = force3 = force4 = "0";
      temp1 = temp2 = temp3 = "0";
    });

    _dataSubscription?.cancel();
    _connectionCheckTimer?.cancel();
    _connection?.dispose();
    _connection = null;

    _showSnackBar('Device disconnected', Colors.orange);
  }

  Future<void> _analyzeData() async {
    final ip = IpRepository().ip; // ← single source of truth
    if (ip.isEmpty) {
      AlertDialog(
        content: Text("No IP configured"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("Ok"),
          ),
        ],
      );
      return;
    }

    setState(() {
      isServerConnected = true;
    });

    final base = ip.startsWith('http') ? ip : 'http://$ip';
    final saveUrl = Uri.parse('$base/socks_backend/saveData.php');
    final getUrl = Uri.parse('$base/socks_backend/getResult.php');
    try {
      // 1. Send data to saveData.php
      // final saveUrl = Uri.parse(
      //   "http://192.168.1.8/socks_backend/saveData.php", //192.168.1.8
      // );
      final response = await http.post(
        saveUrl,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "force1": double.tryParse(force1) ?? 0,
          "force2": double.tryParse(force2) ?? 0,
          "force3": double.tryParse(force3) ?? 0,
          "force4": double.tryParse(force4) ?? 0,
          "temp1": double.tryParse(temp1) ?? 0,
          "temp2": double.tryParse(temp2) ?? 0,
          "temp3": double.tryParse(temp3) ?? 0,
        }),
      );
      setState(() {
        isServerConnecting = true;
      });
      if (response.statusCode == 200) {
        debugPrint("✅ Data sent: ${response.body}");
        _showSnackBar("Data has been sent", Colors.green);
      } else {
        _showSnackBar("Failed to send data", Colors.red);
        return;
      }

      // 2. Fetch analyzed result
      // final getUrl = Uri.parse(
      //   "http://192.168.1.8/socks_backend/getResult.php", //192.168.1.8
      // );
      final getResponse = await http.get(getUrl);

      if (getResponse.statusCode == 200) {
        final result = jsonDecode(getResponse.body);

        if (result["success"] == true) {
          final data = result["data"];

          setState(() {
            analysisResult = data["result"];
          });

          _showSnackBar("Analysis: $analysisResult", Colors.green);
        } else {
          _showSnackBar("No analysis result", Colors.orange);
        }
      }
    } catch (e) {
      debugPrint("❌ Analyze error: $e");
      _showSnackBar("Error analyzing data", Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    double height = SizeConfig.screenHeight;
    double width = SizeConfig.screenWidth;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Disense Socks",
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ElevatedButton(
              onPressed: _isConnecting ? null : _handleConnectButton,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isConnecting
                    ? Colors.grey
                    : const Color.fromARGB(255, 48, 139, 51),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: _isConnecting
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Connecting",
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      ],
                    )
                  : Text(
                      _isConnected ? "Connected" : "Connect",
                      style: TextStyle(color: Colors.white, fontSize: 22),
                    ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 5, right: 5),
        child: Column(
          children: [
            SizedBox(height: height * 0.02),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (builder) => ForceTemp(
                      force1: force1,
                      force2: force2,
                      force3: force3,
                      force4: force4,
                    ),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                height: height * 0.27,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3), // shadow color
                      spreadRadius: 2, // how much it spreads
                      blurRadius: 5, // softness of shadow
                      offset: Offset(0, 3), // x, y position
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 12,
                    bottom: 12,
                    right: 8,
                    left: 8,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.water_drop,
                            color: const Color.fromARGB(255, 152, 55, 20),
                            size: 35,
                          ),
                          SizedBox(width: width * 0.01),
                          Text(
                            "Pressure",
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 152, 55, 20),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.01),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Force 1",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 246, 30, 14),
                            ),
                          ),
                          Text(
                            force1,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 246, 30, 14),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.01),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Force 2",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 238, 138, 8),
                            ),
                          ),
                          Text(
                            force2,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 238, 138, 8),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.01),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Force 3",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 239, 216, 7),
                            ),
                          ),
                          Text(
                            force3,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 239, 216, 7),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.01),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Force 4",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 7, 239, 30),
                            ),
                          ),
                          Text(
                            force4,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 7, 239, 30),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: height * 0.02),
            SizedBox(
              width: double.infinity,
              height: height * 0.05,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (builder) => ForceGraph(
                        force1: double.parse(force1),
                        force2: double.parse(force2),
                        force3: double.parse(force3),
                        force4: double.parse(force4),
                        forceStream: _forceController.stream, // <-- live feed
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 50, 163, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                child: Text(
                  "Graph Plot",
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),
            SizedBox(height: height * 0.02),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (builder) =>
                        Temparature(temp1: temp1, temp2: temp2, temp3: temp3),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3), // shadow color
                      spreadRadius: 2, // how much it spreads
                      blurRadius: 5, // softness of shadow
                      offset: Offset(0, 3), // x, y position
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 12,
                    bottom: 12,
                    right: 8,
                    left: 8,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.thermostat,
                            color: const Color.fromARGB(255, 152, 55, 20),
                            size: 35,
                          ),
                          SizedBox(width: width * 0.01),
                          Text(
                            "Temperature",
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 152, 55, 20),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.01),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Temperature 1",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 36, 4, 247),
                            ),
                          ),
                          Text(
                            temp1,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 36, 4, 247),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.01),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Temperature 2",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 67, 88, 206),
                            ),
                          ),
                          Text(
                            temp2,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 67, 88, 206),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.01),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Temperature 3",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 176, 2, 124),
                            ),
                          ),
                          Text(
                            temp3,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 176, 2, 124),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: height * 0.02),
            SizedBox(
              width: double.infinity,
              height: height * 0.05,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (builder) => TempGraphPage(
                        temp1: double.parse(temp1),
                        temp2: double.parse(temp2),
                        temp3: double.parse(temp3),
                        forceStream: _forceController.stream,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 50, 163, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                child: Text(
                  "Graph Plot",
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),
            SizedBox(height: height * 0.02),
            SizedBox(
              width: double.infinity,
              height: height * 0.05,
              child: ElevatedButton(
                onPressed: _analyzeData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 50, 163, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                child: Text(
                  "Analyze",
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),
            SizedBox(height: height * 0.01),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.black, width: 2),
                ),
                child: Center(
                  child: isServerConnecting
                      ? Text(analysisResult, style: TextStyle(fontSize: 30))
                      : isServerConnected
                      ? Text("Connecting", style: TextStyle(fontSize: 30))
                      : Text(
                          "Server not connected",
                          style: TextStyle(fontSize: 30),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /* -------------------------------------------------------- */
  /*  bluetooth connection handler                            */
  /* -------------------------------------------------------- */
  // In your _handleConnectButton method, just add this:
  Future<void> _handleConnectButton() async {
    setState(() => _isConnecting = true);

    try {
      // Step 1: Request permissions
      bool hasPermissions = await _requestBluetoothPermissions();
      if (!hasPermissions) {
        _showSnackBar('Bluetooth permissions are required', Colors.red);
        return;
      }

      // Step 2: Check and enable Bluetooth
      bool isBluetoothReady = await _ensureBluetoothEnabled();
      if (!isBluetoothReady) {
        _showSnackBar('Bluetooth is required to connect', Colors.red);
        return;
      }

      // Step 3: Show Bluetooth picker dialog
      final selected = await showDialog<BluetoothDevice>(
        context: context,
        builder: (_) => const BluetoothPickerDialog(),
      );

      // 👇 ADD: This is the key part - when dialog returns a device, it means connection succeeded
      if (selected != null) {
        debugPrint('User picked ${selected.name} ${selected.address}');

        // 👇 UPDATE: Set connection state immediately when device is returned
        setState(() {
          _isConnected = true;
          _connectedDevice = selected;
        });

        // 👇 ADD: Start reading data immediately
        await _startReadingData(selected);

        _showSnackBar(
          'Connected to ${selected.name ?? 'Unknown Device'}!',
          Colors.green,
        );
      }
    } catch (e) {
      debugPrint('Error in connect button: $e');
      _showSnackBar('Connection failed: $e', Colors.red);
    } finally {
      if (mounted) {
        setState(() => _isConnecting = false);
      }
    }
  }

  /* -------------------------------------------------------- */
  /*  permission handling                                     */
  /* -------------------------------------------------------- */
  Future<bool> _requestBluetoothPermissions() async {
    try {
      // Check Android version and request appropriate permissions
      final androidVersion = await _getAndroidVersion();

      Map<Permission, PermissionStatus> statuses;

      if (androidVersion >= 31) {
        // Android 12+
        statuses = await [
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
        ].request();
      } else {
        // Android 11 and below
        statuses = await [Permission.bluetooth, Permission.location].request();
      }

      // Check if all required permissions are granted
      bool allGranted = statuses.values.every((status) => status.isGranted);

      if (!allGranted) {
        _showPermissionDialog();
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('Error requesting permissions: $e');
      return false;
    }
  }

  Future<int> _getAndroidVersion() async {
    // For simplicity, we'll assume Android 12+
    // In production, use device_info_plus to get actual version
    return 33;
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bluetooth Permissions Required'),
        content: const Text(
          'This app needs Bluetooth permissions to connect to devices. '
          'Please grant the permissions or enable them in app settings.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /* -------------------------------------------------------- */
  /*  bluetooth state management                              */
  /* -------------------------------------------------------- */
  Future<bool> _ensureBluetoothEnabled() async {
    try {
      // Check if Bluetooth is already enabled
      final isEnabled = await _blue.isEnabled;
      if (isEnabled == true) {
        return true;
      }

      // Show enabling dialog
      _showLoadingDialog('Enabling Bluetooth...');

      // Try to enable Bluetooth
      _blue.turnOn();

      // Wait for Bluetooth to be enabled (max 10 seconds)
      bool enabled = await _waitForBluetoothEnabled();

      // Close loading dialog
      Navigator.of(context).pop();

      if (enabled) {
        _showSnackBar('Bluetooth enabled successfully!', Colors.green);
        return true;
      } else {
        _showBluetoothError();
        return false;
      }
    } catch (e) {
      // Close loading dialog if it's showing
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }
      debugPrint('Error enabling Bluetooth: $e');
      _showBluetoothError();
      return false;
    }
  }

  Future<bool> _waitForBluetoothEnabled() async {
    for (int i = 0; i < 100; i++) {
      try {
        final isEnabled = await _blue.isEnabled;
        if (isEnabled == true) {
          return true;
        }
        await Future.delayed(const Duration(milliseconds: 100));
      } catch (e) {
        debugPrint('Error checking Bluetooth state: $e');
      }
    }
    return false;
  }

  /* -------------------------------------------------------- */
  /*  ui helpers                                         _     */
  /* -------------------------------------------------------- */
  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  void _showBluetoothError() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bluetooth Required'),
        content: const Text(
          'Please enable Bluetooth manually in your device settings to use this feature.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
