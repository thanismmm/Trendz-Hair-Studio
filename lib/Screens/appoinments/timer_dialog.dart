// timer_dialog.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:trendz_merchant/Services/api_services.dart';
import 'package:trendz_merchant/pages/App/Booking/booking_bill_page.dart';

class TimerDialog extends StatefulWidget {
  final Map<String, dynamic> booking;
  final Function onFinish;
  final ApiService apiService;
  final Function refreshCallback;

  const TimerDialog({
    super.key,
    required this.booking,
    required this.onFinish,
    required this.apiService,
    required this.refreshCallback,
  });

  @override
  _TimerDialogState createState() => _TimerDialogState();
}

class _TimerDialogState extends State<TimerDialog>
    with SingleTickerProviderStateMixin {
  late Stopwatch _stopwatch;
  late Timer _timer;
  String _timeElapsed = '00:00:00';
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  bool _isRunning = false;
  bool _isProcessing = false;
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch();
    _timer = Timer.periodic(const Duration(milliseconds: 100), _updateTimer);

    // Initialize animations
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _opacityAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.repeat(reverse: true);

    // Start processing the booking when dialog opens
    _processBooking();
  }

  @override
  void dispose() {
    _timer.cancel();
    _stopwatch.stop();
    _controller.dispose();
    super.dispose();
  }

  void _updateTimer(Timer timer) {
    if (_stopwatch.isRunning) {
      setState(() {
        _timeElapsed = _formatTime(_stopwatch.elapsedMilliseconds);
      });
    }
  }

  String _formatTime(int milliseconds) {
    int seconds = (milliseconds / 1000).truncate();
    int minutes = (seconds / 60).truncate();
    int hours = (minutes / 60).truncate();

    String hoursStr = (hours % 60).toString().padLeft(2, '0');
    String minutesStr = (minutes % 60).toString().padLeft(2, '0');
    String secondsStr = (seconds % 60).toString().padLeft(2, '0');

    return '$hoursStr:$minutesStr:$secondsStr';
  }

  Future<void> _processBooking() async {
    try {
      setState(() {
        _isProcessing = true;
      });

      final bookingId = widget.booking['id'];
      await widget.apiService.processBooking(bookingId);

      setState(() {
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text('Failed to process booking: $e'),
      //     backgroundColor: Colors.red,
      //   ),
      // );
    }
  }

  void _startTimer() {
    setState(() {
      _stopwatch.start();
      _isRunning = true;
    });
  }

  void _stopTimer() {
    setState(() {
      _stopwatch.stop();
      _isRunning = false;
    });
  }

  void _resetTimer() {
    setState(() {
      _stopwatch.reset();
      _timeElapsed = '00:00:00';
      _isRunning = false;
    });
  }

  // In your TimerDialog's _finishBooking method
Future<void> _finishBooking() async {
  try {
    setState(() {
      _isCompleted = true;
    });
    
    final bookingId = widget.booking['id'];
    final response = await widget.apiService.completeBooking(bookingId);
    
    _stopwatch.stop();
    Navigator.of(context).pop(); // Close the timer dialog
    
    // Show the bill with the completed booking data
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return BookingBillPage(booking: response['data']);
      },
    );
    
    // Call the refresh callback
    widget.refreshCallback();
    
    widget.onFinish();
  } catch (e) {
    setState(() {
      _isCompleted = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to complete booking: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  String _formatServiceNames(List<dynamic> services) {
    return services.map<String>((service) => service['name']).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade50,
              Colors.deepPurple.shade100,
            ],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with booking info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurple.withOpacity(0.1),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Booking #${widget.booking['unique_reference']}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatServiceNames(widget.booking['services']),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.deepPurple,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (_isProcessing)
                    const Text(
                      'Processing booking...',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else if (_isCompleted)
                    const Text(
                      'Completing booking...',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Timer display with modern design
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.scale(
                  scale: _isRunning ? _scaleAnimation.value : 1.0,
                  child: Opacity(
                    opacity: _isRunning ? _opacityAnimation.value : 1.0,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: _isRunning
                              ? [Colors.deepPurple, Colors.purpleAccent]
                              : [Colors.grey.shade300, Colors.grey.shade400],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.3),
                            blurRadius: 15,
                            spreadRadius: 2,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Progress circle background
                          Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),

                          // Timer text
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Elapsed Time',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.deepPurple,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _timeElapsed,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),

                          // Circular progress indicator
                          SizedBox(
                            width: 200,
                            height: 200,
                            child: CircularProgressIndicator(
                              value: _stopwatch.elapsedMilliseconds /
                                  3600000, // 1 hour max
                              strokeWidth: 4,
                              backgroundColor:
                                  Colors.deepPurple.withOpacity(0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _isRunning ? Colors.deepPurple : Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Control buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Start button
                _buildControlButton(
                  icon: Icons.play_arrow,
                  label: 'Start',
                  color: Colors.green,
                  onPressed:
                      _stopwatch.isRunning || _isProcessing || _isCompleted
                          ? null
                          : _startTimer,
                ),

                // Stop button
                _buildControlButton(
                  icon: Icons.pause,
                  label: 'Pause',
                  color: Colors.orange,
                  onPressed:
                      _stopwatch.isRunning && !_isCompleted ? _stopTimer : null,
                ),

                // Reset button
                _buildControlButton(
                  icon: Icons.refresh,
                  label: 'Reset',
                  color: Colors.blue,
                  onPressed: _stopwatch.elapsedMilliseconds > 0 && !_isCompleted
                      ? _resetTimer
                      : null,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Finish button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCompleted ? null : _finishBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _isCompleted ? Colors.grey : Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: _isCompleted
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                          SizedBox(width: 8),
                          Text('Completing...'),
                        ],
                      )
                    : const Text(
                        'Finish Booking',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 8),

            // Close button
            TextButton(
              onPressed: _isCompleted
                  ? null
                  : () {
                      _stopwatch.stop();
                      Navigator.of(context).pop();
                    },
              child: Text(
                'Close',
                style: TextStyle(
                  color: _isCompleted ? Colors.grey : Colors.deepPurple,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: onPressed != null ? color : Colors.grey.shade300,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: onPressed != null
                    ? color.withOpacity(0.4)
                    : Colors.transparent,
                blurRadius: 6,
                spreadRadius: 1,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(icon, color: Colors.white),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: onPressed != null ? color : Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
