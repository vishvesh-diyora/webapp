import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webapp/core/constants/app_constants.dart';
import 'package:webapp/core/domain/category_type.dart';
import 'package:webapp/features/dashboard/widgets/dashboard_page_header.dart';
import 'package:webapp/features/website/domain/entities/website_document.dart';
import 'package:webapp/features/website/presentation/bloc/my_websites_bloc.dart';
import 'package:webapp/features/dashboard/screens/category_detail_screen.dart';

class MyWebsitesScreen extends StatelessWidget {
  const MyWebsitesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyWebsitesBloc, MyWebsitesState>(
      builder: (context, state) {
        return RefreshIndicator(
          color: Theme.of(context).colorScheme.primary,
          onRefresh: () async {
            context.read<MyWebsitesBloc>().add(const MyWebsitesRequested());
          },
          child: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, MyWebsitesState state) {
    if (state is MyWebsitesLoading) {
      return ListView(
        children: const [
          SizedBox(height: 220, child: Center(child: CircularProgressIndicator())),
        ],
      );
    }
    if (state is MyWebsitesFailure) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(state.message, textAlign: TextAlign.center),
          ),
        ],
      );
    }
    if (state is MyWebsitesReady) {
      if (state.websites.isEmpty) {
        return const _EmptyWebsitesPlaceholder();
      }
      return CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppConstants.dashboardHorizontalGutter,
                20,
                AppConstants.dashboardHorizontalGutter,
                12,
              ),
              child: DashboardPageHeader(
                title: 'My Sites',
                subtitle:
                    '${state.websites.length} saved ${state.websites.length == 1 ? 'project' : 'projects'} on this device.',
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppConstants.dashboardHorizontalGutter,
              0,
              AppConstants.dashboardHorizontalGutter,
              24,
            ),
            sliver: SliverList.separated(
              itemCount: state.websites.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _WebsiteTile(site: state.websites[index]),
            ),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}

class _EmptyWebsitesPlaceholder extends StatelessWidget {
  const _EmptyWebsitesPlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
              minWidth: constraints.maxWidth,
            ),
            child: Center(
              child: Padding(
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
                        'Create your first site from the Create tab, then it will show up here.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF64748B),
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WebsiteTile extends StatelessWidget {
  const _WebsiteTile({required this.site});

  final WebsiteDocument site;

  static List<Color> _gradientFor(int type) {
    return switch (type) {
      CategoryType.ecommerce => const [Color(0xFF10B981), Color(0xFF34D399)],
      CategoryType.restaurantMenu => const [Color(0xFFF59E0B), Color(0xFFFBBF24)],
      CategoryType.businessProfile => const [Color(0xFF0EA5E9), Color(0xFF38BDF8)],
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
                  child: const Icon(Icons.language_rounded, color: Colors.white),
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
                  icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
                  onPressed: site.id == null
                      ? null
                      : () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete website?'),
                              content: Text('Remove "${site.name}" permanently?'),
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
                            context.read<MyWebsitesBloc>().add(MyWebsitesDeleted(site.id!));
                          }
                        },
                ),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}