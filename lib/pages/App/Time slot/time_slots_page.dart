import 'package:flutter/material.dart';
import 'package:trendz_merchant/Services/api_services.dart';
import 'package:trendz_merchant/pages/App/Time%20slot/time_slot_card.dart';
import 'package:trendz_merchant/pages/App/Time%20slot/time_slot_form.dart';

class TimeSlotsPage extends StatefulWidget {
  const TimeSlotsPage({super.key});

  @override
  State<TimeSlotsPage> createState() => _TimeSlotsPageState();
}

class _TimeSlotsPageState extends State<TimeSlotsPage> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _timeSlots = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTimeSlots();
  }

  Future<void> _loadTimeSlots() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.fetchTimeSlots();
      setState(() => _timeSlots = List<Map<String, dynamic>>.from(response));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add Time Slots First')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteTimeSlot(String slotId) async {
    bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this time slot?'),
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
      await _apiService.deleteTimeSlot(slotId);
      await _loadTimeSlots();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Time slot deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete time slot: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showAddTimeSlotDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return TimeSlotForm(
          title: 'Add Time Slot',
          onSubmit: (timeSlotData) async {
            try {
              setState(() => _isLoading = true);
              await _apiService.createTimeSlot(timeSlotData);
              await _loadTimeSlots();
              if (mounted) Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Time slot created successfully')),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to create time slot: $e')),
              );
            } finally {
              if (mounted) setState(() => _isLoading = false);
            }
          },
        );
      },
    );
  }

  void _showEditTimeSlotDialog(Map<String, dynamic> slot) {
    showDialog(
      context: context,
      builder: (context) {
        return TimeSlotForm(
          title: 'Edit Time Slot',
          existingSlot: slot,
          onSubmit: (timeSlotData) async {
            try {
              setState(() => _isLoading = true);
              await _apiService.updateTimeSlot(
                  slot['id'].toString(), timeSlotData);
              await _loadTimeSlots();
              if (mounted) Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Time slot updated successfully')),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to update time slot: $e')),
              );
            } finally {
              if (mounted) setState(() => _isLoading = false);
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Time Slots'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTimeSlots,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddTimeSlotDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _timeSlots.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.access_time, size: 60),
                      const SizedBox(height: 16),
                      const Text('No time slots found'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _showAddTimeSlotDialog,
                        child: const Text("Add Time Slot"),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _timeSlots.length,
                  itemBuilder: (context, index) {
                    final slot = _timeSlots[index];
                    return TimeSlotCard(
                        slot: slot,
                        onEdit: () => _showEditTimeSlotDialog(slot),
                        onDelete: () => _deleteTimeSlot(slot['id'].toString()),
                        onToggleStatus: (bool currentStatus) async {
                          // Optimistically update the UI
                          setState(() {
                            _timeSlots[index]['is_active'] = !currentStatus;
                          });
                          try {
                            setState(() => _isLoading = true);
                            await _apiService.toggleSlotStatus(slot['id'].toString());
                            await _loadTimeSlots(); // Refresh the list from backend
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('Slot status ${!currentStatus ? 'activated' : 'deactivated'}')),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('Failed to update slot status: $e')),
                            );
                            // Optionally revert the UI if the API call fails
                            setState(() {
                              _timeSlots[index]['is_active'] = currentStatus;
                            });
                          } finally {
                            setState(() => _isLoading = false);
                          }
                        });
                  },
                ),
    );
  }
}
