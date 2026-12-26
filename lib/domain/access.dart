import 'app_user.dart';

const loginPath = '/login';
const registerPath = '/register';
const customerPath = '/home';
const adminPath = '/admin';

/// Тухайн хаяг руу орох эрхгүй бол очих ёстой хаягийг, эрхтэй бол null буцаана.
/// Router хуудас солих бүрд үүнийг дууддаг.
String? redirectFor(AppUser? user, String location) {
  if (user == null) {
    final isPublic = location == loginPath || location == registerPath;
    return isPublic ? null : loginPath;
  }
  final home = user.isAdmin ? adminPath : customerPath;
  final isAllowed = location == home || location.startsWith('$home/');
  return isAllowed ? null : home;
}
