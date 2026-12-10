import '../data/helper_knowledge.dart';
import '../models/helper_entry.dart';

class HelperRepository {
  static const String fallbackAnswer =
      "I'm your offline chemistry helper! I can answer questions about balancing equations, or analyze a chemical equation if you type one.";

  static String search(String query) {
    final lowerQuery = query.toLowerCase().trim();

    // Exact match
    for (var entry in HelperKnowledge.entries) {
      if (entry.question.toLowerCase() == lowerQuery) {
        return entry.answer;
      }
    }

    // Keyword match (most matched keywords)
    HelperEntry? bestMatch;
    int maxMatches = 0;

    for (var entry in HelperKnowledge.entries) {
      int matches = 0;
      for (var keyword in entry.keywords) {
        if (lowerQuery.contains(keyword.toLowerCase())) {
          matches++;
        }
      }
      if (matches > maxMatches) {
        maxMatches = matches;
        bestMatch = entry;
      }
    }

    if (bestMatch != null && maxMatches > 0) {
      return bestMatch.answer;
    }

    return fallbackAnswer;
  }
}
