String removeDashLine(String input) {
  // Step 1: Replace multiple dashes (with optional spaces) between words with a single space
  String result = input.replaceAll(RegExp(r'\s*-{2,}\s*'), ' ');

  // Step 2: Replace standalone multiple dashes (not between words) with empty string
  result = result.replaceAll(RegExp(r'-{2,}'), '');

  return result.trim();
}
