class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String studentNumber;
  final List<String> friends;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.studentNumber,
    this.friends = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'studentNumber': studentNumber,
      'friends': friends,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String,
      studentNumber: json['studentNumber'] as String,
      friends: List<String>.from(json['friends'] as List? ?? []),
    );
  }
}
