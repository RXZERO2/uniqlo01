import 'package:material_ui/material_ui.dart';
import 'models/uniqlo_product.dart';
import 'screens/product_detail_screen.dart';

void main() {
  runApp(const UniqloApp());
}

class UniqloApp extends StatelessWidget {
  const UniqloApp({super.key});

  static const Color uniqloRed = Color(0xFFE60012);
  static const Color inkBlack = Color(0xFF1B1B1B);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UNIQLO Store',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: uniqloRed,
          primary: uniqloRed,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F7F8),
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
  int _cartCount = 0;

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

  void _addToCart(int qty) {
    setState(() {
      _cartCount += qty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final products = _filteredProducts;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: UniqloApp.inkBlack,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              color: UniqloApp.uniqloRed,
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
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'UNIQLO',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.6,
                    color: UniqloApp.inkBlack,
                  ),
                ),
                Text(
                  'LIFEWEAR CATALOG',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Wishlist (${_favoriteIds.length})',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: UniqloApp.inkBlack,
                      duration: const Duration(seconds: 1),
                      content: Text(
                        'Wishlist has ${_favoriteIds.length} saved item(s)',
                      ),
                    ),
                  );
                },
                icon: Icon(
                  _favoriteIds.isNotEmpty
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: _favoriteIds.isNotEmpty
                      ? UniqloApp.uniqloRed
                      : UniqloApp.inkBlack,
                ),
              ),
              if (_favoriteIds.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: _BadgeDot(count: _favoriteIds.length),
                ),
            ],
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Shopping Bag ($_cartCount)',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: UniqloApp.inkBlack,
                      duration: const Duration(seconds: 1),
                      content: Text('Shopping bag has $_cartCount item(s)'),
                    ),
                  );
                },
                icon: const Icon(Icons.shopping_bag_outlined),
              ),
              if (_cartCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: _BadgeDot(count: _cartCount),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search & Category Filter Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search by keyword or item code...',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF9CA3AF),
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        size: 20,
                        color: Color(0xFF6B7280),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF3F4F6),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = category == _selectedCategory;
                      final label = category == 'All'
                          ? 'ALL (${UniqloProduct.samples.length})'
                          : category.toUpperCase();
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? UniqloApp.inkBlack
                                : Colors.white,
                            border: Border.all(
                              color: isSelected
                                  ? UniqloApp.inkBlack
                                  : const Color(0xFFD1D5DB),
                            ),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: isSelected
                                  ? Colors.white
                                  : UniqloApp.inkBlack,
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
          const Divider(height: 1, color: Color(0xFFE5E7EB)),

          // Item Count Bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: const Color(0xFFF7F7F8),
            child: Row(
              children: [
                Text(
                  'SHOWING ${products.length} OF ${UniqloProduct.samples.length} ITEMS',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: Color(0xFF4B5563),
                  ),
                ),
                const Spacer(),
                const Text(
                  'LIST VIEW',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: UniqloApp.uniqloRed,
                  ),
                ),
              ],
            ),
          ),

          // Main 20-Item ListView
          Expanded(
            child: products.isEmpty
                ? const Center(
                    child: Text(
                      'No matching Uniqlo items found.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final isFav = _favoriteIds.contains(product.id);
                      return _UniqloProductListCard(
                        product: product,
                        isFavorite: isFav,
                        onToggleFavorite: () => _toggleFavorite(product.id),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => ProductDetailScreen(
                                product: product,
                                isFavorite: _favoriteIds.contains(product.id),
                                onToggleFavorite: () =>
                                    _toggleFavorite(product.id),
                                onAddToCart: _addToCart,
                              ),
                            ),
                          );
                        },
                      );
                    },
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
  final VoidCallback onTap;

  const _UniqloProductListCard({
    required this.product,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final itemNumber = product.id.toString().padLeft(2, '0');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image Thumbnail
                Stack(
                  children: [
                    Container(
                      width: 112,
                      height: 124,
                      color: const Color(0xFFF4F4F5),
                      padding: const EdgeInsets.all(8),
                      child: Hero(
                        tag: 'uniqlo_item_${product.id}',
                        child: Image.asset(
                          product.imageUrl,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        color: UniqloApp.inkBlack,
                        child: Text(
                          '#$itemNumber',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    if (product.isNew)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          color: UniqloApp.uniqloRed,
                          child: const Text(
                            'NEW',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),

                // Product Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              product.sizes.length == 1
                                  ? '${product.category.toUpperCase()}  •  ${product.sizes.first}'
                                  : '${product.category.toUpperCase()}  •  ${product.sizes.first}–${product.sizes.last}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.7,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: onToggleFavorite,
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 19,
                                color: isFavorite
                                    ? UniqloApp.uniqloRed
                                    : const Color(0xFF9CA3AF),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: UniqloApp.inkBlack,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: product.colorHex,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFD1D5DB),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              product.colorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF4B5563),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatThb(product.price),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: UniqloApp.uniqloRed,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.star,
                            size: 14,
                            color: UniqloApp.inkBlack,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${product.rating}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: UniqloApp.inkBlack,
                            ),
                          ),
                          Text(
                            ' (${product.reviews})',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ],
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

class _BadgeDot extends StatelessWidget {
  final int count;

  const _BadgeDot({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: UniqloApp.uniqloRed,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
