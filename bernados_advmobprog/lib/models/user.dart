class User {
  final String id; // Handled as String to match Firebase UID properly
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final int age;
  final String contactNo;
  final String image;
  final String accessToken;
  final String refreshToken;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.age = 0,
    this.contactNo = '',
    required this.image,
    required this.accessToken,
    required this.refreshToken,
  });

  String get fName => firstName;
  String get lName => lastName;
  String get emailAddress => email;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['fName'] ?? json['firstName'] ?? '',
      lastName: json['lName'] ?? json['lastName'] ?? '',
      age: json['age'] is int
          ? json['age']
          : int.tryParse(json['age']?.toString() ?? '') ?? 0,
      contactNo: json['contactNo'] ?? json['phone'] ?? '',
      image: json['image'] ?? '',
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'fName': firstName,
      'lName': lastName,
      'emailAddress': email,
      'age': age,
      'contactNo': contactNo,
      'image': image,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}