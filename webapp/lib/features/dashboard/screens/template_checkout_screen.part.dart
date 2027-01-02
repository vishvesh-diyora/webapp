part of 'category_detail_screen.dart';

class TemplateCheckoutScreen extends StatefulWidget {
  const TemplateCheckoutScreen({
    required this.categoryType,
    required this.document,
    required this.templateName,
    this.pendingOrderId,
    this.primaryActionLabel = 'Place Order',
  });

  final int categoryType;
  final WebsiteDocument document;
  final String templateName;
  final String? pendingOrderId;
  final String primaryActionLabel;

  @override
  State<TemplateCheckoutScreen> createState() => _TemplateCheckoutScreenState();
}

class _TemplateCheckoutScreenState extends State<TemplateCheckoutScreen> {
  _PreviewMode _selectedMode = _PreviewMode.mobile;
  bool _isSubmitting = false;

  String get _categoryTitle => CategoryType.homeTitle(widget.categoryType);

  Future<void> _confirmDeletePending() async {
    final id = widget.pendingOrderId;
    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove pending order?'),
        content: const Text('Remove this pending website from your list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    context.read<MyWebsitesBloc>().add(PendingWebsiteDeleted(id));
    Navigator.of(context).pop();
  }

  Future<void> _onPrimaryAction() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      context.read<MyWebsitesBloc>().add(
        PendingWebsitePlaced(
          categoryType: widget.categoryType,
          templateType: widget.document.templateType,
          categoryTitle: _categoryTitle,
          templateName: widget.templateName,
          existingId: widget.pendingOrderId,
        ),
      );

      final opened = await openTemplateOrderWhatsApp(
        categoryTitle: _categoryTitle,
        templateName: widget.templateName,
        templateNumber: widget.document.templateType,
      );

      if (!mounted) return;

      if (!opened) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open WhatsApp.')),
        );
      } else if (widget.pendingOrderId == null) {
        DashboardNavigationScope.of(context).openSitesTab(
          snackBarMessage:
              'Pending website saved. Our team will contact you for confirmation.',
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder sent on WhatsApp.')),
        );
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
          document: widget.document,
          compact: compact,
          mobileProfileLayout: mobileProfileLayout,
        ),
      ),
    );
  }

  Widget _buildPreview(_PreviewMode mode, BoxConstraints constraints) {
    final content = CategoryTemplatePreviewContent(
      key: ValueKey(widget.document.templateType),
      document: widget.document,
      compact: mode == _PreviewMode.mobile,
      mobileProfileLayout: mode == _PreviewMode.mobile,
    );

    final screenBg = PreviewScreenBackground.forTemplate(
      widget.document,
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
    final document = ExportDocumentResolver.ensureFullContent(widget.document);

    final previewSection = _DevicePreviewSection(
      selectedMode: selectedMode,
      onModeChanged: (mode) => setState(() => _selectedMode = mode),
      onFullscreenTap: () => _openFullscreenPreview(context, selectedMode),
      previewBuilder: (previewConstraints) =>
          _buildPreview(selectedMode, previewConstraints),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFEEF2FF),
      appBar: AppBar(
        elevation: 0.5,
        scrolledUnderElevation: 0.5,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: const Color(0xFF0F172A),
        title: const Text(
          'Checkout',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: Color(0xFF0F172A),
          ),
        ),
        actions: [
          if (widget.pendingOrderId != null)
            IconButton(
              tooltip: 'Remove',
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Color(0xFFEF4444),
                size: 22,
              ),
              onPressed: _confirmDeletePending,
            ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isPortraitLayout =
                constraints.maxWidth < constraints.maxHeight;
            final content = _CheckoutStepHeader(
              child: isPortraitLayout
                  ? _buildPortraitCheckout(previewSection: previewSection)
                  : Row(
                      children: [
                        Expanded(flex: 3, child: previewSection),
                        Expanded(
                          flex: 1,
                          child: _PlaceOrderPanel(
                            categoryTitle: _categoryTitle,
                            templateName: widget.templateName,
                            templateNumber: document.templateType,
                            actionLabel: widget.primaryActionLabel,
                            isLoading: _isSubmitting,
                            onAction: _onPrimaryAction,
                          ),
                        ),
                      ],
                    ),
            );
            return content;
          },
        ),
      ),
    );
  }

  Widget _buildPortraitCheckout({required Widget previewSection}) {
    final document = ExportDocumentResolver.ensureFullContent(widget.document);
    final orderPanel = _PlaceOrderPanel(
      categoryTitle: _categoryTitle,
      templateName: widget.templateName,
      templateNumber: document.templateType,
      actionLabel: widget.primaryActionLabel,
      isLoading: _isSubmitting,
      onAction: _onPrimaryAction,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 3, child: previewSection),
        Expanded(
          flex: 1,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: orderPanel,
          ),
        ),
      ],
    );
  }
}

class _CheckoutStepHeader extends StatelessWidget {
  const _CheckoutStepHeader({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            'Review & place order',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              color: Colors.indigo.shade700,
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class _PlaceOrderPanel extends StatelessWidget {
  const _PlaceOrderPanel({
    required this.categoryTitle,
    required this.templateName,
    required this.templateNumber,
    required this.actionLabel,
    required this.isLoading,
    required this.onAction,
  });

  final String categoryTitle;
  final String templateName;
  final int templateNumber;
  final String actionLabel;
  final bool isLoading;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFCFDFF).withValues(alpha: 0.98),
        border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              categoryTitle,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Name: $templateName · Type: $templateNumber',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                height: 1.35,
              ),
            ),
            const Spacer(),
            const Text(
              'Send this layout to us on WhatsApp to place your order. '
              'We will confirm and help you go live.',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                height: 1.4,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 14),
            FullWidthGradientButton(
              label: actionLabel,
              isLoading: isLoading,
              onTap: onAction,
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
