import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_classic/flutter_blue_classic.dart';
import 'package:permission_handler/permission_handler.dart';

/// ----------------------------------------------------------
///  Bluetooth Picker Dialog
///  1. heading
///  2. scan button
///  3. list of paired devices (fixed height, scrollable)
///  4. list of available devices (hidden until scan pressed,
///     limited height, visible one by one in real-time)
///  5. on-tap connect
///  6. close button
/// ----------------------------------------------------------
class BluetoothPickerDialog extends StatefulWidget {
  const BluetoothPickerDialog({super.key});

  @override
  State<BluetoothPickerDialog> createState() => _BluetoothPickerDialogState();
}

class _BluetoothPickerDialogState extends State<BluetoothPickerDialog> {
  final FlutterBlueClassic _blue = FlutterBlueClassic();
  bool isConnected = false;

  //  Clean variable declarations
  final List<BluetoothDevice> _paired = [];
  final List<BluetoothDevice> _found = [];

  StreamSubscription? _scanSubscription;
  StreamSubscription? _stateSubscription;
  bool _isScanning = false;
  bool _isBluetoothEnabled = false;
  bool _isCheckingState = true;
  bool _showAvailableSection = false;

  @override
  void initState() {
    super.initState();
    _initializeBluetooth();
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    _stateSubscription?.cancel();
    super.dispose();
  }

  /* -------------------------------------------------------- */
  /*  INITIALIZATION                                          */
  /* -------------------------------------------------------- */
  Future<void> _initializeBluetooth() async {
    await _requestBluetoothPermissions();
    await _checkBluetoothState();
    _listenToBluetoothState();
    _loadPaired();
    _listenToScanResults();
  }

  /* -------------------------------------------------------- */
  /*  PERMISSIONS                                             */
  /* -------------------------------------------------------- */
  Future<void> _requestBluetoothPermissions() async {
    try {
      final androidInfo = await _getAndroidVersion();

      Map<Permission, PermissionStatus> statuses;
      if (androidInfo >= 31) {
        statuses = await [
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
          Permission.locationWhenInUse, // Still needed for device discovery
        ].request();
      } else {
        statuses = await [Permission.bluetooth, Permission.location].request();
      }

      if (!statuses.values.every((s) => s.isGranted)) {
        _showPermissionDialog();
      }
    } catch (e) {
      debugPrint('Error requesting permissions: $e');
    }
  }

  Future<int> _getAndroidVersion() async {
    return 33; // Assume Android 12+ for demo
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bluetooth Permissions Required'),
        content: const Text(
          'This app needs Bluetooth permissions to scan and connect to devices. '
          'Please grant the permissions in the next dialog or go to app settings.',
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

  Future<bool> _hasRequiredPermissions() async {
    final androidVersion = await _getAndroidVersion();
    if (androidVersion >= 31) {
      final scanStatus = await Permission.bluetoothScan.status;
      final connectStatus = await Permission.bluetoothConnect.status;
      final locationStatus = await Permission.locationWhenInUse.status;
      return scanStatus.isGranted &&
          connectStatus.isGranted &&
          locationStatus.isGranted;
    } else {
      final bluetoothStatus = await Permission.bluetooth.status;
      final locationStatus = await Permission.location.status;
      return bluetoothStatus.isGranted && locationStatus.isGranted;
    }
  }

  /* -------------------------------------------------------- */
  /*  BLUETOOTH STATE MANAGEMENT                              */
  /* -------------------------------------------------------- */
  Future<void> _checkBluetoothState() async {
    try {
      final isEnabled = await _blue.isEnabled;
      if (mounted) {
        setState(() {
          _isBluetoothEnabled = isEnabled ?? false;
          _isCheckingState = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isBluetoothEnabled = false;
          _isCheckingState = false;
        });
      }
    }
  }

  void _listenToBluetoothState() {
    _stateSubscription = _blue.adapterState.listen((state) {
      if (mounted) {
        final isEnabled = (state == BluetoothAdapterState.on);
        setState(() {
          _isBluetoothEnabled = isEnabled;
          _isCheckingState = false;
          if (!isEnabled && _isScanning) {
            _isScanning = false;
          }
        });
        if (isEnabled) {
          _loadPaired();
        } else {
          setState(() {
            _paired.clear();
            _found.clear();
          });
        }
      }
    });
  }

  Future<void> _enableBluetooth() async {
    try {
      _showLoadingDialog('Enabling Bluetooth...');
      _blue.turnOn();
      await _waitForBluetoothEnabled();
      Navigator.of(context).pop();
      _showSnackBar('Bluetooth enabled successfully!', Colors.green);
    } catch (e) {
      Navigator.of(context).pop();
      _showBluetoothError();
    }
  }

  Future<void> _waitForBluetoothEnabled() async {
    for (int i = 0; i < 100; i++) {
      final isEnabled = await _blue.isEnabled;
      if (isEnabled == true) return;
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  /* -------------------------------------------------------- */
  /*  DEVICE SCANNING                                         */
  /* -------------------------------------------------------- */
  Future<void> _toggleScan() async {
    if (!(await _hasRequiredPermissions())) {
      await _requestBluetoothPermissions();
      return;
    }
    if (!_isBluetoothEnabled) {
      await _enableBluetooth();
      return;
    }

    try {
      if (_isScanning) {
        _blue.stopScan();
        setState(() => _isScanning = false);
      } else {
        setState(() {
          _found.clear();
          _showAvailableSection = true;
          _isScanning = true;
        });

        // Start discovery
        _blue.startScan();

        // Auto-stop after 30 seconds
        Future.delayed(const Duration(seconds: 30), () async {
          if (mounted && _isScanning) {
            _blue.stopScan();
            setState(() => _isScanning = false);
          }
        });
      }
    } catch (e) {
      debugPrint('Error during scan toggle: $e');
      _showSnackBar(
        'Scan failed. Check permissions and try again.',
        Colors.red,
      );
    }
  }

  Future<void> _loadPaired() async {
    try {
      if (_isBluetoothEnabled && await _hasRequiredPermissions()) {
        final bonded = await _blue.bondedDevices;
        if (mounted) {
          setState(() {
            _paired
              ..clear()
              ..addAll(bonded ?? []);
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading paired devices: $e');
    }
  }

  void _listenToScanResults() {
    _scanSubscription = _blue.scanResults.listen((device) {
      if (device.address.isEmpty || !mounted) return;
      setState(() {
        if (!_found.any((d) => d.address == device.address)) {
          _found.add(device);
        }
      });
    });
  }

  /* -------------------------------------------------------- */
  /*  DEVICE CONNECTION                                       */
  /* -------------------------------------------------------- */
  Future<void> _connectToDevice(BluetoothDevice device) async {
    try {
      // Show connecting dialog
      _showLoadingDialog('Connecting...');

      // Attempt connection
      //await _blue.connect(device.address);

      // Close loading dialog
      if (mounted && Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      // Show success message
      _showSnackBar(
        'Connected to ${device.name ?? 'Unknown Device'}!',
        Colors.green,
      );
      setState(() {
        isConnected = true;
      });

      // Return connected device to parent
      if (mounted) {
        Navigator.pop(context, device);
      }
    } catch (e) {
      // Close loading dialog
      if (mounted && Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      debugPrint("❌ Failed to connect to ${device.name}: $e");
      _showSnackBar('Failed to connect: $e', Colors.red);
    }
  }

  /* -------------------------------------------------------- */
  /*  UI HELPERS                                              */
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
          'Please enable Bluetooth in your device settings to use this feature.',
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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  /* -------------------------------------------------------- */
  /*  UI BUILD                                                */
  /* -------------------------------------------------------- */
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // heading
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    'Bluetooth Devices',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // Debug info (optional - can remove in production)
            if (_isCheckingState)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Checking Bluetooth state...',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              )
            else if (!_isBluetoothEnabled)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Bluetooth is disabled',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),

            // scan button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: _isCheckingState ? null : _toggleScan,
                child: _isScanning
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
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
                            "Scanning...",
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ],
                      )
                    : const Text(
                        "Scan",
                        style: TextStyle(color: Colors.white, fontSize: 21),
                      ),
              ),
            ),

            // paired devices (always shown, limited height)
            const _SectionTitle('Paired Devices'),
            SizedBox(
              height: 120, // 👈 fixed height for scrolling
              child: _DeviceList(_paired, _connectToDevice),
            ),

            // available devices (only shown after scan pressed)
            if (_showAvailableSection) ...[
              _SectionTitle('Available Devices (${_found.length} found)'),
              SizedBox(
                height: 120, // 👈 fixed height for scrolling
                child: _DeviceList(_found, _connectToDevice),
              ),
            ],

            // close button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ------------------------------------------------------------ */
/*  HELPER WIDGETS                                              */
/* ------------------------------------------------------------ */
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color.fromARGB(255, 99, 44, 250),
        ),
      ),
    );
  }
}

class _DeviceList extends StatelessWidget {
  final List<BluetoothDevice> devices;
  final ValueChanged<BluetoothDevice> onTap;
  const _DeviceList(this.devices, this.onTap);

  @override
  Widget build(BuildContext context) {
    if (devices.isEmpty) {
      return const Center(
        child: Text('No Devices found', style: TextStyle(color: Colors.grey)),
      );
    }
    return ListView.builder(
      itemCount: devices.length,
      itemBuilder: (context, i) {
        final d = devices[i];
        return ListTile(
          dense: true,
          leading: const Icon(Icons.bluetooth, color: Colors.blue),
          title: Text(d.name?.isEmpty ?? true ? 'Unknown' : d.name!),
          subtitle: Text(d.address),
          onTap: () => onTap(d), // 👈 This calls _connectToDevice
        );
      },
    );
  }
}
