import 'package:flutter/material.dart';
import '../models/store_models.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';

/// Gym Store Cart screen with quantity steppers, promo code (JOGGIE10),
/// price summary, and Place Order confirmation with 4-step tracking preview.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _promoController = TextEditingController();
  bool _promoApplied = false;
  String? _promoFeedback;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromoCode() {
    final code = _promoController.text.trim().toUpperCase();
    setState(() {
      if (code == 'JOGGIE10') {
        _promoApplied = true;
        _promoFeedback = '10% discount applied!';
      } else {
        _promoApplied = false;
        _promoFeedback = 'Try sample code JOGGIE10 for 10% off.';
      }
    });
  }

  void _showOrderConfirmationSheet(BuildContext context, StoreOrder order) {
    const timelineSteps = ['Packed', 'On the Way', 'Hub', 'Delivered'];
    showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: const BoxDecoration(
                  color: JoggieColors.limeSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 34,
                  color: Color(0xFF5FB81B),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'ORDER PLACED SUCCESSFULLY!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: JoggieColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Order #${order.id} • ${order.itemCount} item(s) • ${GymStoreCatalog.formatNpr(order.totalNpr)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: JoggieColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: JoggieColors.darkCard,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ORDER DELIVERY TIMELINE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: JoggieColors.lime,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: List.generate(timelineSteps.length, (index) {
                        final active = index == 0;
                        return Expanded(
                          child: Column(
                            children: [
                              Container(
                                height: 5,
                                margin: EdgeInsets.only(
                                  right:
                                      index == timelineSteps.length - 1 ? 0 : 6,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? JoggieColors.lime
                                      : const Color(0xFF323642),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                timelineSteps[index],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: active
                                      ? Colors.white
                                      : const Color(0xFF8C93A0),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              PrimaryLimeButton(
                label: 'BACK TO STORE',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = JoggieStateScope.of(context);
    final items = profile.cartItems;
    final subtotal = profile.cartSubtotalNpr;
    final discount = _promoApplied ? (subtotal * 0.10).round() : 0;
    final deliveryFee =
        subtotal == 0 ? 0 : (subtotal >= 3000 ? 0 : 150);
    final grandTotal = (subtotal - discount + deliveryFee).clamp(0, 999999);

    return Scaffold(
      backgroundColor: JoggieColors.surfaceAlt,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: JoggieColors.border),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: JoggieColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MY GYM CART',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                            color: JoggieColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${profile.cartItemCount} item(s) ready for checkout',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: JoggieColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (items.isEmpty)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 440),
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: JoggieColors.border),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              color: JoggieColors.limeSoft,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              size: 30,
                              color: JoggieColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'YOUR CART IS EMPTY',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: JoggieColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Browse protein, dumbbells, belts, and activewear in the Joggie Store.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: JoggieColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          PrimaryLimeButton(
                            label: 'BROWSE GYM STORE',
                            height: 48,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            else ...[
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        children: [
                          // Free Delivery Progress Hint
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color: JoggieColors.limeSoft,
                              borderRadius: BorderRadius.circular(14),
                              border:
                                  Border.all(color: JoggieColors.limeMuted),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.local_shipping_rounded,
                                  size: 18,
                                  color: JoggieColors.textPrimary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    subtotal >= 3000
                                        ? 'Free Delivery unlocked on this order!'
                                        : 'Add ${GymStoreCatalog.formatNpr(3000 - subtotal)} more for Free Delivery.',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: JoggieColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Cart Item Cards
                          ...items.map(
                            (item) => Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: JoggieColors.border),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 58,
                                    height: 58,
                                    decoration: BoxDecoration(
                                      color: JoggieColors.surface,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: ProductImage(
                                      imageAsset: item.product.imageAsset,
                                      fallbackIcon: item.product.icon,
                                      fallbackIconSize: 26,
                                      borderRadius: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.product.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: JoggieColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          item.selectedVariant,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: JoggieColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          GymStoreCatalog.formatNpr(
                                            item.lineTotalNpr,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w900,
                                            color: JoggieColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      GestureDetector(
                                        onTap: () => profile.removeFromCart(
                                          item.product.id,
                                          item.selectedVariant,
                                        ),
                                        child: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 19,
                                          color: JoggieColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: JoggieColors.surface,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            GestureDetector(
                                              onTap: () =>
                                                  profile.updateCartQuantity(
                                                item.product.id,
                                                item.selectedVariant,
                                                item.quantity - 1,
                                              ),
                                              child: const Icon(
                                                Icons.remove_rounded,
                                                size: 16,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 9,
                                              ),
                                              child: Text(
                                                '${item.quantity}',
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () =>
                                                  profile.updateCartQuantity(
                                                item.product.id,
                                                item.selectedVariant,
                                                item.quantity + 1,
                                              ),
                                              child: const Icon(
                                                Icons.add_rounded,
                                                size: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Promo Code Box
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: JoggieColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _promoController,
                                        textCapitalization:
                                            TextCapitalization.characters,
                                        decoration: const InputDecoration(
                                          hintText:
                                              'Promo code (try JOGGIE10)',
                                          hintStyle: TextStyle(
                                            fontSize: 12.5,
                                            color: JoggieColors.textMuted,
                                          ),
                                          border: InputBorder.none,
                                          isDense: true,
                                        ),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: _applyPromoCode,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: JoggieColors.dark,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: const Text(
                                        'APPLY',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (_promoFeedback != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    _promoFeedback!,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: _promoApplied
                                          ? const Color(0xFF5FB81B)
                                          : JoggieColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Order Summary Dark Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: JoggieColors.darkCard,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Column(
                              children: [
                                _SummaryRow(
                                  'Subtotal',
                                  GymStoreCatalog.formatNpr(subtotal),
                                ),
                                const SizedBox(height: 8),
                                _SummaryRow(
                                  'Delivery Fee',
                                  deliveryFee == 0
                                      ? 'FREE'
                                      : GymStoreCatalog.formatNpr(deliveryFee),
                                  highlight: deliveryFee == 0,
                                ),
                                if (discount > 0) ...[
                                  const SizedBox(height: 8),
                                  _SummaryRow(
                                    'Promo (JOGGIE10)',
                                    '- ${GymStoreCatalog.formatNpr(discount)}',
                                    highlight: true,
                                  ),
                                ],
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Divider(
                                    color: Color(0xFF2D313B),
                                    height: 1,
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'TOTAL PAYABLE',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.8,
                                        color: Color(0xFFA1A7B3),
                                      ),
                                    ),
                                    Text(
                                      GymStoreCatalog.formatNpr(grandTotal),
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        color: JoggieColors.lime,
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
              ),

              // Bottom Place Order Bar
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: JoggieColors.border)),
                ),
                child: PrimaryLimeButton(
                  label:
                      'PLACE ORDER • ${GymStoreCatalog.formatNpr(grandTotal)}',
                  onPressed: () {
                    final order = profile.placeOrder(
                      discountNpr: discount,
                      deliveryFeeNpr: deliveryFee,
                    );
                    _showOrderConfirmationSheet(context, order);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(
    this.label,
    this.value, {
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFFA1A7B3),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: highlight ? JoggieColors.lime : Colors.white,
          ),
        ),
      ],
    );
  }
}
