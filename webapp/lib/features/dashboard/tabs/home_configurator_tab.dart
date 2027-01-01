import 'package:flutter/material.dart';
import 'package:webapp/core/constants/app_constants.dart';
import 'package:webapp/core/domain/category_type.dart';
import 'package:webapp/features/dashboard/data/category_templates_data.dart';
import 'package:webapp/features/website/domain/entities/website_document.dart';
import 'package:webapp/features/dashboard/screens/category_detail_screen.dart';
import 'package:webapp/features/dashboard/widgets/dashboard_page_header.dart';
import 'package:webapp/features/templates/preview/shared/site_banner_layout.dart';

class HomeConfiguratorTab extends StatefulWidget {
  const HomeConfiguratorTab({super.key});

  @override
  State<HomeConfiguratorTab> createState() => _HomeConfiguratorTabState();
}

class _HomeConfiguratorTabState extends State<HomeConfiguratorTab> {
  late final PageController _bannerPageController =
      PageController(viewportFraction: 0.88);

  @override
  void dispose() {
    _bannerPageController.dispose();
    super.dispose();
  }

  static const double _wideBannerBreakpoint = 600;

  static const _banners = [
    _BannerData(
      title: 'Build in Minutes',
      subtitle: 'Choose a category, pick a template, save on this device',
      gradient: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFF6366F1)],
      icon: Icons.rocket_launch_rounded,
    ),
    _BannerData(
      title: '22+ Layouts',
      subtitle: 'Multiple polished starters in every category',
      gradient: [Color(0xFF0284C7), Color(0xFF2563EB), Color(0xFF6366F1)],
      icon: Icons.auto_awesome_mosaic_rounded,
    ),
    _BannerData(
      title: 'Edit & Save',
      subtitle: 'Same JSON powers preview and your saved sites list',
      gradient: [Color(0xFF059669), Color(0xFF0D9488), Color(0xFF0EA5E9)],
      icon: Icons.sync_rounded,
    ),
  ];

  static const _categories = [
    _CategoryData(
      type: CategoryType.ecommerce,
      title: 'Ecommerce Or Shopping',
      price: 'Free',
      gradient: [Color(0xFF10B981), Color(0xFF34D399)],
      icon: Icons.shopping_bag_outlined,
    ),
    _CategoryData(
      type: CategoryType.restaurantMenu,
      title: 'Restaurant Menu',
      price: 'Free',
      gradient: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
      icon: Icons.restaurant_menu,
    ),
    _CategoryData(
      type: CategoryType.businessProfile,
      title: 'Business Profile',
      price: 'Free',
      gradient: [Color(0xFF0EA5E9), Color(0xFF38BDF8)],
      icon: Icons.business_center_outlined,
    ),
    _CategoryData(
      type: CategoryType.portfolio,
      title: 'Portfolio',
      price: 'Free',
      gradient: [Color(0xFF6366F1), Color(0xFF818CF8)],
      icon: Icons.work_outline_rounded,
    ),
    _CategoryData(
      type: CategoryType.giftReveal,
      title: 'Gift Reveal',
      price: 'Free',
      gradient: [Color(0xFFEC4899), Color(0xFFF472B6)],
      icon: Icons.card_giftcard_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppConstants.dashboardHorizontalGutter,
                20,
                AppConstants.dashboardHorizontalGutter,
                4,
              ),
              child: const DashboardPageHeader(
                title: 'Create Website',
                subtitle: 'Pick a category, preview templates, and save to your library.',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final screenWidth = MediaQuery.sizeOf(context).width;
                  final isWide = screenWidth >= _wideBannerBreakpoint;
                  if (isWide) {
                    return _WideBannerRow(
                      banners: _banners,
                      maxWidth: constraints.maxWidth,
                    );
                  }
                  return SizedBox(
                    height: _mobileBannerHeight(screenWidth),
                    child: PageView.builder(
                      controller: _bannerPageController,
                      itemCount: _banners.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: _BannerCard(data: _banners[index]),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppConstants.dashboardHorizontalGutter,
                16,
                AppConstants.dashboardHorizontalGutter,
                12,
              ),
              child: Text(
                'Choose a category',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: const Color(0xFF0F172A),
                    ),
              ),
            ),
          ),
          _categoryListSliver(context),
        ],
      ),
    );
  }

  static double _mobileBannerHeight(double screenWidth) {
    const pagePadding = 12.0;
    final cardWidth = screenWidth * 0.88 - pagePadding;
    return SiteBannerLayout.heightForWidth(cardWidth);
  }

  static Widget _categoryListSliver(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final twoPerRow = size.width > size.height;
    final children = <Widget>[];

    if (twoPerRow) {
      for (var i = 0; i < _categories.length; i += 2) {
        children.add(
          Padding(
            padding: EdgeInsets.only(bottom: i + 2 < _categories.length ? 12 : 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _CategoryListTile(data: _categories[i])),
                if (i + 1 < _categories.length) ...[
                  const SizedBox(width: 12),
                  Expanded(child: _CategoryListTile(data: _categories[i + 1])),
                ],
              ],
            ),
          ),
        );
      }
    } else {
      for (var i = 0; i < _categories.length; i++) {
        children.add(
          Padding(
            padding: EdgeInsets.only(bottom: i < _categories.length - 1 ? 12 : 0),
            child: _CategoryListTile(data: _categories[i]),
          ),
        );
      }
    }

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        AppConstants.dashboardHorizontalGutter,
        0,
        AppConstants.dashboardHorizontalGutter,
        24,
      ),
      sliver: SliverList(delegate: SliverChildListDelegate(children)),
    );
  }
}

class _BannerData {
  const _BannerData({
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final List<Color> gradient;
  final IconData icon;
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.data, this.compact = false});
  final _BannerData data;
  final bool compact;

  Color get _shadowColor => data.gradient.last;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.hasBoundedHeight && constraints.maxHeight > 0
            ? constraints.maxHeight
            : SiteBannerLayout.heightForWidth(width);

        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _shadowColor.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: height,
              width: width,
              child: Stack(
                clipBehavior: Clip.antiAlias,
                children: [
                  Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: data.gradient,
                    stops: data.gradient.length == 3 ? const [0.0, 0.55, 1.0] : null,
                  ),
                ),
              ),
            ),
            const Positioned(
              right: -36,
              top: -40,
              child: _BannerGlowOrb(size: 130, opacity: 0.22),
            ),
            Positioned(
              left: -24,
              bottom: -32,
              child: _BannerGlowOrb(
                size: 100,
                opacity: 0.18,
                color: data.gradient.first,
              ),
            ),
            Positioned(
              right: 12,
              top: 12,
              child: SizedBox(
                width: 72,
                height: 72,
                child: CustomPaint(painter: _BannerDotGridPainter()),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.14),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.12),
                    ],
                    stops: const [0.0, 0.42, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(data.icon, color: Colors.white, size: 22),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 14 : 20,
                  12,
                  compact ? 44 : 52,
                  compact ? 14 : 18,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      maxLines: compact ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 15 : 18,
                        height: 1.15,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: compact ? 4 : 6),
                    Text(
                      data.subtitle,
                      maxLines: compact ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: compact ? 11 : 12,
                        height: 1.25,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BannerGlowOrb extends StatelessWidget {
  const _BannerGlowOrb({
    required this.size,
    required this.opacity,
    this.color = Colors.white,
  });

  final double size;
  final double opacity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

class _BannerDotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.12);
    const step = 7.0;
    for (var x = 0.0; x < size.width; x += step) {
      for (var y = 0.0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WideBannerRow extends StatelessWidget {
  const _WideBannerRow({required this.banners, required this.maxWidth});
  final List<_BannerData> banners;
  final double maxWidth;

  bool _isCompactCard(double width) {
    final gaps = (banners.length - 1) * 12;
    const horizontalPadding = 40.0;
    final cardWidth = (width - horizontalPadding - gaps) / banners.length;
    return cardWidth < 280;
  }

  @override
  Widget build(BuildContext context) {
    final compact = _isCompactCard(maxWidth);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppConstants.dashboardHorizontalGutter),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < banners.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: _BannerCard(data: banners[i], compact: compact),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryData {
  const _CategoryData({
    required this.type,
    required this.title,
    required this.price,
    required this.gradient,
    required this.icon,
  });

  final int type;
  final String title;
  final String price;
  final List<Color> gradient;
  final IconData icon;

  WebsiteDocument get template => CategoryTemplatesData.defaultForCategory(type);
}

class _CategoryListTile extends StatelessWidget {
  const _CategoryListTile({required this.data});
  final _CategoryData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CategoryDetailScreen(
                categoryType: data.type,
                initialDocument: data.template,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white.withValues(alpha: 0.92),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: data.gradient.first.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: data.gradient,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: data.gradient.last.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(data.icon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          letterSpacing: -0.2,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CategoryType.description(data.type),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        data.price,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Icon(Icons.arrow_forward_rounded, color: Color(0xFF94A3B8), size: 20),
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
