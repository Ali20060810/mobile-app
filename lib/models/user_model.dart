/// UserModel represents a registered user and their digital wallet state.
class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String phone;
  final double walletBalance;
  final String currency;
  final String walletId;
  final String securityPinHash;
  final DateTime createdAt;
  final String avatarUrl;

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.phone,
    required this.walletBalance,
    required this.currency,
    required this.walletId,
    required this.securityPinHash,
    required this.createdAt,
    required this.avatarUrl,
  });

  /// Factory constructor to parse Firestore map
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? 'PayPulse User',
      phone: map['phone'] ?? '',
      walletBalance: (map['walletBalance'] as num?)?.toDouble() ?? 0.0,
      currency: map['currency'] ?? 'USD',
      walletId: map['walletId'] ?? 'WAL-0000-0000',
      securityPinHash: map['securityPinHash'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
      avatarUrl: map['avatarUrl'] ?? 'https://i.pravatar.cc/150?u=$id',
    );
  }

  /// Convert UserModel to Map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'phone': phone,
      'walletBalance': walletBalance,
      'currency': currency,
      'walletId': walletId,
      'securityPinHash': securityPinHash,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'avatarUrl': avatarUrl,
    };
  }

  /// Copy object with modified fields
  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? phone,
    double? walletBalance,
    String? currency,
    String? walletId,
    String? securityPinHash,
    DateTime? createdAt,
    String? avatarUrl,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      phone: phone ?? this.phone,
      walletBalance: walletBalance ?? this.walletBalance,
      currency: currency ?? this.currency,
      walletId: walletId ?? this.walletId,
      securityPinHash: securityPinHash ?? this.securityPinHash,
      createdAt: createdAt ?? this.createdAt,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
