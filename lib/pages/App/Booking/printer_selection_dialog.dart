// printer_selection_dialog.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';


class PrinterSelectionDialog extends StatefulWidget {
  const PrinterSelectionDialog({Key? key}) : super(key: key);

  @override
  _PrinterSelectionDialogState createState() => _PrinterSelectionDialogState();
}

class _PrinterSelectionDialogState extends State<PrinterSelectionDialog> {
  List<ScanResult> _scanResults = [];
  bool _isScanning = false;
  StreamSubscription<List<ScanResult>>? _scanSubscription;

  @override
  void initState() {
    super.initState();
    _startScan();
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  void _startScan() async {
    setState(() => _isScanning = true);
    _scanResults.clear();

    // Start scanning
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      for (ScanResult result in results) {
        if (!_scanResults.any((r) => r.device.remoteId == result.device.remoteId) &&
            (result.device.name.isNotEmpty || result.advertisementData.localName.isNotEmpty)) {
          setState(() {
            _scanResults.add(result);
          });
        }
      }
    }, onError: (error) {
      print('Scan error: $error');
    });

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
    
    // Stop scanning after timeout
    Future.delayed(const Duration(seconds: 10), () {
      setState(() => _isScanning = false);
      FlutterBluePlus.stopScan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Printer'),
      content: SizedBox(
        width: double.maxFinite,
        height: 300,
        child: _isScanning && _scanResults.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : _scanResults.isEmpty
                ? const Center(child: Text('No printers found'))
                : ListView.builder(
                    itemCount: _scanResults.length,
                    itemBuilder: (context, index) {
                      ScanResult result = _scanResults[index];
                      BluetoothDevice device = result.device;
                      String deviceName = device.name.isNotEmpty 
                          ? device.name 
                          : result.advertisementData.localName.isNotEmpty
                              ? result.advertisementData.localName
                              : 'Unknown Device';
                      
                      return ListTile(
                        title: Text(deviceName),
                        subtitle: Text(device.remoteId.toString()),
                        onTap: () {
                          Navigator.pop(context, device);
                        },
                      );
                    },
                  ),
      ),
      actions: [
        TextButton(
          onPressed: _startScan,
          child: const Text('Scan Again'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}