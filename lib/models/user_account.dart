class UserAccount {
  const UserAccount({
    required this.username,
    required this.salt,
    required this.passwordHash,
  });

  final String username;
  final String salt;
  final String passwordHash;

  Map<String, dynamic> toJson() => {'salt': salt, 'hash': passwordHash};

  factory UserAccount.fromJson(String username, Map<String, dynamic> json) =>
      UserAccount(
        username: username,
        salt: json['salt'] as String,
        passwordHash: json['hash'] as String,
      );
}
