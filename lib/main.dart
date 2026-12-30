import 'package:material_ui/material_ui.dart';
import 'models/uniqlo_product.dart';
import 'screens/cart_checkout_screen.dart';
import 'screens/product_detail_screen.dart';

void main() {
  runApp(const UniqloApp());
}

class UniqloColors {
  static const Color canvas = Color(0xFF0E0F13);
  static const Color charcoal = Color(0xFF141519);
  static const Color surface = Color(0xFF1B1D24);
  static const Color surfaceElevated = Color(0xFF232631);
  static const Color border = Color(0xFF2B2F3D);
  static const Color crimson = Color(0xFFFF1F2D);
  static const Color crimsonDeep = Color(0xFFB50010);
  static const Color gold = Color(0xFFF5B942);
  static const Color goldSoft = Color(0xFFE5A93B);
  static const Color textPrimary = Color(0xFFF5F6F8);
  static const Color textSecondary = Color(0xFFA0A6B5);
  static const Color textMuted = Color(0xFF6E7485);
}

class UniqloApp extends StatelessWidget {
  const UniqloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UNIQLO Demo Store (Sample Only)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: UniqloColors.crimson,
          secondary: UniqloColors.gold,
          surface: UniqloColors.surface,
        ),
        scaffoldBackgroundColor: UniqloColors.canvas,
      ),
      home: const UniqloListScreen(),
    );
  }
}

class UniqloListScreen extends StatefulWidget {
  const UniqloListScreen({super.key});

  @override
  State<UniqloListScreen> createState() => _UniqloListScreenState();
}

class _UniqloListScreenState extends State<UniqloListScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final Set<int> _favoriteIds = {};
  final List<CartItem> _cartItems = [];

  int get _cartCount =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  int get _cartSubtotal =>
      _cartItems.fold(0, (sum, item) => sum + item.lineTotal);

  static const List<String> _categories = [
    'All',
    'T-Shirts',
    'Outerwear',
    'Casual Shirts',
    'Bottoms',
    'Knitwear',
    'Sweatshirts',
    'Innerwear',
    'Sport Utility',
    'Accessories',
  ];

  List<UniqloProduct> get _filteredProducts {
    return UniqloProduct.samples.where((item) {
      final matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.code.contains(q);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _toggleFavorite(int id) {
    setState(() {
      if (_favoriteIds.contains(id)) {
        _favoriteIds.remove(id);
      } else {
        _favoriteIds.add(id);
      }
    });
  }

  void _addToCart(
    UniqloProduct product,
    String size,
    int qty, {
    bool showToast = true,
  }) {
    setState(() {
      final existingIndex = _cartItems.indexWhere(
        (item) => item.product.id == product.id && item.size == size,
      );
      if (existingIndex >= 0) {
        _cartItems[existingIndex].quantity += qty;
      } else {
        _cartItems.add(CartItem(product: product, size: size, quantity: qty));
      }
    });

    if (showToast && mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: UniqloColors.surfaceElevated,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 2000),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: UniqloColors.gold, width: 1),
          ),
          action: SnackBarAction(
            label: 'CHECKOUT ->',
            textColor: UniqloColors.gold,
            onPressed: _openCheckout,
          ),
          content: Row(
            children: [
              const Icon(
                Icons.check_circle,
                color: UniqloColors.gold,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Added $qty x ${product.name} ($size) to bag',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: UniqloColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  void _openCheckout() {
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CartCheckoutScreen(
          cartItems: _cartItems,
          onCartChanged: () => setState(() {}),
          onOrderCompleted: () {
            setState(() {
              _cartItems.clear();
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = _filteredProducts;

    return Scaffold(
      backgroundColor: UniqloColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            // Demo Website Notice Strip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              color: const Color(0xFF1E171A),
              child: const Text(
                'DEMO WEBSITE ONLY  •  SAMPLE EDUCATIONAL PROJECT (SIMULATED STORE & CHECKOUT)',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: UniqloColors.gold,
                ),
              ),
            ),
            // Top Streetwear Dark Header Bar (Centered max-width 960)
            Container(
              decoration: const BoxDecoration(
                color: UniqloColors.charcoal,
                border: Border(
                  bottom: BorderSide(color: UniqloColors.border, width: 1),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        // Signature Red Square Logo
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: UniqloColors.crimson,
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: [
                              BoxShadow(
                                color: UniqloColors.crimson.withValues(
                                  alpha: 0.35,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'UNI\nQLO',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              height: 1.05,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'UNIQLO',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 2.0,
                                      color: UniqloColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: UniqloColors.gold.withValues(
                                          alpha: 0.14,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: UniqloColors.gold.withValues(
                                            alpha: 0.6,
                                          ),
                                          width: 1,
                                        ),
                                      ),
                                      child: const Text(
                                        'U • DARK EDITION',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.0,
                                          color: UniqloColors.gold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'STREETWEAR LIFEWEAR ARCHIVE  •  DEMO STORE',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.1,
                                  color: UniqloColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _HeaderActionButton(
                          icon: _favoriteIds.isNotEmpty
                              ? Icons.favorite
                              : Icons.favorite_border,
                          iconColor: _favoriteIds.isNotEmpty
                              ? UniqloColors.crimson
                              : UniqloColors.textPrimary,
                          count: _favoriteIds.length,
                          badgeColor: UniqloColors.crimson,
                          tooltip: 'Wishlist (${_favoriteIds.length})',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: UniqloColors.surfaceElevated,
                                duration: const Duration(seconds: 1),
                                content: Text(
                                  'Wishlist: ${_favoriteIds.length} saved item(s)',
                                  style: const TextStyle(
                                    color: UniqloColors.textPrimary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 10),
                        _HeaderActionButton(
                          icon: Icons.shopping_bag_outlined,
                          iconColor: UniqloColors.gold,
                          count: _cartCount,
                          badgeColor: UniqloColors.gold,
                          badgeTextColor: UniqloColors.charcoal,
                          tooltip: 'Checkout & Payment ($_cartCount)',
                          onTap: _openCheckout,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Centered Main Container (Max-width 960 for balanced Web & Mobile view)
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    children: [
                      // Hero Banner
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                        child: _UniqloHeroBanner(
                          totalItems: UniqloProduct.samples.length,
                        ),
                      ),

                      // Search & Category Chips
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 42,
                              child: TextField(
                                onChanged: (value) {
                                  setState(() {
                                    _searchQuery = value;
                                  });
                                },
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: UniqloColors.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText:
                                      'Search Uniqlo U collection or item code...',
                                  hintStyle: const TextStyle(
                                    fontSize: 13,
                                    color: UniqloColors.textMuted,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 19,
                                    color: UniqloColors.crimson,
                                  ),
                                  filled: true,
                                  fillColor: UniqloColors.surface,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 0,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: UniqloColors.border,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: UniqloColors.crimson,
                                      width: 1.4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 34,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _categories.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final category = _categories[index];
                                  final isSelected =
                                      category == _selectedCategory;
                                  final label = category == 'All'
                                      ? 'ALL (${UniqloProduct.samples.length})'
                                      : category.toUpperCase();
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(6),
                                    onTap: () {
                                      setState(() {
                                        _selectedCategory = category;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 160,
                                      ),
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? UniqloColors.crimson
                                            : UniqloColors.surface,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: isSelected
                                              ? UniqloColors.crimson
                                              : UniqloColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        label,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.8,
                                          color: isSelected
                                              ? Colors.white
                                              : UniqloColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Status & Count Bar
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                        child: Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: UniqloColors.gold,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'SHOWING ${products.length} OF ${UniqloProduct.samples.length} ITEMS',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: UniqloColors.textSecondary,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: UniqloColors.crimson.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: UniqloColors.crimson.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                              ),
                              child: const Text(
                                'LIST VIEW • 20 COLLECTION',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                  color: UniqloColors.crimson,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 20-Item ListView
                      Expanded(
                        child: products.isEmpty
                            ? const Center(
                                child: Text(
                                  'No matching Uniqlo items found.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: UniqloColors.textSecondary,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  4,
                                  16,
                                  24,
                                ),
                                itemCount: products.length,
                                itemBuilder: (context, index) {
                                  final product = products[index];
                                  final isFav = _favoriteIds.contains(
                                    product.id,
                                  );
                                  return _UniqloProductListCard(
                                    product: product,
                                    isFavorite: isFav,
                                    onToggleFavorite: () =>
                                        _toggleFavorite(product.id),
                                    onQuickAdd: () {
                                      final defaultSize =
                                          product.sizes.contains('M')
                                          ? 'M'
                                          : product.sizes.first;
                                      _addToCart(product, defaultSize, 1);
                                    },
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute<void>(
                                          builder: (_) => ProductDetailScreen(
                                            product: product,
                                            isFavorite: _favoriteIds.contains(
                                              product.id,
                                            ),
                                            onToggleFavorite: () =>
                                                _toggleFavorite(product.id),
                                            onAddToCart: (size, qty) =>
                                                _addToCart(product, size, qty),
                                            onBuyNow: (size, qty) {
                                              _addToCart(
                                                product,
                                                size,
                                                qty,
                                                showToast: false,
                                              );
                                              _openCheckout();
                                            },
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                      ),

                      // Sticky Checkout & Payment Bar whenever Cart has items
                      if (_cartItems.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: UniqloColors.charcoal,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: UniqloColors.gold.withValues(alpha: 0.75),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: UniqloColors.gold.withValues(
                                    alpha: 0.16,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.shopping_bag,
                                  size: 20,
                                  color: UniqloColors.gold,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$_cartCount ITEM(S) IN BAG',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.6,
                                        color: UniqloColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      formatThb(_cartSubtotal),
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w900,
                                        color: UniqloColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: UniqloColors.crimson,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: _openCheckout,
                                icon: const Icon(
                                  Icons.payment_rounded,
                                  size: 17,
                                ),
                                label: const Text(
                                  'PROCEED TO CHECKOUT',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UniqloHeroBanner extends StatelessWidget {
  final int totalItems;

  const _UniqloHeroBanner({required this.totalItems});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: UniqloColors.crimson.withValues(alpha: 0.45),
          width: 1,
        ),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFD60016),
            Color(0xFF7D0514),
            Color(0xFF26121A),
            Color(0xFF161820),
          ],
          stops: [0.0, 0.38, 0.75, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: UniqloColors.crimson.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative glowing orb & geometric accent
          Positioned(
            right: -30,
            top: -40,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: UniqloColors.gold.withValues(alpha: 0.09),
              ),
            ),
          ),
          Positioned(
            right: 65,
            bottom: -22,
            child: Text(
              'LIFEWEAR',
              style: TextStyle(
                fontSize: 50,
                fontWeight: FontWeight.w900,
                color: Colors.white.withValues(alpha: 0.06),
                letterSpacing: 4,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: UniqloColors.charcoal.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: UniqloColors.gold,
                            width: 1,
                          ),
                        ),
                        child: const Text(
                          '★ PARIS ATELIER  •  SEASONAL DROP',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: UniqloColors.gold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'UNIQLO U  STREETWEAR COLLECTION',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Curated silhouettes in deep charcoal, crimson & brushed gold — explore all $totalItems signature LifeWear pieces.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.white.withValues(alpha: 0.85),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: UniqloColors.charcoal.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: UniqloColors.gold.withValues(alpha: 0.75),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$totalItems',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: UniqloColors.gold,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'ITEMS',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UniqloProductListCard extends StatelessWidget {
  final UniqloProduct product;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onQuickAdd;
  final VoidCallback onTap;

  const _UniqloProductListCard({
    required this.product,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onQuickAdd,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final itemNumber = product.id.toString().padLeft(2, '0');
    final isTopRated = product.rating >= 4.9;
    final accentColor = product.isNew
        ? UniqloColors.crimson
        : (isTopRated ? UniqloColors.gold : const Color(0xFF4B5568));
    final sizeText = product.sizes.length == 1
        ? product.sizes.first
        : '${product.sizes.first}–${product.sizes.last}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: UniqloColors.surface,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: UniqloColors.surfaceElevated,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: UniqloColors.border),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Left Color Accent Strip
                  Container(width: 4, color: accentColor),

                  // Card Inner Content
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Dark Studio Spotlight Product Thumbnail
                          Stack(
                            children: [
                              Container(
                                width: 112,
                                height: 118,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: UniqloColors.border,
                                  ),
                                  gradient: const RadialGradient(
                                    center: Alignment.center,
                                    radius: 0.85,
                                    colors: [
                                      Color(0xFF34394B),
                                      Color(0xFF1F222D),
                                    ],
                                  ),
                                ),
                                child: Hero(
                                  tag: 'uniqlo_item_${product.id}',
                                  child: Image.asset(
                                    product.imageUrl,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 6,
                                top: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: UniqloColors.charcoal.withValues(
                                      alpha: 0.9,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: UniqloColors.gold.withValues(
                                        alpha: 0.5,
                                      ),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    '#$itemNumber',
                                    style: const TextStyle(
                                      color: UniqloColors.gold,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              if (product.isNew || isTopRated)
                                Positioned(
                                  right: 6,
                                  bottom: 6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: product.isNew
                                          ? UniqloColors.crimson
                                          : UniqloColors.gold,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                    child: Text(
                                      product.isNew ? 'NEW' : 'BEST',
                                      style: TextStyle(
                                        color: product.isNew
                                            ? Colors.white
                                            : UniqloColors.charcoal,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 16),

                          // Middle Details Column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: UniqloColors.surfaceElevated,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: UniqloColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        product.category.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.8,
                                          color: UniqloColors.gold,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'CODE ${product.code}  •  $sizeText',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: UniqloColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  product.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: UniqloColors.textPrimary,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  product.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: UniqloColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Container(
                                      width: 15,
                                      height: 15,
                                      padding: const EdgeInsets.all(1.5),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: UniqloColors.gold.withValues(
                                            alpha: 0.7,
                                          ),
                                          width: 1,
                                        ),
                                      ),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: product.colorHex,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        product.colorName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: UniqloColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 16,
                                      color: UniqloColors.gold,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      '${product.rating}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: UniqloColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      ' (${product.reviews})',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: UniqloColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Right Price & Quick Action Column
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: onToggleFavorite,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: isFavorite
                                        ? UniqloColors.crimson.withValues(
                                            alpha: 0.16,
                                          )
                                        : UniqloColors.charcoal,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isFavorite
                                          ? UniqloColors.crimson
                                          : UniqloColors.border,
                                    ),
                                  ),
                                  child: Icon(
                                    isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    size: 16,
                                    color: isFavorite
                                        ? UniqloColors.crimson
                                        : UniqloColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                formatThb(product.price),
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w900,
                                  color: UniqloColors.crimson,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              InkWell(
                                borderRadius: BorderRadius.circular(5),
                                onTap: onQuickAdd,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: UniqloColors.crimson.withValues(
                                      alpha: 0.14,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: UniqloColors.crimson.withValues(
                                        alpha: 0.7,
                                      ),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.add_shopping_cart,
                                        size: 13,
                                        color: UniqloColors.crimson,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'ADD',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.7,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final int count;
  final Color badgeColor;
  final Color badgeTextColor;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderActionButton({
    required this.icon,
    required this.iconColor,
    required this.count,
    required this.badgeColor,
    this.badgeTextColor = Colors.white,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: UniqloColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: UniqloColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 19, color: iconColor),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: badgeTextColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
