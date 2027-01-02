import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webapp/core/domain/category_type.dart';
import 'package:webapp/features/dashboard/dashboard_navigation.dart';
import 'package:webapp/features/dashboard/widgets/gradient_pill_button.dart';
import 'package:webapp/features/dashboard/widgets/full_width_gradient_button.dart';
import 'package:webapp/features/dashboard/widgets/slide_push_route.dart';
import 'package:webapp/features/website/domain/template_order_whatsapp.dart';
import 'package:webapp/features/website/presentation/bloc/my_websites_bloc.dart';
import 'package:webapp/features/dashboard/data/category_templates_data.dart';
import 'package:webapp/features/dashboard/widgets/category_template_preview_content.dart';
import 'package:webapp/features/dashboard/widgets/portfolio/portfolio_screen_background.dart';
import 'package:webapp/features/dashboard/widgets/preview_device_frame.dart';
import 'package:webapp/features/dashboard/widgets/template_selection_panel.dart';
import 'package:webapp/features/website/domain/entities/website_document.dart';
import 'package:webapp/features/export/export_document_resolver.dart';
import 'package:webapp/features/export/static_site_exporter.dart';
import 'package:webapp/features/dashboard/screens/template_fullscreen_preview_screen.dart';

part 'template_checkout_screen.part.dart';

enum _PreviewMode { mobile, tablet, web }

/// “Choose Website Layout” panel — share of body height (portrait) / width (landscape).
const _templateSelectorScreenFraction = 0.25;

/// Category detail with device preview and responsive detail panel.
class CategoryDetailScreen extends StatefulWidget {
  const CategoryDetailScreen({
    super.key,
    required this.categoryType,
    this.initialDocument,
  });

  final int categoryType;
  final WebsiteDocument? initialDocument;

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  _PreviewMode _selectedMode = _PreviewMode.mobile;
  bool _isSaving = false;
  late WebsiteDocument _selectedDocument;
  late List<TemplateDefinition> _templateDefinitions;
  late int _selectedTemplateType;

  @override
  void initState() {
    super.initState();
    _templateDefinitions = CategoryTemplatesData.templatesForCategory(widget.categoryType);
    if (widget.initialDocument != null) {
      _selectedDocument =
          ExportDocumentResolver.ensureFullContent(widget.initialDocument!);
      _selectedTemplateType = _selectedDocument.templateType;
    } else {
      final first = _templateDefinitions.firstOrNull;
      _selectedTemplateType = first?.templateType ?? 1;
      _selectedDocument = first?.toDocument() ??
          CategoryTemplatesData.byType(widget.categoryType)!;
    }
  }

  void _selectTemplate(TemplateDefinition definition) {
    if (definition.templateType == _selectedTemplateType) return;
    setState(() {
      _selectedTemplateType = definition.templateType;
      _selectedDocument = definition.toDocument().copyWith(
        id: _selectedDocument.id,
        updatedAt: _selectedDocument.updatedAt,
      );
    });
  }

  void _openCheckout() {
    final definition = _templateDefinitions
        .where((t) => t.templateType == _selectedTemplateType)
        .firstOrNull;
    Navigator.of(context).push(
      slidePushRoute<void>(
        page: TemplateCheckoutScreen(
          categoryType: widget.categoryType,
          document: _selectedDocument,
          templateName: definition?.name ?? _selectedDocument.name,
        ),
      ),
    );
  }

  Future<void> _downloadSelectedTemplate() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final document = ExportDocumentResolver.ensureFullContent(
        _selectedDocument.copyWith(updatedAt: DateTime.now()),
      );
      final path = await StaticSiteExporter.exportAndDownload(document);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Website ZIP ready ($path). Upload the whole folder to your host.',
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not download: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _openFullscreenPreview(BuildContext context, _PreviewMode mode) {
    final (compact, mobileProfileLayout) = switch (mode) {
      _PreviewMode.mobile => (true, true),
      _PreviewMode.tablet => (false, false),
      _PreviewMode.web => (false, false),
    };
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => TemplateFullscreenPreviewScreen(
          document: _selectedDocument,
          compact: compact,
          mobileProfileLayout: mobileProfileLayout,
        ),
      ),
    );
  }

  Widget _buildPreview(_PreviewMode mode, BoxConstraints constraints) {
    final content = CategoryTemplatePreviewContent(
      key: ValueKey(_selectedDocument.templateType),
      document: _selectedDocument,
      compact: mode == _PreviewMode.mobile,
      mobileProfileLayout: mode == _PreviewMode.mobile,
    );

    final screenBg = PreviewScreenBackground.forTemplate(
      _selectedDocument,
      mobileProfileLayout: mode == _PreviewMode.mobile,
    );

    final (fitWidth, fitHeight, frame) = switch (mode) {
      _PreviewMode.mobile => (
          IPhonePreviewFrame.fitWidth,
          IPhonePreviewFrame.fitHeight,
          IPhonePreviewFrame(screenBackground: screenBg, child: content),
        ),
      _PreviewMode.tablet => (
          TabletPreviewFrame.fitWidth,
          TabletPreviewFrame.fitHeight,
          TabletPreviewFrame(screenBackground: screenBg, child: content),
        ),
      _PreviewMode.web => (
          DesktopPreviewFrame.fitWidth,
          DesktopPreviewFrame.fitHeight,
          DesktopPreviewFrame(screenBackground: screenBg, child: content),
        ),
    };

    return RepaintBoundary(
      child: _FittedDevicePreview(
        maxWidth: constraints.maxWidth,
        maxHeight: constraints.maxHeight,
        fitWidth: fitWidth,
        fitHeight: fitHeight,
        child: frame,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedMode = _selectedMode;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: const Color(0xFFF8FAFF).withValues(alpha: 0.92),
        surfaceTintColor: Colors.transparent,
        title: Text(
          CategoryType.homeTitle(widget.categoryType),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: Color(0xFF0F172A),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GradientPillButton(
              label: 'Download',
              icon: Icons.download_rounded,
              isLoading: _isSaving,
              onTap: _downloadSelectedTemplate,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GradientPillButton(
              label: 'Next',
              icon: Icons.arrow_forward_rounded,
              onTap: _openCheckout,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isPortraitLayout =
                constraints.maxWidth < constraints.maxHeight;

            final previewSection = _DevicePreviewSection(
              selectedMode: selectedMode,
              onModeChanged: (mode) => setState(() => _selectedMode = mode),
              onFullscreenTap: () => _openFullscreenPreview(context, selectedMode),
              previewBuilder: (previewConstraints) => _buildPreview(
                selectedMode,
                previewConstraints,
              ),
            );

            if (isPortraitLayout) {
              return _PortraitSelectorLayout(
                maxHeight: constraints.maxHeight,
                preview: previewSection,
                templateDefinitions: _templateDefinitions,
                selectedTemplateType: _selectedTemplateType,
                onTemplateSelected: _selectTemplate,
              );
            }

            return Row(
              children: [
                Expanded(flex: 3, child: previewSection),
                Expanded(
                  flex: 1,
                  child: _CategoryDetailPanel(
                    templateDefinitions: _templateDefinitions,
                    selectedTemplateType: _selectedTemplateType,
                    onTemplateSelected: _selectTemplate,
                    isBottomSheet: false,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PortraitSelectorLayout extends StatelessWidget {
  const _PortraitSelectorLayout({
    required this.maxHeight,
    required this.preview,
    required this.templateDefinitions,
    required this.selectedTemplateType,
    required this.onTemplateSelected,
  });

  final double maxHeight;
  final Widget preview;
  final List<TemplateDefinition> templateDefinitions;
  final int selectedTemplateType;
  final ValueChanged<TemplateDefinition> onTemplateSelected;

  @override
  Widget build(BuildContext context) {
    final sheetHeight = maxHeight * _templateSelectorScreenFraction;

    return Column(
      children: [
        Expanded(child: preview),
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: SizedBox(
            height: sheetHeight,
            child: _CategoryDetailPanel(
              templateDefinitions: templateDefinitions,
              selectedTemplateType: selectedTemplateType,
              onTemplateSelected: onTemplateSelected,
              isBottomSheet: true,
            ),
          ),
        ),
      ],
    );
  }
}

class _DevicePreviewSection extends StatelessWidget {
  const _DevicePreviewSection({
    required this.selectedMode,
    required this.onModeChanged,
    required this.onFullscreenTap,
    required this.previewBuilder,
  });

  final _PreviewMode selectedMode;
  final ValueChanged<_PreviewMode> onModeChanged;
  final VoidCallback onFullscreenTap;
  final Widget Function(BoxConstraints constraints) previewBuilder;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
            child: LayoutBuilder(
              builder: (context, constraints) => previewBuilder(constraints),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
          child: Center(
            child: _PreviewViewportToolbar(
              selectedMode: selectedMode,
              onModeChanged: onModeChanged,
              onFullscreenTap: onFullscreenTap,
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryDetailPanel extends StatelessWidget {
  const _CategoryDetailPanel({
    required this.templateDefinitions,
    required this.selectedTemplateType,
    required this.onTemplateSelected,
    required this.isBottomSheet,
  });

  final List<TemplateDefinition> templateDefinitions;
  final int selectedTemplateType;
  final ValueChanged<TemplateDefinition> onTemplateSelected;
  final bool isBottomSheet;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFCFDFF).withValues(alpha: 0.98),
        border: Border(
          top: isBottomSheet
              ? const BorderSide(color: Color(0xFFE2E8F0))
              : BorderSide.none,
          left: isBottomSheet
              ? BorderSide.none
              : const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        borderRadius: isBottomSheet
            ? const BorderRadius.vertical(top: Radius.circular(20))
            : BorderRadius.zero,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.06),
            blurRadius: 20,
            offset: isBottomSheet ? const Offset(0, -6) : const Offset(-6, 0),
          ),
        ],
      ),
      child: TemplateSelectionPanel(
        templates: templateDefinitions,
        selectedTemplateType: selectedTemplateType,
        onSelected: onTemplateSelected,
        isMobileLayout: isBottomSheet,
      ),
    );
  }
}

class _PreviewViewportToolbar extends StatelessWidget {
  const _PreviewViewportToolbar({
    required this.selectedMode,
    required this.onModeChanged,
    required this.onFullscreenTap,
  });

  static const _outerRadius = 28.0;
  static const _innerRadius = 22.0;
  static const _barHeight = 46.0;

  final _PreviewMode selectedMode;
  final ValueChanged<_PreviewMode> onModeChanged;
  final VoidCallback onFullscreenTap;

  static const _modes = [
    _PreviewMode.mobile,
    _PreviewMode.tablet,
    _PreviewMode.web,
  ];

  static IconData _iconFor(_PreviewMode mode) => switch (mode) {
        _PreviewMode.mobile => Icons.phone_iphone_rounded,
        _PreviewMode.tablet => Icons.tablet_mac_rounded,
        _PreviewMode.web => Icons.desktop_windows_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_outerRadius),
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE8ECF4)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: _barHeight,
              width: 228,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(_innerRadius),
              ),
              child: Row(
                children: [
                  for (final mode in _modes) ...[
                    Expanded(
                      child: _PreviewModeChip(
                        icon: _iconFor(mode),
                        selected: mode == selectedMode,
                        onTap: () => onModeChanged(mode),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            _FullscreenPreviewButton(onTap: onFullscreenTap),
          ],
        ),
      ),
    );
  }
}

class _PreviewModeChip extends StatelessWidget {
  const _PreviewModeChip({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedScale(
          scale: selected ? 1.0 : 0.96,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: selected
                  ? const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.28),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: SizedBox(
              height: double.infinity,
              child: Icon(
                icon,
                size: 21,
                color: selected ? Colors.white : const Color(0xFF64748B),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FullscreenPreviewButton extends StatelessWidget {
  const _FullscreenPreviewButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Full screen preview',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF6366F1).withValues(alpha: 0.14),
                  const Color(0xFF8B5CF6).withValues(alpha: 0.22),
                ],
              ),
              border: Border.all(
                color: const Color(0xFF6366F1).withValues(alpha: 0.22),
              ),
            ),
            child: SizedBox(
              width: 48,
              height: _PreviewViewportToolbar._barHeight,
              child: const Icon(
                Icons.open_in_full_rounded,
                size: 21,
                color: Color(0xFF4F46E5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FittedDevicePreview extends StatelessWidget {
  const _FittedDevicePreview({
    required this.child,
    required this.maxWidth,
    required this.maxHeight,
    required this.fitWidth,
    required this.fitHeight,
  });

  final Widget child;
  final double maxWidth;
  final double maxHeight;
  final double fitWidth;
  final double fitHeight;

  @override
  Widget build(BuildContext context) {
    if (maxWidth <= 0 || maxHeight <= 0) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: maxWidth,
      height: maxHeight,
      child: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          clipBehavior: Clip.none,
          child: SizedBox(
            width: fitWidth,
            height: fitHeight,
            child: child,
          ),
        ),
      ),
    );
  }
}
