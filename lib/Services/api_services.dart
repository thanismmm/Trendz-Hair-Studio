import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:trendz_merchant/Models/branches_modal.dart';
import 'package:trendz_merchant/Models/service_modal.dart';
import 'dart:convert' as env;

const securestorage = FlutterSecureStorage();

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: "http://35.169.19.237",
    headers: {
      "Content-Type": "application/json",
    },
  ));

  // Login with email and password
  // Future<Map<String, dynamic>> loginWithEmailPassword(
  //     String email, String password) async {
  //   try {
  //     final response = await _dio.post('/api/merchant/login', data: {
  //       "email": email,
  //       "password": password,
  //     });
  //     return response.data;
  //   } catch (e) {
  //     if (e is DioException) {
  //       throw e.response?.data["message"] ?? "Login failed";
  //     }
  //     throw "An unexpected error occurred";
  //   }
  // }

  Future<Map<String, dynamic>> loginWithEmailPassword(
      String email, String password) async {
    try {
      final response = await _dio.post('/api/merchant/login', data: {
        "email": email,
        "password": password,
      });

      // Store booking fees from the response
      if (response.data['data']?['shop']?['booking_fees'] != null) {
        await securestorage.write(
            key: "booking_fee",
            value: response.data['data']['shop']['booking_fees']);
      }

      return response.data;
    } catch (e) {
      if (e is DioException) {
        throw e.response?.data["message"] ?? "Login failed";
      }
      throw "An unexpected error occurred";
    }
  }

  // Services Management
  Future<Services> fetchServices() async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/services',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return Services.fromJson(response.data is String
            ? env.jsonDecode(response.data)
            : response.data);
      } else {
        throw Exception(
            'Internal Server Error. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchMerchantServices() async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/services',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = response.data['data'] ?? [];
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception(
            'Failed to fetch services. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> updateServiceStatus(int serviceId, int value) async {
    try {
      final token = await securestorage.read(key: "token");
      await _dio.put('/api/merchant/services/$serviceId',
          data: {'isEnabled': value},
          options: Options(
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          ));
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<String> createService(Map<String, dynamic> serviceData) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.post(
        '/api/merchant/services',
        data: serviceData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 201) {
        return response.data['message'];
      } else {
        throw Exception(
            'Failed to create service. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<Map<String, dynamic>> updateService(
      int serviceId, Map<String, dynamic> serviceData) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.put(
        '/api/merchant/services/$serviceId',
        data: serviceData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception(
            'Failed to update service. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<String> deleteService({required int serviceid}) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.delete(
        '/api/merchant/services/$serviceid',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data['message'];
      } else {
        throw Exception(
            'Failed to delete service. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Branches Management
  Future<List<Branches>> fetchBranches() async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/branches',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        List data = response.data['data'];
        return data.map((json) => Branches.fromJson(json)).toList();
      }
      throw Exception('Failed to fetch branches');
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // fetch summery details
Future<Map<String, dynamic>> fetchSummery() async {
  try {
    final token = await securestorage.read(key: "token");
    final response = await _dio.get(
      '/api/merchant/dashboard/summary',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );
    
    // Return the data part of the response
    return response.data['data'] ?? {};
  } on DioException catch (e) {
    debugPrint('Fetch Summary Error: ${e.response?.data}');
    rethrow;
  }
}

  // Walking Customers Management
  Future fetchWalkingCustomers() async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/walking-customer',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      } else {
        throw Exception(
            'Failed to fetch customers. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

//   Future<Map<String, dynamic>> createWalkingCustomer(Map<String, dynamic> data) async {
//   try {
//     final token = await securestorage.read(key: "token");
//     final response = await _dio.post(
//       '/api/merchant/walking-customer', // Note the plural 'customers'
//       data: data,
//       options: Options(
//         headers: {
//           'Authorization': 'Bearer $token',
//           'Content-Type': 'application/json',
//         },
//       ),
//     );
//     return response.data;
//   } on DioException catch (e) {
//     debugPrint('Create Customer Error: ${e.response?.data}');
//     rethrow;
//   }
// }

// Future<dynamic> fetchTimeSlots() async {
//   try {
//     final token = await securestorage.read(key: "token");
//     final response = await _dio.get(
//       '/api/slots',
//       options: Options(
//         headers: {
//           'Authorization': 'Bearer $token',
//         },
//       ),
//     );
//     return response.data;
//   } on DioException catch (e) {
//     debugPrint('Fetch Time Slots Error: ${e.response?.data}');
//     rethrow;
//   }
// }

// Future<void> deleteTimeSlot(String slotId) async {
//   try {
//     final token = await securestorage.read(key: "token");
//     await _dio.delete(
//       '/api/slots/$slotId',
//       options: Options(
//         headers: {
//           'Authorization': 'Bearer $token',
//         },
//       ),
//     );
//   } on DioException catch (e) {
//     debugPrint('Delete Time Slot Error: ${e.response?.data}');
//     rethrow;
//   }
// }

  Future<Map<String, dynamic>> createWalkingCustomer(
      Map<String, dynamic> data) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.post(
        '/api/merchant/walking-customer', // or your correct endpoint
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Create Customer Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateWalkingCustomer(
      String customerId, Map<String, dynamic> data) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.put(
        '/api/merchant/walking-customer/$customerId',
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );
      return response.data;
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> deleteWalkingCustomer(String customerId) async {
    try {
      final token = await securestorage.read(key: "token");
      await _dio.delete(
        '/api/merchant/walking-customer/$customerId',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<Map<String, dynamic>> getWalkingCustomerDetails(
      String customerId) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/walking-customer/$customerId',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ==================== Barber Management ====================

  Future<List<dynamic>> fetchBarber() async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/barber',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data['data'];
    } on DioException catch (e) {
      debugPrint('Fetch Barber Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addBarber(dynamic data) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.post(
        '/api/merchant/barber',
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            // Let Dio automatically set Content-Type for FormData
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Add Barber Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateBarber(
      String barberId, dynamic data) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.put(
        '/api/merchant/barber/$barberId',
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Update Barber Error: ${e.response?.data}');
      rethrow;
    }
  }

//   Future<Map<String, dynamic>> addBarber(FormData data) async {
//   try {
//     final token = await securestorage.read(key: "token");
//     final response = await _dio.post(
//       '/api/merchant/barbers',
//       data: data,
//       options: Options(
//         headers: {
//           'Authorization': 'Bearer $token',
//           'Content-Type': 'multipart/form-data',
//         },
//       ),
//     );
//     return response.data;
//   } on DioException catch (e) {
//     debugPrint('Add Barber Error: ${e.response?.data}');
//     rethrow;
//   }
// }

// Future<Map<String, dynamic>> updateBarber(String barberId, FormData data) async {
//   try {
//     final token = await securestorage.read(key: "token");
//     final response = await _dio.put(
//       '/api/merchant/barbers/$barberId',
//       data: data,
//       options: Options(
//         headers: {
//           'Authorization': 'Bearer $token',
//           'Content-Type': 'multipart/form-data',
//         },
//       ),
//     );
//     return response.data;
//   } on DioException catch (e) {
//     debugPrint('Update Barber Error: ${e.response?.data}');
//     rethrow;
//   }
// }

  Future<void> deleteBarber(String barberId) async {
    try {
      final token = await securestorage.read(key: "token");
      await _dio.delete(
        '/api/merchant/barber/$barberId',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<Map<String, dynamic>> getBarberDetails(String barberId) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/barbers/$barberId',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

//---------Time slot Managment---------------------

  Future<List<dynamic>> fetchTimeSlots() async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/slots',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data['data'];
    } on DioException catch (e) {
      debugPrint('Fetch Time Slots Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createTimeSlot(Map<String, dynamic> data) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.post(
        '/api/merchant/slots',
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Create Time Slot Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateTimeSlot(
      String slotId, Map<String, dynamic> data) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.put(
        '/api/merchant/slots/$slotId',
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Update Time Slot Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<void> deleteTimeSlot(String slotId) async {
    try {
      final token = await securestorage.read(key: "token");
      await _dio.delete(
        '/api/merchant/slots/$slotId',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
    } on DioException catch (e) {
      debugPrint('Delete Time Slot Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<void> toggleSlotStatus(String slotId) async {
    try {
      final token = await securestorage.read(key: "token");
      await _dio.patch(
        '/api/merchant/deactivate-slot/$slotId',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );
    } on DioException catch (e) {
      debugPrint('Toggle Slot Status Error: ${e.response?.data}');
      rethrow;
    }
  }

// Future<void> toggleSlotStatus(String slotId, bool isActive) async {
//   try {
//     final token = await securestorage.read(key: "token");
//     // Always call deactivate endpoint - the backend should toggle the status
//     await _dio.put(
//       '/api/merchant/deactivate-slot/$slotId',
//       data: {'is_active': !isActive}, // Send the opposite of current status
//       options: Options(
//         headers: {
//           'Authorization': 'Bearer $token',
//           'Content-Type': 'application/json',
//         },
//       ),
//     );
//   } on DioException catch (e) {
//     debugPrint('Toggle Slot Status Error: ${e.response?.data}');
//     rethrow;
//   }
// }

  Future<List<dynamic>> fetchRegisteredCustomer() async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/customers',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data['data'];
    } on DioException catch (e) {
      debugPrint('Fetch Time Slots Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<void> deleteRegisteredCustomer(String customerId) async {
    try {
      final token = await securestorage.read(key: "token");
      await _dio.delete(
        '/api/merchant/customers/$customerId',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
    } on DioException catch (e) {
      debugPrint('Delete Time Slot Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<void> updateBookingFee(double fee) async {
    try {
      final token = await securestorage.read(key: "token");

      // For GET requests with query parameters, use 'queryParameters'
      final response = await _dio.get(
        '/api/merchant/shops/booking-fees',
        queryParameters: {
          'booking_fees': fee.toStringAsFixed(2) // Send as query parameter
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json', // Still include this
            'Accept': 'application/json', // Explicitly accept JSON
          },
        ),
      );

      // Debug print to see the full response
      debugPrint('Booking fee update response: ${response.data}');

      if (response.data['success'] == false) {
        throw Exception(
            response.data['message'] ?? 'Failed to update booking fees');
      }
    } on DioException catch (e) {
      debugPrint('Update Booking Fee Error: ${e.response?.data}');
      throw Exception(
          e.response?.data['message'] ?? 'Failed to update booking fees');
    }
  }

  //------------Booking Appointments---------------------
  // Add these methods to your ApiService class in api_services.dart

  Future<Map<String, dynamic>> fetchTodayAppointments() async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/booking/today',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Fetch Today Appointments Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchTomorrowAppointments() async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/booking/tomorrow',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Fetch Tomorrow Appointments Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchFutureAppointments() async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/booking/future',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Fetch Future Appointments Error: ${e.response?.data}');
      rethrow;
    }
  }

  // Update the method in ApiService class
  Future<Map<String, dynamic>> fetchAllBookings({int page = 1}) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/booking/all',
        queryParameters: {'page': page},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Fetch All Bookings Error: ${e.response?.data}');
      rethrow;
    }
  }

  // Alternative approach if you don't have a specific endpoint
  Future<Map<String, dynamic>?> findBookingByReference(String reference) async {
    try {
      int page = 1;
      bool hasMorePages = true;

      while (hasMorePages) {
        final response = await fetchAllBookings(page: page);

        if (response['success'] == true && response['data'] != null) {
          final bookings = response['data']['data'] as List<dynamic>;

          // Search for the booking with matching reference
          for (var booking in bookings) {
            if (booking['unique_reference'] == reference) {
              return booking;
            }
          }

          // Check if there are more pages
          hasMorePages = response['data']['next_page_url'] != null;
          page++;
        } else {
          hasMorePages = false;
        }
      }

      return null;
    } catch (e) {
      throw Exception('Error searching for booking: $e');
    }
  }

  Future<Map<String, dynamic>> fetchUpcomingQueue() async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.get(
        '/api/merchant/booking/queue',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      // Format time strings to remove seconds
      if (response.data['data'] != null) {
        final data = response.data['data'];

        // Format current slot time
        if (data['current_slot'] != null) {
          final slot = data['current_slot'];
          if (slot['start_time'] != null) {
            slot['start_time'] = _formatTime(slot['start_time']);
          }
          if (slot['end_time'] != null) {
            slot['end_time'] = _formatTime(slot['end_time']);
          }
        }

        // Format all slots time
        if (data['all_slots'] != null) {
          final allSlots = data['all_slots'] as List<dynamic>;
          for (var slot in allSlots) {
            if (slot['start_time'] != null) {
              slot['start_time'] = _formatTime(slot['start_time']);
            }
            if (slot['end_time'] != null) {
              slot['end_time'] = _formatTime(slot['end_time']);
            }
          }
        }
      }

      return response.data;
    } on DioException catch (e) {
      debugPrint('Fetch Upcoming Queue Error: ${e.response?.data}');
      rethrow;
    }
  }

// Helper method to format time (remove seconds)
  String _formatTime(String timeString) {
    try {
      if (timeString.contains(':')) {
        final parts = timeString.split(':');
        if (parts.length >= 2) {
          return '${parts[0]}:${parts[1]}'; // Return only hours and minutes
        }
      }
      return timeString;
    } catch (e) {
      return timeString;
    }
  }

  Future<Map<String, dynamic>> processBooking(int bookingId) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.patch(
        '/api/merchant/booking/process/$bookingId',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Process Booking Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> completeBooking(int bookingId) async {
    try {
      final token = await securestorage.read(key: "token");
      final response = await _dio.patch(
        '/api/merchant/booking/complete/$bookingId',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Complete Booking Error: ${e.response?.data}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> cancelBooking(int bookingId,
      {String? reason}) async {
    try {
      final token = await securestorage.read(key: "token");
      final Map<String, dynamic> data = {};

      if (reason != null && reason.isNotEmpty) {
        data['cancellation_reason'] = reason;
      }

      final response = await _dio.patch(
        '/api/merchant/booking/cancel/$bookingId',
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      debugPrint('Cancel Booking Error: ${e.response?.data}');
      rethrow;
    }
  }

}
