import 'package:material_ui/material_ui.dart';
import '../models/uniqlo_product.dart';

String formatThb(int amount) {
  final str = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    final posFromRight = str.length - i;
    buffer.write(str[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buffer.write(',');
    }
  }
  return 'THB ${buffer.toString()}';
}

class ProductDetailScreen extends StatefulWidget {
  final UniqloProduct product;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final void Function(String size, int quantity) onAddToCart;
  final void Function(String size, int quantity) onBuyNow;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onAddToCart,
    required this.onBuyNow,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String _selectedSize;
  late bool _isFavorite;
  int _quantity = 1;

  static const Color _canvas = Color(0xFF0E0F13);
  static const Color _charcoal = Color(0xFF141519);
  static const Color _surface = Color(0xFF1B1D24);
  static const Color _border = Color(0xFF2B2F3D);
  static const Color _crimson = Color(0xFFFF1F2D);
  static const Color _gold = Color(0xFFF5B942);
  static const Color _textPrimary = Color(0xFFF5F6F8);
  static const Color _textSecondary = Color(0xFFA0A6B5);

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.product.sizes.contains('M')
        ? 'M'
        : widget.product.sizes.first;
    _isFavorite = widget.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final totalPrice = product.price * _quantity;

    return Scaffold(
      backgroundColor: _canvas,
      appBar: AppBar(
        backgroundColor: _charcoal,
        foregroundColor: _textPrimary,
        elevation: 0,
        title: Text(
          '${product.category.toUpperCase()}  •  #${product.code}',
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: _gold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Wishlist',
            onPressed: () {
              setState(() {
                _isFavorite = !_isFavorite;
              });
              widget.onToggleFavorite();
            },
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? _crimson : _textPrimary,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Dark Studio Spotlight Hero Stage
                          Container(
                            width: double.infinity,
                            height: 300,
                            padding: const EdgeInsets.all(24),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: _border),
                              ),
                              gradient: RadialGradient(
                                center: Alignment.center,
                                radius: 0.75,
                                colors: [
                                  Color(0xFF363C50),
                                  Color(0xFF181A22),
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
                          Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (product.isNew) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _crimson,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: const Text(
                                          'NEW ARRIVAL',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _gold.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: _gold.withValues(alpha: 0.5),
                                        ),
                                      ),
                                      child: Text(
                                        'ITEM #${product.code}',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: _gold,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 18,
                                      color: _gold,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${product.rating} (${product.reviews} reviews)',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: _textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  product.name,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: _textPrimary,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  formatThb(product.price),
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                    color: _crimson,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                const Divider(height: 1, color: _border),
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    const Text(
                                      'COLOR: ',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.9,
                                        color: _textSecondary,
                                      ),
                                    ),
                                    Text(
                                      product.colorName.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.9,
                                        color: _gold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  width: 36,
                                  height: 36,
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _gold,
                                      width: 1.6,
                                    ),
                                  ),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: product.colorHex,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Row(
                                  children: [
                                    const Text(
                                      'SELECT SIZE: ',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.9,
                                        color: _textSecondary,
                                      ),
                                    ),
                                    Text(
                                      _selectedSize,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.9,
                                        color: _textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: product.sizes.map((size) {
                                    final isSelected = size == _selectedSize;
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(6),
                                      onTap: () {
                                        setState(() {
                                          _selectedSize = size;
                                        });
                                      },
                                      child: Container(
                                        constraints: const BoxConstraints(
                                          minWidth: 50,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 15,
                                          vertical: 11,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? _crimson
                                              : _charcoal,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: isSelected
                                                ? _crimson
                                                : _border,
                                            width: 1.4,
                                          ),
                                        ),
                                        child: Text(
                                          size,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: isSelected
                                                ? Colors.white
                                                : _textPrimary,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 22),
                                const Text(
                                  'QUANTITY',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.9,
                                    color: _textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: _charcoal,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: _border,
                                          width: 1.4,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            onPressed: _quantity > 1
                                                ? () => setState(
                                                    () => _quantity--,
                                                  )
                                                : null,
                                            icon: const Icon(
                                              Icons.remove,
                                              size: 18,
                                            ),
                                          ),
                                          SizedBox(
                                            width: 36,
                                            child: Text(
                                              '$_quantity',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w800,
                                                color: _textPrimary,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: _quantity < 10
                                                ? () => setState(
                                                    () => _quantity++,
                                                  )
                                                : null,
                                            icon: const Icon(
                                              Icons.add,
                                              size: 18,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        const Text(
                                          'SUBTOTAL',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.9,
                                            color: _textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          formatThb(totalPrice),
                                          style: const TextStyle(
                                            fontSize: 19,
                                            fontWeight: FontWeight.w900,
                                            color: _gold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                const Divider(height: 1, color: _border),
                                const SizedBox(height: 18),
                                const Text(
                                  'LIFEWEAR DESIGN NOTES',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                    color: _gold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  product.description,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.6,
                                    color: _textSecondary,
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

                // Sticky Bottom CTA Bar (Add to Bag + Buy Now / Instant Checkout)
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: const BoxDecoration(
                    color: _charcoal,
                    border: Border(
                      top: BorderSide(color: _border, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _textPrimary,
                              backgroundColor: _surface,
                              side: const BorderSide(color: _gold, width: 1.3),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              widget.onAddToCart(_selectedSize, _quantity);
                              Navigator.pop(context);
                            },
                            icon: const Icon(
                              Icons.add_shopping_cart,
                              size: 18,
                              color: _gold,
                            ),
                            label: const Text(
                              'ADD TO BAG',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 52,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _crimson,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              widget.onBuyNow(_selectedSize, _quantity);
                            },
                            icon: const Icon(
                              Icons.payment_rounded,
                              size: 18,
                            ),
                            label: Text(
                              'BUY NOW  •  ${formatThb(totalPrice)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                              ),
                            ),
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
    );
  }
}
