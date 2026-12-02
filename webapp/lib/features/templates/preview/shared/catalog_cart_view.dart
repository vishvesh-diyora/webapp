import 'package:flutter/material.dart';
import 'package:webapp/features/dashboard/widgets/portfolio/portfolio_avatar.dart';
import 'package:webapp/features/templates/preview/layout_theme.dart';
import 'package:webapp/features/templates/preview/layouts/site_layout_blocks.dart';
import 'package:webapp/features/templates/preview/shared/catalog_item_pricing.dart';
import 'package:webapp/features/templates/preview/shared/catalog_product_grid.dart';
import 'package:webapp/features/templates/preview/shared/catalog_product_utils.dart';
import 'package:webapp/features/templates/preview/shared/site_image.dart';

/// One row in the in-preview shopping cart.
class CatalogCartLine {
  const CatalogCartLine({
    required this.item,
    required this.name,
    required this.unitPrice,
    required this.qty,
  });

  final Map<String, dynamic> item;
  final String name;
  final num unitPrice;
  final int qty;

  num get lineTotal => unitPrice * qty;
}

/// Cart screen styled with [LayoutTheme] — reuses catalog product thumb + price patterns.
class CatalogCartView extends StatelessWidget {
  const CatalogCartView({
    super.key,
    required this.theme,
    required this.compact,
    required this.title,
    required this.lines,
    required this.onBack,
    required this.onRemoveLine,
    required this.onChangeQty,
    required this.onPlaceOrder,
    this.canPlaceOrder = true,
  });

  final LayoutTheme theme;
  final bool compact;
  final String title;
  final List<CatalogCartLine> lines;
  final VoidCallback onBack;
  final ValueChanged<String> onRemoveLine;
  final void Function(String name, int qty) onChangeQty;
  final VoidCallback onPlaceOrder;
  final bool canPlaceOrder;

  num get _total => lines.fold<num>(0, (sum, line) => sum + line.lineTotal);

  int get _itemCount => lines.fold<int>(0, (sum, line) => sum + line.qty);

  @override
  Widget build(BuildContext context) {
    final checkoutHeight = compact ? 76.0 : 84.0;

    return ColoredBox(
      color: theme.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SiteNavBar(
            theme: theme,
            title: title,
            compact: compact,
            mobileLayout: true,
            onBackTap: onBack,
          ),
          Expanded(
            child: lines.isEmpty
                ? Center(
                    child: Padding(
                      padding: theme.pad(compact),
                      child: Text(
                        'Your cart is empty.',
                        style: theme.body(compact, size: 14),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: theme.pad(compact),
                    itemCount: lines.length,
                    separatorBuilder: (_, _) => SizedBox(height: compact ? 10 : 12),
                    itemBuilder: (context, index) {
                      final line = lines[index];
                      return _CatalogCartLineTile(
                        line: line,
                        theme: theme,
                        compact: compact,
                        onRemove: () => onRemoveLine(line.name),
                        onDecrement: () => onChangeQty(line.name, line.qty - 1),
                        onIncrement: () => onChangeQty(line.name, line.qty + 1),
                      );
                    },
                  ),
          ),
          if (lines.isNotEmpty)
            Material(
              elevation: 8,
              color: theme.surface,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 12 : 16,
                  compact ? 10 : 12,
                  compact ? 12 : 16,
                  compact ? 10 : 12,
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    height: checkoutHeight - (compact ? 20 : 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Total',
                                style: theme.body(compact, size: 11),
                              ),
                              Text(
                                catalogMoney(context, _total),
                                style: theme.heading(compact, size: compact ? 18 : 20),
                              ),
                              Text(
                                '$_itemCount item(s)',
                                style: theme.body(compact, size: 10),
                              ),
                            ],
                          ),
                        ),
                        FilledButton(
                          onPressed: canPlaceOrder ? onPlaceOrder : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: theme.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 16 : 20,
                              vertical: compact ? 12 : 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(theme.radius),
                            ),
                          ),
                          child: Text(
                            'Place Order',
                            style: theme.body(compact, size: 13).copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CatalogCartLineTile extends StatelessWidget {
  const _CatalogCartLineTile({
    required this.line,
    required this.theme,
    required this.compact,
    required this.onRemove,
    required this.onDecrement,
    required this.onIncrement,
  });

  final CatalogCartLine line;
  final LayoutTheme theme;
  final bool compact;
  final VoidCallback onRemove;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final thumb = compact ? 72.0 : 84.0;
    final images = catalogProductImages(line.item);
    final imagePath = images.isNotEmpty ? images.first : null;
    final subtitle = catalogProductSubtitle(line.item);

    return DecoratedBox(
      decoration: theme.cardDecoration(),
      child: Padding(
        padding: EdgeInsets.all(compact ? 10 : 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(CatalogProductGrid.imageRadius),
              child: SizedBox(
                width: thumb,
                height: thumb / CatalogProductGrid.imageAspect,
                child: imagePath != null && imagePath.isNotEmpty
                    ? SiteImage(
                        path: imagePath,
                        width: thumb,
                        height: thumb / CatalogProductGrid.imageAspect,
                        shape: ProfileImageShape.square,
                        fit: BoxFit.cover,
                      )
                    : ColoredBox(
                        color: theme.primary.withValues(alpha: 0.1),
                        child: Icon(Icons.image_outlined, color: theme.primary, size: compact ? 24 : 28),
                      ),
              ),
            ),
            SizedBox(width: compact ? 10 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.heading(compact, size: compact ? 14 : 15),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    SizedBox(height: compact ? 2 : 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.body(compact, size: 10),
                    ),
                  ],
                  SizedBox(height: compact ? 8 : 10),
                  Text(
                    catalogMoney(context, line.unitPrice),
                    style: theme.body(compact, size: 12).copyWith(
                          color: theme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  SizedBox(height: compact ? 8 : 10),
                  Row(
                    children: [
                      _QtyButton(
                        icon: Icons.remove_rounded,
                        theme: theme,
                        compact: compact,
                        onTap: onDecrement,
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10),
                        child: Text(
                          '${line.qty}',
                          style: theme.heading(compact, size: 14),
                        ),
                      ),
                      _QtyButton(
                        icon: Icons.add_rounded,
                        theme: theme,
                        compact: compact,
                        onTap: onIncrement,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: onRemove,
                        icon: Icon(Icons.delete_outline_rounded, color: theme.text.withValues(alpha: 0.55)),
                        tooltip: 'Remove',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.theme,
    required this.compact,
    required this.onTap,
  });

  final IconData icon;
  final LayoutTheme theme;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 32.0 : 36.0;
    return Material(
      color: theme.primary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(theme.radius * 0.5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(theme.radius * 0.5),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: compact ? 18 : 20, color: theme.primary),
        ),
      ),
    );
  }
}