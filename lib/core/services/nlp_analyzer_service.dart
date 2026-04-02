import 'package:string_similarity/string_similarity.dart';
import 'nlp_knowledge_base.dart';
import '../models/tactical_preset.dart';

class AnalysisResult {
  final TacticalPreset preset;
  final List<String> readyModules;
  final List<String> incompatibleModules;
  final double score;

  AnalysisResult({
    required this.preset,
    required this.readyModules,
    required this.incompatibleModules,
    required this.score,
  });
}

class NLPAnalyzerService {
  static AnalysisResult? analyze(String userInput, Map<String, bool> sensorStatus) {
    if (userInput.trim().isEmpty) return null;

    final input = userInput.toLowerCase();
    TacticalPreset? bestPreset;
    double maxScore = 0.0;

    for (var preset in TacticalKnowledge.presets) {
      double presetScore = 0.0;
      
      // Calculate similarity for each keyword and take the maximum
      for (var keyword in preset.keywords) {
        // Direct containment is strong
        if (input.contains(keyword.toLowerCase())) {
          presetScore = 1.0;
          break;
        }
        
        // Use string_similarity for fuzzy matching
        double similarity = StringSimilarity.compareTwoStrings(input, keyword.toLowerCase());
        if (similarity > presetScore) {
          presetScore = similarity;
        }
      }

      if (presetScore > maxScore) {
        maxScore = presetScore;
        bestPreset = preset;
      }
    }

    // Threshold check (0.3 as requested)
    if (bestPreset != null && maxScore > 0.3) {
      final List<String> ready = [];
      final List<String> incompatible = [];

      for (var moduleId in bestPreset.modules) {
        if (sensorStatus[moduleId] == true) {
          ready.add(moduleId);
        } else {
          incompatible.add(moduleId);
        }
      }

      return AnalysisResult(
        preset: bestPreset,
        readyModules: ready,
        incompatibleModules: incompatible,
        score: maxScore,
      );
    }

    return null;
  }
}
