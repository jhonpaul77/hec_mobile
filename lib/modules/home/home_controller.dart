import 'package:hec_mobile/modules/home/user_service.dart';

class HomeController {
  final UserService _userService = UserService();
  UserModel? currentUser;

  Future<void> loadUserData() async {
    currentUser = await _userService.fetchUserProfile();
  }
}
