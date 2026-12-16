import 'package:flutter/material.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: AppBar(
        title: const Text(
          'Explore Hazards',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF253D2C),
          ),
        ),
        backgroundColor: const Color(0xFFF7FAF7),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nearby road hazards',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF253D2C),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Explore reported road issues around your area.',
              style: TextStyle(color: Color(0xFF718078)),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1EB),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE3EAE5)),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.map_outlined,
                      size: 65,
                      color: Color(0xFF2E6F40),
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Hazard Map',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF253D2C),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Interactive map integration coming next.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF718078)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
