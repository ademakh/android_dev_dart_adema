import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/local_storage.dart';
import '../services/secure_session.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  final String username;
  final String email;

  const AuthSuccess({required this.username, required this.email});

  @override
  List<Object?> get props => [username, email];
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  Future<void> login(String email, String password) async {
    if (state is AuthLoading) return;

    emit(const AuthLoading());

    try {
      final success = await SecureSession.authenticate(email, password);

      if (isClosed) return;

      if (success) {
        emit(
          AuthSuccess(
            username: LocalStorage.userName.value,
            email: email.trim().toLowerCase(),
          ),
        );
      } else {
        emit(const AuthError('Неверный email или пароль'));
      }
    } catch (_) {
      if (isClosed) return;

      emit(const AuthError('Не удалось войти в аккаунт'));
    }
  }
}
