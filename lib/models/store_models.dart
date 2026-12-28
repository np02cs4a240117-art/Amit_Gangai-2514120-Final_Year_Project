import 'package:flutter/material.dart';

enum StoreCategory { all, supplements, equipment, apparel, accessories }

extension StoreCategoryInfo on StoreCategory {
  String get label {
    switch (this) {
      case StoreCategory.all:
        return 'All';
      case StoreCategory.supplements:
        return 'Supplements';
      case StoreCategory.equipment:
        return 'Equipment';
      case StoreCategory.apparel:
        return 'Apparel';
      case StoreCategory.accessories:
        return 'Accessories';
    }
  }
}

/// A gym product sold by a verified Joggie vendor.
class GymProduct {
  const GymProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.priceNpr,
    required this.rating,
    required this.reviewCount,
    required this.stock,
    required this.sellerName,
    required this.badge,
    required this.description,
    required this.highlights,
    required this.variants,
    required this.icon,
    required this.accentColor,
    required this.imageAsset,
  });

  final String id;
  final String name;
  final StoreCategory category;
  final int priceNpr;
  final double rating;
  final int reviewCount;
  final int stock;
  final String sellerName;
  final String badge;
  final String description;
  final List<String> highlights;
  final List<String> variants;
  final IconData icon;
  final Color accentColor;
  final String imageAsset;
}

/// An item currently inside the user's shopping cart.
class CartItem {
  const CartItem({
    required this.product,
    required this.selectedVariant,
    required this.quantity,
  });

  final GymProduct product;
  final String selectedVariant;
  final int quantity;

  int get lineTotalNpr => product.priceNpr * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      selectedVariant: selectedVariant,
      quantity: quantity ?? this.quantity,
    );
  }
}

/// Sample placed order shown after checkout (with Joggie's 4-step delivery timeline).
class StoreOrder {
  const StoreOrder({
    required this.id,
    required this.itemCount,
    required this.totalNpr,
    required this.statusStep,
    required this.placedAt,
  });

  final String id;
  final int itemCount;
  final int totalNpr;
  final int statusStep; // 0: Packed, 1: On the Way, 2: Hub, 3: Delivered
  final DateTime placedAt;
}

/// Sample catalog data for the Joggie Gym Store frontend.
class GymStoreCatalog {
  const GymStoreCatalog._();

  static const List<GymProduct> products = [
    GymProduct(
      id: 'whey-isolate',
      name: 'Joggie Pro Whey Isolate',
      category: StoreCategory.supplements,
      priceNpr: 6800,
      rating: 4.9,
      reviewCount: 142,
      stock: 16,
      sellerName: 'Himalayan Fit Hub',
      badge: 'BESTSELLER',
      description:
          'Fast-absorbing 100% whey protein isolate engineered for lean muscle recovery after heavy strength sessions. Mixes smoothly in water or milk with zero chalky aftertaste.',
      highlights: [
        '27g pure protein & 5.8g BCAAs per scoop',
        'Low sugar & low lactose formula',
        'Lab-tested batch authenticity verified',
      ],
      variants: ['Rich Chocolate (2 kg)', 'Vanilla Bean (2 kg)', 'Mango Lassi (1 kg)'],
      icon: Icons.bolt_rounded,
      accentColor: Color(0xFF8CE043),
      imageAsset: 'assets/images/shop_whey_isolate.jpg',
    ),
    GymProduct(
      id: 'creatine-mono',
      name: 'Micronized Creatine 300g',
      category: StoreCategory.supplements,
      priceNpr: 2450,
      rating: 4.8,
      reviewCount: 98,
      stock: 24,
      sellerName: 'Nepal Nutrition Lab',
      badge: 'PURE 5G',
      description:
          'Ultra-micronized creatine monohydrate to boost explosive strength, training volume, and cellular hydration across weekly push/pull/leg splits.',
      highlights: [
        '60 unflavored servings (5g each)',
        'Zero fillers or artificial dyes',
        'Dissolves instantly in shakes or water',
      ],
      variants: ['Unflavored (300 g)', 'Blue Raspberry (300 g)'],
      icon: Icons.science_rounded,
      accentColor: Color(0xFF5FB81B),
      imageAsset: 'assets/images/shop_creatine.jpg',
    ),
    GymProduct(
      id: 'hex-dumbbells',
      name: 'Rubber Hex Dumbbell Pair',
      category: StoreCategory.equipment,
      priceNpr: 5200,
      rating: 4.9,
      reviewCount: 64,
      stock: 9,
      sellerName: 'Kathmandu Iron Works',
      badge: 'HOME GYM',
      description:
          'Anti-roll hexagonal rubber-coated dumbbells with knurled chrome handles for safe, floor-friendly home strength workouts.',
      highlights: [
        'Floor-safe virgin rubber encasing',
        'Ergonomic contoured steel grip',
        'Sold as a matched pair',
      ],
      variants: ['2 x 7.5 kg', '2 x 10 kg', '2 x 15 kg'],
      icon: Icons.fitness_center_rounded,
      accentColor: Color(0xFF181A1F),
      imageAsset: 'assets/images/shop_hex_dumbbells.jpg',
    ),
    GymProduct(
      id: 'resistance-bands',
      name: 'Power Resistance Band Set',
      category: StoreCategory.equipment,
      priceNpr: 1850,
      rating: 4.7,
      reviewCount: 115,
      stock: 30,
      sellerName: 'Everest Athletics',
      badge: '5 LEVELS',
      description:
          'Heavy-duty natural latex resistance bands with door anchor and ankle straps for pull-up assistance, warmups, and full-body travel workouts.',
      highlights: [
        '5 progressive tension levels (5–55 kg)',
        'Snap-resistant layered latex',
        'Includes carry pouch & workout guide',
      ],
      variants: ['Standard 5-Band Kit', 'Heavy Pro Loop'],
      icon: Icons.linear_scale_rounded,
      accentColor: Color(0xFF8CE043),
      imageAsset: 'assets/images/shop_resistance_bands.jpg',
    ),
    GymProduct(
      id: 'dryfit-tee',
      name: 'Joggie AeroFit Compression Tee',
      category: StoreCategory.apparel,
      priceNpr: 1650,
      rating: 4.8,
      reviewCount: 83,
      stock: 21,
      sellerName: 'Biratnagar Activewear',
      badge: 'BREATHABLE',
      description:
          'Four-way stretch moisture-wicking training shirt tailored for athletic shoulders and unrestricted chest and back movement.',
      highlights: [
        'Sweat-wicking micro-mesh back panel',
        'Anti-odor quick-dry fabric',
        'Reflective Joggie chest emblem',
      ],
      variants: ['Obsidian Black - M', 'Obsidian Black - L', 'Lime Volt - L'],
      icon: Icons.checkroom_rounded,
      accentColor: Color(0xFF181A1F),
      imageAsset: 'assets/images/shop_compression_tee.png',
    ),
    GymProduct(
      id: 'lifting-belt',
      name: 'Pro Leather Lifting Belt',
      category: StoreCategory.accessories,
      priceNpr: 2950,
      rating: 4.9,
      reviewCount: 51,
      stock: 12,
      sellerName: 'Kathmandu Iron Works',
      badge: 'HEAVY DUTY',
      description:
          '10mm double-stitched suede leather weight belt built to stabilize your core during heavy squats, deadlifts, and overhead presses.',
      highlights: [
        '4-inch uniform back support',
        'Dual-prong stainless steel buckle',
        'Soft interior suede lining',
      ],
      variants: ['Medium (28–33 in)', 'Large (33–38 in)'],
      icon: Icons.shield_outlined,
      accentColor: Color(0xFF5FB81B),
      imageAsset: 'assets/images/shop_lifting_belt.jpg',
    ),
    GymProduct(
      id: 'shaker-bottle',
      name: 'Matte Black Cyclone Shaker',
      category: StoreCategory.accessories,
      priceNpr: 750,
      rating: 4.6,
      reviewCount: 190,
      stock: 45,
      sellerName: 'Himalayan Fit Hub',
      badge: 'BPA FREE',
      description:
          'Leak-proof 700 ml protein shaker with stainless steel whisk ball and bottom twist storage pod for whey or pre-workout.',
      highlights: [
        '700 ml capacity with ml/oz markings',
        '100% leak-proof snap lid',
        'Dishwasher safe & odor resistant',
      ],
      variants: ['Matte Black (700 ml)', 'Lime & Dark (700 ml)'],
      icon: Icons.local_drink_rounded,
      accentColor: Color(0xFF8CE043),
      imageAsset: 'assets/images/shop_shaker_bottle.png',
    ),
    GymProduct(
      id: 'jogger-shorts',
      name: 'FlexKnit Training Shorts',
      category: StoreCategory.apparel,
      priceNpr: 1550,
      rating: 4.7,
      reviewCount: 72,
      stock: 18,
      sellerName: 'Biratnagar Activewear',
      badge: 'ZIP POCKETS',
      description:
          'Lightweight 7-inch athletic shorts with zippered phone pockets and side hem vents for squats and cardio intervals.',
      highlights: [
        'Two deep zip pockets for phone & keys',
        'Elastic waistband with internal drawcord',
        '7-inch above-knee athletic cut',
      ],
      variants: ['Carbon Grey - M', 'Carbon Grey - L', 'Jet Black - XL'],
      icon: Icons.directions_run_rounded,
      accentColor: Color(0xFF181A1F),
      imageAsset: 'assets/images/shop_training_shorts.png',
    ),
  ];

  static String formatNpr(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return 'NPR $s';
    final head = s.substring(0, s.length - 3);
    final tail = s.substring(s.length - 3);
    return 'NPR $head,$tail';
  }
}
