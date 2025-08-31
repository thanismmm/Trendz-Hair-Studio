import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:trendz_merchant/Components/elevated_button.dart';
import 'package:trendz_merchant/Providers/user_provider.dart';
import 'package:trendz_merchant/Screens/Profile/Profile_page.dart';
import 'package:trendz_merchant/Screens/Reports/report.dart';
import 'package:trendz_merchant/Screens/shop_setting/shop_setting.dart';
import 'package:trendz_merchant/Services/api_services.dart';
import 'package:trendz_merchant/pages/App/Barbar%20deatail/Barbar_listng.dart';
import 'package:trendz_merchant/pages/App/Booking/booking_detail_page.dart';
import 'package:trendz_merchant/pages/App/Time%20slot/time_slots_page.dart';
import 'package:trendz_merchant/pages/App/registerd_cutomer.dart/customer_listing_page.dart';
import 'package:trendz_merchant/pages/App/walking%20customer/walking_customers_page.dart';
import 'package:trendz_merchant/pages/splashScreen.dart';
import 'package:trendz_merchant/widgets/Navigation.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<Settings> {
  final secureStorage = const FlutterSecureStorage();
  String? _fullName;
  String? _email;
  double _bookingFee = 50.0;

  // Controllers for Add to Babar form
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _refCodeController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadBookingFee();
  }

  Future<void> _loadUserData() async {
    String? fullName = await secureStorage.read(key: "fullname");
    String? email = await secureStorage.read(key: "email");
    setState(() {
      _fullName = fullName;
      _email = email;
    });
  }

  Future<void> _loadBookingFee() async {
    String? fee = await secureStorage.read(key: "booking_fee");
    if (fee != null) {
      setState(() {
        _bookingFee = double.parse(fee);
      });
    }
  }

  Future<void> _saveBookingFee() async {
    await secureStorage.write(
        key: "booking_fee", value: _bookingFee.toString());
  }

  void _showBookingFeeDialog(BuildContext context) {
    TextEditingController feeController =
        TextEditingController(text: _bookingFee.toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Update Booking Fee'),
          content: TextField(
            controller: feeController,
            decoration: const InputDecoration(
              labelText: 'Booking Fee',
              hintText: 'Enter amount',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newFee = double.tryParse(feeController.text);
                if (newFee == null || newFee < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a valid positive amount'),
                    ),
                  );
                  return;
                }

                try {
                  final apiService =
                      Provider.of<ApiService>(context, listen: false);
                  await apiService.updateBookingFee(newFee);

                  setState(() {
                    _bookingFee = newFee;
                  });
                  await _saveBookingFee();

                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Booking fee updated to ${newFee.toStringAsFixed(2)}'),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: ${e.toString()}'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userprovider = Provider.of<UserProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Settings",
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                children: [
                  Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircleAvatar(
                            radius: 30,
                            backgroundImage:
                                AssetImage("lib/assets/images/profile.png"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "$_fullName",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 20),
                            ),
                            Text(
                              "$_email",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontSize: 18),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  CustomNavigation(
                    navigate: () {
                      Navigator.push(
                          context,
                          CupertinoPageRoute(
                              builder: (context) => const ProfilePage()));
                    },
                    navigationtitle: "Profile Settings",
                    navigationIcon: Icon(
                      Iconsax.personalcard,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),

                  // Updated Walking Customer navigation
                  CustomNavigation(
                    navigate: () {
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (context) => const WalkingCustomersPage(),
                        ),
                      );
                    },
                    navigationtitle: "Walking Customer",
                    navigationIcon: Icon(
                      Iconsax.user_add,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  CustomNavigation(
                    navigate: () {
                      _showBookingFeeDialog(context);
                    },
                    navigationtitle:
                        "Booking Fee (Current: ${_bookingFee.toStringAsFixed(2)})",
                    navigationIcon: Icon(
                      Iconsax.money,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  CustomNavigation(
                    navigate: () {
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (context) => const BarbarListing(),
                        ),
                      );
                    },
                    navigationtitle: "Babar Management",
                    navigationIcon: Icon(
                      Iconsax.user_edit,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  CustomNavigation(
                    navigate: () {
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (context) => const CustomerListingPage(),
                        ),
                      );
                    },
                    navigationtitle: "Registerd Customer Details",
                    navigationIcon: Icon(
                      Iconsax.profile_2user,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),

                  
                  CustomNavigation(
                    navigate: () {
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (context) => const TimeSlotsPage(),
                        ),
                      );
                    },
                    navigationtitle: "Time Slots",
                    navigationIcon: Icon(
                      Iconsax.clock,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),

                  CustomNavigation(
                    navigate: () {
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (context) => const BookingDetailPage(),
                        ),
                      );
                    },
                    navigationtitle: "Booking Details",
                    navigationIcon: Icon(
                      Iconsax.book,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),

                  CustomNavigation(
                    navigate: () {
                      Navigator.push(
                          context,
                          CupertinoPageRoute(
                              builder: (context) => const ShopSettingsPage()));
                    },
                    navigationtitle: "Shop Settings",
                    navigationIcon: Icon(
                      Iconsax.setting,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  CustomNavigation(
                    navigate: () {
                      Navigator.push(
                          context,
                          CupertinoPageRoute(
                              builder: (context) => const SalesReportPage()));
                    },
                    navigationtitle: "Reports",
                    navigationIcon: Icon(
                      Iconsax.setting,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  CustomNavigation(
                    navigate: () {
                      Navigator.push(
                          context,
                          CupertinoPageRoute(
                              builder: (context) => const ProfilePage()));
                    },
                    navigationtitle: "Customers Feedbacks",
                    navigationIcon: Icon(
                      Iconsax.voice_cricle,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  CustomNavigation(
                    navigate: () {},
                    navigationtitle: "Privacy Policy",
                    navigationIcon: Icon(
                      Iconsax.setting_4,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  CustomNavigation(
                    navigate: () {},
                    navigationtitle: "App Updates",
                    navigationIcon: Icon(
                      Iconsax.cpu,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "App Version: 1.0.0",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                  const SizedBox(height: 10),
                  CustomElevatedButton(
                    text: "Logout",
                    icon: Iconsax.logout4,
                    onPressed: () {
                      _showConfirmationDialog(context);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await secureStorage.delete(
                  key: "token",
                );
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SplashScreen(),
                  ),
                  (route) => false,
                );
              },
              child: Text(
                'Yes',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        );
      },
    );
  }
}
