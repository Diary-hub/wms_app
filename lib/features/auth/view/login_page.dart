import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Import Bloc
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:wms_app/core/widgets/custom_button.dart';
import 'package:wms_app/core/widgets/custom_text_field.dart';
import 'package:wms_app/features/auth/cubit/auth_cubit.dart'; // Import Cubit
import 'package:go_router/go_router.dart'; // Import go_router

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    // Get the cubit and call the login function
    context.read<AuthCubit>().login(_usernameController.text, _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    // BlocListener is for "side effects" like showing dialogs or snackbars
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          // --- THIS IS THE CHANGE ---
          // Navigate to the dashboard
          context.go('/dashboard');
          // --------------------------

          // Show a success snackbar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Login Successful! Welcome ${state.userName}'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is AuthFailure) {
          // Show an error snackbar
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error), backgroundColor: Colors.red));
        }
      },
      // BlocBuilder is for rebuilding the UI (like showing a spinner)
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          // Check if the state is AuthLoading
          final isLoading = state is AuthLoading;

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double cardWidth = 400;
                  if (constraints.maxWidth < 450) {
                    cardWidth = constraints.maxWidth * 0.9;
                  }

                  return ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: cardWidth),
                    child: Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              PhosphorIcons.warehouse(),
                              size: 64,
                              color: Theme.of(context).primaryColor,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'WMS Login',
                              style: Theme.of(
                                context,
                              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 24),

                            // Fields are disabled while loading
                            fieldset(
                              isDisabled: isLoading,
                              child: Column(
                                children: [
                                  CustomTextField(
                                    controller: _usernameController,
                                    labelText: 'Username',
                                    icon: PhosphorIcons.user(),
                                  ),
                                  const SizedBox(height: 16),
                                  CustomTextField(
                                    controller: _passwordController,
                                    labelText: 'Password',
                                    icon: PhosphorIcons.lock(),
                                    obscureText: true,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            CustomButton(
                              text: 'LOGIN',
                              onPressed: _onLoginPressed,
                              // Pass the loading state to the button
                              isLoading: isLoading,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  // Helper widget to disable text fields while loading
  Widget fieldset({required bool isDisabled, required Widget child}) {
    return AbsorbPointer(
      absorbing: isDisabled,
      child: Opacity(opacity: isDisabled ? 0.5 : 1.0, child: child),
    );
  }
}
