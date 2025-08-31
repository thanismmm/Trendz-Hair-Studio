import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:trendz_merchant/Services/api_services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' as io;

class AddtoBarbar extends StatefulWidget {
  final Map<String, dynamic>? existingCustomer;
  final VoidCallback onSuccess;

  const AddtoBarbar({
    super.key,
    this.existingCustomer,
    required this.onSuccess,
  });

  @override
  State<AddtoBarbar> createState() => _AddtoBarbarState();
}

class _AddtoBarbarState extends State<AddtoBarbar> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  bool _isLoading = false;
  XFile? _image;
  final ImagePicker _picker = ImagePicker();

  // Controllers
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  int _isActive = 1;
  int _isAvailable = 1;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existingCustomer?['name'] ?? '');
    _codeController = TextEditingController(
      text:
          widget.existingCustomer?['code']?.toString().replaceAll('TRB ', '') ??
              '',
    );
    _descriptionController = TextEditingController(
        text: widget.existingCustomer?['description'] ?? '');
    _phoneController =
        TextEditingController(text: widget.existingCustomer?['phone'] ?? '');
    _emailController =
        TextEditingController(text: widget.existingCustomer?['email'] ?? '');

    _isActive = widget.existingCustomer?['is_active'] ?? 1;
    _isAvailable = widget.existingCustomer?['is_available'] ?? 1;

    if (widget.existingCustomer?['image_url'] != null) {
      _image = XFile(widget.existingCustomer!['image_url']);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = pickedFile;
      });
    }
  }

  Future<void> _openCamera() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _image = pickedFile;
      });
    }
  }

  Future<MultipartFile?> _getImageFile() async {
    if (_image == null) return null;

    if (kIsWeb) {
      final bytes = await _image!.readAsBytes();
      return MultipartFile.fromBytes(
        bytes,
        filename: _image!.name,
      );
    } else {
      return MultipartFile.fromFile(
        _image!.path,
        filename: _image!.name.split('/').last,
      );
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final imageFile = await _getImageFile();
      
      // Create FormData instead of regular JSON
      final formData = FormData.fromMap({
        'saloon_id': '1',
        'name': _nameController.text.trim(),
        'code': 'TRB ' + _codeController.text.trim(),
        'description': _descriptionController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'is_active': _isActive.toString(),
        'is_available': _isAvailable.toString(),
        if (imageFile != null) 'image': imageFile,
      });

      debugPrint('FormData fields: ${formData.fields.map((e) => e.key).join(', ')}');
      if (imageFile != null) {
        debugPrint('Image file attached: ${imageFile.filename}');
      }

      if (widget.existingCustomer != null) {
        final barberId = widget.existingCustomer!['id'].toString();
        await _apiService.updateBarber(barberId, formData);
      } else {
        await _apiService.addBarber(formData);
      }

      widget.onSuccess();
      if (mounted) Navigator.pop(context);
    } on DioException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.response?.data['message'] ?? e.message}'),
          ),
        );
        debugPrint('Full error details: ${e.response?.data}');
        debugPrint('Error status code: ${e.response?.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An error occurred: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  ImageProvider getProfileImage() {
    if (_image != null) {
      return kIsWeb 
          ? NetworkImage(_image!.path)
          : FileImage(io.File(_image!.path)) as ImageProvider;
    }
    
    if (widget.existingCustomer?['image'] != null) {
      return NetworkImage('http://35.169.19.237/${widget.existingCustomer!['image']}');
    }
    
    return const AssetImage('lib/assets/images/profile.png');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.existingCustomer != null ? 'Edit Barber' : 'Add New Barber'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: getProfileImage(),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.camera_alt, color: Colors.white),
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              builder: (context) => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    leading: const Icon(Icons.photo_library),
                                    title: const Text('Choose from Gallery'),
                                    onTap: () {
                                      Navigator.pop(context);
                                      _pickFromGallery();
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.camera_alt),
                                    title: const Text('Take a Photo'),
                                    onTap: () {
                                      Navigator.pop(context);
                                      _openCamera();
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Barber Name*',
                  prefixIcon: Icon(Iconsax.user),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'Barber Code*',
                  prefixIcon: Icon(Iconsax.tag),
                  prefixText: 'TRB ',
                ),
                validator: (value) =>
                    (value == null || value.isEmpty || value == 'TRB ')
                        ? 'Required'
                        : null,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Iconsax.call),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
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
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Iconsax.note_text),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              SwitchListTile(
                title: const Text('Active'),
                value: _isActive == 1,
                onChanged: (value) => setState(() => _isActive = value ? 1 : 0),
              ),
              SwitchListTile(
                title: const Text('Available'),
                value: _isAvailable == 1,
                onChanged: (value) =>
                    setState(() => _isAvailable = value ? 1 : 0),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(
                          widget.existingCustomer != null
                              ? 'Update Barber'
                              : 'Add Barber',
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}