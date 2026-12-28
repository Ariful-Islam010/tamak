/// Utility to handle conversion and parsing of Bengali and English numbers
class NumberUtils {
  /// Converts Bengali numerals (০-৯) to standard English ASCII numerals (0-9).
  static String toEnglish(String input) {
    return input
        .replaceAll('০', '0')
        .replaceAll('১', '1')
        .replaceAll('২', '2')
        .replaceAll('৩', '3')
        .replaceAll('৪', '4')
        .replaceAll('৫', '5')
        .replaceAll('৬', '6')
        .replaceAll('৭', '7')
        .replaceAll('৮', '8')
        .replaceAll('৯', '9')
        .trim();
  }

  /// Converts standard English ASCII numerals (0-9) to Bengali numerals (০-৯).
  static String toBengali(dynamic number) {
    if (number == null) return '';
    return number
        .toString()
        .replaceAll('0', '০')
        .replaceAll('1', '১')
        .replaceAll('2', '২')
        .replaceAll('3', '৩')
        .replaceAll('4', '৪')
        .replaceAll('5', '৫')
        .replaceAll('6', '৬')
        .replaceAll('7', '৭')
        .replaceAll('8', '৮')
        .replaceAll('9', '৯');
  }

  /// Safely parses an integer from either Bengali or English numerals.
  /// Returns null if string is empty or invalid.
  static int? tryParse(String? input) {
    if (input == null || input.trim().isEmpty) return null;
    final englishStr = toEnglish(input);
    return int.tryParse(englishStr);
  }
}
