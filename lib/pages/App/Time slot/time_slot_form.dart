import 'package:flutter/material.dart';

class TimeSlotForm extends StatefulWidget {
  final Map<String, dynamic>? existingSlot;
  final Function(Map<String, dynamic>) onSubmit;
  final String title;

  const TimeSlotForm({
    super.key,
    this.existingSlot,
    required this.onSubmit,
    required this.title,
  });

  @override
  State<TimeSlotForm> createState() => _TimeSlotFormState();
}

class _TimeSlotFormState extends State<TimeSlotForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late TextEditingController _maxBookingsController;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    _nameController =
        TextEditingController(text: widget.existingSlot?['slot_name'] ?? '');
    
    _startTime = widget.existingSlot != null
        ? _parseTime(widget.existingSlot!['start_time'])
        : TimeOfDay.now();
        
    if (widget.existingSlot != null) {
      _endTime = _parseTime(widget.existingSlot!['end_time']);
    } else {
      final now = TimeOfDay.now();
      final nextHour = (now.hour + 1) % 24;
      _endTime = now.replacing(hour: nextHour);
    }
    
    _maxBookingsController = TextEditingController(
      text: widget.existingSlot?['max_bookings']?.toString() ?? '1',
    );
  }

  TimeOfDay _parseTime(String timeString) {
    final parts = timeString.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                _buildNameField(),
                const SizedBox(height: 16),
                _buildTimePickers(),
                const SizedBox(height: 16),
                _buildMaxBookingsField(),
                const SizedBox(height: 24),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          widget.title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: InputDecoration(
        labelText: 'Slot Name',
        prefixIcon: const Icon(Icons.label),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context).cardColor,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a slot name';
        }
        return null;
      },
    );
  }

  Widget _buildTimePickers() {
    return Row(
      children: [
        Expanded(
          child: _buildTimePicker('Start Time', _startTime, (time) {
            if (time != null) setState(() => _startTime = time);
          }),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildTimePicker('End Time', _endTime, (time) {
            if (time != null) setState(() => _endTime = time);
          }),
        ),
      ],
    );
  }

  Widget _buildTimePicker(String title, TimeOfDay time, ValueChanged<TimeOfDay?> onChanged) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).dividerColor, width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final selectedTime = await showTimePicker(
            context: context,
            initialTime: time,
          );
          onChanged(selectedTime);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 20,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    time.format(context),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMaxBookingsField() {
    return TextFormField(
      controller: _maxBookingsController,
      decoration: InputDecoration(
        labelText: 'Max Bookings',
        prefixIcon: const Icon(Icons.people),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Theme.of(context).cardColor,
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter max bookings';
        }
        if (int.tryParse(value) == null) {
          return 'Enter a valid number';
        }
        return null;
      },
    );
  }

  // Widget _buildActiveSwitch() {
  //   return Card(
  //     elevation: 0,
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.circular(12),
  //       side: BorderSide(color: Theme.of(context).dividerColor, width: 1),
  //     ),
  //     child: Padding(
  //       padding: const EdgeInsets.all(12),
  //       child: Row(
  //         children: [
  //           Container(
  //             padding: const EdgeInsets.all(8),
  //             decoration: BoxDecoration(
  //               color: Theme.of(context).primaryColor.withOpacity(0.1),
  //               borderRadius: BorderRadius.circular(8),
  //             ),
  //             child: Icon(
  //               Icons.toggle_on,
  //               size: 20,
  //               color: Theme.of(context).primaryColor,
  //             ),
  //           ),
  //           const SizedBox(width: 12),
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   'Active Slot',
  //                   style: Theme.of(context).textTheme.bodyLarge,
  //                 ),
  //                 Text(
  //                   'Slot is available for booking',
  //                   style: Theme.of(context).textTheme.bodySmall?.copyWith(
  //                         color: Theme.of(context).hintColor,
  //                       ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           Switch(
  //             value: _isActive,
  //             onChanged: (value) => setState(() => _isActive = value),
  //             activeColor: Theme.of(context).primaryColor,
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: _submitForm,
        child: Text(
          widget.title.startsWith('Add') ? 'Save Time Slot' : 'Update Time Slot',
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final timeSlotData = {
        'slot_name': _nameController.text,
        'start_time':
            '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
        'end_time':
            '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}',
        'max_bookings': int.parse(_maxBookingsController.text),
      };
      widget.onSubmit(timeSlotData);
    }
  }
}