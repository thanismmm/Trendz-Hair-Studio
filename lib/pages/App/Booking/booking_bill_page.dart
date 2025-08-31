// booking_bill_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:trendz_merchant/pages/App/Booking/print_service.dart';

class BookingBillPage extends StatelessWidget {
  final Map<String, dynamic> booking;

  const BookingBillPage({Key? key, required this.booking}) : super(key: key);

  // Helper methods
  String _calculateServicesTotal(List<dynamic> services) {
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
    return _formatCurrency(total.toStringAsFixed(2));
  }

  String _calculateTotalAmount(List<dynamic> services, dynamic bookingFee) {
    double servicesTotal = 0.0;
    double fee = 0.0;

    if (services != null) {
      for (var service in services) {
        try {
          servicesTotal += double.parse(service['price']?.toString() ?? '0');
        } catch (e) {
          // Ignore parsing errors
        }
      }
    }

    try {
      fee = double.parse(bookingFee?.toString() ?? '0');
    } catch (e) {
      fee = 0.0;
    }

    double total = servicesTotal + fee;
    return _formatCurrency(total.toStringAsFixed(2));
  }

  String _formatCurrency(String amount) {
    try {
      final parsedAmount = double.parse(amount);
      return 'LKR ${parsedAmount.toStringAsFixed(2)}';
    } catch (e) {
      return 'LKR $amount';
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  String _formatTime(String? timeString) {
    if (timeString == null) return 'N/A';
    try {
      if (timeString.contains(':')) {
        final parts = timeString.split(':');
        if (parts.length >= 2) {
          return '${parts[0]}:${parts[1]}';
        }
      }
      return timeString;
    } catch (e) {
      return timeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              const Text(
                'BOOKING RECEIPT',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 16),
              Divider(thickness: 1, color: Colors.grey[300]),
              const SizedBox(height: 16),

              // Booking Details
              _buildDetailRow('Booking Number',
                  booking['booking_number']?.toString() ?? 'N/A'),
              _buildDetailRow(
                  'Booking Date', _formatDate(booking['booking_date'])),
              _buildDetailRow('Status',
                  booking['status']?.toString().toUpperCase() ?? 'N/A'),
              const SizedBox(height: 16),

              // Customer Details
              const Text(
                'CUSTOMER DETAILS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 12),
              _buildDetailRow('Name', booking['customer']['name'] ?? 'N/A'),
              _buildDetailRow('Email', booking['customer']['email'] ?? 'N/A'),
              _buildDetailRow(
                  'Phone', booking['customer']['phone_number'] ?? 'N/A'),
              const SizedBox(height: 16),

              // Services
              const Text(
                'SERVICES',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 12),
              ..._buildServiceList(booking['services']),
              const SizedBox(height: 16),

              // Payment Summary
              const Text(
                'PAYMENT SUMMARY',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 12),
              _buildDetailRow('Services Total',
                  _calculateServicesTotal(booking['services'])),
              _buildDetailRow('Booking Fee',
                  _formatCurrency(booking['shop']['booking_fees'] ?? '0.00')),
              Divider(thickness: 1, color: Colors.grey[300]),
              _buildDetailRow(
                'TOTAL',
                _calculateTotalAmount(
                    booking['services'], booking['shop']['booking_fees']),
                isBold: true,
                textColor: Colors.deepPurple,
              ),
              const SizedBox(height: 24),

              // Thank you message
              Text(
                'Thank you for your booking!',
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _showPrintOptions(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Print'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value,
      {bool isBold = false, Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: Colors.grey[700],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: textColor ?? Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildServiceList(List<dynamic> services) {
    if (services == null || services.isEmpty) {
      return [
        Text(
          'No services',
          style: TextStyle(color: Colors.grey[600]),
        ),
      ];
    }

    return services.map<Widget>((service) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                service['name'] ?? 'Unknown Service',
                style: const TextStyle(fontSize: 14),
              ),
            ),
            Text(
              _formatCurrency(service['price'] ?? '0.00'),
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      );
    }).toList();
  }

  void _showPrintOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Print Options'),
          content: const Text('Select how you want to print the receipt'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                PrintService.print80mmReceipt(booking, context);
              },
              child: const Text('80mm Thermal Printer'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                PrintService.shareAsPdf(booking, context);
              },
              child: const Text('Share as PDF'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }
}
