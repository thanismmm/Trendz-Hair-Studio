import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:iconsax/iconsax.dart';

import 'package:trendz_merchant/Services/api_services.dart';
import 'package:trendz_merchant/Components/elevated_button.dart';
import 'package:trendz_merchant/pages/App/walking%20customer/add_walking_customer.dart';

class WalkingCustomersPage extends StatefulWidget {
  const WalkingCustomersPage({super.key});

  @override
  State<WalkingCustomersPage> createState() => _WalkingCustomersPageState();
}

class _WalkingCustomersPageState extends State<WalkingCustomersPage> {
  final _secureStorage = const FlutterSecureStorage();
  final _apiService = ApiService();
  List<Map<String, dynamic>> _customers = [];
  bool _isLoading = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.fetchWalkingCustomers();
      if (response is List) {
        print(response);
        // Assuming the response is a list of customer data
        setState(() => _customers = List<Map<String, dynamic>>.from(response));
      } else {
        throw Exception('Unexpected response format');
      }
      setState(() =>   _customers = List<Map<String, dynamic>>.from(response)
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add Walking Customers First')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteCustomer(String customerId) async {
    bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this customer?'),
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
      
      await _apiService.deleteWalkingCustomer(customerId);
      
      await _loadCustomers();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Customer deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete customer: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToAddCustomer() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddWalkingCustomer(onSuccess: _loadCustomers),
      ),
    );
  }

void _navigateToEditCustomer(Map<String, dynamic> customer) {
  // Transform the customer data to ensure all fields are strings
  final customerData = {
    'id': customer['id'] is Map 
        ? customer['id']['id'].toString()  // if nested
        : customer['id'].toString(),
    'fullname': customer['fullname']?.toString() ?? '',
    'phone_number': customer['phone_number']?.toString() ?? '',
    'email': customer['email']?.toString() ?? '',
    'age': customer['age']?.toString() ?? '',
    'gender': customer['gender']?.toString() ?? '',
    'address': customer['address']?.toString() ?? '',
    'occupation': customer['occupation']?.toString() ?? '',
    'services': customer['services'] ?? [],
    'created_at': customer['created_at']?.toString() ?? '',
  };

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => AddWalkingCustomer(
        existingCustomer: customerData,
        onSuccess: _loadCustomers,
      ),
    ),
  );
}

  List<Map<String, dynamic>> get _filteredCustomers {
    if (_searchQuery.isEmpty) return _customers;
    return _customers.where((customer) {
      return customer['fullname'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          customer['phone_number'].toString().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Walking Customers'),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.refresh),
            onPressed: _loadCustomers,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name or phone...',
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
                : _filteredCustomers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Iconsax.user_octagon, size: 60),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty
                                  ? 'No customers found'
                                  : 'No matching customers',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (_searchQuery.isEmpty) ...[
                              const SizedBox(height: 8),
                              CustomElevatedButton(
                                text: "Add Customer",
                                icon: Iconsax.user_add,
                                onPressed: _navigateToAddCustomer,
                              ),
                            ],
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredCustomers.length,
                        itemBuilder: (context, index) {
                          final customer = _filteredCustomers[index];
                          return _buildCustomerCard(customer);
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddCustomer,
        child: const Icon(Iconsax.user_add),
      ),
    );
  }

Widget _buildCustomerCard(Map<String, dynamic> customer) {
  return Card(
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    child: ExpansionTile(
      title: Row(
        children: [
          CircleAvatar(
            child: Text(customer['fullname']?.toString().substring(0, 1) ?? '?'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer['fullname'] ?? 'No name',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  customer['phone_number'] ?? 'No phone',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Iconsax.edit, size: 20),
            onPressed: () => _navigateToEditCustomer(customer),
          ),
          IconButton(
            icon: const Icon(Iconsax.trash, size: 20),
            onPressed: () => _deleteCustomer(customer['id'].toString()),
          ),
        ],
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCompactDetailRow(Iconsax.sms, customer['email']),
              _buildCompactDetailRow(Iconsax.calendar, 'Age: ${customer['age'] ?? 'N/A'}'),
              _buildCompactDetailRow(Iconsax.user, customer['gender']),
              _buildCompactDetailRow(Iconsax.location, customer['address']),
              _buildCompactDetailRow(Iconsax.briefcase, customer['occupation']),
              if (customer['services'] != null && (customer['services'] as List).isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Services:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Wrap(
                  spacing: 8,
                  children: (customer['services'] as List)
                      .map((service) => Chip(
                            label: Text(service['name']?.toString() ?? 'Unknown'),
                            padding: EdgeInsets.zero,
                            labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Last Visit: ${customer['created_at']?.toString() ?? 'N/A'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _buildCompactDetailRow(IconData icon, String? text) {
  if (text == null || text.isEmpty) return const SizedBox.shrink();
  
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 8),
        Flexible(child: Text(text)),
      ],
    ),
  );
}

  Widget _buildCustomerDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 8),
          Flexible(child: Text(text)),
        ],
      ),
    );
  }
}