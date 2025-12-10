class Contact {
  String id;
  String firstName;
  String lastName;
  String gender;
  String phone;
  String company;
  bool isFavorite;
  DateTime? createdAt;


// Constructor
  Contact({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.phone,
    required this.company,
    this.isFavorite = false,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'gender': gender,
      'phone': phone,
      'company': company,
      'isFavorite': isFavorite,
      'created_at': createdAt,
    };
  }

  factory Contact.fromMap(String id, Map<String, dynamic> map) {
    return Contact(
      id: id,
      firstName: map['first_name'] ?? '',
      lastName: map['last_name'] ?? '',
      gender: map['gender'] ?? '',
      phone: map['phone'] ?? '',
      company: map['company'] ?? '',
      isFavorite: map['isFavorite'] ?? false,
      createdAt: map['created_at']?.toDate(),
    );
  }
}
