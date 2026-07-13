import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Potch Wash',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const BookingScreen(),
    );
  }
}

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _suburbController = TextEditingController();
  String _carSize = 'Medium';
  final _noteController = TextEditingController();
  String _statusMessage = '';
  bool _isLoading = false;

  // ✅ YOUR IP ADDRESS IS 192.168.0.33
  final String apiUrl = 'http://192.168.0.33:8000/bookings/';

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Booking...';
    });

    try {
      DateTime now = DateTime.now().add(const Duration(minutes: 45));

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'suburb': _suburbController.text.trim(),
          'car_size': _carSize,
          'time_slot': now.toIso8601String(),
          'note': _noteController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          _statusMessage = '✅ Booking Successful! We will call you.';
          _isLoading = false;
        });
        _suburbController.clear();
        _noteController.clear();
      } else {
        setState(() {
          _statusMessage = '❌ Server Error: ${response.body}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Connection Error: Make sure backend is running!';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🚗 Potch Wash'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              const Text(
                'Book your car wash',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _suburbController,
                decoration: const InputDecoration(
                  labelText: '🏠 Your Suburb',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your suburb';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _carSize,
                decoration: const InputDecoration(
                  labelText: '🚘 Car Size',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Small', child: Text('Small (e.g., VW Polo)')),
                  DropdownMenuItem(value: 'Medium', child: Text('Medium (e.g., Sedan)')),
                  DropdownMenuItem(value: 'Large', child: Text('Large (e.g., SUV/Bakkie)')),
                ],
                onChanged: (value) {
                  setState(() {
                    _carSize = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: '📝 Special instructions (gate code, etc.)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitBooking,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 18),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Book Now'),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _statusMessage.contains('✅')
                      ? Colors.green.shade50
                      : _statusMessage.contains('❌')
                          ? Colors.red.shade50
                          : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _statusMessage.contains('✅')
                        ? Colors.green.shade800
                        : _statusMessage.contains('❌')
                            ? Colors.red.shade800
                            : Colors.black,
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
