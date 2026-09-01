import '../models/user_session.dart';
import 'api_service.dart';

class SessionController {
  SessionController({required this.apiService});

  final ApiService apiService;
  UserSession? _currentUser;

  UserSession? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  String get token => _currentUser?.token ?? '';

  Future<UserSession> login({
    required String email,
    required String password,
  }) async {
    final user = await apiService.login(email: email, password: password);
    _currentUser = user;
    return user;
  }

  void logout() {
    _currentUser = null;
  }
}
