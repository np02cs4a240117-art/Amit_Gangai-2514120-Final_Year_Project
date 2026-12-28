import 'package:flutter/material.dart';
import '../models/store_models.dart';
import '../models/user_profile.dart';
import '../theme/joggie_theme.dart';
import '../widgets/joggie_widgets.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

/// Gym Store Product List screen with search, category filters,
/// featured promo banner, responsive product grid, and live cart badge.
class GymStoreScreen extends StatefulWidget {
  const GymStoreScreen({
    super.key,
    this.showBackButton = false,
  });

  final bool showBackButton;

  @override
  State<GymStoreScreen> createState() => _GymStoreScreenState();
}

class _GymStoreScreenState extends State<GymStoreScreen> {
  StoreCategory _selectedCategory = StoreCategory.all;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GymProduct> get _filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    return GymStoreCatalog.products.where((product) {
      final matchesCategory = _selectedCategory == StoreCategory.all ||
          product.category == _selectedCategory;
      final matchesSearch = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.label.toLowerCase().contains(query) ||
          product.sellerName.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _openCart(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CartScreen()),
    );
  }

  void _openProductDetail(BuildContext context, GymProduct product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  void _showOrdersSheet(BuildContext context, UserProfileState profile) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        const steps = ['Packed', 'On the Way', 'Hub', 'Delivered'];
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'MY STORE ORDERS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: JoggieColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Live 4-step delivery tracking from verified Joggie sellers.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: JoggieColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              if (profile.orders.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: JoggieColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'No orders placed yet. Add items to your cart and place an order to see live delivery steps.',
                    style: TextStyle(
                      fontSize: 13,
                      color: JoggieColors.textSecondary,
                    ),
                  ),
                )
              else
                ...profile.orders.take(3).map(
                      (order) => Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: JoggieColors.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Order #${order.id}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                    color: JoggieColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  GymStoreCatalog.formatNpr(order.totalNpr),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF5FB81B),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${order.itemCount} item(s) • Status: ${steps[order.statusStep]}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: JoggieColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: List.generate(steps.length, (idx) {
                                final active = idx <= order.statusStep;
                                return Expanded(
                                  child: Column(
                                    children: [
                                      Container(
                                        height: 4,
                                        margin: EdgeInsets.only(
                                          right: idx == steps.length - 1 ? 0 : 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: active
                                              ? JoggieColors.lime
                                              : JoggieColors.border,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        steps[idx],
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: active
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          color: active
                                              ? JoggieColors.textPrimary
                                              : JoggieColors.textMuted,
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
    final products = _filteredProducts;
    final bottomSpace = widget.showBackButton ? 32.0 : 112.0;

    return Scaffold(
      backgroundColor: JoggieColors.surfaceAlt,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 14, 20, bottomSpace),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Header with Cart & Orders buttons
                  Row(
                    children: [
                      if (widget.showBackButton) ...[
                        GestureDetector(
                          onTap: () => Navigator.of(context).maybePop(),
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
                      ],
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'JOGGIE GYM STORE',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.4,
                                color: JoggieColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Verified gear, supplements & apparel.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: JoggieColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _showOrdersSheet(context, profile),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: JoggieColors.border),
                          ),
                          child: const Icon(
                            Icons.local_shipping_outlined,
                            size: 19,
                            color: JoggieColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _CartIconButton(
                        itemCount: profile.cartItemCount,
                        onTap: () => _openCart(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Promo Dark Hero Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: JoggieColors.darkCard,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: JoggieColors.lime,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'CODE: JOGGIE10 • 10% OFF',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.4,
                                    color: JoggieColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'UPGRADE YOUR HOME & GYM SETUP',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  height: 1.15,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Free delivery across Nepal on orders above NPR 3,000.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFFA1A7B3),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: const Color(0xFF222630),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: JoggieColors.lime.withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Icon(
                            Icons.shopping_bag_rounded,
                            size: 30,
                            color: JoggieColors.lime,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Search Bar
                  TextField(
                    key: const ValueKey('store-search-input'),
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search whey, dumbbells, belt, apparel...',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: JoggieColors.textMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: JoggieColors.textSecondary,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            const BorderSide(color: JoggieColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide:
                            const BorderSide(color: JoggieColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: JoggieColors.limePressed,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Category Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: StoreCategory.values.map((category) {
                        final selected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCategory = category),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? JoggieColors.dark
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: selected
                                      ? JoggieColors.dark
                                      : JoggieColors.border,
                                ),
                              ),
                              child: Text(
                                category.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: selected
                                      ? JoggieColors.lime
                                      : JoggieColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Section Count Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedCategory.label.toUpperCase()} PRODUCTS',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                          color: JoggieColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${products.length} items',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: JoggieColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (products.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: JoggieColors.border),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 34,
                            color: JoggieColors.textMuted,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'No matching products found',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: JoggieColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = constraints.maxWidth >= 760
                            ? 3
                            : 2;
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: products.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return _ProductGridCard(
                              product: product,
                              isFavorite: profile.isFavorite(product.id),
                              onToggleFavorite: () =>
                                  profile.toggleFavorite(product.id),
                              onTap: () => _openProductDetail(context, product),
                              onQuickAdd: () {
                                profile.addToCart(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('Added ${product.name} to cart.'),
                                    behavior: SnackBarBehavior.floating,
                                    action: SnackBarAction(
                                      label: 'VIEW CART',
                                      textColor: JoggieColors.lime,
                                      onPressed: () => _openCart(context),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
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

class _CartIconButton extends StatelessWidget {
  const _CartIconButton({
    required this.itemCount,
    required this.onTap,
  });

  final int itemCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('store-cart-button'),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: JoggieColors.dark,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_cart_outlined,
              size: 19,
              color: Colors.white,
            ),
          ),
          if (itemCount > 0)
            Positioned(
              right: -3,
              top: -3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: JoggieColors.lime,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  '$itemCount',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: JoggieColors.textPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductGridCard extends StatelessWidget {
  const _ProductGridCard({
    required this.product,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
    required this.onQuickAdd,
  });

  final GymProduct product;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('store-product-${product.id}'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: JoggieColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Showcase Artwork
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: JoggieColors.surface,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ProductImage(
                        imageAsset: product.imageAsset,
                        fallbackIcon: product.icon,
                        fallbackIconSize: 30,
                        borderRadius: 15,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: JoggieColors.dark,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          product.badge,
                          style: const TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: JoggieColors.lime,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: onToggleFavorite,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 15,
                            color: isFavorite
                                ? const Color(0xFFEF4444)
                                : JoggieColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  product.category.label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: JoggieColors.textMuted,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.star_rounded,
                  size: 13,
                  color: Color(0xFFF59E0B),
                ),
                const SizedBox(width: 2),
                Text(
                  '${product.rating}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: JoggieColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: JoggieColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  GymStoreCatalog.formatNpr(product.priceNpr),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: JoggieColors.textPrimary,
                  ),
                ),
                GestureDetector(
                  key: ValueKey('quick-add-${product.id}'),
                  onTap: onQuickAdd,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: JoggieColors.lime,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      size: 19,
                      color: JoggieColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
