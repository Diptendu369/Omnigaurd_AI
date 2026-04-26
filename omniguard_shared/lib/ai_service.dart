import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:omniguard_shared/models.dart';

class AiService {
  final String apiKey;
  late final GenerativeModel _model;

  AiService({required this.apiKey}) {
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
    );
  }

  Future<Map<String, dynamic>?> analyzeIncident({
    required String incidentType,
    required String locationNode,
    required Map<String, OmniNode> venueNodes,
  }) async {
    final prompt = '''
You are OmniGuard AI, a crisis management system.
An incident of type '$incidentType' has been reported at node location: '$locationNode'.
Venue map nodes: ${jsonEncode(venueNodes.values.map((e) => e.toJson()).toList())}

Analyze the situation and output a JSON object containing:
1. "severity": An integer from 1 to 10.
2. "summary": A brief textual summary for staff.
3. "unsafe_nodes": An array of node IDs that should be avoided during evacuation.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      if (response.text != null) {
        // Strip out markdown formatting if Gemini included it
        String jsonText = response.text!.replaceAll('```json', '').replaceAll('```', '').trim();
        return jsonDecode(jsonText);
      }
    } catch (e) {
      print('AI Service Error: \$e');
    }
    return null;
  }
}
