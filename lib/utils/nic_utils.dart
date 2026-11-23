class NicInfo {
  final String nic;
  final int birthYear;
  final String gender;
  final bool isOldFormat;

  const NicInfo({
    required this.nic,
    required this.birthYear,
    required this.gender,
    required this.isOldFormat,
  });
}

class NicUtils {
  static NicInfo? parse(String raw) {
    final s = raw.trim().toUpperCase();
    // Old format: 9 digits + V/X
    final oldRegex = RegExp(r'^(\d{2})(\d{3})(\d{4})([VX])$');
    final oldMatch = oldRegex.firstMatch(s);
    if (oldMatch != null) {
      final year = 1900 + int.parse(oldMatch.group(1)!);
      final days = int.parse(oldMatch.group(2)!);
      final gender = days > 500 ? 'Female' : 'Male';
      return NicInfo(
        nic: s,
        birthYear: year,
        gender: gender,
        isOldFormat: true,
      );
    }

    // New format: 12 digits
    final newRegex = RegExp(r'^(\d{4})(\d{3})(\d{5})$');
    final newMatch = newRegex.firstMatch(s);
    if (newMatch != null) {
      final year = int.parse(newMatch.group(1)!);
      final days = int.parse(newMatch.group(2)!);
      final gender = days > 500 ? 'Female' : 'Male';
      return NicInfo(
        nic: s,
        birthYear: year,
        gender: gender,
        isOldFormat: false,
      );
    }

    return null;
  }

  static String normalize(String raw) => raw.trim().toUpperCase();
}
