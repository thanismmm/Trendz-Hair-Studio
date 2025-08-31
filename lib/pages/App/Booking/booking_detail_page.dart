import 'package:flutter/material.dart';
import 'package:trendz_merchant/services/api_services.dart';

class BookingDetailPage extends StatefulWidget {
  const BookingDetailPage({super.key});

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _allBookings = [];
  List<Map<String, dynamic>> _filteredBookings = [];
  List<Map<String, dynamic>> _currentPageBookings = [];
  int _currentPage = 1;
  int _totalPages = 1;
  int _perPage = 5; // 5 bookings per page
  bool _isLoading = false;
  List<int> _visiblePages = [];
  String _selectedFilter = 'all'; // 'all', 'upcoming', 'completed', 'canceled', 'pending'

  // Available status filters
  final List<String> _statusFilters = [
    'all',
    'upcoming',
    'completed',
    'canceled',
    'pending'
  ];

  @override
  void initState() {
    super.initState();
    _loadAllBookings();
  }

  Future<void> _loadAllBookings() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _apiService.fetchAllBookings(page: 1);

      if (response['success'] == true) {
        final data = response['data'];
        final List<dynamic> bookingsData = data['data'];

        setState(() {
          _allBookings = bookingsData.cast<Map<String, dynamic>>();
          _applyFilter();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load bookings: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _applyFilter() {
    if (_selectedFilter == 'all') {
      _filteredBookings = List.from(_allBookings);
    } else {
      _filteredBookings = _allBookings.where((booking) {
        return booking['status'].toString().toLowerCase() == _selectedFilter;
      }).toList();
    }
    _updatePagination();
  }

  void _updatePagination() {
    // Calculate total pages
    _totalPages = (_filteredBookings.length / _perPage).ceil();
    if (_totalPages == 0) _totalPages = 1;

    // Ensure current page is within valid range
    if (_currentPage > _totalPages) {
      _currentPage = _totalPages;
    } else if (_currentPage < 1) {
      _currentPage = 1;
    }

    // Get current page bookings
    final startIndex = (_currentPage - 1) * _perPage;
    final endIndex = startIndex + _perPage;
    _currentPageBookings = _filteredBookings.sublist(
      startIndex,
      endIndex > _filteredBookings.length ? _filteredBookings.length : endIndex,
    );

    _updateVisiblePages();
  }

  void _updateVisiblePages() {
    const int maxVisiblePages = 7;
    List<int> pages = [];

    if (_totalPages <= maxVisiblePages) {
      // Show all pages if total pages is less than max visible
      pages = List.generate(_totalPages, (index) => index + 1);
    } else {
      // Always include first page
      pages.add(1);

      // Calculate start and end of visible page range
      int start = _currentPage - 2;
      int end = _currentPage + 2;

      // Adjust if near boundaries
      if (start < 2) {
        start = 2;
        end = start + 4;
      } else if (end > _totalPages - 1) {
        end = _totalPages - 1;
        start = end - 4;
      }

      // Add ellipsis after first page if needed
      if (start > 2) {
        pages.add(-1); // -1 represents ellipsis
      }

      // Add middle pages
      for (int i = start; i <= end; i++) {
        pages.add(i);
      }

      // Add ellipsis before last page if needed
      if (end < _totalPages - 1) {
        pages.add(-1); // -1 represents ellipsis
      }

      // Always include last page
      pages.add(_totalPages);
    }

    setState(() {
      _visiblePages = pages;
    });
  }

  void _goToPage(int page) {
    if (page < 1 || page > _totalPages || page == _currentPage) return;

    setState(() {
      _currentPage = page;
      _updatePagination();
    });
  }

  void _goToPreviousPage() {
    if (_currentPage > 1) {
      _goToPage(_currentPage - 1);
    }
  }

  void _goToNextPage() {
    if (_currentPage < _totalPages) {
      _goToPage(_currentPage + 1);
    }
  }

  void _changeFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
      _currentPage = 1; // Reset to first page when filter changes
      _applyFilter();
    });
  }

  String _formatServiceNames(List<dynamic> services) {
    return services.map<String>((service) => service['name']).join(', ');
  }

  String _formatSlotTimes(List<dynamic> slots) {
    if (slots.isEmpty) return 'No slot';

    final slot = slots.first;
    final startTime = slot['start_time'].substring(0, 5);
    final endTime = slot['end_time'].substring(0, 5);
    return '$startTime - $endTime';
  }

  String _getBarberName(dynamic barber) {
    return barber != null ? barber['name'] : 'Not assigned';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'upcoming':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'canceled':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Bookings'),
      ),
      body: Column(
        children: [
          // Filter chips
          _buildFilterChips(),
          
          // Page info
          _buildPageInfo(),
    
          // Loading Indicator
          if (_isLoading) const LinearProgressIndicator(),
    
          // Bookings List
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await _loadAllBookings();
              },
              child: _filteredBookings.isEmpty && !_isLoading
                  ? const Center(child: Text('No bookings found'))
                  : ListView.builder(
                      itemCount: _currentPageBookings.length,
                      itemBuilder: (context, index) {
                        final booking = _currentPageBookings[index];
                        return _buildBookingCard(booking);
                      },
                    ),
            ),
          ),
    
          // Pagination Controls
          if (_filteredBookings.isNotEmpty) _buildPaginationControls(),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      color: Colors.grey[100],
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _statusFilters.map((filter) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: FilterChip(
                label: Text(
                  filter[0].toUpperCase() + filter.substring(1),
                  style: TextStyle(
                    color: _selectedFilter == filter ? Colors.white : Colors.black,
                  ),
                ),
                selected: _selectedFilter == filter,
                onSelected: (selected) {
                  if (selected) {
                    _changeFilter(filter);
                  }
                },
                selectedColor: Colors.blue,
                checkmarkColor: Colors.white,
                backgroundColor: Colors.grey[300],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPageInfo() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      color: Colors.grey[100],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total: ${_filteredBookings.length} bookings (${_selectedFilter == 'all' ? 'All' : _selectedFilter[0].toUpperCase() + _selectedFilter.substring(1)})',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            'Showing ${((_currentPage - 1) * _perPage) + 1} - '
            '${_currentPage * _perPage > _filteredBookings.length ? _filteredBookings.length : _currentPage * _perPage} of ${_filteredBookings.length}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationControls() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      color: Colors.grey[100],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Previous button
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _currentPage > 1 ? _goToPreviousPage : null,
            color: _currentPage > 1 ? Colors.blue : Colors.grey,
          ),

          // Page numbers
          Row(
            children: _visiblePages.map((page) {
              if (page == -1) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.0),
                  child: Text('...'),
                );
              }

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2.0),
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor:
                        page == _currentPage ? Colors.blue : Colors.transparent,
                    minimumSize: const Size(36, 36),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                  ),
                  onPressed: () => _goToPage(page),
                  child: Text(
                    page.toString(),
                    style: TextStyle(
                      color: page == _currentPage ? Colors.white : Colors.blue,
                      fontWeight: page == _currentPage
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          // Next button
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _currentPage < _totalPages ? _goToNextPage : null,
            color: _currentPage < _totalPages ? Colors.blue : Colors.grey,
          ),

          // Page info
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Text(
              'Page $_currentPage of $_totalPages',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor,
          child: Text(
            booking['unique_reference'].toString().substring(8, 10),
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
        ),
        title: Text(
          booking['customer']['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Services: ${_formatServiceNames(booking['services'])}'),
            Text('Date: ${booking['booking_date']}'),
            Text('Time: ${_formatSlotTimes(booking['slots'])}'),
            Text('Barber: ${_getBarberName(booking['barber'])}'),
            Text('Amount: LKR${booking['total_amount']}'),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getStatusColor(booking['status']),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            booking['status'].toString().toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
        ),
        onTap: () {
          _showBookingDetails(context, booking);
        },
      ),
    );
  }

  void _showBookingDetails(BuildContext context, Map<String, dynamic> booking) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Booking #${booking['unique_reference']}'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Customer', booking['customer']['name']),
                _buildDetailRow('Email', booking['customer']['email']),
                _buildDetailRow('Phone', booking['customer']['phone_number']),
                _buildDetailRow(
                    'Booking Reference', booking['unique_reference']),
                _buildDetailRow('Date', booking['booking_date']),
                _buildDetailRow('Time', _formatSlotTimes(booking['slots'])),
                _buildDetailRow(
                    'Services', _formatServiceNames(booking['services'])),
                _buildDetailRow('Barber', _getBarberName(booking['barber'])),
                _buildDetailRow('Total Amount', '\$${booking['total_amount']}'),
                _buildDetailRow(
                    'Status', booking['status'].toString().toUpperCase()),
                if (booking['cancellation_reason'] != null)
                  _buildDetailRow(
                      'Cancellation Reason', booking['cancellation_reason']),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}