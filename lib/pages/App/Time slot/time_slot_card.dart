import 'package:flutter/material.dart';

class TimeSlotCard extends StatelessWidget {
  final Map<String, dynamic> slot;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Function(bool) onToggleStatus;

  const TimeSlotCard({
    super.key,
    required this.slot,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = slot['is_active'] is bool
        ? slot['is_active'] as bool
        : (slot['is_active'] is int ? slot['is_active'] == 1 : false);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.access_time,
            color: Theme.of(context).primaryColor,
          ),
        ),
        title: Text(slot['slot_name'] ?? 'No name'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${slot['start_time']} - ${slot['end_time']}'),
            Text('Max bookings: ${slot['max_bookings']}'),
            const SizedBox(height: 4),
            Row(
              children: [
                Chip(
                  label: Text(
                    isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      color: isActive ? Colors.green : Colors.red,
                    ),
                  ),
                  backgroundColor: isActive
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: isActive ? Colors.green : Colors.red,
                      width: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: isActive,
                  onChanged: onToggleStatus,
                  activeColor: Colors.green,
                  inactiveThumbColor: Colors.red,
                )
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
