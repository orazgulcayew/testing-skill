import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/extensions/size_extenstion.dart';
import 'package:coinalarm/core/extensions/snackbar_extension.dart';
import 'package:coinalarm/core/presentation/widgets/app_text_field.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/features/auth/data/models/user.dart';
import 'package:coinalarm/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class EditProfileSheet extends StatefulWidget {
  final User user;

  const EditProfileSheet({super.key, required this.user});

  static Future<void> show(BuildContext context, User user) async {
    if (context.isMobile) {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: AppColors.surfaceColor(Theme.of(context).brightness),
        builder: (context) => EditProfileSheet(user: user),
      );
    } else {
      await showDialog(
        context: context,
        builder: (context) => Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: EditProfileSheet(user: user),
          ),
        ),
      );
    }
  }

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _displayNameController;
  late final TextEditingController _avatarUrlController;

  @override
  void initState() {
    super.initState();
    _displayNameController =
        TextEditingController(text: widget.user.displayName);
    _avatarUrlController =
        TextEditingController(text: widget.user.avatarUrl ?? '');
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _avatarUrlController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final displayName = _displayNameController.text.trim();
      final avatarUrl = _avatarUrlController.text.trim();
      final hasChanges = displayName != widget.user.displayName ||
          (avatarUrl.isNotEmpty
              ? avatarUrl != (widget.user.avatarUrl ?? '')
              : widget.user.avatarUrl != null);

      if (!hasChanges) {
        if (context.isMobile) {
          Navigator.of(context).pop();
        } else {
          Navigator.of(context).pop();
        }
        return;
      }

      context.read<AuthBloc>().add(AuthProfileUpdateRequested(
            displayName: displayName,
            avatarUrl: avatarUrl.isNotEmpty ? avatarUrl : null,
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          context.showSnackBar(
            message: 'settings.profile.editSuccess'.tr(),
            type: SnackBarType.success,
          );
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        }
        if (state.status == AuthStatus.error) {
          context.showSnackBar(
            message: state.errorMessage ?? 'settings.profile.editError'.tr(),
            type: SnackBarType.error,
          );
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (prev, curr) =>
            prev.status != curr.status || prev.user != curr.user,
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
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'settings.profile.editTitle'.tr(),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryTextColor(brightness),
                        ),
                      ),
                      IconButton(
                        onPressed: isLoading
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: SvgIconWidget(
                          svgPath: CoinAlarmIcons.close,
                          color: AppColors.iconColor(brightness),
                        ),
                      ),
                    ],
                  ),
                  const Gap(24),
                  AppTextField(
                    controller: _displayNameController,
                    enabled: !isLoading,
                    labelText: 'settings.profile.displayName'.tr(),
                    hintText: 'settings.profile.displayNameHint'.tr(),
                    prefixIcon: SvgIconWidget(
                      svgPath: CoinAlarmIcons.user,
                      color: AppColors.secondaryTextColor(brightness),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'auth.validation.displayNameRequired'.tr();
                      }
                      if (value.trim().length > 50) {
                        return 'settings.profile.displayNameTooLong'.tr();
                      }
                      return null;
                    },
                    textInputAction: TextInputAction.next,
                  ),
                  // const Gap(16),
                  // AppTextField(
                  //   controller: _avatarUrlController,
                  //   enabled: !isLoading,
                  //   labelText: 'settings.profile.avatarUrl'.tr(),
                  //   hintText: 'settings.profile.avatarUrlHint'.tr(),
                  //   keyboardType: TextInputType.url,
                  //   prefixIcon: SvgIconWidget(
                  //     svgPath: CoinAlarmIcons.link,
                  //     color: AppColors.secondaryTextColor(brightness),
                  //   ),
                  //   textInputAction: TextInputAction.done,
                  // ),
                  const Gap(32),
                  FilledButton(
                    onPressed: isLoading ? null : _submit,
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
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.neutral),
                            ),
                          )
                        : Text(
                            'settings.profile.save'.tr(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
