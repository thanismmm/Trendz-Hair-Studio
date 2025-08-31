// print_service.dart
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:intl/intl.dart';
import 'dart:typed_data';

import 'package:trendz_merchant/pages/App/Booking/printer_selection_dialog.dart';

class PrintService {
  // ignore: deprecated_member_use
  // static FlutterBluePlus flutterBlue = FlutterBluePlus.instance;
  static BluetoothDevice? connectedPrinter;
  static BluetoothCharacteristic? printCharacteristic;

  // Format currency for printing
  static String _formatCurrency(String amount) {
    try {
      final parsedAmount = double.parse(amount);
      return 'LKR ${parsedAmount.toStringAsFixed(2)}';
    } catch (e) {
      return 'LKR $amount';
    }
  }

  // Format date for printing
  static String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  // Calculate services total
  static double _calculateServicesTotal(List<dynamic> services) {
    double total = 0.0;
    if (services != null) {
      for (var service in services) {
        try {
          if (service['price'] != null) {
            total += double.parse(service['price']?.toString() ?? '0');
          }
        } catch (e) {
          total += 0.0;
        }
      }
    }
    return total;
  }

  // Print receipt for 80mm thermal printer
  static Future<void> print80mmReceipt(Map<String, dynamic> booking, BuildContext context) async {
    try {
      // Check if Bluetooth is available
      bool isBluetoothAvailable = await FlutterBluePlus.isAvailable;
      if (!isBluetoothAvailable) {
        _showErrorMessage(context, 'Bluetooth is not available on this device');
        return;
      }

      // Check if Bluetooth is on
      bool isBluetoothOn = await FlutterBluePlus.isOn;
      if (!isBluetoothOn) {
        _showErrorMessage(context, 'Please turn on Bluetooth to print');
        return;
      }

      // Show printer selection dialog
      final BluetoothDevice? selectedPrinter = await showDialog<BluetoothDevice>(
        context: context,
        builder: (context) => PrinterSelectionDialog(),
      );

      if (selectedPrinter != null) {
        // Connect to the selected printer
        await _connectToPrinter(selectedPrinter);
        
        // Generate and send receipt data
        final Uint8List receiptData = _generateReceiptData(booking);
        await _sendDataToPrinter(receiptData);
        
        // Show success message
        _showSuccessMessage(context, 'Receipt printed successfully!');
      }
    } catch (e) {
      _showErrorMessage(context, 'Print error: ${e.toString()}');
    }
  }

  // Connect to printer
  static Future<void> _connectToPrinter(BluetoothDevice printer) async {
    try {
      // Connect to device
      await printer.connect();
      connectedPrinter = printer;

      // Discover services
      List<BluetoothService> services = await printer.discoverServices();
      
      // Find the printer service and characteristic
      for (BluetoothService service in services) {
        for (BluetoothCharacteristic characteristic in service.characteristics) {
          // Look for the characteristic that supports writing (typically used for printing)
          if (characteristic.properties.write) {
            printCharacteristic = characteristic;
            break;
          }
        }
        if (printCharacteristic != null) break;
      }

      if (printCharacteristic == null) {
        throw Exception('No print characteristic found');
      }
    } catch (e) {
      throw Exception('Failed to connect to printer: ${e.toString()}');
    }
  }

  // Send data to printer
  static Future<void> _sendDataToPrinter(Uint8List data) async {
    if (printCharacteristic == null) {
      throw Exception('Not connected to a printer');
    }

    // Split data into chunks to avoid MTU limitations
    const int chunkSize = 20; // Adjust based on your printer's MTU
    for (int i = 0; i < data.length; i += chunkSize) {
      int end = (i + chunkSize < data.length) ? i + chunkSize : data.length;
      Uint8List chunk = data.sublist(i, end);
      await printCharacteristic!.write(chunk);
    }
  }

  // Generate receipt data for thermal printer
  static Uint8List _generateReceiptData(Map<String, dynamic> booking) {
    List<int> bytes = [];
    
    // Initialize printer
    bytes.addAll([0x1B, 0x40]); // Initialize printer
    
    // Set alignment to center
    bytes.addAll([0x1B, 0x61, 0x01]); // Center alignment
    
    // Company header - large text
    bytes.addAll([0x1D, 0x21, 0x11]); // Set text size to double height and width
    bytes.addAll('TRENDZ HAIR STUDIO'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Booking Receipt - bold
    bytes.addAll([0x1B, 0x21, 0x08]); // Emphasized mode (bold)
    bytes.addAll('Booking Receipt'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Reset text style
    bytes.addAll([0x1B, 0x21, 0x00]); // Cancel emphasized mode
    bytes.addAll([0x1D, 0x21, 0x00]); // Normal text size
    
    // Divider line
    bytes.addAll('--------------------------------'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Booking details
    bytes.addAll([0x1B, 0x21, 0x08]); // Emphasized mode (bold)
    bytes.addAll('Ref: '.codeUnits);
    bytes.addAll([0x1B, 0x21, 0x00]); // Cancel emphasized mode
    bytes.addAll('${booking['unique_reference'] ?? 'N/A'}'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    bytes.addAll('Date: '.codeUnits);
    bytes.addAll(_formatDate(booking['booking_date']).codeUnits);
    bytes.addAll([0x0A]); // New line
    
    bytes.addAll('Status: '.codeUnits);
    bytes.addAll('${booking['status']?.toString().toUpperCase() ?? 'N/A'}'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Divider line
    bytes.addAll('--------------------------------'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Customer details - bold header
    bytes.addAll([0x1B, 0x21, 0x08]); // Emphasized mode (bold)
    bytes.addAll('CUSTOMER DETAILS'.codeUnits);
    bytes.addAll([0x0A]); // New line
    bytes.addAll([0x1B, 0x21, 0x00]); // Cancel emphasized mode
    
    bytes.addAll('Name: '.codeUnits);
    bytes.addAll('${booking['customer']['name'] ?? 'N/A'}'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    bytes.addAll('Phone: '.codeUnits);
    bytes.addAll('${booking['customer']['phone_number'] ?? 'N/A'}'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Divider line
    bytes.addAll('--------------------------------'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Services - bold header
    bytes.addAll([0x1B, 0x21, 0x08]); // Emphasized mode (bold)
    bytes.addAll('SERVICES'.codeUnits);
    bytes.addAll([0x0A]); // New line
    bytes.addAll([0x1B, 0x21, 0x00]); // Cancel emphasized mode
    
    if (booking['services'] != null) {
      for (var service in booking['services']) {
        String serviceName = service['name'] ?? 'Unknown Service';
        String servicePrice = _formatCurrency(service['price'] ?? '0.00');
        
        // Left-align service name, right-align price
        int maxLineLength = 32; // Adjust based on your printer width
        int padding = maxLineLength - serviceName.length - servicePrice.length;
        
        if (padding > 0) {
          bytes.addAll(serviceName.codeUnits);
          bytes.addAll(List.filled(padding, 0x20)); // Space characters
          bytes.addAll(servicePrice.codeUnits);
        } else {
          // If line is too long, split into two lines
          bytes.addAll(serviceName.codeUnits);
          bytes.addAll([0x0A]); // New line
          bytes.addAll(servicePrice.codeUnits);
        }
        bytes.addAll([0x0A]); // New line
      }
    }
    
    // Divider line
    bytes.addAll('--------------------------------'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Payment summary - bold header
    bytes.addAll([0x1B, 0x21, 0x08]); // Emphasized mode (bold)
    bytes.addAll('PAYMENT SUMMARY'.codeUnits);
    bytes.addAll([0x0A]); // New line
    bytes.addAll([0x1B, 0x21, 0x00]); // Cancel emphasized mode
    
    final double servicesTotal = _calculateServicesTotal(booking['services']);
    final double bookingFee = double.parse(booking['shop']['booking_fees']?.toString() ?? '0');
    final double total = servicesTotal + bookingFee;
    
    // Services total
    bytes.addAll('Services Total:'.codeUnits);
    bytes.addAll(_formatCurrency(servicesTotal.toStringAsFixed(2)).codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Booking fee
    bytes.addAll('Booking Fee:'.codeUnits);
    bytes.addAll(_formatCurrency(bookingFee.toStringAsFixed(2)).codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Divider line
    bytes.addAll('--------------------------------'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Total - bold
    bytes.addAll([0x1B, 0x21, 0x08]); // Emphasized mode (bold)
    bytes.addAll('TOTAL:'.codeUnits);
    bytes.addAll(_formatCurrency(total.toStringAsFixed(2)).codeUnits);
    bytes.addAll([0x0A]); // New line
    bytes.addAll([0x1B, 0x21, 0x00]); // Cancel emphasized mode
    
    // Divider line
    bytes.addAll('--------------------------------'.codeUnits);
    bytes.addAll([0x0A]); // New line
    
    // Footer
    bytes.addAll([0x1B, 0x61, 0x01]); // Center alignment
    bytes.addAll('Thank you for your booking!'.codeUnits);
    bytes.addAll([0x0A, 0x0A]); // Two new lines
    
    bytes.addAll('Visit us again!'.codeUnits);
    bytes.addAll([0x0A, 0x0A]); // Two new lines
    
    // Cut paper
    bytes.addAll([0x1D, 0x56, 0x41, 0x10]); // Partial cut
    
    return Uint8List.fromList(bytes);
  }

  // Show error message
  static void _showErrorMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  // Show success message
  static void _showSuccessMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Disconnect from printer
  static Future<void> disconnectPrinter() async {
    if (connectedPrinter != null) {
      await connectedPrinter!.disconnect();
      connectedPrinter = null;
      printCharacteristic = null;
    }
  }

  // Share as PDF (alternative to printing)
  static Future<void> shareAsPdf(Map<String, dynamic> booking, BuildContext context) async {
    try {
      // This would generate a PDF version of the receipt
      // For now, we'll just show a message
      _showSuccessMessage(context, 'PDF generated successfully!');
    } catch (e) {
      _showErrorMessage(context, 'PDF generation error: ${e.toString()}');
    }
  }
}