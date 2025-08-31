import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:trendz_merchant/Services/api_services.dart';

class AddWalkingCustomer extends StatefulWidget {
  final Map<String, dynamic>? existingCustomer;
  final VoidCallback onSuccess;

  const AddWalkingCustomer({
    super.key,
    this.existingCustomer,
    required this.onSuccess,
  });

  @override
  State<AddWalkingCustomer> createState() => _AddWalkingCustomerState();
}

class _AddWalkingCustomerState extends State<AddWalkingCustomer> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  bool _isLoading = false;
  String? _selectedGender;

  // Controllers
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _ageController;
  late final TextEditingController _genderController;
  late final TextEditingController _addressController;
  late final TextEditingController _occupationController;
  List<String> _selectedServices = [];

  @override
  void initState() {
    super.initState();

    // Initialize controllers with proper null handling
    _nameController = TextEditingController(
      text: widget.existingCustomer?['fullname']?.toString() ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.existingCustomer?['phone_number']?.toString() ?? '',
    );
    _emailController = TextEditingController(
      text: widget.existingCustomer?['email']?.toString() ?? '',
    );
    _ageController = TextEditingController(
      text: widget.existingCustomer?['age']?.toString() ?? '',
    );
    _selectedGender = widget.existingCustomer?['gender']?.toString();

    _addressController = TextEditingController(
      text: widget.existingCustomer?['address']?.toString() ?? '',
    );
    _occupationController = TextEditingController(
      text: widget.existingCustomer?['occupation']?.toString() ?? '',
    );

    // Initialize selected services
    if (widget.existingCustomer?['services'] != null) {
      _selectedServices = (widget.existingCustomer!['services'] as List)
          .map((service) =>
              service is Map ? service['id'].toString() : service.toString())
          .toList();
    }

    
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _genderController.dispose();
    _addressController.dispose();
    _occupationController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Convert service IDs to integers
      final servicesData =
          _selectedServices.map((id) => int.tryParse(id) ?? 0).toList();

      final customerData = {
        'fullname': _nameController.text.trim(),
        'phone_number': _phoneController.text.trim(),
        'email': _emailController.text.trim().isNotEmpty
            ? _emailController.text.trim()
            : null,
        'age': _ageController.text.trim().isNotEmpty
            ? int.tryParse(_ageController.text.trim())
            : null,
        'gender': _selectedGender ?? 'Male',
        'address': _addressController.text.trim().isNotEmpty
            ? _addressController.text.trim()
            : null,
        'occupation': _occupationController.text.trim().isNotEmpty
            ? _occupationController.text.trim()
            : null,
        'services': servicesData, // Direct list of IDs instead of map
      };

      // Remove null values
      customerData.removeWhere((key, value) => value == null);

      debugPrint('Submitting customer data: $customerData');

      if (widget.existingCustomer != null) {
        final customerId = widget.existingCustomer!['id'].toString();
        await _apiService.updateWalkingCustomer(customerId, customerData);
      } else {
        await _apiService.createWalkingCustomer(customerData);
      }

      widget.onSuccess();
      if (mounted) Navigator.pop(context);
    } on DioException catch (e) {
      // ... existing error handling ...
    } catch (e) {
      // ... existing error handling ...
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingCustomer != null
            ? 'Edit Customer'
            : 'Add New Customer'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Required Fields
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name*',
                  prefixIcon: Icon(Iconsax.user),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number*',
                  prefixIcon: Icon(Iconsax.call),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Optional Fields
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Iconsax.sms),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  prefixIcon: Icon(Iconsax.calendar),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  prefixIcon: Icon(Iconsax.user),
                ),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                  DropdownMenuItem(value: 'female', child: Text('Female')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value;
                  });
                },
                validator: (value) =>
                    value == null ? 'Please select a gender' : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Iconsax.location),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _occupationController,
                decoration: const InputDecoration(
                  labelText: 'Occupation',
                  prefixIcon: Icon(Iconsax.briefcase),
                ),
              ),
              const SizedBox(height: 24),

              // Services Section
              _buildServicesSection(),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(widget.existingCustomer != null
                          ? 'Update Customer'
                          : 'Add Customer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServicesSection() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _apiService.fetchMerchantServices(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        if (snapshot.hasError) {
          return Text('Error loading services: ${snapshot.error}');
        }

        final services = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Services:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: services.map((service) {
                final serviceId = service['id'].toString();
                return FilterChip(
                  label: Text(service['name']?.toString() ?? 'Unknown'),
                  selected: _selectedServices.contains(serviceId),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedServices.add(serviceId);
                      } else {
                        _selectedServices.remove(serviceId);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}
