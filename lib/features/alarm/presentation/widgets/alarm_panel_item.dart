import 'package:cached_network_image/cached_network_image.dart';
import 'package:coinalarm/config/constants/drawing_icons.dart';
import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/config/utils/app_date_formatting.dart';
import 'package:coinalarm/core/presentation/widgets/svg_icon_widget.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/features/home/presentation/widgets/dashboard_newly_added_tickers_table.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../data/models/alarm.dart';
import '../bloc/alarm_bloc.dart';

class AlarmPanelItem extends StatefulWidget {
  final Alarm alarm;
  final Function(Alarm)? onTap;

  const AlarmPanelItem({
    super.key,
    required this.alarm,
    this.onTap,
  });

  @override
  State<AlarmPanelItem> createState() => _AlarmPanelItemState();
}

class _AlarmPanelItemState extends State<AlarmPanelItem> {
  void _handleDelete() {
    context.read<AlarmBloc>().add(DeleteAlarm(widget.alarm.id));
  }

  String _getTriggerTypeLabel(String triggerType) {
    switch (triggerType) {
      case 'crossing':
        return 'alarm.triggerTypes.crossing'.tr();
      case 'crossing_up':
        return 'alarm.triggerTypes.crossingUp'.tr();
      case 'crossing_down':
        return 'alarm.triggerTypes.crossingDown'.tr();
      default:
        return triggerType;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onTap != null ? () => widget.onTap!(widget.alarm) : null,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppColors.dividerColor(theme.brightness),
                width: 1,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Main content - expands to fill available space
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Row 1: Symbol, Category, Price
                      Row(
                        children: [
                          ClipOval(
                              child: CachedNetworkImage(
                            imageUrl: widget.alarm.ticker?.iconUrl ?? '',
                            width: 16,
                            height: 16,
                            placeholder: (context, url) => InitialsPlaceholder(
                                theme: theme,
                                base: widget.alarm.ticker?.symbol ?? '',
                                size: 16),
                            errorWidget: (context, url, error) =>
                                InitialsPlaceholder(
                                    theme: theme,
                                    base: widget.alarm.ticker?.symbol ?? '',
                                    size: 16),
                          )),
                          const Gap(4),
                          Flexible(
                            flex: 1,
                            child: Text(
                              widget.alarm.ticker?.symbol ?? '',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Gap(6),
                          Flexible(
                            flex: 1,
                            child: Text(
                              widget.alarm.price.toStringAsFixed(
                                  widget.alarm.ticker?.precision ?? 0),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.primaryColorInverse(
                                    theme.brightness),
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const Gap(3),
                      // Row 2: Trigger type and date
                      Row(
                        children: [
                          Flexible(
                            flex: 1,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.marketCategoryBackgroundColor(
                                  theme.brightness,
                                  category:
                                      widget.alarm.ticker?.marketCategory ??
                                          MarketCategory.futures,
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: Text(
                                widget.alarm.ticker?.marketCategory.value
                                        .toUpperCase() ??
                                    MarketCategory.futures.value.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.marketCategoryTextColor(
                                    theme.brightness,
                                    category:
                                        widget.alarm.ticker?.marketCategory ??
                                            MarketCategory.futures,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Gap(4),
                          Text(
                            _getTriggerTypeLabel(widget.alarm.triggerType),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.secondaryTextColor(
                                  theme.brightness),
                              fontSize: 11,
                            ),
                          ),
                          const Gap(4),
                          Text(
                            '•',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.secondaryTextColor(
                                  theme.brightness),
                              fontSize: 11,
                            ),
                          ),
                          const Gap(4),
                          Flexible(
                            child: Text(
                              widget.alarm.lastTriggeredAt != null
                                  ? AppDateFormatting.formatDateMonthHourMinute(
                                      widget.alarm.lastTriggeredAt!,
                                      locale: context.locale.toString(),
                                    )
                                  : AppDateFormatting.formatDateMonthHourMinute(
                                      widget.alarm.createdAt,
                                      locale: context.locale.toString(),
                                    ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.secondaryTextColor(
                                    theme.brightness),
                                fontSize: 11,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Gap(8),
                // Actions column - fixed width
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Transform.scale(
                      scale: 0.7,
                      child: Switch.adaptive(
                        value: widget.alarm.isActive,
                        onChanged: (value) {
                          context.read<AlarmBloc>().add(
                                ToggleAlarm(widget.alarm.id, value),
                              );
                        },
                      ),
                    ),
                    const Gap(2),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _handleDelete,
                        borderRadius: BorderRadius.circular(3),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: SvgIconWidget(
                            svgPath: CoinAlarmIcons.deleteFill,
                            color: AppColors.errorColor(theme.brightness),
                            size: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
