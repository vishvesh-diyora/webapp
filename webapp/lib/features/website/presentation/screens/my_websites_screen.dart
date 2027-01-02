import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webapp/core/constants/app_constants.dart';
import 'package:webapp/core/domain/category_type.dart';
import 'package:webapp/features/dashboard/dashboard_content_insets.dart';
import 'package:webapp/features/dashboard/widgets/dashboard_page_header.dart';
import 'package:webapp/features/dashboard/data/category_templates_data.dart';
import 'package:webapp/features/export/export_document_resolver.dart';
import 'package:webapp/features/website/domain/entities/hosted_site_link.dart';
import 'package:webapp/features/website/domain/entities/pending_website_order.dart';
import 'package:webapp/features/website/domain/entities/website_document.dart';
import 'package:webapp/features/website/domain/site_url_utils.dart';
import 'package:webapp/features/website/presentation/bloc/my_websites_bloc.dart';
import 'package:webapp/features/website/presentation/hosted_site_opener.dart';
import 'package:webapp/features/dashboard/screens/category_detail_screen.dart';
import 'package:webapp/features/dashboard/widgets/slide_push_route.dart';

class MyWebsitesScreen extends StatelessWidget {
  const MyWebsitesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyWebsitesBloc, MyWebsitesState>(
      builder: (context, state) {
        final gutter = AppConstants.dashboardHorizontalGutter;

        return SafeArea(
          child: RefreshIndicator(
            color: Theme.of(context).colorScheme.primary,
            onRefresh: () async {
              context.read<MyWebsitesBloc>().add(const MyWebsitesRequested());
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(gutter, 20, gutter, 4),
                    child: DashboardPageHeader(
                      title: 'Sites',
                      subtitle: _headerSubtitle(state),
                      trailing: _AddWebsiteTextButton(
                        onPressed: () => _showAddWebsiteSheet(context),
                      ),
                    ),
                  ),
                ),
                ..._contentSlivers(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _headerSubtitle(MyWebsitesState state) {
    if (state is MyWebsitesReady) {
      if (state.hostedSites.isEmpty &&
          state.websites.isEmpty &&
          state.pendingOrders.isEmpty) {
        return 'Add a live URL to open its admin panel from here.';
      }
      return _subtitle(state);
    }
    if (state is MyWebsitesFailure) {
      return 'Could not load your saved sites.';
    }
    return 'Saved live sites on this device.';
  }

  List<Widget> _contentSlivers(BuildContext context, MyWebsitesState state) {
    final gutter = AppConstants.dashboardHorizontalGutter;

    if (state is MyWebsitesLoading) {
      return const [
        SliverToBoxAdapter(
          child: SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      ];
    }
    if (state is MyWebsitesFailure) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(state.message, textAlign: TextAlign.center),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(
            bottom: DashboardContentInsets.scrollBottomClearance(context),
          ),
          sliver: const SliverToBoxAdapter(child: SizedBox.shrink()),
        ),
      ];
    }
    if (state is MyWebsitesReady) {
      final hasProjects = state.websites.isNotEmpty;
      final hasHosted = state.hostedSites.isNotEmpty;
      final hasPending = state.pendingOrders.isNotEmpty;

      if (!hasProjects && !hasHosted && !hasPending) {
        return [
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: _EmptyWebsitesPlaceholder()),
          ),
        ];
      }

      return [
        if (hasPending) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 10),
              child: Text(
                'PENDING WEBSITES',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              0,
              gutter,
              hasHosted || hasProjects
                  ? 8
                  : DashboardContentInsets.scrollBottomClearance(context),
            ),
            sliver: SliverList.separated(
              itemCount: state.pendingOrders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _PendingWebsiteTile(order: state.pendingOrders[index]),
            ),
          ),
        ],
        if (hasHosted) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 10),
              child: Text(
                'LIVE WEBSITES',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              0,
              gutter,
              hasProjects
                  ? 8
                  : DashboardContentInsets.scrollBottomClearance(context),
            ),
            sliver: SliverList.separated(
              itemCount: state.hostedSites.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _HostedSiteTile(site: state.hostedSites[index]),
            ),
          ),
        ],
        if (hasProjects) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 10),
              child: Text(
                'YOUR PROJECTS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              0,
              gutter,
              DashboardContentInsets.scrollBottomClearance(context),
            ),
            sliver: SliverList.separated(
              itemCount: state.websites.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _WebsiteTile(site: state.websites[index]),
            ),
          ),
        ],
      ];
    }
    return const [SliverToBoxAdapter(child: SizedBox.shrink())];
  }

  static String _subtitle(MyWebsitesReady state) {
    final parts = <String>[];
    if (state.pendingOrders.isNotEmpty) {
      parts.add(
        '${state.pendingOrders.length} pending',
      );
    }
    if (state.hostedSites.isNotEmpty) {
      parts.add(
        '${state.hostedSites.length} live ${state.hostedSites.length == 1 ? 'site' : 'sites'}',
      );
    }
    if (state.websites.isNotEmpty) {
      parts.add(
        '${state.websites.length} ${state.websites.length == 1 ? 'project' : 'projects'}',
      );
    }
    return parts.isEmpty
        ? 'Saved on this device.'
        : '${parts.join(' · ')} on this device.';
  }

  static Future<void> _showAddWebsiteSheet(BuildContext context) async {
    final bloc = context.read<MyWebsitesBloc>();
    final urlController = TextEditingController();
    String? errorText;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final bottom = MediaQuery.viewInsetsOf(context).bottom;
            return Padding(
              padding: EdgeInsets.only(bottom: bottom),
              child: Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF0EA5E9)],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.link_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Add website',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Paste your live site URL. It will save here in sites tab and from here you can open it in preview or admin panel.',
                      style: TextStyle(color: Color(0xFF64748B), height: 1.4),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 60,
                      child: TextField(
                        controller: urlController,
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: 'Website URL',
                          hintText: 'Add your website url here',
                          errorText: errorText,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 18,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: const BorderSide(
                              color: Color(0xFF6366F1),
                              width: 1.5,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: const BorderSide(
                              color: Color(0xFFEF4444),
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: const BorderSide(
                              color: Color(0xFFEF4444),
                              width: 1.5,
                            ),
                          ),
                        ),
                        onChanged: (_) {
                          if (errorText != null) {
                            setSheetState(() => errorText = null);
                          }
                        },
                        onSubmitted: (_) => _saveHostedSite(
                          bloc: bloc,
                          closeSheet: () => Navigator.pop(sheetContext),
                          url: urlController.text,
                          setError: (msg) => setSheetState(() => errorText = msg),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _saveHostedSite(
                            bloc: bloc,
                            closeSheet: () => Navigator.pop(sheetContext),
                            url: urlController.text,
                            setError: (msg) =>
                                setSheetState(() => errorText = msg),
                          ),
                          borderRadius: BorderRadius.circular(25),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF6366F1,
                                  ).withValues(alpha: 0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Text(
                                'Save website',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    urlController.dispose();
  }

  static void _saveHostedSite({
    required MyWebsitesBloc bloc,
    required VoidCallback closeSheet,
    required String url,
    required void Function(String) setError,
  }) {
    if (!isValidSiteUrlInput(url)) {
      setError('Enter a valid website address.');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    closeSheet();
    bloc.add(HostedSiteAdded(url: url));
  }
}

class _AddWebsiteTextButton extends StatelessWidget {
  const _AddWebsiteTextButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap:
            onPressed ?? () => MyWebsitesScreen._showAddWebsiteSheet(context),
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              '+ Add Website',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PendingWebsiteTile extends StatelessWidget {
  const _PendingWebsiteTile({required this.order});

  final PendingWebsiteOrder order;

  void _openCheckout(BuildContext context) {
    final document = CategoryTemplatesData.byTypeAndTemplateType(
      order.categoryType,
      order.templateType,
    );
    if (document == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Template not found for this order.')),
      );
      return;
    }
    Navigator.of(context).push(
      slidePushRoute<void>(
        page: TemplateCheckoutScreen(
          categoryType: order.categoryType,
          document: ExportDocumentResolver.ensureFullContent(document),
          templateName: order.templateName,
          pendingOrderId: order.id,
          primaryActionLabel: 'Remind Again',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openCheckout(context),
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white.withValues(alpha: 0.94),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.schedule_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pending Website',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${order.categoryTitle} · ${order.templateName} (#${order.templateType})',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF94A3B8),
                    size: 22,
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

class _HostedSiteTile extends StatelessWidget {
  const _HostedSiteTile({required this.site});

  final HostedSiteLink site;

  void _openSite(BuildContext context, {required bool admin}) {
    final url = admin ? siteAdminUrl(site.url) : site.url;
    openHostedSiteUrl(context, url: url);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withValues(alpha: 0.94),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF0EA5E9)],
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.public_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      site.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      site.url,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFEF4444),
                  size: 22,
                ),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Remove website?'),
                      content: Text(
                        'Remove "${site.displayName}" from your list?',
                      ),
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
                  if (confirmed == true && context.mounted) {
                    context.read<MyWebsitesBloc>().add(
                      HostedSiteDeleted(site.id),
                    );
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openSite(context, admin: false),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('Preview'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    foregroundColor: const Color(0xFF4F46E5),
                    side: const BorderSide(color: Color(0xFFC7D2FE)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _openSite(context, admin: true),
                  icon: const Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 18,
                  ),
                  label: const Text('Admin Panel'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    backgroundColor: const Color(0xFF4F46E5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyWebsitesPlaceholder extends StatelessWidget {
  const _EmptyWebsitesPlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 168,
            height: 168,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF6366F1),
                  Color(0xFFA855F7),
                  Color(0xFF0EA5E9),
                ],
                stops: [0.0, 0.45, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
                BoxShadow(
                  color: const Color(0xFF0EA5E9).withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  right: 18,
                  top: 22,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 28,
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                ),
                Icon(
                  Icons.language_rounded,
                  size: 80,
                  color: Colors.white.withValues(alpha: 0.95),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'No websites yet',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              'Create your first website from the Home tab. Once your website is live, it will appear here.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF64748B),
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WebsiteTile extends StatelessWidget {
  const _WebsiteTile({required this.site});

  final WebsiteDocument site;

  static List<Color> _gradientFor(int type) {
    return switch (type) {
      CategoryType.ecommerce => const [Color(0xFF10B981), Color(0xFF34D399)],
      CategoryType.restaurantMenu => const [
        Color(0xFFF59E0B),
        Color(0xFFFBBF24),
      ],
      CategoryType.businessProfile => const [
        Color(0xFF0EA5E9),
        Color(0xFF38BDF8),
      ],
      CategoryType.portfolio => const [Color(0xFF6366F1), Color(0xFF818CF8)],
      CategoryType.giftReveal => const [Color(0xFFEC4899), Color(0xFFF472B6)],
      _ => const [Color(0xFF64748B), Color(0xFF94A3B8)],
    };
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _gradientFor(site.type);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CategoryDetailScreen(
                categoryType: site.type,
                initialDocument: site,
              ),
            ),
          );
        },
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white.withValues(alpha: 0.94),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: gradient.first.withValues(alpha: 0.1),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: gradient),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.language_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        site.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${CategoryType.label(site.type)} · Layout ${site.templateType}',
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFEF4444),
                  ),
                  onPressed: site.id == null
                      ? null
                      : () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete website?'),
                              content: Text(
                                'Remove "${site.name}" permanently?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true && context.mounted) {
                            context.read<MyWebsitesBloc>().add(
                              MyWebsitesDeleted(site.id!),
                            );
                          }
                        },
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
