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
    context.read<AuthBloc>().add(GoogleLoginRequestedEvent());
  }

  void _redirectToHome() {
    if (!mounted) return;
    final router = GoRouter.of(context);
    final rootNav = Navigator.of(context, rootNavigator: true);
    ResponsiveShell.requestTab(0);
    rootNav.popUntil((route) => route.isFirst);
    router.go('/?tab=0');
  }

  void _showWelcomeAndRedirectDialog({required String displayName}) {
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
              final rawFirstName = (state.user?.firstName ?? '').trim();
              final rawName = (state.user?.name ?? '').trim();
              final displayName = rawFirstName.isNotEmpty
                  ? rawFirstName
                  : (rawName.isNotEmpty ? rawName.split(' ').first : 'Peserta');
              _showWelcomeAndRedirectDialog(displayName: displayName);
            } else {
              _redirectToHome();
            }
            return;
          }

          if (_loginSubmitted && state.errorMessage != null) {
            final isCancelled = state.errorCode == 'GOOGLE_CANCELLED';
            _loginSubmitted = false;
            _activeAction = _AuthAction.none;

            if (isCancelled) return;

            AuthStatusDialog.showError(
              context,
              title: 'Gagal masuk',
              message: state.errorMessage!,
              primaryLabel: 'Coba lagi',
              onConfirm: () => Navigator.of(context, rootNavigator: true).pop(),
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
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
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
                            if (!v.contains('@')) return 'Format email tidak valid';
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
                              () => _obscurePassword = !_obscurePassword,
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
                            final isEmailLoading = state.isLoading &&
                                _activeAction != _AuthAction.google;

                            return SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: Material(
                                color: AppColors.greenPrimary,
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: state.isLoading ? null : _submitLogin,
                                  child: Center(
                                    child: isEmailLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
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
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              SizedBox(width: 8),
                                              Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 18,
                                                color: AppColors.ctaTextDark,
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),

                        const Row(
                          children: [
                            Expanded(
                              child: Divider(color: AppColors.surfaceBorder),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 14),
                              child: Text(
                                'atau',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(color: AppColors.surfaceBorder),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            final isGoogleLoading = state.isLoading &&
                                _activeAction == _AuthAction.google;

                            return SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: Material(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: state.isLoading
                                      ? null
                                      : _submitGoogleLogin,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.surfaceBorder,
                                        width: 1,
                                      ),
                                    ),
                                    child: isGoogleLoading
                                        ? const Center(
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                SizedBox(
                                                  width: 18,
                                                  height: 18,
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color:
                                                        AppColors.greenBright,
                                                  ),
                                                ),
                                                SizedBox(width: 10),
                                                Text(
                                                  'Menghubungkan ke Google...',
                                                  style: TextStyle(
                                                    color:
                                                        AppColors.textSecondary,
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        : const Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              GoogleGIcon(size: 18),
                                              SizedBox(width: 12),
                                              Text(
                                                'Lanjutkan dengan Google',
                                                style: TextStyle(
                                                  color: AppColors.textPrimary,
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.navBarBorder, width: 1),
                  ),
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Belum punya akun?  ',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push('/register'),
                      child: const Text(
                        'Daftar gratis',
                        style: TextStyle(
                          color: AppColors.greenMint,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeBackDialog extends StatefulWidget {
  final String displayName;
  final VoidCallback onFinish;

  const _WelcomeBackDialog({
    required this.displayName,
    required this.onFinish,
  });

  @override
  State<_WelcomeBackDialog> createState() => _WelcomeBackDialogState();
}

class _WelcomeBackDialogState extends State<_WelcomeBackDialog> {
  Timer? _timer;
  int _secondsLeft = 3;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        _complete();
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _complete() {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    if (!mounted) return;
    widget.onFinish();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.90, end: 1.0),
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) => Transform.scale(
            scale: scale,
            child: child,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF102A1D),
                  Color(0xFF0C1A13),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.greenPrimary.withValues(alpha: 0.55),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.greenPrimary.withValues(alpha: 0.18),
                  blurRadius: 32,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.greenPillBg,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: AppColors.greenPillBorder,
                      width: 1,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 13,
                        color: AppColors.greenBright,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'BERHASIL MASUK',
                        style: TextStyle(
                          color: AppColors.greenBright,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.greenPrimary.withValues(alpha: 0.12),
                    border: Border.all(
                      color: AppColors.greenPrimary.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.greenPillBg,
                      ),
                      child: const Icon(
                        Icons.waving_hand_rounded,
                        size: 28,
                        color: AppColors.greenBright,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Selamat datang kembali,\n${widget.displayName}!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    height: 1.22,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Sesi kamu sudah aktif dan tersinkron. Siap melanjutkan latihan terbaikmu hari ini?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFBCEAD0),
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 1.0, end: 0.0),
                    duration: const Duration(seconds: 3),
                    builder: (context, value, child) => LinearProgressIndicator(
                      value: value,
                      minHeight: 5,
                      backgroundColor: Colors.white.withValues(alpha: 0.10),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.greenBright,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Membuka Beranda dalam $_secondsLeft detik...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.greenMint.withValues(alpha: 0.90),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: Material(
                    color: AppColors.greenPrimary,
                    borderRadius: BorderRadius.circular(13),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(13),
                      onTap: _complete,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Lanjut ke Beranda',
                            style: TextStyle(
                              color: AppColors.ctaTextDark,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 17,
                            color: AppColors.ctaTextDark,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}