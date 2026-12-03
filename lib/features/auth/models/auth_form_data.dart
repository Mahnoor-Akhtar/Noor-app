/// Data submitted from the Sign Up form UI.
class SignUpFormData {
  const SignUpFormData({
    required this.fullName,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.partnerInviteCode,
  });

  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;
  final String partnerInviteCode;
}

/// Data submitted from the Sign In form UI.
class SignInFormData {
  const SignInFormData({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;
}

/// Visual environment variant matching the two authentication reference screens.
enum CosmicAuthVariant {
  signUp,
  signIn,
}
