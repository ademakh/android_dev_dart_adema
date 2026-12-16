import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ---------- Состояния ----------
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

// ---------- Cubit ----------
class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  static const String _validEmail = 'student@narxoz.kz';
  static const String _validPassword = '123456';

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());

    // Имитация запроса на сервер
    await Future.delayed(const Duration(seconds: 2));
    if (isClosed) return;

    final cleanEmail = email.trim().toLowerCase();

    if (cleanEmail == _validEmail && password == _validPassword) {
      emit(AuthSuccess(
        username: cleanEmail.split('@').first,
        email: cleanEmail,
      ));
    } else {
      emit(const AuthError('Неверный email или пароль'));
    }
  }
}