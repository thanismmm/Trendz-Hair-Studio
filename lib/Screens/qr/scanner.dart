import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:trendz_merchant/Services/api_services.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final ApiService _apiService = ApiService();
  MobileScannerController cameraController = MobileScannerController();
  bool isLoading = false;
  bool isScanning = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
      ),
      body: Stack(
        children: [
          // Full screen camera view
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              if (!isScanning) return;
              
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  setState(() {
                    isScanning = false; // Prevent multiple scans
                  });
                  _handleScannedCode(barcode.rawValue!);
                  break;
                }
              }
            },
          ),
          
          // Semi-transparent overlay with cutout
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.5),
                  Colors.black.withOpacity(0.5),
                  Colors.black.withOpacity(0.5),
                  Colors.black.withOpacity(0.5),
                ],
                stops: const [0.0, 0.3, 0.7, 1.0],
              ),
            ),
            child: Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white,
                    width: 2.0,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Icon(
                      Icons.qr_code_scanner,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }

  Future<void> _handleScannedCode(String code) async {
    setState(() {
      isLoading = true;
    });

    try {
      // Search for the booking by reference
      final bookingData = await _findBookingByReference(code);
      
      if (bookingData != null) {
        // Stop the camera
        cameraController.stop();
        
        // Return to dashboard with booking data
        Navigator.pop(context, bookingData);
      } else {
        _showErrorDialog('Booking not found');
        setState(() {
          isScanning = true; // Re-enable scanning
        });
      }
    } catch (e) {
      _showErrorDialog('Error fetching booking details: $e');
      setState(() {
        isScanning = true; // Re-enable scanning
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<Map<String, dynamic>?> _findBookingByReference(String reference) async {
    try {
      int page = 1;
      bool hasMorePages = true;
      
      while (hasMorePages) {
        final response = await _apiService.fetchAllBookings(page: page);
        
        if (response['success'] == true && response['data'] != null) {
          final bookings = response['data']['data'] as List<dynamic>;
          
          // Search for the booking with matching reference
          for (var booking in bookings) {
            if (booking['unique_reference'] == reference) {
              return booking;
            }
          }
          
          // Check if there are more pages
          hasMorePages = response['data']['next_page_url'] != null;
          page++;
        } else {
          hasMorePages = false;
        }
      }
      
      return null;
    } catch (e) {
      throw Exception('Error searching for booking: $e');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Not Found'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  isScanning = true;
                });
                cameraController.start();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}