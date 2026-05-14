import 'dart:async';

import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/extensions/size_extenstion.dart';
import 'package:coinalarm/core/extensions/snackbar_extension.dart';
import 'package:coinalarm/core/presentation/widgets/confirmation_dialog.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:coinalarm/features/auth/presentation/widgets/otp_input.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

class DeleteAccountDialog {
  static Future<void> show(BuildContext context) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'settings.dialogs.deleteAccount.title'.tr(),
      message: 'settings.dialogs.deleteAccount.message'.tr(),
      yesText: 'settings.dialogs.deleteAccount.continueButton'.tr(),
      noText: 'settings.dialogs.deleteAccount.cancelButton'.tr(),
      isDestructive: true,
    );

    if (confirmed && context.mounted) {
      context.read<AuthBloc>().add(const AuthRequestDeleteAccountRequested());
    }
  }
}

class DeleteAccountOtpDialog extends StatefulWidget {
  final String userEmail;

  const DeleteAccountOtpDialog({super.key, required this.userEmail});

  static Future<void> show(BuildContext context, String userEmail) async {
    if (context.isMobile) {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: AppColors.surfaceColor(Theme.of(context).brightness),
        builder: (context) => DeleteAccountOtpDialog(userEmail: userEmail),
      );
    } else {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => DeleteAccountOtpDialog(userEmail: userEmail),
      );
    }
  }

  @override
  State<DeleteAccountOtpDialog> createState() => _DeleteAccountOtpDialogState();
}

class _DeleteAccountOtpDialogState extends State<DeleteAccountOtpDialog> {
  final _otpController = TextEditingController();
  Timer? _resendTimer;
  int _resendCountdown = 0;
  bool _isResending = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _otpController.dispose();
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

  void _submit() {
    final otp = _otpController.text;
    setState(() => _errorMessage = null);

    if (otp.length != 5) {
      setState(() =>
          _errorMessage = 'settings.dialogs.deleteAccount.invalidOtp'.tr());
      return;
    }

    context.read<AuthBloc>().add(AuthDeleteAccountRequested(otp: otp));
  }

  void _resendOtp() {
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });
    context.read<AuthBloc>().add(const AuthRequestDeleteAccountRequested());
    _startResendTimer();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.unauthenticated) {
          if (context.mounted) {
            Navigator.of(context).pop();
            context.go('/login');
          }
        }
        if (state.status == AuthStatus.error) {
          setState(() => _errorMessage = state.errorMessage);
        }
        if (state.status == AuthStatus.deleteAccountOtpSent && _isResending) {
          setState(() => _isResending = false);
          context.showSnackBar(
            message: 'settings.dialogs.deleteAccount.otpSent'.tr(),
            type: SnackBarType.success,
          );
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (prev, curr) => prev.status != curr.status,
        builder: (context, state) {
          final isLoading = state.status == AuthStatus.loading;

          return Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceColor(brightness),
              borderRadius: context.isMobile
                  ? const BorderRadius.vertical(top: Radius.circular(24))
                  : BorderRadius.circular(16),
            ),
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              bottom: 24 + MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'settings.dialogs.deleteAccount.otpTitle'.tr(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryTextColor(brightness),
                      ),
                    ),
                    IconButton(
                      onPressed:
                          isLoading ? null : () => Navigator.of(context).pop(),
                      icon: SvgIconWidget(
                        svgPath: CoinAlarmIcons.close,
                        color: AppColors.iconColor(brightness),
                      ),
                    ),
                  ],
                ),
                const Gap(8),
                Text(
                  widget.userEmail,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.successTextColor(brightness),
                  ),
                ),
                const Gap(8),
                Text(
                  'settings.dialogs.deleteAccount.otpMessage'.tr(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryTextColor(brightness),
                  ),
                ),
                const Gap(24),
                OtpInput(
                  controller: _otpController,
                  enabled: !isLoading,
                  errorText: _errorMessage,
                  onCompleted: (_) => _submit(),
                ),
                const Gap(24),
                FilledButton(
                  onPressed: isLoading ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: AppColors.neutral,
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
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.neutral),
                          ),
                        )
                      : Text(
                          'settings.dialogs.deleteAccount.confirmDelete'.tr(),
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
                          'settings.dialogs.deleteAccount.resendIn'
                              .tr(namedArgs: {
                            'time': _formatCountdown(_resendCountdown),
                          }),
                        )
                      : Text('settings.dialogs.deleteAccount.resend'.tr()),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
