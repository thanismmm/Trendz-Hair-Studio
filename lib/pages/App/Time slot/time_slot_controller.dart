import 'package:trendz_merchant/Services/api_services.dart';

class TimeSlotController {
  final ApiService _apiService;

  TimeSlotController(this._apiService);

  Future<List<Map<String, dynamic>>> fetchTimeSlots() async {
    try {
      final response = await _apiService.fetchTimeSlots();
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> createTimeSlot(Map<String, dynamic> data) async {
    try {
      await _apiService.createTimeSlot(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateTimeSlot(String slotId, Map<String, dynamic> data) async {
    try {
      await _apiService.updateTimeSlot(slotId, data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTimeSlot(String slotId) async {
    try {
      await _apiService.deleteTimeSlot(slotId);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> toggleSlotStatus(String slotId, bool isActive) async {
  try {
    await _apiService.toggleSlotStatus(slotId);
  } catch (e) {
    rethrow;
  }
}
}