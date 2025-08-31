import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:iconsax/iconsax.dart';
import 'package:trendz_merchant/Components/elevated_button.dart';
import 'package:trendz_merchant/Screens/appoinments/timer_dialog.dart';
import 'package:trendz_merchant/Screens/qr/scanner.dart';
import 'package:trendz_merchant/Services/api_services.dart';
import 'package:trendz_merchant/pages/App/settings.dart';

class Dashboard extends StatefulWidget {
  final VoidCallback? onNavigateToAppointments; // Callback for navigation

  const Dashboard({super.key, this.onNavigateToAppointments});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class SummaryCard extends StatelessWidget {
  final String title;
  final String imageurl;
  final dynamic value;
  final bool isLoading;
  final bool isCurrency;
  final double? width;
  final double? height;

  const SummaryCard({
    super.key,
    required this.title,
    required this.imageurl,
    required this.value,
    this.isLoading = false,
    this.isCurrency = false,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity, // Use provided width or expand
      height: height, // Use provided height or null (auto height)
      constraints: height != null ? BoxConstraints(maxHeight: height!) : null,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Theme.of(context).focusColor,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  isLoading
                      ? const CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.grey),
                        )
                      : Text(
                          isCurrency
                              ? 'LKR ${value.toStringAsFixed(2)}'
                              : value.toString(),
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                  Image.asset(
                    imageurl,
                    width: 40,
                    height: 40,
                    fit: BoxFit.contain,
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

class _DashboardState extends State<Dashboard> {
  final securestorage = FlutterSecureStorage();
  final ApiService _apiService = ApiService();

  String? name;
  String? branch;
  String? saloonName;
  Map<String, dynamic>? summaryData;
  Map<String, dynamic>? upcomingQueue;
  bool isLoading = true;
  bool isSummaryLoading = true;
  String errorMessage = '';

  Future<void> _fetchUserDetails() async {
    name = await securestorage.read(key: "fullname");
    branch = await securestorage.read(key: "branch");
    saloonName = await securestorage.read(key: "saloon_name");
    setState(() {});
  }

  Future<void> _fetchUpcomingQueue() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final response = await _apiService.fetchUpcomingQueue();
      setState(() {
        upcomingQueue = response;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load upcoming bookings';
        isLoading = false;
      });
    }
  }

  Future<void> _fetchSummaryData() async {
    setState(() {
      isSummaryLoading = true;
    });

    try {
      final response = await _apiService.fetchSummery();
      setState(() {
        summaryData = response;
        isSummaryLoading = false;
      });
    } catch (e) {
      setState(() {
        isSummaryLoading = false;
      });
      print('Error fetching summary: $e');
    }
  }

  Future<void> _refreshDashboard() async {
    try {
      await Future.wait([
        _fetchUserDetails(),
        _fetchUpcomingQueue(),
        _fetchSummaryData(),
      ]);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to refresh data: $e')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchUserDetails();
    _fetchUpcomingQueue();
    _fetchSummaryData();
  }

  final TextEditingController searchController = TextEditingController();

  Widget _buildSingleUpcomingBooking() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage.isNotEmpty) {
      return Text(
        errorMessage,
        style: const TextStyle(color: Colors.red),
        textAlign: TextAlign.center,
      );
    }

    if (upcomingQueue == null || upcomingQueue!['data'] == null) {
      return const Text('No upcoming bookings');
    }

    final data = upcomingQueue!['data'];
    final currentSlot = data['current_slot'];
    final totalUpcoming = data['total_upcoming_bookings'] ?? 0;

    Map<String, dynamic>? firstBooking;
    String slotTime = '';

    if (currentSlot != null &&
        currentSlot['bookings'] != null &&
        (currentSlot['bookings'] as List).isNotEmpty) {
      final bookings = currentSlot['bookings'] as List<dynamic>;
      firstBooking = bookings.first;
      slotTime = '${currentSlot['start_time']} - ${currentSlot['end_time']}';
    }

    final pendingCount = totalUpcoming;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Upcoming Bookings",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (slotTime.isNotEmpty)
              Text(slotTime,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.green, fontWeight: FontWeight.bold)),
            Text("Pending : $pendingCount",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.green[400], fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 15),
        if (firstBooking != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Theme.of(context).focusColor,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Ref: #${firstBooking['id'] ?? 'N/A'}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Customer: ${firstBooking['customer_name'] ?? 'N/A'}",
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Position: #${firstBooking['current_position'] ?? 'N/A'}",
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Services: ${(firstBooking['services'] as List<dynamic>?)?.join(', ') ?? 'N/A'}",
                        style: const TextStyle(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Amount: LKR ${firstBooking['total_amount'] ?? '0.00'}",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                const CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.blue,
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 24,
                  ),
                )
              ],
            ),
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Theme.of(context).focusColor,
            ),
            child: const Text(
              "No upcoming bookings at the moment",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
        const SizedBox(height: 15),
        CustomElevatedButton(
          text: "See all appointments",
          icon: Iconsax.arrow_right,
          onPressed: () {
            widget.onNavigateToAppointments?.call(); // Use callback to navigate
          },
        ),
      ],
    );
  }

  Future<void> _scanQRCode() async {
    final bookingData = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRScannerScreen(),
      ),
    );

    if (bookingData != null) {
      _showBookingDetailsPopup(bookingData);
    }
  }

  void _showBookingDetailsPopup(Map<String, dynamic> bookingData) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ColorFilter.mode(
            Colors.black.withOpacity(0.5),
            BlendMode.lighten,
          ),
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Text(
                        'Booking Details',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow(
                        'Reference', bookingData['unique_reference'] ?? 'N/A'),
                    _buildDetailRow(
                        'Customer', bookingData['customer']['name'] ?? 'N/A'),
                    _buildDetailRow('Phone',
                        bookingData['customer']['phone_number'] ?? 'N/A'),
                    _buildDetailRow(
                        'Date', bookingData['booking_date'] ?? 'N/A'),
                    _buildDetailRow('Status',
                        _capitalizeFirst(bookingData['status'] ?? 'N/A')),
                    _buildDetailRow('Total Amount',
                        'LKR ${bookingData['total_amount'] ?? '0.00'}'),
                    const SizedBox(height: 16),
                    const Text('Services:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...(bookingData['services'] as List<dynamic>?)
                            ?.map((service) => Padding(
                                  padding: const EdgeInsets.only(
                                      left: 8.0, bottom: 4),
                                  child: Text(
                                      '• ${service['name']} - LKR ${service['price']}'),
                                ))
                            .toList() ??
                        [const Text('No services')],
                    const SizedBox(height: 16),
                    const Text('Time Slot:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (bookingData['slots'] != null &&
                        (bookingData['slots'] as List).isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text(
                            '${_formatTime(bookingData['slots'][0]['start_time'])} - ${_formatTime(bookingData['slots'][0]['end_time'])}'),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.only(left: 8.0),
                        child: Text('No time slot assigned'),
                      ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // In the _showBookingDetailsPopup method, find the Process button and update it:
                        if (bookingData['status'] == 'upcoming' ||
                            bookingData['status'] == 'processing')
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                _processBooking(
                                    bookingData); // Pass the booking data directly
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text('Start Service'),
                            ),
                          ),
                        if (bookingData['status'] == 'upcoming' ||
                            bookingData['status'] == 'processing')
                          const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('Close'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _capitalizeFirst(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  String _formatTime(String timeString) {
    try {
      if (timeString.contains(':')) {
        final parts = timeString.split(':');
        if (parts.length >= 2) {
          return '${parts[0]}:${parts[1]}'; // Return only hours and minutes
        }
      }
      return timeString;
    } catch (e) {
      return timeString;
    }
  }

  // In dashboard.dart, replace the _processBooking method with this:
  Future<void> _processBooking(Map<String, dynamic> bookingData) async {
    try {
      setState(() {
        isLoading = true;
      });

      // Process the booking first
      // await _apiService.processBooking(bookingData['id']);

      // Close the booking details dialog
      Navigator.of(context).pop();

      // Show the timer dialog with the booking data
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return TimerDialog(
            booking: bookingData, // Use the booking data from QR scan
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
            refreshCallback:
                _fetchUpcomingQueue, // Refresh the queue after completion
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error processing booking: $e')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: const Text("Dashboard"),
        centerTitle: true,
        actions: [
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              CupertinoPageRoute(builder: (context) => const Settings()),
            ),
            child: const CircleAvatar(
              backgroundImage: AssetImage("lib/assets/images/logo.png"),
            ),
          ),
          const SizedBox(width: 15),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshDashboard,
        color: Theme.of(context).primaryColor,
        backgroundColor: Colors.white,
        strokeWidth: 2.0,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Row(
                  children: [
                    Text(
                      "Hi ${name ?? 'Merchant'}",
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(fontWeight: FontWeight.bold, fontSize: 26),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: _scanQRCode,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        width: double.infinity,
                        height: 130,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.grey.withOpacity(0.1),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Scan QR Code:",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            const Icon(
                              Icons.qr_code_scanner,
                              size: 80,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildSingleUpcomingBooking(),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: SummaryCard(
                            title: "Today Appointments",
                            imageurl: "lib/assets/images/chart1.png",
                            value: isSummaryLoading
                                ? 0
                                : (summaryData?['today_bookings_count'] ?? 0),
                            isLoading: isSummaryLoading,
                            height: 120,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SummaryCard(
                            title: "Tomorrow Appointments",
                            imageurl: "lib/assets/images/chart2.png",
                            value: isSummaryLoading
                                ? 0
                                : (summaryData?['tomorrow_bookings_count'] ??
                                    0),
                            isLoading: isSummaryLoading,
                            height: 120,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SummaryCard(
                            title: "Today Revenue",
                            imageurl: "lib/assets/images/chart4.png",
                            value: isSummaryLoading
                                ? 0
                                : (summaryData?['today_revenue'] ?? 0),
                            isLoading: isSummaryLoading,
                            isCurrency: true,
                            height: 100,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SummaryCard(
                            title: "Revenue this month",
                            imageurl: "lib/assets/images/chart5.png",
                            value: isSummaryLoading
                                ? 0
                                : (summaryData?['monthly_revenue'] ?? 0),
                            isLoading: isSummaryLoading,
                            isCurrency: true,
                            height: 100,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.withOpacity(0.1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          "lib/assets/images/logo.png",
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              saloonName ?? "TrendZ Hair Studio",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Merchant Platform",
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.science_outlined,
                        color: Theme.of(context).primaryColor,
                        size: 32,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
