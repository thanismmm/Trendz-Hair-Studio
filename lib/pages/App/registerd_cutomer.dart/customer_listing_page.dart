import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:iconsax/iconsax.dart';
import 'package:trendz_merchant/Services/api_services.dart';
import 'package:trendz_merchant/pages/App/walking%20customer/add_walking_customer.dart';

class CustomerListingPage extends StatefulWidget {
  const CustomerListingPage({super.key});

  @override
  State<CustomerListingPage> createState() => _CustomerListingPageState();
}

class _CustomerListingPageState extends State<CustomerListingPage> {
  final ApiService _apiService = ApiService();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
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
      final response = await _apiService.fetchRegisteredCustomer();
      setState(() => _customers = List<Map<String, dynamic>>.from(response));
        } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registered Customer Not Found')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Future<void> _deleteCustomer(String customerId) async {
  //   bool confirmDelete = await showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Confirm Delete'),
  //       content: const Text('Are you sure you want to delete this customer?'),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context, false),
  //           child: const Text('Cancel'),
  //         ),
  //         TextButton(
  //           onPressed: () => Navigator.pop(context, true),
  //           child: const Text('Delete', style: TextStyle(color: Colors.red)),
  //         ),
  //       ],
  //     ),
  //   );

  //   if (confirmDelete != true) return;

  //   try {
  //     setState(() => _isLoading = true);
  //     await _apiService.deleteRegisteredCustomer(customerId);
  //     await _loadCustomers();
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Customer deleted successfully')),
  //     );
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Failed to delete customer: $e')),
  //     );
  //   } finally {
  //     setState(() => _isLoading = false);
  //   }
  // }

  void _navigateToAddCustomer() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddWalkingCustomer(onSuccess: _loadCustomers),
      ),
    );
  }

  // void _navigateToEditCustomer(Map<String, dynamic> customer) {
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => AddWalkingCustomer(
  //         existingCustomer: customer,
  //         onSuccess: _loadCustomers,
  //       ),
  //     ),
  //   );
  // }

  List<Map<String, dynamic>> get _filteredCustomers {
    if (_searchQuery.isEmpty) return _customers;
    return _customers.where((customer) {
      return customer['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          customer['phone_number'].toString().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registered Customers'),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.refresh),
            onPressed: _loadCustomers,
          ),
          IconButton(
            icon: const Icon(Iconsax.user_add),
            onPressed: _navigateToAddCustomer,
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
                              ElevatedButton(
                                onPressed: _navigateToAddCustomer,
                                child: const Text("Add Customer"),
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
    );
  }

  Widget _buildCustomerCard(Map<String, dynamic> customer) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(customer['name']?.toString().substring(0, 1) ?? '?'),
        ),
        title: Text(customer['name'] ?? 'No name'),
        subtitle: Text(customer['phone_number'] ?? 'No phone'),
        trailing: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // IconButton(
            //   icon: const Icon(Iconsax.edit, size: 20),
            //   onPressed: () => _navigateToEditCustomer(customer),
            // ),
            // IconButton(
            //   icon: const Icon(Iconsax.trash, size: 20),
            //   onPressed: () => _deleteCustomer(customer['id'].toString()),
            // ),
          ],
        ),
        onTap: () => _showCustomerDetails(customer),
      ),
    );
  }

  void _showCustomerDetails(Map<String, dynamic> customer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 40,
                  child: Text(
                    customer['name']?.toString().substring(0, 1) ?? '?',
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  customer['name'] ?? 'No name',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const Divider(height: 32),
              _buildDetailRow(Iconsax.call, customer['phone_number']),
              _buildDetailRow(Iconsax.sms, customer['email']),
              // _buildDetailRow(Iconsax.calendar, 'Age: ${customer['age'] ?? 'N/A'}'),
              _buildDetailRow(Iconsax.user, customer['gender']),
              _buildDetailRow(Iconsax.location, customer['address']),
              _buildDetailRow(Iconsax.briefcase, customer['occupation']),
              if (customer['services'] != null && (customer['services'] as List).isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Services:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: (customer['services'] as List)
                      .map((service) => Chip(
                            label: Text(service['name']?.toString() ?? 'Unknown'),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String? text) {
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 16),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}