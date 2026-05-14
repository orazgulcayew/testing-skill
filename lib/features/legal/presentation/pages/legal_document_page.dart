import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/core/presentation/widgets/responsive_layout.dart';
import 'package:coinalarm/core/presentation/widgets/states_widgets.dart';
import 'package:coinalarm/core/service_locator.dart';
import 'package:coinalarm/features/legal/data/repositories/legal_repository.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

class LegalDocumentPage extends StatefulWidget {
  final String slug;

  const LegalDocumentPage({
    super.key,
    required this.slug,
  });

  @override
  State<LegalDocumentPage> createState() => _LegalDocumentPageState();
}

class _LegalDocumentPageState extends State<LegalDocumentPage> {
  late final LegalRepository _repository;
  bool _isLoading = true;
  String? _errorMessage;
  String? _title;
  String? _content;

  @override
  void initState() {
    super.initState();
    _repository = getIt<LegalRepository>();
    _loadDocument();
  }

  Future<void> _loadDocument() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _repository.getLegalDocument(widget.slug);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response.success && response.data != null) {
          _title = response.data!.title;
          _content = response.data!.content;
        } else {
          _errorMessage = response.message ??
              'legal.documentPage.failedToLoadDocument'.tr();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_title ?? 'legal.documentPage.loading'.tr()),
      ),
      body: ResponsiveLayout(
        mobile: _buildMobileLayout(context, brightness, theme),
        tablet: _buildTabletLayout(context, brightness, theme),
        desktop: _buildDesktopLayout(context, brightness, theme),
      ),
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    Brightness brightness,
    ThemeData theme,
  ) {
    return _buildContent(context, brightness, theme);
  }

  Widget _buildTabletLayout(
    BuildContext context,
    Brightness brightness,
    ThemeData theme,
  ) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: _buildContent(context, brightness, theme),
      ),
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    Brightness brightness,
    ThemeData theme,
  ) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: _buildContent(context, brightness, theme),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    Brightness brightness,
    ThemeData theme,
  ) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return ErrorStateWidget(
        title: 'legal.documentPage.errorLoadingDocument'.tr(),
        message: _errorMessage!,
        onRetry: () {
          _loadDocument();
        },
      );
    }

    if (_content == null) {
      return Center(
        child: Text(
          'legal.documentPage.documentNotFound'.tr(),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.secondaryTextColor(brightness),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Html(
        data: _content!,
        style: {
          'body': Style(
            margin: Margins.zero,
            padding: HtmlPaddings.zero,
            color: AppColors.primaryTextColor(brightness),
            fontSize: FontSize(theme.textTheme.bodyMedium?.fontSize ?? 16),
            lineHeight: const LineHeight(1.6),
          ),
          'h1': Style(
            color: AppColors.primaryTextColor(brightness),
            fontSize: FontSize(theme.textTheme.headlineMedium?.fontSize ?? 28),
            fontWeight: FontWeight.bold,
            margin: Margins.only(bottom: 16, top: 24),
          ),
          'h2': Style(
            color: AppColors.primaryTextColor(brightness),
            fontSize: FontSize(theme.textTheme.titleLarge?.fontSize ?? 24),
            fontWeight: FontWeight.bold,
            margin: Margins.only(bottom: 12, top: 20),
          ),
          'h3': Style(
            color: AppColors.primaryTextColor(brightness),
            fontSize: FontSize(theme.textTheme.titleMedium?.fontSize ?? 20),
            fontWeight: FontWeight.w600,
            margin: Margins.only(bottom: 10, top: 16),
          ),
          'p': Style(
            color: AppColors.primaryTextColor(brightness),
            fontSize: FontSize(theme.textTheme.bodyMedium?.fontSize ?? 16),
            lineHeight: const LineHeight(1.6),
            margin: Margins.only(bottom: 12),
          ),
          'strong': Style(
            color: AppColors.primaryTextColor(brightness),
            fontWeight: FontWeight.bold,
          ),
          'hr': Style(
            border: Border(
              bottom: BorderSide(
                color: AppColors.dividerColor(brightness),
                width: 1,
              ),
            ),
            margin: Margins.symmetric(vertical: 16),
          ),
          'ul': Style(
            margin: Margins.only(left: 20, bottom: 12),
          ),
          'ol': Style(
            margin: Margins.only(left: 20, bottom: 12),
          ),
          'li': Style(
            color: AppColors.primaryTextColor(brightness),
            fontSize: FontSize(theme.textTheme.bodyMedium?.fontSize ?? 16),
            lineHeight: const LineHeight(1.6),
            margin: Margins.only(bottom: 8),
          ),
          'a': Style(
            color: AppColors.primaryColor(brightness),
            textDecoration: TextDecoration.underline,
          ),
        },
      ),
    );
  }
}
