import '../../../core/config/api_routes.dart';
import '../../../core/config/app_config.dart';
import '../../../core/mock/mock_data.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/utils/app_exceptions.dart';
import 'user_model.dart';

abstract class AuthRepository {
  /// Restores a saved session (token on disk). Returns null if none/invalid.
  Future<User?> restoreSession();
  Future<User> login({required String email, required String password});
  Future<User> register({required String fullName, required String email, required String password});
  Future<void> logout();
  Future<User> updateProfile(User current, {String? fullName, String? email, String? preferredLocation});
}

// ---------------------------------------------------------------------------
// MOCK — demonstration only. Not real authentication.
// Demo account: alex@ecoguide.demo / Eco12345
// ---------------------------------------------------------------------------
class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._tokens, this._session) {
    _accounts[AppConfig.demoEmail] = _Account(
      AppConfig.demoPassword,
      const User(
        id: DemoSession.demoUserId,
        fullName: 'Alex Tan',
        email: AppConfig.demoEmail,
        preferredLocation: AppConfig.defaultLocationLabel,
      ),
    );
  }

  final TokenStorage _tokens;
  final DemoSession _session;
  final Map<String, _Account> _accounts = {};
  int _counter = 1;

  Future<void> _latency() => Future<void>.delayed(const Duration(milliseconds: 700));

  @override
  Future<User?> restoreSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final token = await _tokens.read();
    if (token == null || !token.startsWith('demo-token:')) return null;
    final account = _accounts[token.substring('demo-token:'.length)];
    if (account == null) {
      await _tokens.clear();
      return null;
    }
    _session.userId = account.user.id;
    _session.firstName = account.user.firstName;
    return account.user;
  }

  @override
  Future<User> login({required String email, required String password}) async {
    await _latency();
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) throw const InvalidCredentialsException();
    _session.userId = account.user.id;
    _session.firstName = account.user.firstName;
    await _tokens.write('demo-token:${account.user.email}');
    return account.user;
  }

  @override
  Future<User> register({required String fullName, required String email, required String password}) async {
    await _latency();
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) throw const EmailAlreadyUsedException();
    _counter++;
    final user = User(
      id: 'u$_counter',
      fullName: fullName.trim(),
      email: key,
      preferredLocation: AppConfig.defaultLocationLabel,
    );
    _accounts[key] = _Account(password, user);
    _session.userId = user.id;
    _session.firstName = user.firstName;
    await _tokens.write('demo-token:$key');
    return user;
  }

  @override
  Future<void> logout() async {
    await _tokens.clear();
  }

  @override
  Future<User> updateProfile(User current, {String? fullName, String? email, String? preferredLocation}) async {
    await _latency();
    final updated = current.copyWith(
      fullName: fullName,
      email: email?.trim().toLowerCase(),
      preferredLocation: preferredLocation,
    );
    final oldKey = current.email;
    final account = _accounts.remove(oldKey);
    if (account != null) {
      _accounts[updated.email] = _Account(account.password, updated);
      await _tokens.write('demo-token:${updated.email}');
    }
    return updated;
  }
}

class _Account {
  _Account(this.password, this.user);
  final String password;
  final User user;
}

// ---------------------------------------------------------------------------
// REAL API — expects: POST /auth/login -> { token, user }, GET /auth/me -> user
// ---------------------------------------------------------------------------
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api, this._tokens);

  final ApiClient _api;
  final TokenStorage _tokens;

  @override
  Future<User?> restoreSession() async {
    final token = await _tokens.read();
    if (token == null) return null;
    try {
      final json = await _api.get(ApiRoutes.me) as Map<String, dynamic>;
      return User.fromJson((json['user'] as Map<String, dynamic>?) ?? json);
    } on SessionExpiredException {
      await _tokens.clear();
      return null;
    } on OfflineException {
      rethrow; // keep the token; caller decides how to treat offline start-up
    }
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final json = await _api.post(ApiRoutes.login, data: {'email': email.trim(), 'password': password})
        as Map<String, dynamic>;
    await _tokens.write(json['token'] as String);
    return User.fromJson(json['user'] as Map<String, dynamic>);
  }

  @override
  Future<User> register({required String fullName, required String email, required String password}) async {
    final json = await _api.post(
      ApiRoutes.register,
      data: {'fullName': fullName.trim(), 'email': email.trim(), 'password': password},
    ) as Map<String, dynamic>;
    await _tokens.write(json['token'] as String);
    return User.fromJson(json['user'] as Map<String, dynamic>);
  }

  @override
  Future<void> logout() => _tokens.clear();

  @override
  Future<User> updateProfile(User current, {String? fullName, String? email, String? preferredLocation}) async {
    final json = await _api.patch(ApiRoutes.updateProfile, data: {
      if (fullName != null) 'fullName': fullName,
      if (email != null) 'email': email,
      if (preferredLocation != null) 'preferredLocation': preferredLocation,
    }) as Map<String, dynamic>;
    return User.fromJson((json['user'] as Map<String, dynamic>?) ?? json);
  }
}
