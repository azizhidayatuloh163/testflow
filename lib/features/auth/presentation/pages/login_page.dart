
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/responsive_shell.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_status_dialog.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/google_g_icon.dart';
import '../widgets/testflow_brand_header.dart';

enum _AuthAction { none, email, google }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _loginSubmitted = false;
  bool _isWelcomeDialogOpen = false;

  _AuthAction _activeAction = _AuthAction.none;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submitLogin() {
    if (_loginSubmitted) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _loginSubmitted = true;
      _activeAction = _AuthAction.email;
    });

    context.read<AuthBloc>().add(
      LoginRequestedEvent(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      ),
    );
  }

  void _submitGoogleLogin() {
    if (_loginSubmitted) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _loginSubmitted = true;
      _activeAction = _AuthAction.google;
    });

    context.read<AuthBloc>().add(
      GoogleLoginRequestedEvent(),
    );
  }

  void _redirectToHome() {
    if (!mounted) return;

    final router = GoRouter.of(context);
    final rootNav = Navigator.of(
      context,
      rootNavigator: true,
    );

    ResponsiveShell.requestTab(0);
    rootNav.popUntil((route) => route.isFirst);
    router.go('/?tab=0');
  }

  void _showWelcomeAndRedirectDialog({
    required String displayName,
  }) {
    if (_isWelcomeDialogOpen || !mounted) return;

    _isWelcomeDialogOpen = true;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (_) => _WelcomeBackDialog(
        displayName: displayName,
        onFinish: () {
          _isWelcomeDialogOpen = false;
          _redirectToHome();
        },
      ),
    ).whenComplete(() {
      _isWelcomeDialogOpen = false;
    });
  }