part of 'auth_cubit.dart'; // This connects to the cubit file we'll make next

// We use an abstract class to define the states

@immutable
abstract class AuthState {}

// 1. Initial State: When the app starts
class AuthInitial extends AuthState {}

// 2. Loading State: When the "LOGIN" button is pressed
class AuthLoading extends AuthState {}

// 3. Success State: When login is successful
// We'll pass the user's name to the dashboard
class AuthSuccess extends AuthState {
  final String userName;
  AuthSuccess(this.userName);
}

// 4. Failure State: When login fails (wrong password, etc.)
class AuthFailure extends AuthState {
  final String error;
  AuthFailure(this.error);
}
