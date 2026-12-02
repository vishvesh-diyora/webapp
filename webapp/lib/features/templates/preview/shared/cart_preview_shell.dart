import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webapp/core/domain/category_type.dart';
import 'package:webapp/features/templates/preview/layout_theme.dart';
import 'package:webapp/features/templates/preview/shared/catalog_cart_view.dart';
import 'package:webapp/features/templates/preview/shared/catalog_item_pricing.dart';
import 'package:webapp/features/templates/preview/shared/catalog_product_utils.dart';
import 'package:webapp/features/website/domain/entities/website_document.dart';

class CartScope extends InheritedWidget {
  const CartScope({super.key, required this.addToCart, required super.child});

  final void Function(Map<String, dynamic> item) addToCart;

  static CartScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CartScope>();

  @override
  bool updateShouldNotify(CartScope oldWidget) => false;
}

/// Lets [VariantCategoryPreview] register its nested [Navigator] for in-template routes (cart, PDP).
class CatalogNavigatorRegistrar extends InheritedWidget {
  const CatalogNavigatorRegistrar({
    super.key,
    required this.register,
    required super.child,
  });

  final ValueChanged<GlobalKey<NavigatorState>?> register;

  static CatalogNavigatorRegistrar? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<CatalogNavigatorRegistrar>();

  @override
  bool updateShouldNotify(CatalogNavigatorRegistrar oldWidget) => false;
}

/// In-app cart bar for restaurant and ecommerce previews (mirrors published JS cart).
class CartPreviewShell extends StatefulWidget {
  const CartPreviewShell({
    super.key,
    required this.document,
    required this.compact,
    required this.whatsappField,
    required this.child,
  });

  final WebsiteDocument document;
  final bool compact;
  final String whatsappField;
  final Widget child;

  @override
  State<CartPreviewShell> createState() => _CartPreviewShellState();
}

class _CartPreviewShellState extends State<CartPreviewShell> {
  final Map<String, _CartLine> _cart = {};
  GlobalKey<NavigatorState>? _catalogNavigatorKey;
  final GlobalKey<ScaffoldMessengerState> _templateMessengerKey = GlobalKey<ScaffoldMessengerState>();
  bool _cartPageOpen = false;

  void _addItem(Map<String, dynamic> item) {
    final name = catalogItemLabel(item);
    final price = catalogSalePrice(item);
    setState(() {
      final line = _cart[name];
      if (line == null) {
        _cart[name] = _CartLine(item: item, name: name, price: price, qty: 1);
      } else {
        _cart[name] = line.copyWith(qty: line.qty + 1);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final count = _cart.values.fold<int>(0, (sum, line) => sum + line.qty);
      final barHeight = widget.compact ? 64.0 : 72.0;
      final bottomInset = count > 0 && !_cartPageOpen ? barHeight + 8 : 16.0;
      final messenger = _templateMessengerKey.currentState;
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Added $name to cart'),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.fromLTRB(12, 0, 12, bottomInset),
            duration: const Duration(seconds: 2),
          ),
        );
    });
  }

  void _removeLine(String name) {
    setState(() => _cart.remove(name));
  }

  void _setQty(String name, int qty) {
    setState(() {
      if (qty <= 0) {
        _cart.remove(name);
        return;
      }
      final line = _cart[name];
      if (line != null) {
        _cart[name] = line.copyWith(qty: qty);
      }
    });
  }

  List<CatalogCartLine> _cartLines() {
    return [
      for (final line in _cart.values)
        CatalogCartLine(
          item: line.item,
          name: line.name,
          unitPrice: line.price,
          qty: line.qty,
        ),
    ];
  }

  Future<void> _checkoutWhatsApp(String phoneOrWhatsApp) async {
    final digits = phoneOrWhatsApp.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty || _cart.isEmpty) return;

    final total = _cart.values.fold<double>(0, (sum, line) => sum + line.price * line.qty);
    final primary = widget.document.blockByContentType(ContentType.primary)?.contentData ?? {};
    final currency = catalogCurrencyFromPrimary(primary);
    final lines = <String>[
      for (final line in _cart.values)
        '• ${line.name} × ${line.qty} — ${catalogFormatMoney(line.price * line.qty, currency: currency)}',
    ];
    final text = 'Hello! I would like to place an order:\n\n'
        '${lines.join('\n')}\n\n'
        'Total: ${catalogFormatMoney(total, currency: currency)}';

    final uri = Uri.parse('https://wa.me/$digits?text=${Uri.encodeComponent(text)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openCartView(String whatsapp) async {
    final primary = widget.document.blockByContentType(ContentType.primary)?.contentData ?? {};
    final theme = LayoutTheme.fromContent(primary);
    final isRestaurant = widget.document.type == CategoryType.restaurantMenu;
    final title = isRestaurant ? 'Your order' : 'Your cart';

    final catalogNav = _catalogNavigatorKey?.currentState;
    final navigator = catalogNav ?? Navigator.of(context);

    setState(() => _cartPageOpen = true);
    try {
    await navigator.push<void>(
      MaterialPageRoute<void>(
        builder: (navContext) {
          return StatefulBuilder(
            builder: (context, setModalState) {
              void refresh() => setModalState(() {});

              void remove(String name) {
                _removeLine(name);
                refresh();
                if (_cart.isEmpty) {
                  Navigator.pop(navContext);
                }
              }

              void changeQty(String name, int qty) {
                _setQty(name, qty);
                refresh();
                if (_cart.isEmpty) {
                  Navigator.pop(navContext);
                }
              }

              return CatalogCurrencyScope(
                symbol: catalogCurrencyFromPrimary(primary),
                child: CatalogCartView(
                theme: theme,
                compact: widget.compact,
                title: title,
                lines: _cartLines(),
                onBack: () => Navigator.pop(navContext),
                onRemoveLine: remove,
                onChangeQty: changeQty,
                canPlaceOrder: whatsapp.isNotEmpty,
                onPlaceOrder: () async {
                  await _checkoutWhatsApp(whatsapp);
                },
              ),
              );
            },
          );
        },
      ),
    );
    } finally {
      if (mounted) setState(() => _cartPageOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = widget.document.blockByContentType(ContentType.primary)?.contentData ?? {};
    final theme = LayoutTheme.fromContent(primary);
    final whatsapp = primary[widget.whatsappField] as String? ?? primary['phone'] as String? ?? '';
    final total = _cart.values.fold<double>(0, (sum, line) => sum + line.price * line.qty);
    final count = _cart.values.fold<int>(0, (sum, line) => sum + line.qty);

    final barHeight = widget.compact ? 64.0 : 72.0;
    final showCartBar = count > 0 && !_cartPageOpen;

    final currencySymbol = catalogCurrencyFromPrimary(primary);

    return ScaffoldMessenger(
      key: _templateMessengerKey,
      child: CatalogCurrencyScope(
      symbol: currencySymbol,
      child: CatalogNavigatorRegistrar(
        register: (key) => setState(() => _catalogNavigatorKey = key),
        child: CartScope(
      addToCart: _addItem,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: showCartBar ? barHeight : 0),
            child: widget.child,
          ),
          if (showCartBar)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Material(
                elevation: 8,
                color: theme.secondary,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: widget.compact ? 12 : 16, vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$count item${count == 1 ? '' : 's'}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: widget.compact ? 11 : 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                catalogMoney(context, total),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: widget.compact ? 16 : 18,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton(
                          onPressed: () => _openCartView(whatsapp),
                          style: FilledButton.styleFrom(
                            backgroundColor: theme.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: widget.compact ? 16 : 20,
                              vertical: widget.compact ? 12 : 14,
                            ),
                          ),
                          child: Text('View Cart', style: TextStyle(fontSize: widget.compact ? 13 : 14, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                ),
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

class _CartLine {
  const _CartLine({
    required this.item,
    required this.name,
    required this.price,
    required this.qty,
  });

  final Map<String, dynamic> item;
  final String name;
  final num price;
  final int qty;

  _CartLine copyWith({int? qty}) => _CartLine(item: item, name: name, price: price, qty: qty ?? this.qty);
}