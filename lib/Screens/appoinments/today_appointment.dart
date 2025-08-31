import 'dart:async';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:trendz_merchant/Components/elevated_button.dart';
import 'package:trendz_merchant/Services/api_services.dart';
import 'timer_dialog.dart'; // Import the timer dialog

class TodayAppointment extends StatefulWidget {
  @override
  _TodayBookingPageState createState() => _TodayBookingPageState();
}

class _TodayBookingPageState extends State<TodayAppointment> {
  String dropdownvalue = 'Maruthamunai';
  List<Map<String, dynamic>> todayBookings = [];
  bool isLoading = true;
  String errorMessage = '';
  int totalBookings = 0;

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _fetchTodayAppointments();
  }

  Future<void> _fetchTodayAppointments() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });

      final response = await _apiService.fetchTodayAppointments();

      if (response['success'] == true) {
        final List<dynamic> bookingsData = response['data']['data'];
        setState(() {
          todayBookings = _parseBookings(bookingsData);
          totalBookings = response['data']['total'] ?? 0;
        });
      } else {
        setState(() {
          errorMessage =
              response['message'] ?? 'Failed to fetch today appointments';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching today appointments: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> _parseBookings(List<dynamic> bookingsData) {
    return bookingsData.map((booking) {
      // Format date and time
      String dateTimeStr = '';
      try {
        final bookingDate = DateTime.parse(booking['booking_date']);
        final now = DateTime.now();

        if (bookingDate.year == now.year &&
            bookingDate.month == now.month &&
            bookingDate.day == now.day) {
          dateTimeStr = 'Today';
        } else {
          dateTimeStr =
              '${bookingDate.day}/${bookingDate.month}/${bookingDate.year}';
        }

        // Add time if available from slots
        if (booking['slots'] != null && booking['slots'].isNotEmpty) {
          final slot = booking['slots'][0];
          if (slot['start_time'] != null) {
            dateTimeStr += ' | ${slot['start_time'].substring(0, 5)}';
          }
        }
      } catch (e) {
        dateTimeStr = 'Date not available';
      }

      // Get services list
      List<String> services = [];
      if (booking['services'] != null) {
        services = List<String>.from(booking['services']
            .map((service) => service['name'] ?? 'Unknown Service'));
      }

      // Get user name
      String userName = 'Unknown Customer';
      if (booking['customer'] != null) {
        userName = booking['customer']['name'] ?? userName;
      }

      return {
        "id": booking['id'],
        "reference_no": booking['unique_reference'] ?? 'N/A',
        "booking_no": booking['booking_number']?.toString() ?? 'N/A',
        "branch": "Maruthamunai", // You might need to get this from shop data
        "date_time": dateTimeStr,
        "qr_code": booking['unique_reference'] ?? 'N/A',
        "services": services,
        "user_name": userName,
        "user_profile": "lib/assets/images/user1.png", // Default image
        "status": booking['status'] ?? 'unknown',
        "total_amount": booking['total_amount'] ?? '0.00',
        "raw_data": booking, // Store the raw booking data for the timer
      };
    }).toList();
  }

  void _showCancelBookingDialog(
      BuildContext context, Map<String, dynamic> booking) {
    final TextEditingController reasonController = TextEditingController();
    bool isCancelling = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cancel Booking',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Booking #${booking["reference_no"]}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Customer: ${booking["user_name"]}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Reason for cancellation (optional):',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: reasonController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        hintText: 'Enter reason for cancellation...',
                      ),
                    ),
                    const SizedBox(height: 20),
                    isCancelling
                        ? const Center(child: CircularProgressIndicator())
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Back'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () async {
                                  setState(() => isCancelling = true);
                                  try {
                                    await _apiService.cancelBooking(
                                      booking['raw_data']['id'],
                                      reason: reasonController.text.isNotEmpty
                                          ? reasonController.text
                                          : null,
                                    );

                                    Navigator.of(context).pop();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Booking cancelled successfully'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );

                                    // Refresh the appointments list
                                    await _refreshData();
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            'Failed to cancel booking: $e'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  } finally {
                                    setState(() => isCancelling = false);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Confirm Cancel'),
                              ),
                            ],
                          ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showCancelConfirmation(
      BuildContext context, Map<String, dynamic> booking) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Confirm Cancellation',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to cancel booking #${booking["reference_no"]}?',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              const Text(
                'This action cannot be undone.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.red,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'No, Keep Booking',
                style: TextStyle(color: Colors.deepPurple),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showCancelBookingDialog(context, booking);
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.red.withOpacity(0.1),
              ),
              child: const Text(
                'Yes, Cancel Booking',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        );
      },
    );
  }

  Future<void> _refreshData() async {
    await _fetchTodayAppointments();
  }

  // _showTimerDialog method
  void _showTimerDialog(BuildContext context, Map<String, dynamic> booking) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return TimerDialog(
          booking: booking['raw_data'],
          onFinish: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'The Booking is Completed',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.all(16),
              ),
            );
          },
          apiService: _apiService,
          refreshCallback: _refreshData, // Pass the refresh callback
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Bookings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    DropdownButton(
                      underline: const SizedBox.shrink(),
                      value: dropdownvalue,
                      items: ["Maruthamunai", "Sainthamaruthu"]
                          .map((String items) {
                        return DropdownMenuItem(
                          value: items,
                          child: Text(items),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          dropdownvalue = newValue!;
                        });
                      },
                    ),
                    const SizedBox(width: 5),
                    Text(totalBookings.toString())
                  ],
                )
              ],
            ),
            const SizedBox(height: 10),
            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (errorMessage.isNotEmpty)
              Center(
                child: Text(
                  errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
              )
            else if (todayBookings.isEmpty)
              const Center(
                child: Text('No appointments for today'),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: todayBookings.length,
                  itemBuilder: (context, index) {
                    final booking = todayBookings[index];
                    return Card(
                      color: Colors.grey.withOpacity(0.1),
                      margin: const EdgeInsets.symmetric(vertical: 6.0),
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () {
                              _showQRCodeDialog(
                                  context,
                                  booking["qr_code"],
                                  booking["reference_no"],
                                  booking["booking_no"]);
                            },
                            child: QrImageView(
                              data: booking["qr_code"],
                              backgroundColor: Colors.white,
                              version: QrVersions.auto,
                              size: 60.0,
                            ),
                          ),
                          Expanded(
                            child: ListTile(
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 15),
                              title: InkWell(
                                onTap: () {
                                  _showBookingDetailsDialog(context, booking);
                                },
                                child: Text(
                                  "Reference Number: ${booking["reference_no"]}",
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              subtitle: InkWell(
                                onTap: () {
                                  _showBookingDetailsDialog(context, booking);
                                },
                                child: Text(
                                  "${booking["branch"]}\n${booking["date_time"]}",
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showBookingDetailsDialog(
      BuildContext context, Map<String, dynamic> booking) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
            backgroundColor: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              width: 350, // Set the width of the dialog
              padding: const EdgeInsets.all(10.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Booking Details",
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "User: ${booking["user_name"]}",
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Reference: ${booking["reference_no"]}",
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Branch: ${booking["branch"]}\nDate & Time: ${booking["date_time"]}",
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const Divider(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Services:",
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 5),
                  ...booking["services"].map<Widget>((service) {
                    return Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 18,
                            ),
                            const SizedBox(
                              width: 4,
                            ),
                            Text(service)
                          ],
                        ));
                  }).toList(),
                  const Divider(height: 20),
                  Column(
                    children: [
                      CustomElevatedButton(
                        text: "Complete Booking",
                        icon: Iconsax.tick_circle,
                        onPressed: () {
                          Navigator.of(context).pop();
                          _showTimerDialog(context, booking);
                        },
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      CustomElevatedButton(
                        backgroundColor: const Color.fromARGB(255, 255, 17, 0),
                        text: "Cancel Booking",
                        icon: Iconsax.pen_remove,
                        onPressed: () {
                          Navigator.of(context).pop();
                          _showCancelConfirmation(context, booking);
                        },
                      ),
                      const SizedBox(
                        height: 4,
                      ),
                    ],
                  ),
                ],
              ),
            ));
      },
    );
  }

  void _showQRCodeDialog(BuildContext context, String qrCodeData,
      String referenceNumber, String bookingNumber) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Booking Details",
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Divider(thickness: 1),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Reference Number:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Flexible(
                        child: Text(
                          referenceNumber,
                          textAlign: TextAlign.right,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Booking Number:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(bookingNumber),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: QrImageView(
                      data: qrCodeData,
                      backgroundColor: Colors.white,
                      version: QrVersions.auto,
                      size: 150.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text("Close"),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
