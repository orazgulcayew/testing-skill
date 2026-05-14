import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/presentation/widgets/responsive_layout.dart';
import 'package:coinalarm/core/presentation/widgets/states_widgets.dart';
import 'package:coinalarm/core/service_locator.dart';
import 'package:coinalarm/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:coinalarm/features/auth/presentation/cubit/session_cubit.dart';
import 'package:coinalarm/features/settings/presentation/widgets/session_tile.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class SessionsPage extends StatefulWidget {
  const SessionsPage({super.key});

  @override
  State<SessionsPage> createState() => _SessionsPageState();
}

class _SessionsPageState extends State<SessionsPage> {
  late final SessionCubit _sessionCubit;

  @override
  void initState() {
    super.initState();
    _sessionCubit = getIt<SessionCubit>()..loadSessions();
  }

  @override
  void dispose() {
    _sessionCubit.close();
    super.dispose();
  }

  Future<void> _showRevokeConfirm(
    BuildContext context,
    String sessionId,
    bool isCurrentSession,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('settings.sessions.revokeConfirmTitle'.tr()),
        content: Text(
          isCurrentSession
              ? 'settings.sessions.revokeConfirmMessage'.tr()
              : 'settings.sessions.revokeConfirmMessageOther'.tr(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('settings.sessions.cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: Text('settings.sessions.revoke'.tr()),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await _sessionCubit.revokeSession(sessionId);
    }
  }

  Future<void> _showRevokeAllConfirm(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('settings.sessions.revokeAllConfirmTitle'.tr()),
        content: Text('settings.sessions.revokeAllConfirmMessage'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('settings.sessions.cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: Text('settings.sessions.revokeAll'.tr()),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await _sessionCubit.revokeAllOtherSessions();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _sessionCubit,
      child: BlocListener<SessionCubit, SessionState>(
        listener: (context, state) {
          if (state is SessionRevokedCurrent) {
            context.read<AuthBloc>().add(
                  AuthLogoutRequested(sessionId: state.sessionId),
                );
          }
          if (state is SessionError && state.sessions != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text('settings.sessions.title'.tr()),
          ),
          body: ResponsiveLayout(
            mobile: _buildMobileLayout(context),
            tablet: _buildTabletLayout(context),
            desktop: _buildDesktopLayout(context),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return _buildContent(context);
  }

  Widget _buildTabletLayout(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final currentDeviceId = _sessionCubit.currentDeviceId;

    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        if (state is SessionLoaded) {
          if (state.sessions.isEmpty) {
            return EmptyStateWidget(
              title: 'settings.sessions.emptyTitle'.tr(),
              description: 'settings.sessions.emptyDescription'.tr(),
              iconPath: CoinAlarmIcons.devices,
            );
          }

          return RefreshIndicator(
            color: AppColors.primaryColorInverse(Theme.of(context).brightness),
            onRefresh: () => _sessionCubit.loadSessions(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...state.sessions.map(
                  (session) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SessionTile(
                      session: session,
                      isCurrentSession: session.deviceId == currentDeviceId,
                      onRevoke: () => _showRevokeConfirm(
                        context,
                        session.id,
                        session.deviceId == currentDeviceId,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is SessionError && state.sessions != null) {
          final sessions = state.sessions!;
          final hasOtherSessions =
              sessions.any((s) => s.deviceId != currentDeviceId);

          return RefreshIndicator(
            color: AppColors.primaryColorInverse(Theme.of(context).brightness),
            onRefresh: () => _sessionCubit.loadSessions(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (hasOtherSessions) ...[
                  OutlinedButton.icon(
                    onPressed: () => _showRevokeAllConfirm(context),
                    icon: const Icon(Icons.logout),
                    label: Text('settings.sessions.revokeAll'.tr()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                  ),
                  const Gap(16),
                ],
                ...sessions.map(
                  (session) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SessionTile(
                      session: session,
                      isCurrentSession: session.deviceId == currentDeviceId,
                      onRevoke: () => _showRevokeConfirm(
                        context,
                        session.id,
                        session.deviceId == currentDeviceId,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (state is SessionError) {
          return ErrorStateWidget(
            title: 'settings.sessions.errorTitle'.tr(),
            message: state.message,
            onRetry: () => _sessionCubit.loadSessions(),
          );
        }

        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
