import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/secure_storage_service.dart';

enum AuthStatus { initial, unauthenticated, authenticated, onboarding }

class AuthNotifier extends AsyncNotifier<AuthStatus> {
  late SecureStorageService _storage;
  
  @override
  Future<AuthStatus> build() async {
    _storage = ref.read(secureStorageProvider);
    return await _checkInitialState();
  }

  Future<AuthStatus> _checkInitialState() async {
    // Delay slightly to show splash if everything is remarkably fast
    await Future.delayed(const Duration(milliseconds: 1500));
    
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

    if (!hasSeenOnboarding) {
      return AuthStatus.onboarding;
    }

    final token = await _storage.getAccessToken();
    if (token != null) {
      return AuthStatus.authenticated;
    }

    return AuthStatus.unauthenticated;
  }

  Future<void> login(String accessToken, String refreshToken) async {
    state = const AsyncValue.loading();
    await _storage.saveTokens(accessToken: accessToken, refreshToken: refreshToken);
    state = const AsyncValue.data(AuthStatus.authenticated);
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    await _storage.clearTokens();
    state = const AsyncValue.data(AuthStatus.unauthenticated);
  }

  Future<void> completeOnboarding() async {
    state = const AsyncValue.loading();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    state = const AsyncValue.data(AuthStatus.unauthenticated);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthStatus>(() {
  return AuthNotifier();
});
