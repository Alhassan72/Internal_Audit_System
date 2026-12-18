import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/usecases/login_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase loginUseCase;

  AuthCubit({required this.loginUseCase}) : super(const AuthInitial());

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await loginUseCase(
        username: username,
        password: password,
      );
      emit(AuthAuthenticated(user));
    } on Failure catch (failure) {
      emit(AuthError(failure.message));
    } catch (_) {
      emit(const AuthError('حدث خطأ غير متوقع أثناء تسجيل الدخول'));
    }
  }

  void logout() {
    emit(const AuthInitial());
  }
}
