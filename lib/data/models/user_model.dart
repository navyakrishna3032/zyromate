class UserModel {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String mobileNumber;
  final String? address;
  final String? dob;
  final String? location;
  final String? doj;
  final String? role;
  final String? token;

  const UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobileNumber,
    this.address,
    this.dob,
    this.location,
    this.doj,
    this.role,
    this.token,
  });

  String get fullName => '$firstName $lastName';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['user_id'] ?? json['id'] ?? 0,
      firstName: json['first_name'] ?? json['firstName'] ?? '',
      lastName: json['last_name'] ?? json['lastName'] ?? '',
      email: json['email'] ?? '',
      mobileNumber: json['mobile_number'] ?? json['mobileNumber'] ?? '',
      address: json['address'],
      dob: json['dob'],
      location: json['location'],
      doj: json['doj'],
      role: json['role'] ?? json['designation'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'mobile_number': mobileNumber,
        'address': address,
        'dob': dob,
        'location': location,
        'doj': doj,
        'role': role,
        'token': token,
      };
}
