class SignupUserParams {
  final String firstname;
  final String lastname;
  final String phone;
  final String city;
  final String email;
  final String password;

  const SignupUserParams({
    required this.firstname,
    required this.lastname,
    required this.phone,
    required this.city,
    required this.email,
    required this.password,
  });
}
