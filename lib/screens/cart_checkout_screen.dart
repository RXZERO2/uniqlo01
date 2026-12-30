import 'package:material_ui/material_ui.dart';
import '../models/uniqlo_product.dart';
import 'product_detail_screen.dart';

class CartItem {
  final UniqloProduct product;
  final String size;
  int quantity;

  CartItem({
    required this.product,
    required this.size,
    this.quantity = 1,
  });

  int get lineTotal => product.price * quantity;
}

enum PaymentMethod {
  promptPay,
  creditCard,
  eWallet,
  cod,
}

enum DeliveryMethod {
  clickAndCollect,
  homeDelivery,
}

class CartCheckoutScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final VoidCallback onCartChanged;
  final VoidCallback onOrderCompleted;

  const CartCheckoutScreen({
    super.key,
    required this.cartItems,
    required this.onCartChanged,
    required this.onOrderCompleted,
  });

  @override
  State<CartCheckoutScreen> createState() => _CartCheckoutScreenState();
}

class _CartCheckoutScreenState extends State<CartCheckoutScreen> {
  static const Color _canvas = Color(0xFF0E0F13);
  static const Color _charcoal = Color(0xFF141519);
  static const Color _surface = Color(0xFF1B1D24);
  static const Color _surfaceElevated = Color(0xFF232631);
  static const Color _border = Color(0xFF2B2F3D);
  static const Color _crimson = Color(0xFFFF1F2D);
  static const Color _gold = Color(0xFFF5B942);
  static const Color _success = Color(0xFF22C55E);
  static const Color _textPrimary = Color(0xFFF5F6F8);
  static const Color _textSecondary = Color(0xFFA0A6B5);
  static const Color _textMuted = Color(0xFF6E7485);

  DeliveryMethod _deliveryMethod = DeliveryMethod.clickAndCollect;
  PaymentMethod _paymentMethod = PaymentMethod.promptPay;
  String _selectedWallet = 'TrueMoney Wallet';
  String? _appliedPromo;
  bool _isProcessing = false;

  final TextEditingController _nameCtrl = TextEditingController(
    text: 'Alex Morgan (Demo User)',
  );
  final TextEditingController _phoneCtrl = TextEditingController(
    text: '081-234-5678',
  );
  final TextEditingController _addressCtrl = TextEditingController(
    text: 'CentralWorld Flagship Store, Bangkok 10330',
  );
  final TextEditingController _cardNumCtrl = TextEditingController(
    text: '4532 •••• •••• 8890',
  );
  final TextEditingController _cardExpCtrl = TextEditingController(
    text: '08/29',
  );
  final TextEditingController _cardCvvCtrl = TextEditingController(
    text: '842',
  );

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cardNumCtrl.dispose();
    _cardExpCtrl.dispose();
    _cardCvvCtrl.dispose();
    super.dispose();
  }

  int get _subtotal =>
      widget.cartItems.fold(0, (sum, item) => sum + item.lineTotal);

  int get _discount {
    if (_appliedPromo == 'UNIQLOU10') {
      return (_subtotal * 0.10).round();
    }
    if (_appliedPromo == 'WELCOME100' && _subtotal >= 500) {
      return 100;
    }
    return 0;
  }

  int get _shippingFee {
    if (widget.cartItems.isEmpty) return 0;
    if (_deliveryMethod == DeliveryMethod.clickAndCollect) return 0;
    return (_subtotal - _discount) >= 1500 ? 0 : 50;
  }

  int get _grandTotal {
    final total = _subtotal - _discount + _shippingFee;
    return total < 0 ? 0 : total;
  }

  int get _totalUnits =>
      widget.cartItems.fold(0, (sum, item) => sum + item.quantity);

  String _paymentLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.promptPay:
        return 'QR PromptPay (Simulated)';
      case PaymentMethod.creditCard:
        return 'Credit / Debit Card';
      case PaymentMethod.eWallet:
        return 'E-Wallet ($_selectedWallet)';
      case PaymentMethod.cod:
        return 'Cash on Delivery (COD)';
    }
  }

  Future<void> _submitPayment() async {
    if (widget.cartItems.isEmpty || _isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    final snapshotItems = widget.cartItems
        .map(
          (e) => CartItem(
            product: e.product,
            size: e.size,
            quantity: e.quantity,
          ),
        )
        .toList();
    final paidTotal = _grandTotal;
    final paidSubtotal = _subtotal;
    final paidDiscount = _discount;
    final paidShipping = _shippingFee;
    final paidMethod = _paymentLabel(_paymentMethod);
    final deliveryLabel = _deliveryMethod == DeliveryMethod.clickAndCollect
        ? 'Click & Collect (Store Pickup)'
        : 'Home Delivery (${_addressCtrl.text.trim()})';
    final orderNo =
        'UQ-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    widget.onOrderCompleted();
    setState(() {
      _isProcessing = false;
    });

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: _gold, width: 1.2),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: _success.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(color: _success, width: 1.6),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: _success,
                          size: 34,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Center(
                      child: Text(
                        'PAYMENT SUCCESSFUL',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.3,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Text(
                        'DEMO ORDER CONFIRMED • #$orderNo',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: _gold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Center(
                      child: Text(
                        'Sample Website Receipt — No real payment was charged.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: _textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _charcoal,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ReceiptMetaRow(
                            label: 'Customer',
                            value: _nameCtrl.text.trim(),
                          ),
                          const SizedBox(height: 6),
                          _ReceiptMetaRow(
                            label: 'Payment',
                            value: paidMethod,
                          ),
                          const SizedBox(height: 6),
                          _ReceiptMetaRow(
                            label: 'Delivery',
                            value: deliveryLabel,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(height: 1, color: _border),
                          ),
                          ...snapshotItems.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.quantity}x ${item.product.name} (${item.size})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: _textSecondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    formatThb(item.lineTotal),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: _textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Divider(height: 1, color: _border),
                          ),
                          _ReceiptMetaRow(
                            label: 'Subtotal',
                            value: formatThb(paidSubtotal),
                          ),
                          if (paidDiscount > 0) ...[
                            const SizedBox(height: 4),
                            _ReceiptMetaRow(
                              label: 'Promo Discount',
                              value: '- ${formatThb(paidDiscount)}',
                              valueColor: _success,
                            ),
                          ],
                          const SizedBox(height: 4),
                          _ReceiptMetaRow(
                            label: 'Shipping',
                            value: paidShipping == 0
                                ? 'FREE'
                                : formatThb(paidShipping),
                            valueColor: paidShipping == 0 ? _gold : null,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Text(
                                'TOTAL PAID (DEMO)',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.9,
                                  color: _textPrimary,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                formatThb(paidTotal),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: _crimson,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _crimson,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'DONE • BACK TO UNIQLO STORE',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.cartItems;

    return Scaffold(
      backgroundColor: _canvas,
      appBar: AppBar(
        backgroundColor: _charcoal,
        foregroundColor: _textPrimary,
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 16, color: _gold),
            const SizedBox(width: 8),
            Text(
              'DEMO CHECKOUT & PAYMENT ($_totalUnits)',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.3,
                color: _textPrimary,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: items.isEmpty
                ? _buildEmptyBag()
                : Column(
                    children: [
                      // Demo Disclaimer Banner
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _gold.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _gold.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: _gold,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'SAMPLE WEBSITE NOTICE: Simulated checkout for demonstration purposes only. No real payment is processed.',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: _textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 760;

                            final bagCard = _SectionCard(
                              stepNumber: '01',
                              title: 'SHOPPING BAG ITEMS',
                              subtitle:
                                  'Selected LifeWear items ($_totalUnits pcs)',
                              child: Column(
                                children: List.generate(items.length, (index) {
                                  final cartItem = items[index];
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: index == items.length - 1
                                          ? 0
                                          : 12,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: _charcoal,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: _border),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 64,
                                            height: 68,
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              gradient: const RadialGradient(
                                                colors: [
                                                  Color(0xFF34394B),
                                                  Color(0xFF1E212B),
                                                ],
                                              ),
                                            ),
                                            child: Image.asset(
                                              cartItem.product.imageUrl,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  cartItem.product.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: _textPrimary,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  'Size: ${cartItem.size}  •  ${cartItem.product.colorName}',
                                                  style: const TextStyle(
                                                    fontSize: 11.5,
                                                    color: _textSecondary,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  formatThb(cartItem.lineTotal),
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w900,
                                                    color: _crimson,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            decoration: BoxDecoration(
                                              color: _surface,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: _border,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      if (cartItem.quantity >
                                                          1) {
                                                        cartItem.quantity--;
                                                      } else {
                                                        items.removeAt(index);
                                                      }
                                                    });
                                                    widget.onCartChanged();
                                                  },
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(6),
                                                    child: Icon(
                                                      cartItem.quantity == 1
                                                          ? Icons.delete_outline
                                                          : Icons.remove,
                                                      size: 16,
                                                      color:
                                                          cartItem.quantity == 1
                                                          ? _crimson
                                                          : _textPrimary,
                                                    ),
                                                  ),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                      ),
                                                  child: Text(
                                                    '${cartItem.quantity}',
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: _textPrimary,
                                                    ),
                                                  ),
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      cartItem.quantity++;
                                                    });
                                                    widget.onCartChanged();
                                                  },
                                                  child: const Padding(
                                                    padding: EdgeInsets.all(6),
                                                    child: Icon(
                                                      Icons.add,
                                                      size: 16,
                                                      color: _textPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            );

                            final deliveryCard = _SectionCard(
                              stepNumber: '02',
                              title: 'DELIVERY OPTIONS',
                              subtitle:
                                  'Choose store pickup or standard shipping',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _SelectableOptionTile(
                                          isSelected:
                                              _deliveryMethod ==
                                              DeliveryMethod.clickAndCollect,
                                          icon: Icons.storefront_outlined,
                                          title: 'Click & Collect',
                                          subtitle: 'UNIQLO Store Pickup',
                                          badge: 'FREE',
                                          onTap: () => setState(() {
                                            _deliveryMethod =
                                                DeliveryMethod.clickAndCollect;
                                          }),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _SelectableOptionTile(
                                          isSelected:
                                              _deliveryMethod ==
                                              DeliveryMethod.homeDelivery,
                                          icon: Icons.local_shipping_outlined,
                                          title: 'Home Delivery',
                                          subtitle: 'Free on orders >= 1,500',
                                          badge: (_subtotal - _discount) >= 1500
                                              ? 'FREE'
                                              : 'THB 50',
                                          onTap: () => setState(() {
                                            _deliveryMethod =
                                                DeliveryMethod.homeDelivery;
                                          }),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _DarkTextField(
                                          controller: _nameCtrl,
                                          label: 'Recipient Name',
                                          icon: Icons.person_outline,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _DarkTextField(
                                          controller: _phoneCtrl,
                                          label: 'Phone Number',
                                          icon: Icons.phone_outlined,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  _DarkTextField(
                                    controller: _addressCtrl,
                                    label:
                                        _deliveryMethod ==
                                            DeliveryMethod.clickAndCollect
                                        ? 'Selected Store Branch'
                                        : 'Shipping Address',
                                    icon: Icons.location_on_outlined,
                                  ),
                                ],
                              ),
                            );

                            final paymentCard = _SectionCard(
                              stepNumber: '03',
                              title: 'PAYMENT METHOD',
                              subtitle:
                                  'Select simulated payment option (Demo)',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      _PaymentMethodChip(
                                        icon: Icons.qr_code_2_rounded,
                                        label: 'QR PromptPay',
                                        sub: 'Instant QR Scan',
                                        isSelected:
                                            _paymentMethod ==
                                            PaymentMethod.promptPay,
                                        onTap: () => setState(() {
                                          _paymentMethod =
                                              PaymentMethod.promptPay;
                                        }),
                                      ),
                                      _PaymentMethodChip(
                                        icon: Icons.credit_card_rounded,
                                        label: 'Credit / Debit',
                                        sub: 'VISA • Master • JCB',
                                        isSelected:
                                            _paymentMethod ==
                                            PaymentMethod.creditCard,
                                        onTap: () => setState(() {
                                          _paymentMethod =
                                              PaymentMethod.creditCard;
                                        }),
                                      ),
                                      _PaymentMethodChip(
                                        icon:
                                            Icons.account_balance_wallet_outlined,
                                        label: 'E-Wallet',
                                        sub: 'TrueMoney • ShopeePay',
                                        isSelected:
                                            _paymentMethod ==
                                            PaymentMethod.eWallet,
                                        onTap: () => setState(() {
                                          _paymentMethod =
                                              PaymentMethod.eWallet;
                                        }),
                                      ),
                                      _PaymentMethodChip(
                                        icon: Icons.payments_outlined,
                                        label: 'Cash on Delivery',
                                        sub: 'Pay upon arrival',
                                        isSelected:
                                            _paymentMethod == PaymentMethod.cod,
                                        onTap: () => setState(() {
                                          _paymentMethod = PaymentMethod.cod;
                                        }),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  _buildActivePaymentPanel(),
                                ],
                              ),
                            );

                            final promoCard = _SectionCard(
                              stepNumber: '04',
                              title: 'UNIQLO COUPON & PROMO',
                              subtitle: 'Apply promotional discount code',
                              child: Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  _PromoChip(
                                    code: 'UNIQLOU10',
                                    desc: '10% OFF Entire Bag',
                                    isSelected: _appliedPromo == 'UNIQLOU10',
                                    onTap: () {
                                      setState(() {
                                        _appliedPromo =
                                            _appliedPromo == 'UNIQLOU10'
                                            ? null
                                            : 'UNIQLOU10';
                                      });
                                    },
                                  ),
                                  _PromoChip(
                                    code: 'WELCOME100',
                                    desc: 'THB 100 OFF (Min. 500)',
                                    isSelected: _appliedPromo == 'WELCOME100',
                                    onTap: () {
                                      setState(() {
                                        _appliedPromo =
                                            _appliedPromo == 'WELCOME100'
                                            ? null
                                            : 'WELCOME100';
                                      });
                                    },
                                  ),
                                ],
                              ),
                            );

                            final summaryCard = _SectionCard(
                              stepNumber: '05',
                              title: 'ORDER SUMMARY',
                              subtitle: 'Price breakdown (7% VAT included)',
                              child: Column(
                                children: [
                                  _SummaryRow(
                                    label: 'Items Subtotal ($_totalUnits pcs)',
                                    value: formatThb(_subtotal),
                                  ),
                                  if (_discount > 0) ...[
                                    const SizedBox(height: 8),
                                    _SummaryRow(
                                      label: 'Promo Discount ($_appliedPromo)',
                                      value: '- ${formatThb(_discount)}',
                                      valueColor: _success,
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  _SummaryRow(
                                    label: 'Shipping Fee',
                                    value: _shippingFee == 0
                                        ? 'FREE'
                                        : formatThb(_shippingFee),
                                    valueColor: _shippingFee == 0
                                        ? _gold
                                        : _textPrimary,
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Divider(height: 1, color: _border),
                                  ),
                                  Row(
                                    children: [
                                      const Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'GRAND TOTAL',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w900,
                                                color: _textPrimary,
                                              ),
                                            ),
                                            Text(
                                              '7% VAT included • Sample Order',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: _textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        formatThb(_grandTotal),
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          color: _crimson,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );

                            if (isWide) {
                              return SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  14,
                                  16,
                                  24,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          bagCard,
                                          const SizedBox(height: 14),
                                          deliveryCard,
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          paymentCard,
                                          const SizedBox(height: 14),
                                          promoCard,
                                          const SizedBox(height: 14),
                                          summaryCard,
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                14,
                                16,
                                24,
                              ),
                              child: Column(
                                children: [
                                  bagCard,
                                  const SizedBox(height: 14),
                                  paymentCard,
                                  const SizedBox(height: 14),
                                  deliveryCard,
                                  const SizedBox(height: 14),
                                  promoCard,
                                  const SizedBox(height: 14),
                                  summaryCard,
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      // Sticky Confirm Payment Footer Bar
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
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _paymentLabel(_paymentMethod).toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.9,
                                    color: _gold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  formatThb(_grandTotal),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: _textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: SizedBox(
                                height: 50,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _crimson,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: _isProcessing
                                      ? null
                                      : _submitPayment,
                                  child: _isProcessing
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          'CONFIRM & PAY  •  ${formatThb(_grandTotal)}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.9,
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

  Widget _buildActivePaymentPanel() {
    switch (_paymentMethod) {
      case PaymentMethod.promptPay:
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _charcoal,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _gold.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              Container(
                width: 112,
                height: 112,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomPaint(
                  painter: _SimulatedQrPainter(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'DEMO QR PROMPTPAY',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.9,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'UNIQLO DEMO STORE (SAMPLE ONLY)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Simulated QR code for educational demo only. Click Confirm & Pay below to complete sample order.',
                      style: TextStyle(
                        fontSize: 12,
                        color: _textSecondary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Amount Due: ${formatThb(_grandTotal)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: _gold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

      case PaymentMethod.creditCard:
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _charcoal,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border),
          ),
          child: Column(
            children: [
              _DarkTextField(
                controller: _cardNumCtrl,
                label: 'Card Number (Sample)',
                icon: Icons.credit_card,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _DarkTextField(
                      controller: _cardExpCtrl,
                      label: 'Expiry Date (MM/YY)',
                      icon: Icons.calendar_today_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DarkTextField(
                      controller: _cardCvvCtrl,
                      label: 'CVV / CVC',
                      icon: Icons.shield_outlined,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

      case PaymentMethod.eWallet:
        final wallets = ['TrueMoney Wallet', 'ShopeePay', 'LINE Pay'];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _charcoal,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            children: wallets.map((w) {
              final active = _selectedWallet == w;
              return InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => setState(() => _selectedWallet = w),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? _crimson.withValues(alpha: 0.16)
                        : _surfaceElevated,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: active ? _crimson : _border,
                    ),
                  ),
                  child: Text(
                    w,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: active ? Colors.white : _textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );

      case PaymentMethod.cod:
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _charcoal,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border),
          ),
          child: const Row(
            children: [
              Icon(Icons.local_shipping_outlined, color: _gold, size: 22),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Pay upon parcel delivery with cash or QR scan (Simulated Demo Order — no actual shipment).',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: _textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildEmptyBag() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _surface,
                shape: BoxShape.circle,
                border: Border.all(color: _border),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 32,
                color: _gold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'YOUR SHOPPING BAG IS EMPTY',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add any item from the 20-item LifeWear catalog to test the demo checkout.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: _textSecondary),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _crimson,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'EXPLORE 20 UNIQLO ITEMS',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String subtitle;
  final Widget child;

  const _SectionCard({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1D24),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2B2F3D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5B942).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: const Color(0xFFF5B942).withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  stepNumber,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFF5B942),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: Color(0xFFF5F6F8),
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFFA0A6B5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SelectableOptionTile extends StatelessWidget {
  final bool isSelected;
  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final VoidCallback onTap;

  const _SelectableOptionTile({
    required this.isSelected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFFFF1F2D);
    const gold = Color(0xFFF5B942);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? crimson.withValues(alpha: 0.12)
              : const Color(0xFF141519),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? crimson : const Color(0xFF2B2F3D),
            width: isSelected ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected ? crimson : const Color(0xFFA0A6B5),
                ),
                const Spacer(),
                Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFFF5F6F8),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFFA0A6B5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodChip({
    required this.icon,
    required this.label,
    required this.sub,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFFFF1F2D);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 198,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? crimson.withValues(alpha: 0.14)
              : const Color(0xFF141519),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? crimson : const Color(0xFF2B2F3D),
            width: isSelected ? 1.4 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? crimson : const Color(0xFFF5B942),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFF5F6F8),
                    ),
                  ),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFFA0A6B5),
                    ),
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

class _PromoChip extends StatelessWidget {
  final String code;
  final String desc;
  final bool isSelected;
  final VoidCallback onTap;

  const _PromoChip({
    required this.code,
    required this.desc,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFF5B942);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? gold.withValues(alpha: 0.16)
              : const Color(0xFF141519),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? gold : const Color(0xFF2B2F3D),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.local_offer_outlined,
              size: 16,
              color: gold,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '$code • $desc',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? const Color(0xFFF5F6F8)
                      : const Color(0xFFA0A6B5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;

  const _DarkTextField({
    required this.controller,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 13, color: Color(0xFFF5F6F8)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12, color: Color(0xFFA0A6B5)),
        prefixIcon: Icon(icon, size: 18, color: const Color(0xFFF5B942)),
        filled: true,
        fillColor: const Color(0xFF141519),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF2B2F3D)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFFF1F2D), width: 1.3),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFFF5F6F8),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: Color(0xFFA0A6B5)),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _ReceiptMetaRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ReceiptMetaRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFFA0A6B5)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: valueColor ?? const Color(0xFFF5F6F8),
            ),
          ),
        ),
      ],
    );
  }
}

class _SimulatedQrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const grid = 15;
    final cell = size.width / grid;
    final darkPaint = Paint()..color = const Color(0xFF111827);
    final redPaint = Paint()..color = const Color(0xFFE60012);

    void drawFinder(int ox, int oy) {
      for (int y = 0; y < 5; y++) {
        for (int x = 0; x < 5; x++) {
          final isOuter = x == 0 || x == 4 || y == 0 || y == 4;
          final isCenter = x >= 1 && x <= 3 && y >= 1 && y <= 3;
          final isInnerHole =
              (x == 1 || x == 3 || y == 1 || y == 3) &&
              !(x == 2 && y == 2);
          if (isOuter || (isCenter && !isInnerHole)) {
            canvas.drawRect(
              Rect.fromLTWH((ox + x) * cell, (oy + y) * cell, cell, cell),
              darkPaint,
            );
          }
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(grid - 5, 0);
    drawFinder(0, grid - 5);

    for (int y = 0; y < grid; y++) {
      for (int x = 0; x < grid; x++) {
        final inTopLeft = x < 6 && y < 6;
        final inTopRight = x >= grid - 6 && y < 6;
        final inBottomLeft = x < 6 && y >= grid - 6;
        final inCenterLogo = x >= 6 && x <= 8 && y >= 6 && y <= 8;
        if (inTopLeft || inTopRight || inBottomLeft || inCenterLogo) continue;

        if (((x * 7 + y * 13 + x * y) % 3) == 0) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell * 0.92, cell * 0.92),
            darkPaint,
          );
        }
      }
    }

    // Center Uniqlo red mini square emblem
    canvas.drawRect(
      Rect.fromLTWH(6 * cell, 6 * cell, 3 * cell, 3 * cell),
      redPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
