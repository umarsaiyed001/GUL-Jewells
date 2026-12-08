import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'checkout_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  final bool initiallyLiked;
  final Future<void> Function(bool liked)? onWishlistChanged;
  final VoidCallback? onAddToCart;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    this.initiallyLiked = false,
    this.onWishlistChanged,
    this.onAddToCart,
  });

  @override
  State<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState
    extends State<ProductDetailsScreen> {
  // =========================================================
  // COLORS
  // =========================================================

  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);
  static const Color warmCream = Color(0xFFEDE2D4);

  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color deepBurgundy = Color(0xFF2B0710);

  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);

  static const Color mutedText = Color(0xFF80766D);
  static const Color darkText = Color(0xFF332B27);
  static const Color borderColor = Color(0xFFE9DED0);

  // =========================================================
  // STATE
  // =========================================================

  bool _isWishlisted = false;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _isWishlisted = widget.initiallyLiked;
  }

  // =========================================================
  // PRICE
  // =========================================================

  double get _offerPrice {
    final offerPrice = widget.product['offerPrice'];

    if (offerPrice is num) {
      return offerPrice.toDouble();
    }

    final price = widget.product['price'];

    if (price is num) {
      return price.toDouble() * 0.85;
    }

    return 0;
  }

  double get _originalPrice {
    final originalPrice = widget.product['originalPrice'];

    if (originalPrice is num) {
      return originalPrice.toDouble();
    }

    final price = widget.product['price'];

    if (price is num) {
      return price.toDouble();
    }

    return 0;
  }

  int get _discountPercentage {
    if (_originalPrice <= 0) {
      return 0;
    }

    return (((_originalPrice - _offerPrice) /
        _originalPrice) *
        100)
        .round();
  }

  String _formatPrice(double price) {
    return '₹${price.toStringAsFixed(0)}';
  }

  // =========================================================
  // PRODUCT DATA
  // =========================================================

  String get _productName {
    return widget.product['name']?.toString() ??
        'Luxury Jewellery';
  }

  String get _category {
    return widget.product['category']?.toString() ??
        'Jewellery';
  }

  String get _image {
    return widget.product['image']?.toString() ?? '';
  }

  String get _description {
    final productDescription =
    widget.product['description']?.toString().trim();

    if (productDescription != null &&
        productDescription.isNotEmpty) {
      return productDescription;
    }

    switch (_category.toLowerCase()) {
      case 'rings':
        return 'A timeless piece designed to add elegance to every occasion. '
            'Crafted with a premium finish and sophisticated detailing, '
            'this ring is made for those who appreciate refined jewellery.';

      case 'necklaces':
        return 'An elegant necklace designed to become the centrepiece of '
            'your look. Its graceful design makes it perfect for celebrations, '
            'special occasions and everyday luxury.';

      case 'earrings':
        return 'Beautifully designed earrings that bring a subtle touch of '
            'luxury to your style. Lightweight, elegant and perfect for '
            'both special occasions and everyday wear.';

      case 'bracelets':
        return 'A sophisticated bracelet featuring an elegant design and '
            'premium finish. Designed to complement your personal style '
            'with effortless luxury.';

      case 'bangles':
        return 'A classic bangle inspired by timeless jewellery traditions. '
            'Its elegant finish makes it a beautiful addition to any '
            'jewellery collection.';

      default:
        return 'A beautifully crafted jewellery piece from the Gul Jewels '
            'collection, designed with timeless elegance and attention to detail.';
    }
  }

  // =========================================================
  // ADD TO CART
  // =========================================================

  void _addToCart() {
    if (widget.onAddToCart != null) {
      widget.onAddToCart!.call();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 21,
            ),
            SizedBox(width: 10),
            Text(
              'Added to your cart',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
        backgroundColor: darkBurgundy,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // =========================================================
  // BUY NOW
  // =========================================================

  void _buyNow() {
    final double subtotal = _offerPrice * _quantity;

    final double deliveryCharge =
    subtotal >= 25000 ? 0 : 199;

    final double total =
        subtotal + deliveryCharge;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(
          cartProducts: [widget.product],
          quantities: {
            widget.product['id'] as int: _quantity,
          },
          subtotal: subtotal,
          deliveryCharge: deliveryCharge,
          total: total,
        ),
      ),
    );
  }
  // =========================================================
  // WISHLIST
  // =========================================================

  void _toggleWishlist() {
    setState(() {
      _isWishlisted = !_isWishlisted;
    });

    widget.onWishlistChanged?.call(_isWishlisted);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              _isWishlisted
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 9),
            Text(
              _isWishlisted
                  ? 'Added to wishlist'
                  : 'Removed from wishlist',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
        backgroundColor: darkBurgundy,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // =========================================================
  // SHARE PRODUCT
  // =========================================================

  Future<void> _shareProduct() async {
    final String productName = _productName;
    final String price = _formatPrice(_offerPrice);

    final String shareText =
        '✨ Check out this beautiful jewellery from GUL JEWELS ✨\n\n'
        '$productName\n'
        'Category: $_category\n'
        'Special Price: $price\n\n'
        'Timeless Beauty, Made For You 💎\n'
        'GUL JEWELS';
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          title: 'GUL JEWELS - $productName',
          subject: 'GUL JEWELS - $productName',
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Unable to open share options.',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: darkBurgundy,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    }
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop =
                constraints.maxWidth >= 850;

            return Stack(
              children: [
                CustomScrollView(
                  physics:
                  const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: 5,
                          bottom: 10,
                        ),
                        child: _buildBrandHeader(),
                      ),
                    ),

                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 1280,
                          ),
                          child: Container(
                            margin: EdgeInsets.symmetric(
                              horizontal:
                              isDesktop ? 26 : 12,
                            ),
                            padding: EdgeInsets.only(
                              top: isDesktop ? 26 : 18,
                              left: isDesktop ? 26 : 15,
                              right: isDesktop ? 26 : 15,
                              bottom: isDesktop ? 25 : 20,
                            ),
                            decoration: BoxDecoration(
                              color: darkBurgundy,
                              borderRadius:
                              BorderRadius.circular(36),
                              boxShadow: [
                                BoxShadow(
                                  color: darkBurgundy
                                      .withValues(
                                    alpha: 0.20,
                                  ),
                                  blurRadius: 30,
                                  offset:
                                  const Offset(0, 14),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                _buildGoldDivider(),

                                const SizedBox(height: 18),

                                if (isDesktop)
                                  _buildDesktopContent()
                                else
                                  _buildMobileContent(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // =================================================
                // OUTSIDE BACK BUTTON
                // =================================================

                Positioned(
                  top: 13,
                  left: 13,
                  child: _outsideCircleButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                ),

                // =================================================
                // OUTSIDE SHARE BUTTON
                // =================================================

                Positioned(
                  top: 13,
                  right: 13,
                  child: _outsideCircleButton(
                    icon: Icons.share_outlined,
                    onTap: _shareProduct,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // =========================================================
  // BRAND HEADER
  // =========================================================

  Widget _buildBrandHeader() {
    return Column(
      children: [
        const Text(
          'GUL JEWELS',
          style: TextStyle(
            color: burgundy,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.8,
          ),
        ),

        const SizedBox(height: 4),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 1,
              color: champagneGold,
            ),
            const SizedBox(width: 8),
            const Text(
              'PRODUCT DETAILS',
              style: TextStyle(
                color: mutedText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.7,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 24,
              height: 1,
              color: champagneGold,
            ),
          ],
        ),
      ],
    );
  }

  // =========================================================
  // GOLD DIVIDER
  // =========================================================

  Widget _buildGoldDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: lightGold.withValues(
              alpha: 0.30,
            ),
          ),
        ),

        Container(
          margin: const EdgeInsets.symmetric(
            horizontal: 14,
          ),
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: ivory,
            shape: BoxShape.circle,
            border: Border.all(
              color: champagneGold.withValues(
                alpha: 0.50,
              ),
            ),
          ),
          child: const Icon(
            Icons.diamond_outlined,
            color: champagneGold,
            size: 14,
          ),
        ),

        Expanded(
          child: Container(
            height: 1,
            color: lightGold.withValues(
              alpha: 0.30,
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // DESKTOP CONTENT
  // =========================================================

  Widget _buildDesktopContent() {
    return Column(
      children: [
        Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 52,
              child: _buildProductImage(
                height: 570,
              ),
            ),

            const SizedBox(width: 25),

            Expanded(
              flex: 48,
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  _buildCompactProductInfo(),

                  const SizedBox(height: 14),

                  _buildCompactDescription(),

                  const SizedBox(height: 14),

                  _buildCompactFeatures(),

                  const SizedBox(height: 14),

                  _buildCompactQuantity(),

                  const SizedBox(height: 14),

                  _buildActionButtons(),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        _buildCompactDetails(),

        const SizedBox(height: 5),

        _buildFooter(),
      ],
    );
  }

  // =========================================================
  // MOBILE CONTENT
  // =========================================================

  Widget _buildMobileContent() {
    return Column(
      children: [
        _buildProductImage(
          height: 380,
        ),

        _buildProductInfo(),

        _buildDescription(),

        _buildFeatures(),

        _buildQuantity(),

        _buildActionButtons(),

        _buildDetails(),

        _buildFooter(),
      ],
    );
  }

  // =========================================================
  // PRODUCT IMAGE
  // =========================================================


  Widget _buildProductImage({
    required double height,
  }) {
    // Remove starting slash from the asset path.
    final String imagePath = _image.trim().replaceFirst(
      RegExp(r'^/+'),
      '',
    );

    return GestureDetector(
      onTap: _openFullImage,
      child: Hero(
        tag: 'product_${widget.product['id']}',
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: ivory,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: lightGold.withValues(alpha: 0.55),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.20),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              // PRODUCT IMAGE
              ClipRRect(
                borderRadius: BorderRadius.circular(29),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: const BoxDecoration(
                    color: ivory,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        ivory,
                        softIvory,
                      ],
                    ),
                  ),
                  child: imagePath.isEmpty
                      ? const Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: mutedText,
                      size: 55,
                    ),
                  )
                      : Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (
                        context,
                        error,
                        stackTrace,
                        ) {
                      return const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: mutedText,
                          size: 55,
                        ),
                      );
                    },
                  ),
                ),
              ),

              // NEW ARRIVAL + DISCOUNT
              Positioned(
                top: 17,
                left: 17,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.product['featured'] == true)
                      _badge(
                        'NEW ARRIVAL',
                        burgundy,
                        Colors.white,
                      ),

                    if (widget.product['featured'] == true &&
                        _discountPercentage > 0)
                      const SizedBox(height: 8),

                    if (_discountPercentage > 0)
                      _badge(
                        '${_discountPercentage}% OFF',
                        champagneGold,
                        darkBurgundy,
                      ),
                  ],
                ),
              ),

              // WISHLIST
              Positioned(
                top: 17,
                right: 17,
                child: GestureDetector(
                  onTap: _toggleWishlist,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: ivory,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: lightGold.withValues(alpha: 0.50),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.10),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      _isWishlisted
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: _isWishlisted ? burgundy : mutedText,
                      size: 23,
                    ),
                  ),
                ),
              ),

              // VIEW IMAGE
              Positioned(
                bottom: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: ivory,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: lightGold.withValues(alpha: 0.40),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.zoom_in_rounded,
                        color: burgundy,
                        size: 18,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'VIEW IMAGE',
                        style: TextStyle(
                          color: burgundy,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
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
  }


  // =========================================================
  // PRODUCT INFO DESKTOP
  // =========================================================

  Widget _buildCompactProductInfo() {
    return _darkCard(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 27,
                height: 1,
                color: champagneGold,
              ),
              const SizedBox(width: 8),
              Text(
                _category.toUpperCase(),
                style: const TextStyle(
                  color: champagneGold,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.8,
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          Text(
            _productName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: darkBurgundy,
              fontSize: 29,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 11),

          Row(
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: softIvory,
                  borderRadius:
                  BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize:
                  MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: champagneGold,
                      size: 17,
                    ),
                    SizedBox(width: 5),
                    Text(
                      '4.8',
                      style: TextStyle(
                        color: darkBurgundy,
                        fontSize: 10,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 9),

              const Text(
                '120 Reviews',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 13,
                ),
              ),

              const Spacer(),

              if (_discountPercentage > 0)
                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: burgundy,
                    borderRadius:
                    BorderRadius.circular(9),
                  ),
                  child: Text(
                    '${_discountPercentage}% OFF',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            crossAxisAlignment:
            CrossAxisAlignment.end,
            children: [
              Text(
                _formatPrice(_offerPrice),
                style: const TextStyle(
                  color: burgundy,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(width: 10),

              Padding(
                padding:
                const EdgeInsets.only(bottom: 4),
                child: Text(
                  _formatPrice(_originalPrice),
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 12,
                    decoration:
                    TextDecoration.lineThrough,
                  ),
                ),
              ),

              const Spacer(),

              const Text(
                'SPECIAL PRICE',
                style: TextStyle(
                  color: champagneGold,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // DESCRIPTION DESKTOP
  // =========================================================

  Widget _buildCompactDescription() {
    return _darkCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'About This Piece',
            Icons.auto_awesome_outlined,
          ),

          const SizedBox(height: 11),

          Text(
            _description,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: mutedText,
              fontSize: 15,
              height: 1.55,
            ),
          ),

          const SizedBox(height: 11),

          const Row(
            children: [
              Icon(
                Icons.verified_outlined,
                color: champagneGold,
                size: 17,
              ),
              SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Crafted with care for timeless elegance.',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // FEATURES DESKTOP
  // =========================================================

  Widget _buildCompactFeatures() {
    return Row(
      children: [
        Expanded(
          child: _compactFeature(
            Icons.verified_outlined,
            'Premium',
            'Quality',
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: _compactFeature(
            Icons.local_shipping_outlined,
            'Fast',
            'Delivery',
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: _compactFeature(
            Icons.lock_outline_rounded,
            'Secure',
            'Payment',
          ),
        ),
      ],
    );
  }

  Widget _compactFeature(
      IconData icon,
      String title,
      String subtitle,
      ) {
    return Container(
      height: 78,
      padding:
      const EdgeInsets.symmetric(
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: ivory,
        borderRadius:
        BorderRadius.circular(17),
        border: Border.all(
          color: lightGold.withValues(
            alpha: 0.30,
          ),
        ),
      ),
      child: Column(
        mainAxisAlignment:
        MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: champagneGold,
            size: 21,
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              color: darkBurgundy,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              color: mutedText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // QUANTITY DESKTOP
  // =========================================================

  Widget _buildCompactQuantity() {
    return _darkCard(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                'QUANTITY',
                style: TextStyle(
                  color: champagneGold,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Select quantity',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 9,
                ),
              ),
            ],
          ),

          const Spacer(),

          Container(
            height: 39,
            decoration: BoxDecoration(
              color: softIvory,
              borderRadius:
              BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _quantityButton(
                  icon: Icons.remove_rounded,
                  enabled: _quantity > 1,
                  onTap: () {
                    if (_quantity > 1) {
                      setState(() {
                        _quantity--;
                      });
                    }
                  },
                ),

                SizedBox(
                  width: 32,
                  child: Center(
                    child: Text(
                      '$_quantity',
                      style:
                      const TextStyle(
                        color: darkBurgundy,
                        fontSize: 12,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                _quantityButton(
                  icon: Icons.add_rounded,
                  enabled: true,
                  onTap: () {
                    setState(() {
                      _quantity++;
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // DETAILS DESKTOP
  // =========================================================

  Widget _buildCompactDetails() {
    return _darkCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,

        vertical: 18,
      ),
      child: Row(
        children: [
          Expanded(
            child: _miniDetail(
              Icons.category_outlined,
              'Category',
              _category,
            ),
          ),

          _verticalDivider(),

          Expanded(
            child: _miniDetail(
              Icons.collections_bookmark_outlined,
              'Collection',
              'Gul Jewels',
            ),
          ),

          _verticalDivider(),

          Expanded(
            child: _miniDetail(
              Icons.inventory_2_outlined,
              'Availability',
              'In Stock',
            ),
          ),

          _verticalDivider(),

          Expanded(
            child: _miniDetail(
              Icons.local_shipping_outlined,
              'Delivery',
              '3–7 Days',
            ),
          ),

          _verticalDivider(),

          Expanded(
            child: _miniDetail(
              Icons.security_outlined,
              'Payment',
              'Secure',
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniDetail(
      IconData icon,
      String title,
      String value,
      ) {
    return Column(
      children: [
        Icon(
          icon,
          color: champagneGold,
          size: 20,
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            color: mutedText,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: darkBurgundy,
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 45,
      color: warmCream,
      margin:
      const EdgeInsets.symmetric(
        horizontal: 7,
      ),
    );
  }

  // =========================================================
  // MOBILE PRODUCT INFO
  // =========================================================

  Widget _buildProductInfo() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        5,
        20,
        5,
        0,
      ),
      child: _darkCard(
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 27,
                  height: 1,
                  color: champagneGold,
                ),
                const SizedBox(width: 8),
                Text(
                  _category.toUpperCase(),
                  style: const TextStyle(
                    color: champagneGold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.8,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 9),

            Text(
              _productName,
              style: const TextStyle(
                color: darkBurgundy,
                fontSize: 27,
                height: 1.15,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 11),

            Container(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: softIvory,
                borderRadius:
                BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: champagneGold,
                    size: 17,
                  ),
                  SizedBox(width: 5),
                  Text(
                    '4.8',
                    style: TextStyle(
                      color: darkBurgundy,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 7),
                  Text(
                    '•',
                    style: TextStyle(
                      color: lightGold,
                      fontSize: 11,
                    ),
                  ),
                  SizedBox(width: 7),
                  Text(
                    '120 Reviews',
                    style: TextStyle(
                      color: mutedText,
                      fontSize: 19,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            _priceCard(),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // PRICE CARD
  // =========================================================

  Widget _priceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: softIvory,
        borderRadius:
        BorderRadius.circular(18),
        border: Border.all(
          color: lightGold.withValues(
            alpha: 0.35,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Text(
                  'SPECIAL PRICE',
                  style: TextStyle(
                    color: champagneGold,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.3,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _formatPrice(_offerPrice),
                  style: const TextStyle(
                    color: burgundy,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment:
            CrossAxisAlignment.end,
            children: [
              const Text(
                'MRP',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatPrice(_originalPrice),
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 13,
                  decoration:
                  TextDecoration.lineThrough,
                ),
              ),
            ],
          ),

          const SizedBox(width: 12),

          Container(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: ivory,
              borderRadius:
              BorderRadius.circular(10),
            ),
            child: Text(
              'SAVE\n$_discountPercentage%',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: burgundy,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MOBILE DESCRIPTION
  // =========================================================

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        5,
        20,
        5,
        0,
      ),
      child: _sectionCard(
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            _sectionTitle(
              'About This Piece',
              Icons.auto_awesome_outlined,
            ),

            const SizedBox(height: 12),

            Text(
              _description,
              style: const TextStyle(
                color: mutedText,
                fontSize: 11,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 14),

            Container(
              height: 1,
              color: warmCream,
            ),

            const SizedBox(height: 12),

            const Row(
              children: [
                Icon(
                  Icons.verified_outlined,
                  color: champagneGold,
                  size: 18,
                ),
                SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Crafted with care for timeless elegance.',
                    style: TextStyle(
                      color: darkText,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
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

  // =========================================================
  // MOBILE FEATURES
  // =========================================================

  Widget _buildFeatures() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        5,
        20,
        5,
        0,
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'Why Choose Gul Jewels',
            Icons.diamond_outlined,
            darkBackground: true,
          ),

          const SizedBox(height: 11),

          Row(
            children: [
              Expanded(
                child: _feature(
                  Icons.verified_outlined,
                  'Premium',
                  'Quality',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _feature(
                  Icons.local_shipping_outlined,
                  'Fast',
                  'Delivery',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _feature(
                  Icons.lock_outline_rounded,
                  'Secure',
                  'Payment',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MOBILE QUANTITY
  // =========================================================

  Widget _buildQuantity() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        5,
        20,
        5,
        0,
      ),
      child: _darkCard(
        padding:
        const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
        child: Row(
          children: [
            const Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'QUANTITY',
                  style: TextStyle(
                    color: champagneGold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Select quantity',
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 16,
                  ),
                ),
              ],
            ),

            const Spacer(),

            Container(
              height: 41,
              decoration: BoxDecoration(
                color: softIvory,
                borderRadius:
                BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _quantityButton(
                    icon: Icons.remove_rounded,
                    enabled: _quantity > 1,
                    onTap: () {
                      if (_quantity > 1) {
                        setState(() {
                          _quantity--;
                        });
                      }
                    },
                  ),

                  SizedBox(
                    width: 33,
                    child: Center(
                      child: Text(
                        '$_quantity',
                        style:
                        const TextStyle(
                          color: darkBurgundy,
                          fontSize: 13,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  _quantityButton(
                    icon: Icons.add_rounded,
                    enabled: true,
                    onTap: () {
                      setState(() {
                        _quantity++;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // ACTION BUTTONS
  // =========================================================

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: _addToCart,
              icon: const Icon(
                Icons.shopping_bag_outlined,
                size: 18,
              ),
              label: const Text(
                'ADD TO CART',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              style:
              OutlinedButton.styleFrom(
                foregroundColor: burgundy,
                backgroundColor: ivory,
                side: const BorderSide(
                  color: burgundy,
                  width: 1.2,
                ),
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _buyNow,
              icon: const Icon(
                Icons.bolt_rounded,
                size: 19,
              ),
              label: const Text(
                'BUY NOW',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              style:
              ElevatedButton.styleFrom(
                backgroundColor: champagneGold,
                foregroundColor: darkBurgundy,
                elevation: 5,
                shadowColor:
                Colors.black.withValues(
                  alpha: 0.20,
                ),
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // MOBILE DETAILS
  // =========================================================

  Widget _buildDetails() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        5,
        20,
        5,
        0,
      ),
      child: _sectionCard(
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            _sectionTitle(
              'Product Details',
              Icons.info_outline_rounded,
            ),

            const SizedBox(height: 13),

            _detailRow(
              Icons.category_outlined,
              'Category',
              _category,
            ),

            _detailDivider(),

            _detailRow(
              Icons.collections_bookmark_outlined,
              'Collection',
              'Gul Jewels',
            ),

            _detailDivider(),

            _detailRow(
              Icons.inventory_2_outlined,
              'Availability',
              'In Stock',
            ),

            _detailDivider(),

            _detailRow(
              Icons.local_shipping_outlined,
              'Delivery',
              '3–7 Business Days',
            ),

            _detailDivider(),

            _detailRow(
              Icons.security_outlined,
              'Payment',
              'Secure Payment',
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // DARK CARD
  // =========================================================

  Widget _darkCard({
    required Widget child,
    EdgeInsetsGeometry padding =
    const EdgeInsets.all(18),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: ivory,
        borderRadius:
        BorderRadius.circular(20),
        border: Border.all(
          color: lightGold.withValues(
            alpha: 0.35,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.12,
            ),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  // =========================================================
  // SECTION CARD
  // =========================================================

  Widget _sectionCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: ivory,
        borderRadius:
        BorderRadius.circular(20),
        border: Border.all(
          color: lightGold.withValues(
            alpha: 0.35,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.12,
            ),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  // =========================================================
  // SECTION TITLE
  // =========================================================

  Widget _sectionTitle(
      String title,
      IconData icon, {
        bool darkBackground = false,
      }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: softIvory,
            borderRadius:
            BorderRadius.circular(10),
            border: Border.all(
              color: lightGold.withValues(
                alpha: 0.25,
              ),
            ),
          ),
          child: Icon(
            icon,
            color: champagneGold,
            size: 18,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: darkBackground
                  ? Colors.white
                  : darkBurgundy,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // MOBILE FEATURE CARD
  // =========================================================

  Widget _feature(
      IconData icon,
      String title,
      String subtitle,
      ) {
    return Container(
      height: 95,
      decoration: BoxDecoration(
        color: ivory,
        borderRadius:
        BorderRadius.circular(17),
        border: Border.all(
          color: lightGold.withValues(
            alpha: 0.30,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.10,
            ),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment:
        MainAxisAlignment.center,
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: const BoxDecoration(
              color: softIvory,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: champagneGold,
              size: 19,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            title,
            style: const TextStyle(
              color: darkBurgundy,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            subtitle,
            style: const TextStyle(
              color: mutedText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // QUANTITY BUTTON
  // =========================================================

  Widget _quantityButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: 37,
        height: 40,
        child: Center(
          child: Icon(
            icon,
            size: 16,
            color: enabled
                ? burgundy
                : mutedText.withValues(
              alpha: 0.35,
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // BADGE
  // =========================================================

  Widget _badge(
      String text,
      Color background,
      Color foreground,
      ) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius:
        BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.10,
            ),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.9,
        ),
      ),
    );
  }

  // =========================================================
  // OUTSIDE BACK / SHARE BUTTON
  // =========================================================

  Widget _outsideCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: ivory,
          shape: BoxShape.circle,
          border: Border.all(
            color: lightGold.withValues(
              alpha: 0.45,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: burgundy.withValues(
                alpha: 0.08,
              ),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: burgundy,
          size: 18,
        ),
      ),
    );
  }

  // =========================================================
  // DETAIL ROW
  // =========================================================

  Widget _detailRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: softIvory,
            borderRadius:
            BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            color: champagneGold,
            size: 16,
          ),
        ),

        const SizedBox(width: 10),

        Text(
          title,
          style: const TextStyle(
            color: mutedText,
            fontSize: 10,
          ),
        ),

        const Spacer(),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: darkBurgundy,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // DETAIL DIVIDER
  // =========================================================

  Widget _detailDivider() {
    return Padding(
      padding:
      const EdgeInsets.symmetric(
        vertical: 10,
      ),
      child: Container(
        height: 1,
        color: warmCream,
      ),
    );
  }

  // =========================================================
  // FOOTER
  // =========================================================

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        10,
        27,
        10,
        5,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              Container(
                width: 45,
                height: 1,
                color: champagneGold,
              ),

              const Padding(
                padding:
                EdgeInsets.symmetric(
                  horizontal: 10,
                ),
                child: Icon(
                  Icons.diamond_outlined,
                  color: champagneGold,
                  size: 14,
                ),
              ),

              Container(
                width: 45,
                height: 1,
                color: champagneGold,
              ),
            ],
          ),

          const SizedBox(height: 11),

          const Text(
            'GUL JEWELS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.8,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'TIMELESS BEAUTY, MADE FOR YOU',
            style: TextStyle(
              color: lightGold,
              fontSize: 12,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Luxury • Elegance • Trust',
            style: TextStyle(
              color: champagneGold,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // FULL SCREEN IMAGE
  // =========================================================

  void _openFullImage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return Scaffold(
            backgroundColor: deepBurgundy,
            appBar: AppBar(
              backgroundColor: deepBurgundy,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
              title: const Column(
                children: [
                  Text(
                    'GUL JEWELS',
                    style: TextStyle(
                      fontSize: 15,
                      letterSpacing: 2,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'PRODUCT VIEW',
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 1.4,
                      color: lightGold,
                    ),
                  ),
                ],
              ),
            ),
            body: Container(
              width: double.infinity,
              height: double.infinity,
              decoration:
              const BoxDecoration(
                gradient: LinearGradient(
                  begin:
                  Alignment.topCenter,
                  end:
                  Alignment.bottomCenter,
                  colors: [
                    deepBurgundy,
                    darkBurgundy,
                  ],
                ),
              ),
              child: Center(
                child: Hero(
                  tag:
                  'product_${widget.product['id']}_full',
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Image.asset(
                      _image,
                      fit: BoxFit.contain,
                      errorBuilder:
                          (
                          context,
                          error,
                          stackTrace,
                          ) {
                        return const Icon(
                          Icons
                              .image_not_supported_outlined,
                          color:
                          Colors.white54,
                          size: 60,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}