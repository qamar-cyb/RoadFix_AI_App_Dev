import 'package:flutter/material.dart';

class CreateReportScreen extends StatelessWidget {
  const CreateReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: AppBar(
        title: const Text(
          'Report a Hazard',
          style: TextStyle(
            color: Color(0xFF253D2C),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF7FAF7),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Make your roads safer.',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF253D2C),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Report potholes, cracks and road obstructions '
              'to help your community.',
              style: TextStyle(
                color: Color(0xFF718078),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE3EAE5)),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    color: Color(0xFF2E6F40),
                    size: 48,
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Add Hazard Photo',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Color(0xFF253D2C),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Camera and gallery reporting will be added here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF718078), fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _feature(Icons.location_on_outlined, 'GPS Location'),
            _feature(Icons.auto_awesome_outlined, 'AI Hazard Detection'),
            _feature(Icons.description_outlined, 'Report Description'),
          ],
        ),
      ),
    );
  }

  static Widget _feature(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2E6F40)),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF253D2C),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
