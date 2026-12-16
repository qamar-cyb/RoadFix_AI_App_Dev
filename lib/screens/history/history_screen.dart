import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: AppBar(
        title: const Text(
          'My Reports',
          style: TextStyle(
            color: Color(0xFF253D2C),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF7FAF7),
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1EB),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  size: 45,
                  color: Color(0xFF2E6F40),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Your reports will appear here',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF253D2C),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Track submitted hazards and monitor their '
                'verification and repair status.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF718078), height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
