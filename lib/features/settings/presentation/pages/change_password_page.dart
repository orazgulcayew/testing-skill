import 'dart:async';

import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/api/error_codes.dart';
import 'package:coinalarm/core/extensions/snackbar_extension.dart';
import 'package:coinalarm/core/presentation/widgets/app_text_field.dart';
import 'package:coinalarm/core/presentation/widgets/responsive_layout.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:coinalarm/features/auth/presentation/widgets/otp_input.dart';
import 'package:coinalarm/features/home/presentation/widgets/dashboard_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class ChangePasswordPage extends StatefulWidget {
  final String email;

  const ChangePasswordPage({super.key, required this.email});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Timer? _resendTimer;
  int _resendCountdown = 0;
  bool _isResending = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  bool _hasMinLength = false;
  bool _hasUppercase = false;
  bool _hasLowercase = false;
  bool _hasNumber = false;

  int _step = 1;
  String? _errorMessage;
  ErrorCode? _errorCode;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_validatePasswordRealTime);
  }

  void _validatePasswordRealTime() {
    final password = _passwordController.text;
    setState(() {
      _hasMinLength = password.length >= 8;
      _hasUppercase = password.contains(RegExp(r'[A-Z]'));
      _hasLowercase = password.contains(RegExp(r'[a-z]'));
      _hasNumber = password.contains(RegExp(r'[0-9]'));
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendCountdown = 300;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() => _resendCountdown--);
      } else {
        timer.cancel();
      }
    });
  }

  String _formatCountdown(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String? _getOtpErrorMessage() {
    if (_errorMessage != null) return _errorMessage;
    switch (_errorCode) {
      case ErrorCode.invalidOtp:
      case ErrorCode.otpMismatch:
        return 'settings.profile.changePassword.invalidOtp'.tr();
      case ErrorCode.otpExpired:
        return 'settings.profile.changePassword.otpExpired'.tr();
      case ErrorCode.otpRateLimited:
        return 'settings.profile.changePassword.otpRateLimited'.tr();
      default:
        return null;
    }
  }

  void _requestOtp() {
    context.read<AuthBloc>().add(
          AuthRequestPasswordResetRequested(email: widget.email),
        );
  }

  void _resetPassword() {
    final otp = _otpController.text;
    final password = _passwordController.text;

    setState(() {
      _errorMessage = null;
      _errorCode = null;
    });

    if (otp.length != 5) {
      setState(() =>
          _errorMessage = 'settings.profile.changePassword.invalidOtp'.tr());
      return;
    }

    if (!(_hasMinLength && _hasUppercase && _hasLowercase && _hasNumber)) {
      setState(
          () => _errorMessage = 'auth.validation.passwordRequirements'.tr());
      return;
    }

    if (password != _confirmPasswordController.text) {
      setState(
          () => _errorMessage = 'auth.validation.passwordsDoNotMatch'.tr());
      return;
    }

    context.read<AuthBloc>().add(
          AuthResetPasswordRequested(
            email: widget.email,
            otp: otp,
            password: password,
          ),
        );
  }

  void _resendOtp() {
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });
    context.read<AuthBloc>().add(
          AuthRequestPasswordResetRequested(email: widget.email),
        );
    _startResendTimer();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.passwordResetRequested && _step == 1) {
          context.showSnackBar(
            message: 'settings.profile.changePassword.otpSent'.tr(),
            type: SnackBarType.success,
          );
          setState(() {
            _step = 2;
            _isResending = false;
          });
          _startResendTimer();
        }
        if (state.status == AuthStatus.passwordResetRequested && _isResending) {
          setState(() => _isResending = false);
          context.showSnackBar(
            message: 'settings.profile.changePassword.otpSent'.tr(),
            type: SnackBarType.success,
          );
          _startResendTimer();
        }
        if (state.status == AuthStatus.passwordResetSuccess) {
          context.read<AuthBloc>().add(const AuthRefreshUserRequested());
          if (context.mounted) {
            context.showSnackBar(
              message: 'settings.profile.changePassword.success'.tr(),
              type: SnackBarType.success,
            );
          }
          if (context.mounted) {
            context.pop();
          }
        }
        if (state.status == AuthStatus.error && _step == 2) {
          final errorCode = state.errorCode;
          if (errorCode == ErrorCode.otpExpired ||
              errorCode == ErrorCode.invalidOtp ||
              errorCode == ErrorCode.otpMismatch) {
            setState(() {
              _errorMessage = state.errorMessage ??
                  'settings.profile.changePassword.invalidOtp'.tr();
              _errorCode = errorCode;
            });
          } else if (errorCode == ErrorCode.otpRateLimited) {
            setState(() {
              _errorMessage =
                  'settings.profile.changePassword.otpRateLimited'.tr();
              _errorCode = errorCode;
            });
          } else {
            context.showSnackBar(
              message:
                  state.errorMessage ?? 'auth.errors.resetPasswordFailed'.tr(),
              type: SnackBarType.error,
            );
          }
        }
        if (state.status == AuthStatus.error && _step == 1) {
          context.showSnackBar(
            message:
                state.errorMessage ?? 'auth.errors.requestPasswordResetFailed'.tr(),
            type: SnackBarType.error,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('settings.profile.changePassword.title'.tr()),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (prev, curr) => prev.status != curr.status,
          builder: (context, state) {
            final isLoading = state.status == AuthStatus.loading;

            return ResponsiveLayout(
              mobile: _buildContent(context, theme, brightness, isLoading),
              tablet: Center(
                child: DashboardCard(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: _buildForm(context, theme, brightness, isLoading),
                    ),
                  ),
                ),
              ),
              desktop: Center(
                child: DashboardCard(
                  padding: const EdgeInsets.all(48),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: _buildForm(context, theme, brightness, isLoading),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ThemeData theme,
    Brightness brightness,
    bool isLoading,
  ) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _buildForm(context, theme, brightness, isLoading),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    ThemeData theme,
    Brightness brightness,
    bool isLoading,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_step == 1) ...[
          Text(
            'settings.profile.changePassword.step1Description'.tr(),
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.secondaryTextColor(brightness),
            ),
          ),
          const Gap(8),
          Text(
            widget.email,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.successTextColor(brightness),
            ),
          ),
          const Gap(24),
          FilledButton(
            onPressed: isLoading ? null : _requestOtp,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.neutral),
                    ),
                  )
                : Text(
                    'settings.profile.changePassword.sendCode'.tr(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ] else ...[
          Text(
            widget.email,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.successTextColor(brightness),
            ),
          ),
          const Gap(8),
          Text(
            'settings.profile.changePassword.step2Description'.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.secondaryTextColor(brightness),
            ),
          ),
          const Gap(24),
          OtpInput(
            controller: _otpController,
            enabled: !isLoading,
            errorText: _getOtpErrorMessage(),
            onCompleted: (_) => _resetPassword(),
          ),
          const Gap(24),
          AppTextField(
            controller: _passwordController,
            enabled: !isLoading,
            obscureText: !_isPasswordVisible,
            textInputAction: TextInputAction.next,
            labelText: 'auth.resetPassword.newPassword'.tr(),
            hintText: 'auth.resetPassword.newPasswordHint'.tr(),
            prefixIcon: SvgIconWidget(
              svgPath: CoinAlarmIcons.lock,
              color: AppColors.secondaryTextColor(brightness),
            ),
            suffixIcon: IconButton(
              icon: SvgIconWidget(
                svgPath: _isPasswordVisible
                    ? CoinAlarmIcons.eye
                    : CoinAlarmIcons.eyeOff,
                color: AppColors.tertiaryTextColor(brightness),
              ),
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _PasswordRequirement(
                  text: 'auth.register.passwordRequirementMinLength'.tr(),
                  isValid: _hasMinLength,
                ),
                _PasswordRequirement(
                  text: 'auth.register.passwordRequirementLetters'.tr(),
                  isValid: _hasUppercase && _hasLowercase,
                ),
                _PasswordRequirement(
                  text: 'auth.register.passwordRequirementNumber'.tr(),
                  isValid: _hasNumber,
                ),
              ],
            ),
          ),
          const Gap(16),
          AppTextField(
            controller: _confirmPasswordController,
            enabled: !isLoading,
            obscureText: !_isConfirmPasswordVisible,
            textInputAction: TextInputAction.done,
            labelText: 'auth.register.confirmPassword'.tr(),
            hintText: 'auth.register.confirmPasswordHint'.tr(),
            prefixIcon: SvgIconWidget(
              svgPath: CoinAlarmIcons.lock,
              color: AppColors.secondaryTextColor(brightness),
            ),
            suffixIcon: IconButton(
              icon: SvgIconWidget(
                svgPath: _isConfirmPasswordVisible
                    ? CoinAlarmIcons.eye
                    : CoinAlarmIcons.eyeOff,
                color: AppColors.tertiaryTextColor(brightness),
              ),
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() {
                        _isConfirmPasswordVisible =
                            !_isConfirmPasswordVisible;
                      });
                    },
            ),
          ),
          const Gap(24),
          FilledButton(
            onPressed: isLoading ? null : _resetPassword,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.neutral),
                    ),
                  )
                : Text(
                    'auth.resetPassword.button'.tr(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          const Gap(12),
          TextButton(
            onPressed:
                _resendCountdown > 0 || _isResending ? null : _resendOtp,
            child: _resendCountdown > 0
                ? Text(
                    'settings.profile.changePassword.resendIn'
                        .tr(namedArgs: {
                      'time': _formatCountdown(_resendCountdown),
                    }),
                  )
                : Text(
                    'settings.profile.changePassword.resend'.tr(),
                  ),
          ),
        ],
      ],
    );
  }
}

class _PasswordRequirement extends StatelessWidget {
  const _PasswordRequirement({
    required this.text,
    required this.isValid,
  });

  final String text;
  final bool isValid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isValid
        ? AppColors.selectedItemColor(theme.brightness)
        : AppColors.neutralColor600(theme.brightness);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: isValid
            ? AppColors.selectedItemColor(theme.brightness).withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isValid ? Icons.check_circle : Icons.circle_outlined,
            color: color,
            size: 14,
          ),
          const Gap(6),
          Text(
            text,
            style: theme.textTheme.labelSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
