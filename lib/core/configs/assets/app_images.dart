// This class is used to define the assets instead of hardcoding them
class AppImages {
  // private constructor (You can't instantiate objects from that class)
  AppImages._();

  static const String basePath = 'assets/images/';
  static const String appLogo = '${basePath}sawa_logo_splash_screen.png';

  static const String userAvatar1 = '${basePath}avatars/users/user1.png';
  static const String userAvatar2 = '${basePath}avatars/users/user2.png';
  static const String userAvatar3 = '${basePath}avatars/users/user3.png';
  static const String userAvatar4 = '${basePath}avatars/users/user4.png';
  static const String userAvatar5 = '${basePath}avatars/users/user5.png';
  static const String userAvatar6 = '${basePath}avatars/users/user6.png';

  static const List<String> userAvatars = [
    userAvatar1,
    userAvatar2,
    userAvatar3,
    userAvatar4,
    userAvatar5,
    userAvatar6
  ];

  static const String partnerAvatar1 = '${basePath}avatars/partners/partner1.png';
  static const String partnerAvatar2 = '${basePath}avatars/partners/partner2.png';
  static const String partnerAvatar3 = '${basePath}avatars/partners/partner3.png';
  static const String partnerAvatar4 = '${basePath}avatars/partners/partner4.png';
  static const String partnerAvatar5 = '${basePath}avatars/partners/partner5.png';
  static const String partnerAvatar6 = '${basePath}avatars/partners/partner6.png';

  static const List<String> partnerAvatars = [
    partnerAvatar1,
    partnerAvatar2,
    partnerAvatar3,
    partnerAvatar4,
    partnerAvatar5,
    partnerAvatar6,
  ];

  static const String sawaLogo = '${basePath}app_logo.png';
}