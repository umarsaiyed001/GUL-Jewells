import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'my_orders_screen.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'product_details_screen.dart';
import 'cart_screen.dart';
import 'wishlist_screen.dart';
import 'login_screen.dart';

// ===========================================================
// HOME SCREEN
// ===========================================================

class HomeScreen extends StatefulWidget {
  final String userName;

  const HomeScreen({
    super.key,
    this.userName = 'Guest',
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// ===========================================================
// HOME SCREEN STATE
// ===========================================================

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {

  String? _profileImageBase64;


  // =========================================================
  // GUL JEWELS THEME
  // =========================================================

  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);
  static const Color darkText = Color(0xFF30262A);

  // =========================================================
  // CONTROLLERS
  // =========================================================

  final TextEditingController _searchController =
  TextEditingController();

  final ScrollController _scrollController =
  ScrollController();

  final FocusNode _searchFocusNode =
  FocusNode();

  // =========================================================
  // STATE
  // =========================================================

  String _searchText = '';
  String _selectedCategory = 'All';

  bool _isGridView = true;
  bool _showBackButton = false;
  bool _isSearchOpen = false;
  bool _isLoggingOut = false;

  final Set<int> _wishlist = {};
  final Set<int> _cart = {};

  // Firebase products loaded into local UI list.
  List<Map<String, dynamic>> _products = [];

  // Offer banners shown inside the New Collection hero.
  int _activeOfferBanner = 0;
  Timer? _offerBannerTimer;

  final List<String> _offerBanners = [
    '/offer_banner_3.png',
    '/offer_banner_4.png',
  ];

  // =========================================================
  // CATEGORIES
  // =========================================================

  final List<String> _categories = [
    'All',
    'Rings',
    'Necklaces',
    'Earrings',
    'Bracelets',
    'Bangles',
  ];

  // =========================================================
  // FIREBASE PRODUCT STREAM
  // =========================================================

  Stream<QuerySnapshot<Map<String, dynamic>>>
  get _productsStream {
    return FirebaseFirestore.instance
        .collection('products')
        .snapshots();
  }

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;

      final bool shouldShow =
          _scrollController.offset > 450;

      if (shouldShow != _showBackButton &&
          mounted) {
        setState(() {
          _showBackButton = shouldShow;
        });
      }
    });

    _loadSavedData();
    _loadProfileImage();

    _offerBannerTimer = Timer.periodic(
      const Duration(seconds: 2),
          (_) {
        if (!mounted) return;

        setState(() {
          _activeOfferBanner =
              (_activeOfferBanner + 1) %
                  _offerBanners.length;
        });
      },
    );
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    _offerBannerTimer?.cancel();

    _searchController.dispose();
    _scrollController.dispose();
    _searchFocusNode.dispose();

    super.dispose();
  }

  // =========================================================
  // LOAD LOCAL WISHLIST / CART
  // =========================================================

  Future<void> _loadSavedData() async {
    try {
      final SharedPreferences prefs =
      await SharedPreferences.getInstance();

      final List<String> savedWishlist =
          prefs.getStringList('wishlist_ids') ?? [];

      final List<String> savedCart =
          prefs.getStringList('cart_ids') ?? [];

      if (!mounted) return;

      setState(() {
        _wishlist.clear();

        _wishlist.addAll(
          savedWishlist
              .map((e) => int.tryParse(e))
              .whereType<int>(),
        );

        _cart.clear();

        _cart.addAll(
          savedCart
              .map((e) => int.tryParse(e))
              .whereType<int>(),
        );
      });
    } catch (e) {
      debugPrint(
        'Local data load error: $e',
      );
    }
  }

  // =========================================================
  // LOAD PROFILE IMAGE
  // =========================================================

  Future<void> _loadProfileImage() async {
    try {
      final SharedPreferences prefs =
      await SharedPreferences.getInstance();

      final String? savedImage =
      prefs.getString('profileImageBase64');

      debugPrint(
        'PROFILE IMAGE FOUND: ${savedImage != null && savedImage.isNotEmpty}',
      );

      if (!mounted) return;

      setState(() {
        _profileImageBase64 = savedImage;
      });
    } catch (e) {
      debugPrint(
        'PROFILE IMAGE LOAD ERROR: $e',
      );
    }
  }
  // =========================================================
  // SAVE WISHLIST
  // =========================================================

  Future<void> _saveWishlist() async {
    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    await prefs.setStringList(
      'wishlist_ids',
      _wishlist
          .map((e) => e.toString())
          .toList(),
    );
  }

  // =========================================================
  // SAVE CART
  // =========================================================

  Future<void> _saveCart() async {
    final SharedPreferences prefs =
    await SharedPreferences.getInstance();

    await prefs.setStringList(
      'cart_ids',
      _cart
          .map((e) => e.toString())
          .toList(),
    );
  }

  // =========================================================
  // FIREBASE DOCUMENT ID → COMPATIBLE INTEGER ID
  // =========================================================
  //
  // Existing CartScreen / WishlistScreen use int productId.
  // Firebase uses string document IDs.
  // This gives every Firebase product a stable integer ID
  // for the existing UI layer.
  // =========================================================

  int _firebaseProductId(String documentId) {
    int hash = 0;

    for (final int code in documentId.codeUnits) {
      hash = ((hash * 31) + code) & 0x7fffffff;
    }

    return hash == 0 ? 1 : hash;
  }
  // =========================================================
  // FIREBASE DATA → UI PRODUCT
  // =========================================================

  Map<String, dynamic> _mapFirebaseProduct(
      QueryDocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final Map<String, dynamic> data =
    doc.data();

    return {
      'id': _firebaseProductId(doc.id),

      // Firebase document ID is also preserved.
      'firebaseId': doc.id,

      'name':
      data['name']?.toString() ??
          'Unnamed Product',

      'category':
      data['category']?.toString() ??
          'Jewellery',

      'metal':
      data['metal']?.toString() ??
          'Gold',

      'weight':
      _toDouble(data['weight']),

      'metalRate':
      _toDouble(data['metalRate']),

      'metalPrice':
      _toDouble(data['metalPrice']),

      'extraCharges':
      _toDouble(data['extraCharges']),

      'originalPrice':
      _toDouble(data['originalPrice']),

      'offerPrice':
      _toDouble(data['offerPrice']),

      'image':
      data['image']?.toString() ?? '',

      'description':
      data['description']?.toString() ??
          'Premium jewellery crafted with elegance.',

      'featured':
      data['featured'] == true,

      'createdAt':
      data['createdAt'],

      // Keep original Firebase data too.
      ...data,
    };
  }

  // =========================================================
  // FILTERED PRODUCTS
  // =========================================================

  List<Map<String, dynamic>>
  get _filteredProducts {
    return _products.where((product) {
      final String category =
          product['category']
              ?.toString() ??
              '';

      final String name =
          product['name']
              ?.toString() ??
              '';

      final String metal =
          product['metal']
              ?.toString() ??
              '';

      final String description =
          product['description']
              ?.toString() ??
              '';

      final bool categoryMatch =
          _selectedCategory == 'All' ||
              category.toLowerCase() ==
                  _selectedCategory
                      .toLowerCase();

      final String search =
      _searchText
          .trim()
          .toLowerCase();

      final bool searchMatch =
          search.isEmpty ||
              name
                  .toLowerCase()
                  .contains(search) ||
              category
                  .toLowerCase()
                  .contains(search) ||
              metal
                  .toLowerCase()
                  .contains(search) ||
              description
                  .toLowerCase()
                  .contains(search);

      return categoryMatch &&
          searchMatch;
    }).toList();
  }

  // =========================================================
  // FEATURED PRODUCTS
  // =========================================================

  List<Map<String, dynamic>>
  get _featuredProducts {
    return _products
        .where(
          (product) =>
      product['featured'] == true,
    )
        .toList();
  }

  // =========================================================
  // PRICE
  // =========================================================

  double _getPrice(
      Map<String, dynamic> product,
      String key,
      ) {
    return _toDouble(product[key]);
  }

  String _price(double price) {
    return '₹${_formatNumber(price)}';
  }

  String _formatNumber(double value) {
    final int number =
    value.round();

    final String digits =
    number.toString();

    if (digits.length <= 3) {
      return digits;
    }

    final StringBuffer result =
    StringBuffer();

    final int firstLength =
        digits.length % 3;

    if (firstLength != 0) {
      result.write(
        digits.substring(
          0,
          firstLength,
        ),
      );
    }

    for (
    int i = firstLength;
    i < digits.length;
    i += 3
    ) {
      if (result.isNotEmpty) {
        result.write(',');
      }

      result.write(
        digits.substring(
          i,
          i + 3,
        ),
      );
    }

    return result.toString();
  }

  // =========================================================
  // DISCOUNT
  // =========================================================

  int _discountPercentage(
      Map<String, dynamic> product,
      ) {
    final double original =
    _getPrice(
      product,
      'originalPrice',
    );

    final double offer =
    _getPrice(
      product,
      'offerPrice',
    );

    if (original <= 0 ||
        offer >= original) {
      return 0;
    }

    return (((original - offer) /
        original) *
        100)
        .round();
  }

  // =========================================================
  // WISHLIST
  // =========================================================

  Future<void> _toggleWishlist(
      int id,
      ) async {
    setState(() {
      if (_wishlist.contains(id)) {
        _wishlist.remove(id);
      } else {
        _wishlist.add(id);
      }
    });

    await _saveWishlist();

    if (_wishlist.contains(id)) {
      _showMessage(
        'Added to wishlist',
      );
    } else {
      _showMessage(
        'Removed from wishlist',
      );
    }
  }

  // =========================================================
  // ADD TO CART
  // =========================================================

  Future<void> _addToCart(
      Map<String, dynamic> product,
      ) async {
    final int id =
    product['id'] as int;

    final bool alreadyAdded =
    _cart.contains(id);

    if (!alreadyAdded) {
      setState(() {
        _cart.add(id);
      });

      await _saveCart();

      _showMessage(
        '${product['name']} added to cart',
      );
    } else {
      _showMessage(
        'This product is already in your cart',
      );
    }
  }

  // =========================================================
  // OPEN PRODUCT
  // =========================================================

  void _openProduct(
      Map<String, dynamic> product,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProductDetailsScreen(
              product: product,
              initiallyLiked:
              _wishlist.contains(
                product['id'],
              ),
              onWishlistChanged:
                  (bool liked) async {
                final int id =
                product['id'] as int;

                setState(() {
                  if (liked) {
                    _wishlist.add(id);
                  } else {
                    _wishlist.remove(id);
                  }
                });

                await _saveWishlist();
              },
              onAddToCart: () {
                _addToCart(product);
              },
            ),
      ),
    );
  }

  // =========================================================
  // SELECT CATEGORY
  // =========================================================

  void _selectCategory(
      String category,
      ) {
    setState(() {
      _selectedCategory = category;
      _searchText = '';
      _searchController.clear();
    });

    _scrollToProducts();
  }

  // =========================================================
  // CLEAR FILTERS
  // =========================================================

  void _clearFilters() {
    setState(() {
      _selectedCategory = 'All';
      _searchText = '';
      _searchController.clear();
    });
  }

  // =========================================================
  // SEARCH
  // =========================================================

  void _openSearch() {
    setState(() {
      _isSearchOpen = true;
    });

    Future.delayed(
      const Duration(
        milliseconds: 120,
      ),
          () {
        if (mounted) {
          _searchFocusNode
              .requestFocus();
        }
      },
    );
  }

  void _closeSearch() {
    setState(() {
      _isSearchOpen = false;
      _searchText = '';
      _searchController.clear();
    });

    _searchFocusNode.unfocus();
  }

  // =========================================================
  // SCROLL
  // =========================================================

  void _scrollToProducts() {
    Future.delayed(
      const Duration(
        milliseconds: 100,
      ),
          () {
        if (!_scrollController
            .hasClients) {
          return;
        }

        _scrollController.animateTo(
          610,
          duration:
          const Duration(
            milliseconds: 650,
          ),
          curve:
          Curves.easeOutCubic,
        );
      },
    );
  }

  void _scrollToTop() {
    if (!_scrollController
        .hasClients) {
      return;
    }

    _scrollController.animateTo(
      0,
      duration:
      const Duration(
        milliseconds: 650,
      ),
      curve:
      Curves.easeOutCubic,
    );
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Future<void> _logout() async {
    if (_isLoggingOut) return;

    final bool? confirm =
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: ivory,
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(20),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(
              color: darkBurgundy,
              fontSize: 20,
              fontWeight:
              FontWeight.w800,
            ),
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(
              color: mutedText,
              fontSize: 13,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(
                    context,
                    false,
                  ),
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  color: mutedText,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(
                    context,
                    true,
                  ),
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                burgundy,
                foregroundColor:
                Colors.white,
                elevation: 0,
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                    10,
                  ),
                ),
              ),
              child: const Text(
                'LOGOUT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                  FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await FirebaseAuth.instance
          .signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) =>
          const LoginScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoggingOut = false;
      });

      _showMessage(
        'Logout failed',
      );
    }
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void _showMessage(
      String message,
      ) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              fontSize: 12,
              fontWeight:
              FontWeight.w600,
            ),
          ),
          backgroundColor:
          burgundy,
          behavior:
          SnackBarBehavior.floating,
          duration:
          const Duration(
            milliseconds: 1400,
          ),
          margin:
          const EdgeInsets.all(16),
          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(
              13,
            ),
          ),
        ),
      );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
      BuildContext context,
      ) {
    return Scaffold(
      backgroundColor: ivory,
      body: SafeArea(
        child: StreamBuilder<
            QuerySnapshot<
                Map<String, dynamic>>>(
          stream: _productsStream,
          builder: (
              context,
              snapshot,
              ) {
            if (snapshot.hasData) {
              final List<
                  QueryDocumentSnapshot<
                      Map<String, dynamic>>>
              docs =
              snapshot.data!.docs.toList();

              // Latest products first.
              docs.sort(
                    (
                    a,
                    b,
                    ) {
                  final dynamic aTime =
                  a.data()['createdAt'];

                  final dynamic bTime =
                  b.data()['createdAt'];

                  if (aTime is Timestamp &&
                      bTime is Timestamp) {
                    return bTime.compareTo(
                      aTime,
                    );
                  }

                  return 0;
                },
              );

              _products = docs
                  .map(
                _mapFirebaseProduct,
              )
                  .toList();
            }

            return CustomScrollView(
              controller:
              _scrollController,
              physics:
              const BouncingScrollPhysics(),
              slivers: [
                _buildHeader(),

                _buildHero(),



                _buildCategories(),

                _buildProductHeader(),

                if (snapshot.connectionState ==
                    ConnectionState.waiting &&
                    !snapshot.hasData)
                  _buildLoadingProducts()
                else if (snapshot.hasError)
                  _buildFirebaseError()
                else
                  _buildProductSection(),

                _buildCollectionBanner(),

                _buildBestsellerHeader(),

                _buildBestsellers(),

                _buildAboutSection(),

                _buildTrustSection(),

                _buildFooter(),

                const SliverToBoxAdapter(
                  child:
                  SizedBox(
                    height: 35,
                  ),
                ),
              ],
            );
          },
        ),
      ),

      floatingActionButton:
      AnimatedScale(
        scale:
        _showBackButton ? 1 : 0,
        duration:
        const Duration(
          milliseconds: 250,
        ),
        child:
        FloatingActionButton.small(
          backgroundColor:
          burgundy,
          elevation: 7,
          onPressed:
          _scrollToTop,
          child:
          const Icon(
            Icons
                .keyboard_arrow_up_rounded,
            color:
            Colors.white,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _StickyHeaderDelegate(
        minHeight: 86,
        maxHeight: 86,
        child: Container(
          color: ivory,
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderColor),
              boxShadow: [BoxShadow(color: darkBurgundy.withValues(alpha: 0.07), blurRadius: 18, offset: const Offset(0, 6))],
            ),
            child: Row(
              children: [
                Container(
                  width: 50, height: 50, padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: ivory, shape: BoxShape.circle, border: Border.all(color: lightGold, width: 1.2)),
                  child: Image.asset('assets/jewells_logo.png', fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.diamond_outlined, color: champagneGold)),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('GUL JEWELS', style: TextStyle(color: darkBurgundy, fontFamily: 'serif', fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 2.2)),
                      const SizedBox(height: 2),
                      Text('Fine jewellery • Welcome, ${widget.userName}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: mutedText, fontSize: 9, letterSpacing: 0.3)),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220), width: _isSearchOpen ? 150 : 40, height: 40,
                  child: _isSearchOpen
                      ? Container(
                          decoration: BoxDecoration(color: ivory, borderRadius: BorderRadius.circular(20), border: Border.all(color: borderColor)),
                          child: TextField(
                            controller: _searchController, focusNode: _searchFocusNode,
                            onChanged: (value) => setState(() => _searchText = value),
                            style: const TextStyle(color: darkBurgundy, fontSize: 11),
                            decoration: InputDecoration(hintText: 'Search jewellery...', hintStyle: const TextStyle(color: mutedText, fontSize: 10), prefixIcon: const Icon(Icons.search_rounded, color: burgundy, size: 18), suffixIcon: GestureDetector(onTap: _closeSearch, child: const Icon(Icons.close_rounded, color: mutedText, size: 17)), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 11)),
                          ),
                        )
                      : GestureDetector(
                          onTap: _openSearch,
                          child: Container(width: 40, height: 40, decoration: BoxDecoration(color: ivory, shape: BoxShape.circle, border: Border.all(color: borderColor)), child: const Icon(Icons.search_rounded, color: burgundy, size: 19)),
                        ),
                ),
                const SizedBox(width: 6),
                _headerAction(icon: Icons.favorite_border_rounded, badge: _wishlist.isEmpty ? null : _wishlist.length.toString(), onTap: _openWishlist),
                const SizedBox(width: 6),
                _headerAction(icon: Icons.shopping_bag_outlined, badge: _cart.isEmpty ? null : _cart.length.toString(), onTap: _openCart),
                const SizedBox(width: 6),
                GestureDetector(onTap: _showAccountMenu, child: _buildProfileAvatar(size: 40)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // HEADER ACTION
  // =========================================================

  Widget _headerAction({
    required IconData icon,
    required VoidCallback onTap,
    String? badge,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior:
        Clip.none,
        children: [
          Container(
            width: 41,
            height: 41,
            decoration:
            BoxDecoration(
              color:
              Colors.white,
              shape:
              BoxShape.circle,
              border:
              Border.all(
                color:
                borderColor,
              ),
            ),
            child:
            Icon(
              icon,
              color:
              burgundy,
              size: 19,
            ),
          ),
          if (badge != null)
            Positioned(
              right: -2,
              top: -4,
              child:
              Container(
                constraints:
                const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                padding:
                const EdgeInsets
                    .symmetric(
                  horizontal: 4,
                ),
                decoration:
                const BoxDecoration(
                  color:
                  burgundy,
                  shape:
                  BoxShape.circle,
                ),
                child:
                Center(
                  child:
                  Text(
                    badge,
                    style:
                    const TextStyle(
                      color:
                      Colors.white,
                      fontSize: 7,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
// =========================================================
// PROFILE AVATAR
// =========================================================
  Widget _buildProfileAvatar({double size = 42}) {
    final user = FirebaseAuth.instance.currentUser;

    final String photoUrl =
        user?.photoURL?.trim() ?? '';

    final String? localImage =
        _profileImageBase64;

    final String name =
    user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : widget.userName.trim();

    final String initials = name.isEmpty
        ? 'G'
        : name
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .take(2)
        .map((e) => e[0].toUpperCase())
        .join();

    Widget fallbackAvatar() {
      return Center(
        child: Text(
          initials,
          style: TextStyle(
            color: champagneGold,
            fontSize: size * 0.30,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
    }

    Widget avatarImage;

    // =========================================================
    // LOCAL PROFILE IMAGE
    // =========================================================

    if (localImage != null && localImage.isNotEmpty) {
      try {
        avatarImage = Image.memory(
          base64Decode(localImage),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            if (photoUrl.isNotEmpty) {
              return Image.network(
                photoUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    fallbackAvatar(),
              );
            }

            return fallbackAvatar();
          },
        );
      } catch (e) {
        avatarImage = fallbackAvatar();
      }
    }

    // =========================================================
    // FIREBASE PHOTO
    // =========================================================

    else if (photoUrl.isNotEmpty) {
      avatarImage = Image.network(
        photoUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            fallbackAvatar(),
      );
    }

    // =========================================================
    // INITIALS
    // =========================================================

    else {
      avatarImage = fallbackAvatar();
    }

    // =========================================================
    // IMPORTANT:
    // NO GestureDetector HERE
    // Profile icon tap will be handled by its parent.
    // =========================================================

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: darkBurgundy,
        shape: BoxShape.circle,
        border: Border.all(
          color: champagneGold.withValues(alpha: 0.7),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: avatarImage,
    );
  }
// =========================================================
// ACCOUNT MENU
// =========================================================

  void _showAccountMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(
            20,
            18,
            20,
            25,
          ),
          decoration: const BoxDecoration(
            color: ivory,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(
                  height: 22,
                ),

                GestureDetector(
                  onTap: () {
                    _showProfileImage();
                  },
                  child: _buildProfileAvatar(size: 60),
                ),

                const SizedBox(
                  height: 12,
                ),

                Text(
                  widget.userName.isEmpty
                      ? 'Guest'
                      : widget.userName,
                  style: const TextStyle(
                    color: darkBurgundy,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  FirebaseAuth
                      .instance
                      .currentUser
                      ?.email ??
                      'Customer Account',
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(
                  height: 22,
                ),

                // =====================================================
                // MY ORDERS
                // =====================================================

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyOrdersScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.receipt_long_outlined,
                      size: 18,
                    ),
                    label: const Text(
                      'MY ORDERS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: burgundy,
                      side: const BorderSide(
                        color: champagneGold,
                      ),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  height: 10,
                ),

                // =====================================================
                // LOGOUT
                // =====================================================

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoggingOut
                        ? null
                        : () async {
                      Navigator.pop(context);
                      await _logout();
                    },
                    icon: _isLoggingOut
                        ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(
                      Icons.logout_rounded,
                      size: 18,
                    ),
                    label: const Text(
                      'LOGOUT',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: burgundy,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showProfileImage() {
    final String? image = _profileImageBase64;

    if (image == null || image.isEmpty) {
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ivory,
              borderRadius: BorderRadius.circular(22),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                base64Decode(image),
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) {
                  return const SizedBox(
                    height: 250,
                    child: Center(
                      child: Text(
                        'Unable to display profile image',
                        style: TextStyle(
                          color: darkBurgundy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // WISHLIST PAGE
  // =========================================================
// =========================================================
// OPEN WISHLIST
// =========================================================

  Future<void> _openWishlist() async {
    try {
      final SharedPreferences prefs =
      await SharedPreferences.getInstance();

      // Latest wishlist directly from local storage
      final List<String> savedWishlist =
          prefs.getStringList('wishlist_ids') ?? [];

      if (!mounted) return;

      // Home ki in-memory wishlist ko latest storage
      // ke according sync karo.
      setState(() {
        _wishlist.clear();

        _wishlist.addAll(
          savedWishlist
              .map((e) => int.tryParse(e))
              .whereType<int>(),
        );
      });
    } catch (e) {
      debugPrint(
        'Wishlist reload error: $e',
      );
    }

    // Ab latest _wishlist ke basis par products nikalo.
// Ab latest _wishlist ke basis par products nikalo.
    final List<Map<String, dynamic>> wishlistProducts =
    _products.where(
          (product) {
        final dynamic rawId = product['id'];

        final int? id = rawId is int
            ? rawId
            : int.tryParse(
          rawId?.toString() ?? '',
        );

        return id != null && _wishlist.contains(id);
      },
    ).toList();

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            WishlistScreen(
              wishlistProducts: wishlistProducts,

              onProductTap: (product) {
                _openProduct(product);
              },

              onAddToCart: (product) {
                _addToCart(product);
              },
            ),
      ),
    ).then((_) {
      if (mounted) {
        _loadSavedData();
      }
    });
  }

  // =========================================================
  // CART PAGE
  // =========================================================

  void _openCart() {
    final List<
        Map<String, dynamic>>
    cartProducts =
    _products.where(
          (product) {
        final int id =
        product['id'] as int;

        return _cart.contains(
          id,
        );
      },
    ).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>

            CartScreen(
              cartProducts: cartProducts,

              // PRODUCT REMOVE
              onRemove: (int productId) async {
                setState(() {
                  _cart.remove(productId);
                });

                await _saveCart();
              },

            ),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  // =========================================================
  // HERO
  // =========================================================
  Widget _buildHero() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 10, 0, 45),
        child: Container(
          height: 600,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(0),
            color: darkBurgundy,
            boxShadow: [
              BoxShadow(
                color: burgundy.withValues(alpha: 0.20),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // =====================================================
              // FULL-COVER BANNER IMAGE
              // =====================================================
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 650),
                child: Image.asset(
                  _offerBanners[_activeOfferBanner],
                  key: ValueKey(
                    _offerBanners[_activeOfferBanner],
                  ),
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            darkBurgundy,
                            burgundy,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // =====================================================
              // PREMIUM DARK OVERLAY
              // =====================================================
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.72),
                      Colors.black.withValues(alpha: 0.48),
                      Colors.black.withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                    stops: const [
                      0.0,
                      0.38,
                      0.70,
                      1.0,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),

              // =====================================================
              // COLLECTION LABEL
              // =====================================================
              const Positioned(
                left: 70,
                top: 105,
                child: Text(
                  'THE NEW COLLECTION',
                  style: TextStyle(
                    color: lightGold,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.8,
                  ),
                ),
              ),

              // =====================================================
              // HERO CONTENT
              // =====================================================
              Positioned(
                left: 70,
                top: 145,
                right: 250,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Timeless Elegance.',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'serif',
                        fontSize: 52,
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                        letterSpacing: -1.2,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Container(
                      width: 75,
                      height: 2,
                      color: champagneGold,
                    ),

                    const SizedBox(height: 14),

                    const Text(
                      'Made for you.',
                      style: TextStyle(
                        color: lightGold,
                        fontFamily: 'serif',
                        fontSize: 27,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                        height: 1.1,
                      ),
                    ),

                    const SizedBox(height: 150),

                    const Text(
                      'Discover refined pieces crafted to become part of your story. \nGold • Diamonds • Timeless Designs',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        height: 1.7,
                        letterSpacing: 0.3,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // =================================================
                    // SHOP BUTTON
                    // =================================================
                    GestureDetector(
                      onTap: _scrollToProducts,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: 0.18,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'SHOP COLLECTION',
                              style: TextStyle(
                                color: darkBurgundy,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: burgundy,
                              size: 16,
                            ),
                          ],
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
    );
  }

  // =========================================================
  // CATEGORY HEADER  // =========================================================
  // CATEGORY HEADER
  // =========================================================


  Widget _buildCategories() {
    final Map<String, String> categoryImages = {
      'All': '/ring1.jpg',
      'Rings': '/r1.png',
      'Necklaces': '/necklace1.jpg',
      'Earrings': '/earrings1.jpg',
      'Bracelets': '/b3.jpg',
      'Bangles': '/b1.png',
    };

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =========================
            // SINGLE SECTION TITLE
            // =========================

            Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: champagneGold,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SHOP BY CATEGORY',
                      style: TextStyle(
                        color: darkBurgundy,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Find the perfect piece for every moment',
                      style: TextStyle(
                        color: mutedText,
                        fontSize: 9.5,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 14),

            // =========================
            // PREMIUM CATEGORY AREA
            // =========================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                100,
                12,
                120,
                12,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),

                // PREMIUM BACKGROUND
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    softIvory,
                    Colors.white,
                    ivory,
                    softIvory,
                  ],
                ),

                border: Border.all(
                  color: champagneGold.withValues(
                    alpha: 0.28,
                  ),
                ),

                boxShadow: [
                  BoxShadow(
                    color: darkBurgundy.withValues(
                      alpha: 0.07,
                    ),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),

              child: Stack(
                children: [
                  // =========================
                  // GOLD DECORATIVE GLOW - TOP RIGHT
                  // =========================
                  Positioned(
                    right: -35,
                    top: -45,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            champagneGold.withValues(
                              alpha: 0.20,
                            ),
                            champagneGold.withValues(
                              alpha: 0.0,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // =========================
                  // GOLD DECORATIVE GLOW - BOTTOM LEFT
                  // =========================
                  Positioned(
                    left: -40,
                    bottom: -50,
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            lightGold.withValues(
                              alpha: 0.18,
                            ),
                            lightGold.withValues(
                              alpha: 0.0,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // =========================
                  // CATEGORY LIST
                  // =========================
                  SizedBox(
                    height: 205,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics:
                      const BouncingScrollPhysics(),
                      itemCount:
                      categoryImages.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(width: 40),
                      itemBuilder:
                          (context, index) {
                        final String category =
                        categoryImages.keys
                            .elementAt(index);

                        final String image =
                        categoryImages[
                        category]!;

                        final bool selected =
                            _selectedCategory ==
                                category;

                        return GestureDetector(
                          onTap: () {
                            _selectCategory(category);
                          },
                          child:
                          AnimatedContainer(
                            duration:
                            const Duration(
                              milliseconds: 280,
                            ),
                            curve:
                            Curves.easeOut,
                            width: 205,
                            padding:
                            const EdgeInsets
                                .all(5),

                            decoration:
                            BoxDecoration(
                              color: selected
                                  ? darkBurgundy
                                  : Colors.white
                                  .withValues(
                                alpha: 0.94,
                              ),

                              borderRadius:
                              BorderRadius
                                  .circular(
                                22,
                              ),

                              border: Border.all(
                                color: selected
                                    ? champagneGold
                                    : champagneGold
                                    .withValues(
                                  alpha: 0.20,
                                ),
                                width: selected
                                    ? 1.5
                                    : 1,
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color: selected
                                      ? champagneGold
                                      .withValues(
                                    alpha: 0.28,
                                  )
                                      : darkBurgundy
                                      .withValues(
                                    alpha: 0.08,
                                  ),
                                  blurRadius:
                                  selected
                                      ? 16
                                      : 10,
                                  offset:
                                  const Offset(
                                    0,
                                    5,
                                  ),
                                ),
                              ],
                            ),

                            child: Column(
                              mainAxisAlignment:
                              MainAxisAlignment
                                  .center,
                              children: [
                                // IMAGE
                                AnimatedContainer(
                                  duration:
                                  const Duration(
                                    milliseconds:
                                    280,
                                  ),
                                  width: 160,
                                  height: 160,
                                  padding:
                                  const EdgeInsets
                                      .all(3),
                                  decoration:
                                  BoxDecoration(
                                    shape:
                                    BoxShape
                                        .circle,
                                    gradient:
                                    LinearGradient(
                                      begin:
                                      Alignment
                                          .topLeft,
                                      end:
                                      Alignment
                                          .bottomRight,
                                      colors: selected
                                          ? [
                                        champagneGold,
                                        lightGold,
                                      ]
                                          : [
                                        softIvory,
                                        ivory,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: selected
                                            ? champagneGold
                                            .withValues(
                                          alpha:
                                          0.35,
                                        )
                                            : darkBurgundy
                                            .withValues(
                                          alpha:
                                          0.08,
                                        ),
                                        blurRadius: 8,
                                        offset:
                                        const Offset(
                                          0,
                                          3,
                                        ),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child:
                                    _productImage(
                                      image,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 6,
                                ),

                                // CATEGORY NAME
                                Text(
                                  category,
                                  maxLines: 1,
                                  overflow:
                                  TextOverflow
                                      .ellipsis,
                                  textAlign:
                                  TextAlign.center,
                                  style: TextStyle(
                                    color: selected
                                        ? champagneGold
                                        : darkBurgundy,
                                    fontSize: 13.5,
                                    fontWeight:
                                    FontWeight
                                        .w800,
                                    letterSpacing:
                                    0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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


  IconData _categoryIcon(
      String category,
      ) {
    switch (category) {
      case 'Rings':
        return Icons.circle_outlined;

      case 'Necklaces':
        return Icons
            .workspace_premium_outlined;

      case 'Earrings':
        return Icons
            .radio_button_checked;

      case 'Bracelets':
        return Icons
            .all_inclusive_rounded;

      case 'Bangles':
        return Icons
            .donut_large_outlined;

      default:
        return Icons
            .diamond_outlined;
    }
  }

  // =========================================================
  // PRODUCT HEADER
  // =========================================================

  Widget _buildProductHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 30, 20, 15),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Our Jewellery', style: TextStyle(color: darkBurgundy, fontFamily: 'serif', fontSize: 24, fontWeight: FontWeight.w700)),
            SizedBox(height: 4),
            Text('Curated pieces for every occasion', style: TextStyle(color: mutedText, fontSize: 9.5, letterSpacing: 0.2)),
          ])),
          Container(
            height: 38,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: borderColor)),
            child: Row(children: [
              _viewButton(icon: Icons.grid_view_rounded, selected: _isGridView, onTap: () => setState(() => _isGridView = true)),
              _viewButton(icon: Icons.view_list_rounded, selected: !_isGridView, onTap: () => setState(() => _isGridView = false)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _viewButton({
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 39,
        height: 38,
        decoration:
        BoxDecoration(
          color: selected
              ? burgundy
              : Colors.transparent,
          borderRadius:
          BorderRadius.circular(
            10,
          ),
        ),
        child: Icon(
          icon,
          size: 17,
          color: selected
              ? champagneGold
              : mutedText,
        ),
      ),
    );
  }

  // =========================================================
  // PRODUCT SECTION
  // =========================================================

  Widget _buildProductSection() {
    if (_filteredProducts
        .isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding:
          const EdgeInsets
              .symmetric(
            horizontal: 18,
            vertical: 25,
          ),
          child:
          _emptyProductState(),
        ),
      );
    }

    if (_isGridView) {
      return _buildGridView();
    }

    return _buildVerticalListView();
  }

  // =========================================================
  // GRID VIEW
  // =========================================================

  Widget _buildGridView() {
    return SliverPadding(
      padding:
      const EdgeInsets.fromLTRB(
        18,
        0,
        18,
        25,
      ),
      sliver:
      SliverLayoutBuilder(
        builder:
            (context, constraints) {
          final double width =
              constraints
                  .crossAxisExtent;

          final int columns =
          width >= 1100
              ? 4
              : width >= 650
              ? 3
              : 2;

          return SliverGrid(
            delegate:
            SliverChildBuilderDelegate(
                  (
                  context,
                  index,
                  ) {
                final product =
                _filteredProducts[
                index];

                return _AnimatedProductCard(
                  key: ValueKey(
                    product['firebaseId'] ??
                        product['id'],
                  ),
                  index: index,
                  child:
                  _buildProductCard(
                    product,
                  ),
                );
              },
              childCount:
              _filteredProducts
                  .length,
            ),
            gridDelegate:
            SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount:
              columns,
              crossAxisSpacing:
              12,
              mainAxisSpacing:
              14,
              childAspectRatio:
              columns >= 3
                  ? 0.80
                  : 0.70,
            ),
          );
        },
      ),
    );
  }

  // =========================================================
  // PRODUCT CARD
  // =========================================================

  Widget _buildProductCard(Map<String, dynamic> product) {
    final int id = product['id'] as int;
    final bool liked = _wishlist.contains(id);
    final double original = _getPrice(product, 'originalPrice');
    final double offer = _getPrice(product, 'offerPrice');
    final int discount = _discountPercentage(product);
    final String name = product['name']?.toString() ?? 'Jewellery';
    final String category = product['category']?.toString() ?? 'Jewellery';
    final bool featured = product['featured'] == true;

    return GestureDetector(
      onTap: () => _openProduct(product),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: borderColor), boxShadow: [BoxShadow(color: darkBurgundy.withValues(alpha: 0.07), blurRadius: 18, offset: const Offset(0, 8))]),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            flex: 7,
            child: Stack(fit: StackFit.expand, children: [
              Container(color: ivory, child: _productImage(product['image']?.toString() ?? '')),
              if (discount > 0) Positioned(left: 10, top: 10, child: _badge('$discount% OFF', burgundy, Colors.white)),
              if (featured) Positioned(left: 10, bottom: 10, child: _badge('BESTSELLER', champagneGold, darkBurgundy)),
              Positioned(
                right: 10, top: 10,
                child: GestureDetector(
                  onTap: () => _toggleWishlist(id),
                  child: Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.94), shape: BoxShape.circle, boxShadow: [BoxShadow(color: darkBurgundy.withValues(alpha: 0.10), blurRadius: 8)]), child: Icon(liked ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: liked ? burgundy : darkBurgundy, size: 18)),
                ),
              ),
            ]),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(category.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: champagneGold, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                const SizedBox(height: 4),
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: darkText, fontFamily: 'serif', fontSize: 18.5, fontWeight: FontWeight.w700)),
                const Spacer(),
                Row(children: [
                  Expanded(child: Row(children: [
                    Flexible(child: Text(_price(offer), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: burgundy, fontSize: 18.5, fontWeight: FontWeight.w900))),
                    if (original > offer) ...[
                      const SizedBox(width: 5),
                      Flexible(child: Text(_price(original), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: mutedText, fontSize: 15, decoration: TextDecoration.lineThrough))),
                    ],
                  ])),
                  GestureDetector(
                    onTap: () => _addToCart(product),
                    child: Container(width: 36, height: 36, decoration: BoxDecoration(color: burgundy, borderRadius: BorderRadius.circular(12)), child: Icon(_cart.contains(id) ? Icons.check_rounded : Icons.shopping_bag_outlined, color: champagneGold, size: 27)),
                  ),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  // =========================================================
  // VERTICAL LIST  // =========================================================
  // VERTICAL LIST
  // =========================================================

  Widget _buildVerticalListView() {
    return SliverPadding(
      padding:
      const EdgeInsets.fromLTRB(
        18,
        0,
        18,
        25,
      ),
      sliver:
      SliverList.builder(
        itemCount:
        _filteredProducts.length,
        itemBuilder:
            (context, index) {
          return Padding(
            padding:
            const EdgeInsets.only(
              bottom: 12,
            ),
            child:
            _buildListProductCard(
              _filteredProducts[
              index],
            ),
          );
        },
      ),
    );
  }

  Widget _buildListProductCard(
      Map<String, dynamic> product,
      ) {
    final int id =
    product['id'] as int;

    final bool liked =
    _wishlist.contains(id);

    final double original =
    _getPrice(
      product,
      'originalPrice',
    );

    final double offer =
    _getPrice(
      product,
      'offerPrice',
    );

    final int discount =
    _discountPercentage(
      product,
    );

    return GestureDetector(
      onTap: () =>
          _openProduct(
            product,
          ),
      child: Container(
        padding:
        const EdgeInsets.all(
          11,
        ),
        decoration:
        BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.circular(
            18,
          ),
          border: Border.all(
            color:
            borderColor,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 105,
              height: 105,
              child:
              Stack(
                children: [
                  Positioned.fill(
                    child:
                    ClipRRect(
                      borderRadius:
                      BorderRadius
                          .circular(
                        14,
                      ),
                      child:
                      _productImage(
                        product['image']
                            ?.toString() ??
                            '',
                      ),
                    ),
                  ),

                  if (discount >
                      0)
                    Positioned(
                      left: 6,
                      top: 6,
                      child:
                      _badge(
                        '$discount%',
                        burgundy,
                        Colors.white,
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(
              width: 14,
            ),

            Expanded(
              child:
              Column(
                crossAxisAlignment:
                CrossAxisAlignment
                    .start,
                children: [
                  Text(
                    product['category']
                        ?.toString()
                        .toUpperCase() ??
                        'JEWELLERY',
                    style:
                    const TextStyle(
                      color:
                      champagneGold,
                      fontSize: 7,
                      fontWeight:
                      FontWeight.w800,
                      letterSpacing:
                      1,
                    ),
                  ),

                  const SizedBox(
                    height: 5,
                  ),

                  Text(
                    product['name']
                        ?.toString() ??
                        'Jewellery',
                    maxLines: 2,
                    overflow:
                    TextOverflow
                        .ellipsis,
                    style:
                    const TextStyle(
                      color:
                      darkText,
                      fontSize: 14,
                      fontWeight:
                      FontWeight.w800,
                    ),
                  ),

                  const SizedBox(
                    height: 5,
                  ),

                  if ((product['metal']
                      ?.toString() ??
                      '')
                      .isNotEmpty)
                    Text(
                      '${product['metal']} • ${_weightText(product)}',
                      style:
                      const TextStyle(
                        color:
                        mutedText,
                        fontSize:
                        9,
                      ),
                    ),

                  const SizedBox(
                    height: 9,
                  ),

                  Row(
                    children: [
                      Text(
                        _price(
                          offer,
                        ),
                        style:
                        const TextStyle(
                          color:
                          burgundy,
                          fontSize:
                          15,
                          fontWeight:
                          FontWeight
                              .w800,
                        ),
                      ),
                      if (original >
                          offer) ...[
                        const SizedBox(
                          width: 7,
                        ),
                        Text(
                          _price(
                            original,
                          ),
                          style:
                          const TextStyle(
                            color:
                            mutedText,
                            fontSize:
                            9,
                            decoration:
                            TextDecoration
                                .lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            Column(
              children: [
                GestureDetector(
                  onTap: () =>
                      _toggleWishlist(
                        id,
                      ),
                  child:
                  Container(
                    width: 36,
                    height: 36,
                    decoration:
                    BoxDecoration(
                      color:
                      softIvory,
                      shape:
                      BoxShape.circle,
                    ),
                    child:
                    Icon(
                      liked
                          ? Icons
                          .favorite_rounded
                          : Icons
                          .favorite_border_rounded,
                      color:
                      liked
                          ? burgundy
                          : mutedText,
                      size: 18,
                    ),
                  ),
                ),

                const SizedBox(
                  height: 9,
                ),

                Container(
                  width: 36,
                  height: 36,
                  decoration:
                  const BoxDecoration(
                    color:
                    burgundy,
                    shape:
                    BoxShape.circle,
                  ),
                  child:
                  const Icon(
                    Icons
                        .arrow_forward_rounded,
                    color:
                    champagneGold,
                    size: 18,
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
  // PRODUCT IMAGE
  // =========================================================

  Widget _productImage(String imagePath) {
    final String cleanPath = imagePath.trim();

    if (cleanPath.isEmpty) {
      return _imagePlaceholder();
    }

    // Firebase image value:
    // /ring1.jpg
    // /necklace1.jpg
    // /earrings1.jpg
    //
    // Category images bhi isi format me successfully load ho rahi hain.

    if (cleanPath.startsWith('http://') ||
        cleanPath.startsWith('https://')) {
      return Image.network(
        cleanPath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return _imagePlaceholder();
        },
        loadingBuilder: (
            context,
            child,
            progress,
            ) {
          if (progress == null) {
            return child;
          }

          return _imageLoading();
        },
      );
    }

    return Image.asset(
      cleanPath,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return _imagePlaceholder();
      },
    );
  }

  Widget _imageLoading() {
    return Container(
      color: softIvory,
      child: const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: champagneGold,
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: softIvory,
      child: const Center(
        child: Icon(
          Icons.diamond_outlined,
          color: champagneGold,
          size: 40,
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
      const EdgeInsets
          .symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration:
      BoxDecoration(
        color: background,
        borderRadius:
        BorderRadius.circular(
          7,
        ),
      ),
      child:
      Text(
        text,
        style:
        TextStyle(
          color: foreground,
          fontSize: 7,
          fontWeight:
          FontWeight.w800,
          letterSpacing:
          0.4,
        ),
      ),
    );
  }

  // =========================================================
  // EMPTY PRODUCT STATE
  // =========================================================

  Widget _emptyProductState() {
    final bool hasSearch =
        _searchText
            .trim()
            .isNotEmpty;

    final bool hasCategory =
        _selectedCategory !=
            'All';

    return Container(
      padding:
      const EdgeInsets.all(
        30,
      ),
      decoration:
      BoxDecoration(
        color:
        Colors.white,
        borderRadius:
        BorderRadius.circular(
          20,
        ),
        border:
        Border.all(
          color:
          borderColor,
        ),
      ),
      child:
      Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration:
            BoxDecoration(
              color:
              softIvory,
              shape:
              BoxShape.circle,
            ),
            child:
            const Icon(
              Icons
                  .search_off_rounded,
              color:
              champagneGold,
              size: 31,
            ),
          ),

          const SizedBox(
            height: 13,
          ),

          Text(
            hasSearch ||
                hasCategory
                ? 'No jewellery found'
                : 'No products available',
            style:
            const TextStyle(
              color:
              darkBurgundy,
              fontSize: 16,
              fontWeight:
              FontWeight.w700,
            ),
          ),

          const SizedBox(
            height: 6,
          ),

          Text(
            hasSearch ||
                hasCategory
                ? 'Try another search or category.'
                : 'New jewellery will appear here when added by the admin.',
            textAlign:
            TextAlign.center,
            style:
            const TextStyle(
              color:
              mutedText,
              fontSize: 10,
              height: 1.4,
            ),
          ),

          const SizedBox(
            height: 15,
          ),

          if (hasSearch ||
              hasCategory)
            GestureDetector(
              onTap:
              _clearFilters,
              child:
              Container(
                padding:
                const EdgeInsets
                    .symmetric(
                  horizontal: 18,
                  vertical: 9,
                ),
                decoration:
                BoxDecoration(
                  color:
                  burgundy,
                  borderRadius:
                  BorderRadius.circular(
                    20,
                  ),
                ),
                child:
                const Text(
                  'VIEW ALL',
                  style:
                  TextStyle(
                    color:
                    Colors.white,
                    fontSize: 9,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // =========================================================
  // FIREBASE LOADING
  // =========================================================

  Widget _buildLoadingProducts() {
    return SliverToBoxAdapter(
      child:
      Padding(
        padding:
        const EdgeInsets
            .fromLTRB(
          18,
          0,
          18,
          25,
        ),
        child:
        SizedBox(
          height: 260,
          child:
          Center(
            child:
            Column(
              mainAxisAlignment:
              MainAxisAlignment
                  .center,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration:
                  BoxDecoration(
                    color:
                    Colors.white,
                    shape:
                    BoxShape.circle,
                    border:
                    Border.all(
                      color:
                      borderColor,
                    ),
                  ),
                  child:
                  const Padding(
                    padding:
                    EdgeInsets.all(
                      17,
                    ),
                    child:
                    CircularProgressIndicator(
                      strokeWidth:
                      2.2,
                      color:
                      champagneGold,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 12,
                ),
                const Text(
                  'Loading jewellery...',
                  style:
                  TextStyle(
                    color:
                    darkBurgundy,
                    fontSize: 13,
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),
                const SizedBox(
                  height: 4,
                ),
                const Text(
                  'Connecting to GUL Jewels collection',
                  style:
                  TextStyle(
                    color:
                    mutedText,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // FIREBASE ERROR
  // =========================================================

  Widget _buildFirebaseError() {
    return SliverToBoxAdapter(
      child:
      Padding(
        padding:
        const EdgeInsets
            .fromLTRB(
          18,
          0,
          18,
          25,
        ),
        child:
        Container(
          padding:
          const EdgeInsets.all(
            25,
          ),
          decoration:
          BoxDecoration(
            color:
            Colors.white,
            borderRadius:
            BorderRadius.circular(
              20,
            ),
            border:
            Border.all(
              color:
              borderColor,
            ),
          ),
          child:
          Column(
            children: [
              const Icon(
                Icons
                    .cloud_off_rounded,
                color:
                burgundy,
                size: 42,
              ),
              const SizedBox(
                height: 12,
              ),
              const Text(
                'Unable to load products',
                style:
                TextStyle(
                  color:
                  darkBurgundy,
                  fontSize: 16,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
              const SizedBox(
                height: 6,
              ),
              const Text(
                'Please check your Firebase connection and try again.',
                textAlign:
                TextAlign.center,
                style:
                TextStyle(
                  color:
                  mutedText,
                  fontSize: 10,
                ),
              ),
              const SizedBox(
                height: 14,
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {});
                },
                style:
                ElevatedButton
                    .styleFrom(
                  backgroundColor:
                  burgundy,
                  foregroundColor:
                  Colors.white,
                  elevation: 0,
                  padding:
                  const EdgeInsets
                      .symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius
                        .circular(
                      10,
                    ),
                  ),
                ),
                child:
                const Text(
                  'TRY AGAIN',
                  style:
                  TextStyle(
                    fontSize: 9,
                    fontWeight:
                    FontWeight.w800,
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
  // COLLECTION BANNER
  // =========================================================

  Widget _buildCollectionBanner() {
    return SliverToBoxAdapter(
      child:
      Padding(
        padding:
        const EdgeInsets
            .fromLTRB(
          18,
          4,
          18,
          20,
        ),
        child:
        Container(
          height: 135,
          padding:
          const EdgeInsets.all(
            20,
          ),
          decoration:
          BoxDecoration(
            color:
            softIvory,
            borderRadius:
            BorderRadius.circular(
              23,
            ),
            border:
            Border.all(
              color:
              borderColor,
            ),
          ),
          child:
          Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration:
                BoxDecoration(
                  color:
                  Colors.white,
                  shape:
                  BoxShape.circle,
                  border:
                  Border.all(
                    color:
                    lightGold,
                  ),
                ),
                child:
                const Icon(
                  Icons
                      .auto_awesome_rounded,
                  color:
                  champagneGold,
                  size: 29,
                ),
              ),

              const SizedBox(
                width: 17,
              ),

              const Expanded(
                child:
                Column(
                  mainAxisAlignment:
                  MainAxisAlignment
                      .center,
                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
                  children: [
                    Text(
                      'MADE FOR MOMENTS',
                      style:
                      TextStyle(
                        color:
                        champagneGold,
                        fontSize: 7,
                        fontWeight:
                        FontWeight
                            .w800,
                        letterSpacing:
                        1.5,
                      ),
                    ),
                    SizedBox(
                      height: 6,
                    ),
                    Text(
                      'Jewellery that tells\nyour story.',
                      style:
                      TextStyle(
                        color:
                        darkBurgundy,
                        fontSize: 17,
                        fontWeight:
                        FontWeight
                            .w700,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons
                    .arrow_forward_rounded,
                color:
                burgundy,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // BESTSELLER HEADER
  // =========================================================

  Widget _buildBestsellerHeader() {
    return SliverToBoxAdapter(
      child:
      Padding(
        padding:
        const EdgeInsets
            .fromLTRB(
          20,
          5,
          20,
          15,
        ),
        child:
        Row(
          children: [
            const Expanded(
              child:
              Text(
                'Bestsellers',
                style:
                TextStyle(
                  color:
                  darkBurgundy,
                  fontSize: 19,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ),
            Text(
              'POPULAR PICKS',
              style:
              TextStyle(
                color:
                champagneGold,
                fontSize: 8,
                fontWeight:
                FontWeight.bold,
                letterSpacing:
                1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // BESTSELLERS
  // =========================================================

  Widget _buildBestsellers() {
    final List<
        Map<String, dynamic>>
    bestsellers =
        _featuredProducts;

    if (bestsellers.isEmpty) {
      return SliverToBoxAdapter(
        child:
        Padding(
          padding:
          const EdgeInsets
              .fromLTRB(
            18,
            0,
            18,
            25,
          ),
          child:
          Container(
            padding:
            const EdgeInsets.all(
              25,
            ),
            decoration:
            BoxDecoration(
              color:
              softIvory,
              borderRadius:
              BorderRadius.circular(
                20,
              ),
            ),
            child:
            const Center(
              child:
              Text(
                'Featured jewellery will appear here.',
                style:
                TextStyle(
                  color:
                  mutedText,
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SliverToBoxAdapter(
      child:
      Container(
        margin:
        const EdgeInsets.only(
          bottom: 12,
        ),
        padding:
        const EdgeInsets.symmetric(
          vertical: 18,
        ),
        decoration:
        const BoxDecoration(
          gradient:
          LinearGradient(
            colors: [
              softIvory,
              ivory,
            ],
            begin:
            Alignment.topCenter,
            end:
            Alignment.bottomCenter,
          ),
          borderRadius:
          BorderRadius.vertical(
            top:
            Radius.circular(
              28,
            ),
            bottom:
            Radius.circular(
              28,
            ),
          ),
        ),
        child:
        SizedBox(
          height: 265,
          child:
          ListView.builder(
            padding:
            const EdgeInsets
                .symmetric(
              horizontal: 20,
            ),
            scrollDirection:
            Axis.horizontal,
            itemCount:
            bestsellers.length,
            itemBuilder:
                (context, index) {
              final product =
              bestsellers[
              index];

              final double offer =
              _getPrice(
                product,
                'offerPrice',
              );

              final double original =
              _getPrice(
                product,
                'originalPrice',
              );

              return GestureDetector(
                onTap: () =>
                    _openProduct(
                      product,
                    ),
                child:
                Container(
                  width: 175,
                  margin:
                  const EdgeInsets
                      .only(
                    right: 18,
                    bottom: 10,
                  ),
                  decoration:
                  BoxDecoration(
                    color:
                    Colors.white,
                    borderRadius:
                    BorderRadius
                        .circular(
                      20,
                    ),
                    border:
                    Border.all(
                      color:
                      borderColor,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                        burgundy
                            .withValues(
                          alpha:
                          0.07,
                        ),
                        blurRadius:
                        14,
                        offset:
                        const Offset(
                          0,
                          6,
                        ),
                      ),
                    ],
                  ),
                  clipBehavior:
                  Clip.antiAlias,
                  child:
                  Column(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                    children: [
                      Expanded(
                        child:
                        Stack(
                          children: [
                            Positioned
                                .fill(
                              child:
                              _productImage(
                                product['image']
                                    ?.toString() ??
                                    '',
                              ),
                            ),
                            Positioned(
                              right:
                              8,
                              top:
                              8,
                              child:
                              Container(
                                width:
                                32,
                                height:
                                32,
                                decoration:
                                const BoxDecoration(
                                  color:
                                  Colors.white,
                                  shape:
                                  BoxShape.circle,
                                ),
                                child:
                                const Icon(
                                  Icons
                                      .star_rounded,
                                  color:
                                  champagneGold,
                                  size:
                                  18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding:
                        const EdgeInsets
                            .fromLTRB(
                          12,
                          9,
                          12,
                          11,
                        ),
                        child:
                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                          children: [
                            Text(
                              product['name']
                                  ?.toString() ??
                                  'Jewellery',
                              maxLines:
                              1,
                              overflow:
                              TextOverflow
                                  .ellipsis,
                              style:
                              const TextStyle(
                                color:
                                darkText,
                                fontSize:
                                11,
                                fontWeight:
                                FontWeight
                                    .w800,
                              ),
                            ),
                            const SizedBox(
                              height:
                              5,
                            ),
                            Row(
                              children: [
                                Text(
                                  _price(
                                    offer,
                                  ),
                                  style:
                                  const TextStyle(
                                    color:
                                    burgundy,
                                    fontSize:
                                    12,
                                    fontWeight:
                                    FontWeight
                                        .w800,
                                  ),
                                ),
                                if (original >
                                    offer) ...[
                                  const SizedBox(
                                    width:
                                    5,
                                  ),
                                  Text(
                                    _price(
                                      original,
                                    ),
                                    style:
                                    const TextStyle(
                                      color:
                                      mutedText,
                                      fontSize:
                                      8,
                                      decoration:
                                      TextDecoration
                                          .lineThrough,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // =========================================================
  // ABOUT SECTION
  // =========================================================

  Widget _buildAboutSection() {
    return SliverToBoxAdapter(
      child:
      Padding(
        padding:
        const EdgeInsets
            .fromLTRB(
          20,
          28,
          20,
          15,
        ),
        child:
        Column(
          crossAxisAlignment:
          CrossAxisAlignment
              .start,
          children: [
            const Text(
              'The GUL Jewels Promise',
              style:
              TextStyle(
                color:
                darkBurgundy,
                fontSize: 19,
                fontWeight:
                FontWeight.w700,
              ),
            ),
            const SizedBox(
              height: 7,
            ),
            const Text(
              'Thoughtfully selected jewellery with a focus on elegance, quality and timeless design.',
              style:
              TextStyle(
                color:
                mutedText,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // TRUST SECTION
  // =========================================================

  Widget _buildTrustSection() {
    return SliverToBoxAdapter(
      child:
      Padding(
        padding:
        const EdgeInsets
            .fromLTRB(
          18,
          0,
          18,
          15,
        ),
        child:
        Row(
          children: [
            Expanded(
              child:
              _trustCard(
                icon:
                Icons.verified_outlined,
                title:
                'QUALITY',
                subtitle:
                'Premium finish',
              ),
            ),
            const SizedBox(
              width: 9,
            ),
            Expanded(
              child:
              _trustCard(
                icon:
                Icons.security_outlined,
                title:
                'TRUST',
                subtitle:
                'Secure shopping',
              ),
            ),
            const SizedBox(
              width: 9,
            ),
            Expanded(
              child:
              _trustCard(
                icon:
                Icons.auto_awesome_outlined,
                title:
                'ELEGANCE',
                subtitle:
                'Timeless designs',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _trustCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding:
      const EdgeInsets
          .symmetric(
        horizontal: 8,
        vertical: 14,
      ),
      decoration:
      BoxDecoration(
        color:
        Colors.white,
        borderRadius:
        BorderRadius.circular(
          16,
        ),
        border:
        Border.all(
          color:
          borderColor,
        ),
      ),
      child:
      Column(
        children: [
          Icon(
            icon,
            color:
            champagneGold,
            size: 22,
          ),
          const SizedBox(
            height: 8,
          ),
          Text(
            title,
            textAlign:
            TextAlign.center,
            style:
            const TextStyle(
              color:
              darkBurgundy,
              fontSize: 8,
              fontWeight:
              FontWeight.w800,
              letterSpacing:
              0.6,
            ),
          ),
          const SizedBox(
            height: 3,
          ),
          Text(
            subtitle,
            textAlign:
            TextAlign.center,
            style:
            const TextStyle(
              color:
              mutedText,
              fontSize: 7,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // FOOTER
  // =========================================================

  Widget _buildFooter() {
    return SliverToBoxAdapter(
      child:
      Container(
        margin:
        const EdgeInsets.only(
          top: 22,
        ),
        padding:
        const EdgeInsets.fromLTRB(
          22,
          28,
          22,
          28,
        ),
        decoration:
        const BoxDecoration(
          color:
          darkBurgundy,
          borderRadius:
          BorderRadius.vertical(
            top:
            Radius.circular(
              30,
            ),
          ),
        ),
        child:
        Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration:
              BoxDecoration(
                color:
                champagneGold
                    .withValues(
                  alpha: 0.12,
                ),
                shape:
                BoxShape.circle,
                border:
                Border.all(
                  color:
                  champagneGold
                      .withValues(
                    alpha: 0.35,
                  ),
                ),
              ),
              child:
              const Icon(
                Icons
                    .diamond_outlined,
                color:
                champagneGold,
                size: 28,
              ),
            ),

            const SizedBox(
              height: 13,
            ),

            const Text(
              'GUL JEWELS',
              style:
              TextStyle(
                color:
                Colors.white,
                fontSize: 18,
                fontWeight:
                FontWeight.w800,
                letterSpacing:
                2.2,
              ),
            ),

            const SizedBox(
              height: 5,
            ),

            const Text(
              'CRAFTED WITH LOVE',
              style:
              TextStyle(
                color:
                lightGold,
                fontSize: 8,
                fontWeight:
                FontWeight.bold,
                letterSpacing:
                1.8,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            const Text(
              'Jewellery made for memorable moments.',
              textAlign:
              TextAlign.center,
              style:
              TextStyle(
                color:
                Colors.white70,
                fontSize: 9.5,
                height: 1.4,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            Container(
              width:
              double.infinity,
              height: 1,
              color:
              Colors.white
                  .withValues(
                alpha: 0.08,
              ),
            ),

            const SizedBox(
              height: 17,
            ),

            const Text(
              '© GUL JEWELS • PREMIUM JEWELLERY',
              textAlign:
              TextAlign.center,
              style:
              TextStyle(
                color:
                Colors.white54,
                fontSize: 7.5,
                letterSpacing:
                0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HELPERS
  // =========================================================

  double _toDouble(
      dynamic value,
      ) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value?.toString() ??
          '',
    ) ??
        0;
  }

  String _weightText(
      Map<String, dynamic> product,
      ) {
    final double weight =
    _toDouble(
      product['weight'],
    );

    if (weight <= 0) {
      return 'Weight N/A';
    }

    return '${weight.toStringAsFixed(weight % 1 == 0 ? 0 : 2)}g';
  }
}

// ===========================================================
// ANIMATED PRODUCT CARD
// ===========================================================

class _AnimatedProductCard
    extends StatefulWidget {
  final int index;
  final Widget child;

  const _AnimatedProductCard({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<_AnimatedProductCard>
  createState() =>
      _AnimatedProductCardState();
}

class _AnimatedProductCardState
    extends State<_AnimatedProductCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController
  _controller;

  late final Animation<double>
  _fade;

  late final Animation<Offset>
  _slide;

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(
          vsync: this,
          duration:
          const Duration(
            milliseconds: 450,
          ),
        );

    _fade =
        CurvedAnimation(
          parent: _controller,
          curve:
          Curves.easeOut,
        );

    _slide =
        Tween<Offset>(
          begin:
          const Offset(
            0,
            0.06,
          ),
          end:
          Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve:
            Curves.easeOutCubic,
          ),
        );

    Future.delayed(
      Duration(
        milliseconds:
        40 * widget.index,
      ),
          () {
        if (mounted) {
          _controller.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    return FadeTransition(
      opacity: _fade,
      child:
      SlideTransition(
        position: _slide,
        child:
        widget.child,
      ),
    );
  }
}

// ===========================================================
// STICKY HEADER DELEGATE
// ===========================================================

class _StickyHeaderDelegate
    extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _StickyHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent =>
      minHeight;

  @override
  double get maxExtent =>
      maxHeight;

  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,
      bool overlapsContent,
      ) {
    return child;
  }

  @override
  bool shouldRebuild(
      covariant
      _StickyHeaderDelegate
      oldDelegate,
      ) {
    return minHeight !=
        oldDelegate.minHeight ||
        maxHeight !=
            oldDelegate.maxHeight ||
        child !=
            oldDelegate.child;
  }
}