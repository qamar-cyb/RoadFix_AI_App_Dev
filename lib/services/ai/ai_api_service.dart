import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';

class AiAnalysisResult {
  final String imageUrl;
  final bool modelReady;
  final bool detected;
  final String hazardType;
  final String severity;
  final String? detectedClass;
  final double confidence;
  final String suggestedDescription;

  const AiAnalysisResult({
    required this.imageUrl,
    required this.modelReady,
    required this.detected,
    required this.hazardType,
    required this.severity,
    required this.detectedClass,
    required this.confidence,
    required this.suggestedDescription,
  });
}

class AiApiService {
  Future<AiAnalysisResult> analyzeAndUploadImage(File imageFile) async {
    final uri = Uri.parse(
      '${AppConstants.backendBaseUrl}/api/v1/analyze-and-upload',
    );
    final request = http.MultipartRequest('POST', uri);

    final ext = imageFile.path.split('.').last.toLowerCase();
    final mimeSubtype = (ext == 'png') ? 'png' : 'jpeg';

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        contentType: http.MediaType('image', mimeSubtype),
      ),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 25),
    );
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw Exception(
        'Backend error (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final ai = (data['ai'] as Map<String, dynamic>?) ?? {};

    return AiAnalysisResult(
      imageUrl: data['image_url']?.toString() ?? '',
      modelReady: ai['model_ready'] == true,
      detected: ai['detected'] == true,
      hazardType: ai['hazard_type']?.toString() ?? 'Pothole',
      severity: ai['severity']?.toString() ?? 'Medium',
      detectedClass: ai['detected_class']?.toString(),
      confidence: (ai['confidence'] as num?)?.toDouble() ?? 0.0,
      suggestedDescription: ai['suggested_description']?.toString() ?? '',
    );
  }
}
