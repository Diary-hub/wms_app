import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

// This links the two files
part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  // The cubit starts with the AuthInitial state
  AuthCubit() : super(AuthInitial());

  // This is the function our UI will call
  Future<void> login(String username, String password) async {
    // 1. Emit Loading state
    emit(AuthLoading());

    try {
      // --- FAKE API CALL ---
      // We simulate a network delay of 2 seconds
      await Future.delayed(const Duration(seconds: 2));

      // --- FAKE LOGIN LOGIC ---
      if (username.toLowerCase() == 'admin' && password == 'admin') {
        // 2a. Emit Success state
        emit(AuthSuccess('Admin User'));
      } else {
        // 2b. Emit Failure state
        emit(AuthFailure('Invalid username or password'));
      }
      // ------------------------
    } catch (e) {
      // 2c. Emit Failure state if something else goes wrong
      emit(AuthFailure('An unknown error occurred: $e'));
    }
  }

  // A function to reset the state, e.g., on an error
  void reset() {
    emit(AuthInitial());
  }
}
