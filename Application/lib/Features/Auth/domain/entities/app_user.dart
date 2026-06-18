class AppUser {
  final String uid;
  final String email;
  final String role; // 'patient' or 'caregiver'
  final String? otp; // Only for patient
  final String? name;
  final String? age;
  final String? gender;
  final String? linkedPatientId; // kept for backward compat (first linked patient)
  final List<String>? linkedPatientIds; // All linked patients

  const AppUser({
    required this.uid,
    required this.email,
    required this.role,
    this.otp,
    this.name,
    this.age,
    this.gender,
    this.linkedPatientId,
    this.linkedPatientIds,
  });

  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    return AppUser(
      uid: uid,
      email: map['email'] ?? '',
      role: map['role'] ?? '',
      otp: map['otp'],
      name: map['name'],
      age: map['age'],
      gender: map['gender'],
      linkedPatientId: map['linkedPatientId'],
      linkedPatientIds: (map['linkedPatientIds'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'email': email,
      'role': role,
    };
    if (otp != null) map['otp'] = otp;
    if (name != null) map['name'] = name;
    if (age != null) map['age'] = age;
    if (gender != null) map['gender'] = gender;
    if (linkedPatientId != null) map['linkedPatientId'] = linkedPatientId;
    if (linkedPatientIds != null) map['linkedPatientIds'] = linkedPatientIds;
    
    return map;
  }
}

