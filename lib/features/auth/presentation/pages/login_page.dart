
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (prev, curr) =>
            (_loginSubmitted && prev.isLoading && !curr.isLoading) ||
            (!prev.isAuthenticated && curr.isAuthenticated),
        listener: (context, state) {
          if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
          if (state.isLoading) return;

          if (state.isAuthenticated) {
            if (_isWelcomeDialogOpen) return;

            final wasSubmitted = _loginSubmitted;
            _loginSubmitted = false;
            _activeAction = _AuthAction.none;

            if (wasSubmitted) {
              final rawFirstName =
                  (state.user?.firstName ?? '').trim();
              final rawName = (state.user?.name ?? '').trim();

              final displayName = rawFirstName.isNotEmpty
                  ? rawFirstName
                  : (rawName.isNotEmpty
                      ? rawName.split(' ').first
                      : 'Peserta');

              _showWelcomeAndRedirectDialog(
                displayName: displayName,
              );
            } else {
              _redirectToHome();
            }
            return;
          }

          if (_loginSubmitted && state.errorMessage != null) {
            final isCancelled =
                state.errorCode == 'GOOGLE_CANCELLED';

            _loginSubmitted = false;
            _activeAction = _AuthAction.none;

            if (isCancelled) return;

            AuthStatusDialog.showError(
              context,
              title: 'Gagal masuk',
              message: state.errorMessage!,
              primaryLabel: 'Coba lagi',
              onConfirm: () =>
                  Navigator.of(context, rootNavigator: true).pop(),
            );
            return;
          }

          _loginSubmitted = false;
          _activeAction = _AuthAction.none;
        },
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    20, 20, 20, 24,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TestFlowBrandHeader(),
                        const SizedBox(height: 28),

                        const Text(
                          'Masuk ke akun',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.9,
                            height: 1.12,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Simulasi tryout psikotes & TOEFL adaptif dengan AI Tutor personal.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13.5,
                            height: 1.42,
                          ),
                        ),

                        const SizedBox(height: 26),

                        AuthTextField(
                          label: 'Email',
                          hintText: 'nama@mail.com',
                          hintColor: AppColors.scoreNeutralText,
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Email wajib diisi';
                            }

                            if (!v.contains('@')) {
                              return 'Format email tidak valid';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 18),

                        AuthTextField(
                          label: 'Kata sandi',
                          hintText: '••••••••',
                          hintColor: AppColors.scoreNeutralText,
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword =
                                  !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 19,
                              color: AppColors.chevronMuted,
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Kata sandi wajib diisi';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 26),

                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            final isEmailLoading =
                                state.isLoading &&
                                _activeAction !=
                                    _AuthAction.google;

                            return SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: Material(
                                color: AppColors.greenPrimary,
                                borderRadius:
                                    BorderRadius.circular(14),
                                child: InkWell(
                                  borderRadius:
                                      BorderRadius.circular(14),
                                  onTap: state.isLoading
                                      ? null
                                      : _submitLogin,
                                  child: Center(
                                    child: isEmailLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child:
                                                CircularProgressIndicator(
                                              strokeWidth: 2.2,
                                              color: AppColors.ctaTextDark,
                                            ),
                                          )
                                        : const Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'Masuk',
                                                style: TextStyle(
                                                  color: AppColors.ctaTextDark,
                                                  fontSize: 14.5,
                                                  fontWeight:
                                                      FontWeight.w700,
                                                ),
                                              ),
                                              SizedBox(width: 8),
                                              Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 18,
                                                color:
                                                    AppColors.ctaTextDark,
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),