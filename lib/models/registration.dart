// The data of one person who submitted the registration form
class Registration {
  final int id; // unique number, used as the key of the Dismissible
  final String name;
  final String email;
  final String phone;
  final String major;
  final String experience;

  const Registration({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.major,
    required this.experience,
  });
}
