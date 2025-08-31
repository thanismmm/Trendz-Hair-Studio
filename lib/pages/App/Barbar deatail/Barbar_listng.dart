import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:iconsax/iconsax.dart';
import 'package:trendz_merchant/Services/api_services.dart';
import 'package:trendz_merchant/Components/elevated_button.dart';
import 'package:trendz_merchant/pages/App/Barbar%20deatail/AddtoBarbar.dart';

class BarbarListing extends StatefulWidget {
  const BarbarListing({super.key});

  @override
  State<BarbarListing> createState() => _BarbarListingState();
}

class _BarbarListingState extends State<BarbarListing> {
  final _secureStorage = const FlutterSecureStorage();
  final _apiService = ApiService();
  List<Map<String, dynamic>> _barbers = [];
  bool _isLoading = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadBarbers();
  }

  Future<void> _loadBarbers() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.fetchBarber();
      setState(() {
        _barbers = (response)
            .map((item) => item as Map<String, dynamic>)
            .toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The Barber list could not be loaded: Please add a barber first')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteBarber(String barberId) async {
    bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this barber?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmDelete != true) return;

    try {
      setState(() => _isLoading = true);
      await _apiService.deleteBarber(barberId);
      await _loadBarbers();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barber deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete barber: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToAddBarber() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddtoBarbar(onSuccess: _loadBarbers),
      ),
    );
  }

  void _navigateToEditBarber(Map<String, dynamic> barber) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddtoBarbar(
          existingCustomer: barber,
          onSuccess: _loadBarbers,
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredBarbers {
    if (_searchQuery.isEmpty) return _barbers;
    return _barbers.where((barber) {
      return barber['name']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          barber['code'].toString().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barber Management'),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.refresh),
            onPressed: _loadBarbers,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name or code...',
                prefixIcon: const Icon(Iconsax.search_normal),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredBarbers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Iconsax.scissor, size: 60),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty
                                  ? 'No barbers found'
                                  : 'No matching barbers',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (_searchQuery.isEmpty) ...[
                              const SizedBox(height: 8),
                              CustomElevatedButton(
                                text: "Add Barber",
                                icon: Iconsax.user_add,
                                onPressed: _navigateToAddBarber,
                              ),
                            ],
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredBarbers.length,
                        itemBuilder: (context, index) {
                          final barber = _filteredBarbers[index];
                          return _buildBarberCard(barber);
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddBarber,
        child: const Icon(Iconsax.user_add),
      ),
    );
  }

  Widget _buildBarberAvatar(Map<String, dynamic> barber) {
  final imageUrl = barber['image'] != null 
      ? 'http://35.169.19.237/${barber['image']}'
      : null;

  return SizedBox(
    width: 60,
    height: 60,
    child: ClipOval(
      child: imageUrl != null
          ? CachedNetworkImage(
              imageUrl: imageUrl,
              placeholder: (context, url) => Container(
                color: Colors.grey[200],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[200],
                child: const Center(
                  child: Icon(Icons.person, color: Colors.grey),
                ),
              ),
              fit: BoxFit.cover,
              httpHeaders: {'Accept': 'image/*'},
            )
          : Container(
              color: Colors.grey[200],
              child: Center(
                child: Text(
                  barber['name']?.toString().substring(0, 1) ?? '?',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
    ),
  );
}


  Widget _buildBarberCard(Map<String, dynamic> barber) {
    final imageUrl = 'http://35.169.19.237/${barber['image']}';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ExpansionTile(
        title: Row(
          children: [
            _buildBarberAvatar(barber),
            // _buildLocalAvatar(),
            // CircleAvatar(
            //   radius: 30,
            //   child: ClipOval(
            //     child: imageUrl != null
            //         ? CachedNetworkImage(
            //             imageUrl: imageUrl,
            //             placeholder: (context, url) =>
            //                 const CircularProgressIndicator(),
            //             errorWidget: (context, url, error) =>
            //                 const Icon(Icons.error),
            //             fit: BoxFit.cover,
            //             width: 60,
            //             height: 60,
            //           )
            //         : Text(
            //             barber['name']?.toString().substring(0, 1) ?? '?',
            //             style: const TextStyle(fontSize: 24),
            //           ),
            //   ),
            // ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    barber['name'] ?? 'No name',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'Code: ${barber['code'] ?? 'N/A'}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            _buildStatusIndicator(barber),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Iconsax.edit, size: 20),
              onPressed: () => _navigateToEditBarber(barber),
            ),
            IconButton(
              icon: const Icon(Iconsax.trash, size: 20),
              onPressed: () => _deleteBarber(barber['id'].toString()),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // _buildDetailRow(
                //     'Specialization', barber['specialization'] ?? 'N/A'),
                _buildDetailRow('Phone', barber['phone'] ?? 'N/A'),
                _buildDetailRow('Email', barber['email'] ?? 'N/A'),
                if (barber['description'] != null &&
                    barber['description'].isNotEmpty)
                  _buildDetailRow('Description', barber['description']),
                // _buildDetailRow(
                //     'Specialization', barber['saloon_id'] ?? 'N/A'),
                // _buildDetailRow('Salary', '₹${barber['phone'] ?? '0'}'),
                // _buildDetailRow(
                //     'Daily Cuts', barber['email']?.toString() ?? '0'),
                // if (barber['description'] != null &&
                //     barber['description'].isNotEmpty)
                //   _buildDetailRow('Description', barber['description']),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildStatusChip('Active', barber['is_active']),
                    const SizedBox(width: 8),
                    _buildStatusChip('Available', barber['is_available']),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(Map<String, dynamic> barber) {
    final isActive = barber['is_active'] == 1;
    final isAvailable = barber['is_available'] == 1;

    if (!isActive) {
      return const Icon(Iconsax.close_circle, color: Colors.red, size: 20);
    } else if (!isAvailable) {
      return const Icon(Iconsax.info_circle, color: Colors.orange, size: 20);
    } else {
      return const Icon(Iconsax.tick_circle, color: Colors.green, size: 20);
    }
  }

  Widget _buildStatusChip(String label, dynamic status) {
    final isActive = status == 1;
    return Chip(
      label: Text(label),
      backgroundColor: isActive
          ? Colors.green.withOpacity(0.2)
          : Colors.red.withOpacity(0.2),
      labelStyle: TextStyle(
        color: isActive ? Colors.green : Colors.red,
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: isActive ? Colors.green : Colors.red,
          width: 1,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
