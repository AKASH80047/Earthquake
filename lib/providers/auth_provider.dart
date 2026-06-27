import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthUser {
  final String email;
  final String name;
  final String profilePic;

  AuthUser({
    required this.email,
    required this.name,
    this.profilePic = 'https://api.dicebear.com/7.x/adventurer/png?seed=Akash',
  });
}

class AuthState {
  final AuthUser? user;
  final bool isAuthenticated;
  final bool isLoading;
  final String? errorMessage;

  AuthState({
    this.user,
    this.isAuthenticated = false,
    this.isLoading = false,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthUser? user,
    bool? isAuthenticated,
    bool? isLoading,
    String? errorMessage,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState(
    // Default mock user logged in for testing convenience
    user: AuthUser(email: 'akp991892@gmail.com', name: 'Akash Pandey'),
    isAuthenticated: true, 
  ));

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    await Future.delayed(const Duration(milliseconds: 800)); // Simulate network

    if (email.isEmpty || password.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Email and password cannot be empty.',
      );
      return;
    }

    if (!email.contains('@')) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Invalid email address.',
      );
      return;
    }

    state = AuthState(
      user: AuthUser(
        email: email,
        name: email.split('@')[0].toUpperCase(),
      ),
      isAuthenticated: true,
    );
  }

  Future<void> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    await Future.delayed(const Duration(milliseconds: 800));

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'All fields are required.',
      );
      return;
    }

    state = AuthState(
      user: AuthUser(
        email: email,
        name: name,
      ),
      isAuthenticated: true,
    );
  }

  void logout() {
    state = AuthState(user: null, isAuthenticated: false);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
