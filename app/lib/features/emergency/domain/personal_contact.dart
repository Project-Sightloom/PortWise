/// Someone the user chose to call, such as the agent or family.
class PersonalContact {
  const PersonalContact({required this.name, required this.number});

  factory PersonalContact.fromJson(Map<String, Object?> json) =>
      PersonalContact(
        name: json['name']! as String,
        number: json['number']! as String,
      );

  final String name;
  final String number;

  /// Digits with an optional leading plus, or null if it is not a number that
  /// can be dialled. Dialler codes with * or # are refused.
  static String? clean(String input) {
    final value = input.replaceAll(RegExp(r'[\s\-().]'), '');
    return RegExp(r'^\+?\d{3,15}$').hasMatch(value) ? value : null;
  }

  Map<String, Object?> toJson() => {'name': name, 'number': number};
}
