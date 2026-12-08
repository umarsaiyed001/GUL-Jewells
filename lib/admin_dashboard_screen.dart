import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'splash_screen.dart';
import 'admin_products_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_customers_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String userName;

  const AdminDashboardScreen({
    super.key,
    required this.userName,
  });

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {
  // =========================================================
  // COLORS
  // =========================================================

  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF2EBE2);
  static const Color cardWhite = Color(0xFFFFFCF8);

  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color deepBurgundy = Color(0xFF290812);

  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);

  static const Color textDark = Color(0xFF32171E);
  static const Color textMedium = Color(0xFF68545A);
  static const Color mutedText = Color(0xFF8D7D80);

  static const Color borderColor = Color(0xFFE6D8C9);

  // =========================================================
  // STATE
  // =========================================================

  int _selectedMenu = 0;
  bool _isLoggingOut = false;

  final List<String> _menuItems = [
    'Dashboard',
    'Products',
    'Orders',
    'Customers',
    'Offers',
    'Banners',
    'Settings',
  ];

  final List<IconData> _menuIcons = [
    Icons.dashboard_rounded,
    Icons.inventory_2_rounded,
    Icons.shopping_bag_rounded,
    Icons.people_alt_rounded,
    Icons.local_offer_rounded,
    Icons.image_rounded,
    Icons.settings_rounded,
  ];

  // =========================================================
  // FIRESTORE PRODUCT STREAM
  // =========================================================

  Stream<QuerySnapshot<Map<String, dynamic>>>
  get _productsStream {
    return FirebaseFirestore.instance
        .collection('products')
        .snapshots();
  }

  // =========================================================
  // COLLECTION COUNT STREAM
  // =========================================================

  Stream<int> _collectionCount(String collection) {
    return FirebaseFirestore.instance
        .collection(collection)
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  Future<void> _logout() async {
    if (_isLoggingOut) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const SplashScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoggingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Logout failed: $e',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: burgundy,
        ),
      );
    }
  }

  // =========================================================
  // OPEN PRODUCTS
  // =========================================================

  void _openProducts() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminProductsScreen(),
      ),
    );
  }

  // =========================================================
  // MENU CLICK
  // =========================================================

  void _selectMenu(int index) {
    setState(() {
      _selectedMenu = index;
    });

    switch (index) {
      case 0:
        return;
      case 1:
        _openProducts();
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminOrdersScreen(),
          ),
        );
        break;
      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminCustomersScreen(),
          ),
        );
        break;
      case 4:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminOffersScreen(),
          ),
        );
        break;
      case 5:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminBannersScreen(),
          ),
        );
        break;
      case 6:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminSettingsScreen(),
          ),
        );
        break;
    }
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop =
            constraints.maxWidth >= 1050;

        return Scaffold(
          backgroundColor: ivory,

          drawer: isDesktop
              ? null
              : _buildMobileDrawer(),

          appBar: isDesktop
              ? null
              : _buildMobileAppBar(),

          body: Row(
            children: [
              if (isDesktop)
                _buildDesktopSidebar(),

              Expanded(
                child: _buildMainContent(
                  isDesktop,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  // MOBILE APP BAR
  // =========================================================

  PreferredSizeWidget _buildMobileAppBar() {
    return AppBar(
      backgroundColor: darkBurgundy,
      elevation: 0,
      toolbarHeight: 72,
      iconTheme: const IconThemeData(
        color: champagneGold,
      ),
      titleSpacing: 8,
      title: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: champagneGold.withValues(
                alpha: 0.14,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: champagneGold.withValues(
                  alpha: 0.35,
                ),
              ),
            ),
            child: const Icon(
              Icons.diamond_rounded,
              color: champagneGold,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              Text(
                'GUL JEWELS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'ADMIN PANEL',
                style: TextStyle(
                  color: lightGold,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2.2,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Logout',
          onPressed: _isLoggingOut
              ? null
              : _logout,
          icon: _isLoggingOut
              ? const SizedBox(
            width: 20,
            height: 20,
            child:
            CircularProgressIndicator(
              strokeWidth: 2,
              color: champagneGold,
            ),
          )
              : const Icon(
            Icons.logout_rounded,
            color: champagneGold,
          ),
        ),
        const SizedBox(width: 6),
      ],
    );
  }

  // =========================================================
  // DESKTOP SIDEBAR
  // =========================================================

  Widget _buildDesktopSidebar() {
    return Container(
      width: 265,
      decoration: const BoxDecoration(
        color: darkBurgundy,
      ),
      child: SafeArea(
        child: Column(
          children: [
            // BRAND
            Padding(
              padding: const EdgeInsets.fromLTRB(
                22,
                24,
                22,
                20,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color:
                          champagneGold.withValues(
                            alpha: 0.12,
                          ),
                          borderRadius:
                          BorderRadius.circular(14),
                          border: Border.all(
                            color:
                            champagneGold.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                        child: const Icon(
                          Icons.diamond_rounded,
                          color: champagneGold,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 13),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GUL JEWELS',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight:
                                FontWeight.w800,
                                letterSpacing: 1.4,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'ADMIN PANEL',
                              style: TextStyle(
                                color: lightGold,
                                fontSize: 8,
                                fontWeight:
                                FontWeight.w600,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  Container(
                    height: 1,
                    color: Colors.white.withValues(
                      alpha: 0.08,
                    ),
                  ),
                ],
              ),
            ),

            // STORE BRAND
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
              ),
              child: Column(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: champagneGold.withValues(
                        alpha: 0.10,
                      ),
                      border: Border.all(
                        color: champagneGold.withValues(
                          alpha: 0.35,
                        ),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.diamond_outlined,
                      color: champagneGold,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'GUL JEWELS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'LUXURY JEWELLERY',
                    style: TextStyle(
                      color: lightGold,
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.2,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // SECTION TITLE
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'STORE MANAGEMENT',
                  style: TextStyle(
                    color: lightGold.withValues(
                      alpha: 0.85,
                    ),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.7,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // MENU
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                ),
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  return _buildMenuItem(
                    index,
                    desktop: true,
                  );
                },
              ),
            ),

            // USER CARD
            _buildSidebarUser(),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // SIDEBAR USER
  // =========================================================

  Widget _buildSidebarUser() {
    final String displayName =
    widget.userName.trim().isEmpty
        ? 'Administrator'
        : widget.userName.trim();

    final String initial =
    displayName.isNotEmpty
        ? displayName[0].toUpperCase()
        : 'A';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(
            alpha: 0.06,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(
              alpha: 0.08,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: champagneGold,
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: const TextStyle(
                  color: darkBurgundy,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF65C18C),
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        'Administrator',
                        style: TextStyle(
                          color: lightGold,
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Logout',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
              onPressed:
              _isLoggingOut ? null : _logout,
              icon: _isLoggingOut
                  ? const SizedBox(
                width: 16,
                height: 16,
                child:
                CircularProgressIndicator(
                  strokeWidth: 2,
                  color: champagneGold,
                ),
              )
                  : const Icon(
                Icons.logout_rounded,
                size: 18,
                color: champagneGold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // MENU ITEM
  // =========================================================

  Widget _buildMenuItem(
      int index, {
        bool desktop = false,
      }) {
    final bool selected =
        _selectedMenu == index;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 3,
      ),
      child: Material(
        color: selected
            ? Colors.white.withValues(
          alpha: 0.10,
        )
            : Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: () {
            if (!desktop) {
              Navigator.pop(context);
            }

            _selectMenu(index);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: selected
                  ? Border.all(
                color:
                champagneGold.withValues(
                  alpha: 0.25,
                ),
              )
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: selected
                        ? champagneGold
                        .withValues(alpha: 0.15)
                        : Colors.transparent,
                    borderRadius:
                    BorderRadius.circular(9),
                  ),
                  child: Icon(
                    _menuIcons[index],
                    size: 19,
                    color: selected
                        ? champagneGold
                        : lightGold.withValues(
                      alpha: 0.72,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    _menuItems[index],
                    style: TextStyle(
                      color: selected
                          ? Colors.white
                          : Colors.white.withValues(
                        alpha: 0.72,
                      ),
                      fontSize: 14,
                      fontWeight: selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
                if (index != 0)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 11,
                    color: selected
                        ? champagneGold
                        : Colors.white.withValues(alpha: 0.35),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // MOBILE DRAWER
  // =========================================================

  Widget _buildMobileDrawer() {
    return Drawer(
      width: 290,
      backgroundColor: darkBurgundy,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 22),

            Padding(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 22,
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color:
                      champagneGold.withValues(
                        alpha: 0.12,
                      ),
                      borderRadius:
                      BorderRadius.circular(14),
                      border: Border.all(
                        color:
                        champagneGold.withValues(
                          alpha: 0.35,
                        ),
                      ),
                    ),
                    child: const Icon(
                      Icons.diamond_rounded,
                      color: champagneGold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GUL JEWELS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'ADMIN PANEL',
                        style: TextStyle(
                          color: lightGold,
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Divider(
              color: Colors.white.withValues(
                alpha: 0.08,
              ),
            ),

            const SizedBox(height: 12),

            Padding(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 22,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'STORE MANAGEMENT',
                  style: TextStyle(
                    color: lightGold.withValues(
                      alpha: 0.85,
                    ),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.7,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: ListView.builder(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 10,
                ),
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  return _buildMenuItem(index);
                },
              ),
            ),

            _buildSidebarUser(),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // MAIN CONTENT
  // =========================================================

  Widget _buildMainContent(bool isDesktop) {
    return Container(
      color: ivory,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 34 : 18,
            vertical: isDesktop ? 28 : 20,
          ),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              if (isDesktop)
                _buildDesktopTopBar(),

              _buildWelcomeBanner(isDesktop),

              const SizedBox(height: 30),

              _buildSectionHeader(
                title: 'STORE OVERVIEW',
                subtitle:
                'A live overview of your GUL Jewels store',
                icon: Icons.analytics_rounded,
              ),

              const SizedBox(height: 16),

              _buildStatsGrid(isDesktop),

              const SizedBox(height: 32),

              _buildSectionHeader(
                title: 'QUICK MANAGEMENT',
                subtitle:
                'Manage the important areas of your jewellery store',
                icon: Icons.tune_rounded,
              ),

              const SizedBox(height: 16),

              _buildManagementGrid(isDesktop),

              const SizedBox(height: 32),

              _buildRecentProductsSection(isDesktop),

              const SizedBox(height: 32),

              _buildAdminInfo(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // DESKTOP TOP BAR
  // =========================================================

  Widget _buildDesktopTopBar() {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 24,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Admin Dashboard',
              style: TextStyle(
                color: textDark,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ),

          Container(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: cardWhite,
              borderRadius:
              BorderRadius.circular(30),
              border: Border.all(
                color: borderColor,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration:
                  const BoxDecoration(
                    color: Color(0xFF56A979),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'FIREBASE CONNECTED',
                  style: TextStyle(
                    color: textMedium,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          Container(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: darkBurgundy,
              borderRadius:
              BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_user_rounded,
                  color: champagneGold,
                  size: 15,
                ),
                const SizedBox(width: 7),
                Text(
                  widget.userName.isEmpty
                      ? 'ADMIN'
                      : widget.userName.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // WELCOME BANNER
  // =========================================================

  Widget _buildWelcomeBanner(
      bool isDesktop,
      ) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 190,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            darkBurgundy,
            burgundy,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius:
        BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(
              alpha: 0.20,
            ),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -55,
            top: -70,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                  champagneGold.withValues(
                    alpha: 0.10,
                  ),
                  width: 30,
                ),
              ),
            ),
          ),

          Positioned(
            right: 85,
            bottom: -75,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                  champagneGold.withValues(
                    alpha: 0.07,
                  ),
                  width: 22,
                ),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(
              isDesktop ? 28 : 22,
            ),
            child: Row(
              children: [
                Container(
                  width: isDesktop ? 74 : 62,
                  height: isDesktop ? 74 : 62,
                  decoration: BoxDecoration(
                    color:
                    champagneGold.withValues(
                      alpha: 0.12,
                    ),
                    borderRadius:
                    BorderRadius.circular(19),
                    border: Border.all(
                      color:
                      champagneGold.withValues(
                        alpha: 0.32,
                      ),
                    ),
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: champagneGold,
                    size: isDesktop ? 34 : 28,
                  ),
                ),

                const SizedBox(width: 20),

                Expanded(
                  child: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'WELCOME BACK',
                        style: TextStyle(
                          color: lightGold,
                          fontSize: 9,
                          fontWeight:
                          FontWeight.w800,
                          letterSpacing: 2.5,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        widget.userName.isEmpty
                            ? 'Administrator'
                            : widget.userName,
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize:
                          isDesktop ? 28 : 22,
                          fontWeight:
                          FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        'Manage your GUL Jewels store with elegance.',
                        style: TextStyle(
                          color:
                          Colors.white.withValues(
                            alpha: 0.72,
                          ),
                          fontSize:
                          isDesktop ? 12 : 11,
                          fontWeight:
                          FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                if (isDesktop)
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color:
                      Colors.white.withValues(
                        alpha: 0.07,
                      ),
                      borderRadius:
                      BorderRadius.circular(18),
                      border: Border.all(
                        color:
                        champagneGold.withValues(
                          alpha: 0.18,
                        ),
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.admin_panel_settings_rounded,
                          color: champagneGold,
                          size: 26,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'ADMIN',
                          style: TextStyle(
                            color: lightGold,
                            fontSize: 7,
                            fontWeight:
                            FontWeight.w800,
                            letterSpacing: 1.4,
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

  // =========================================================
  // SECTION HEADER
  // =========================================================

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: champagneGold.withValues(
              alpha: 0.12,
            ),
            borderRadius:
            BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: burgundy,
            size: 30,
          ),
        ),

        const SizedBox(width: 13),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================
  // STATS GRID
  // =========================================================

  Widget _buildStatsGrid(bool isDesktop) {
    return Padding(
      padding: const EdgeInsets.only(
        right: 20,
      ),
      child: GridView.count(
        crossAxisCount: isDesktop ? 3 : 1,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: isDesktop ? 4.15 : 4.8,
        children: [
          _buildProductStatCard(),

          _buildLiveStatCard(
            icon: Icons.shopping_bag_outlined,
            title: 'ORDERS',
            subtitle: 'Customer orders',
            stream: _collectionCount('orders'),
            iconBackground: const Color(0xFFF1E7DD),
          ),

          _buildLiveStatCard(
            icon: Icons.people_outline_rounded,
            title: 'CUSTOMERS',
            subtitle: 'Registered customers',
            stream: _collectionCount('users'),
            iconBackground: const Color(0xFFECE6DE),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // PRODUCT STAT
  // =========================================================

  Widget _buildProductStatCard() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE9DED0),
        ),
      ),
      child: StreamBuilder<int>(
        stream: _collectionCount('products'),
        builder: (context, snapshot) {
          final count = snapshot.data ?? 0;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ========================================================
              // PRODUCT ICON
              // ========================================================

              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1E7DD),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: Color(0xFF5A1725),
                  size: 30,
                ),
              ),

              const SizedBox(width: 15),

              // ========================================================
              // NUMBER + TITLE + SUBTITLE
              // ========================================================

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$count',
                          style: const TextStyle(
                            color: Color(0xFF5A1725),
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(width: 8),

                        const Text(
                          'PRODUCTS',
                          style: TextStyle(
                            color: Color(0xFF30262A),
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    const Text(
                      'Live jewellery products',
                      style: TextStyle(
                        color: Color(0xFF80766D),
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),

              // ========================================================
              // LIVE BADGE
              // ========================================================

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF6EE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      color: Color(0xFF4BA86A),
                      size: 8,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: Color(0xFF4BA86A),
                        fontSize: 7.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // =========================================================
  // LIVE STAT
  // =========================================================
  Widget _buildLiveStatCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Stream<int> stream,
    required Color iconBackground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE9DED0),
        ),
      ),
      child: StreamBuilder<int>(
        stream: stream,
        builder: (context, snapshot) {
          final count = snapshot.data ?? 0;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ICON
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF5A1725),
                  size: 30,
                ),
              ),

              const SizedBox(width: 13),

              // NUMBER + TITLE + SUBTITLE
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$count',
                          style: const TextStyle(
                            color: Color(0xFF5A1725),
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFF30262A),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF80766D),
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // =========================================================
  // STAT CARD
  // =========================================================

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color iconBackground,
    bool live = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardWhite,
        borderRadius:
        BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(
              alpha: 0.045,
            ),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: burgundy,
                  size: 21,
                ),
              ),

              const Spacer(),

              if (live)
                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color:
                    const Color(0xFFEAF5EE),
                    borderRadius:
                    BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 6,
                        color:
                        Color(0xFF54A878),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'LIVE',
                        style: TextStyle(
                          color:
                          Color(0xFF43875F),
                          fontSize: 7,
                          fontWeight:
                          FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const Spacer(),

          Row(
            crossAxisAlignment:
            CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: burgundy,
                  fontSize: 31,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding:
                const EdgeInsets.only(
                  bottom: 1,
                ),
                child: Text(
                  title,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 12,
                    fontWeight:
                    FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            subtitle,
            style: const TextStyle(
              color: mutedText,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MANAGEMENT GRID
  // =========================================================

  Widget _buildManagementGrid(bool isDesktop) {
    return GridView.count(
      crossAxisCount: isDesktop ? 3 : 1,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: isDesktop ? 2.25 : 2.9,
      children: [
        _buildManagementCard(
          icon: Icons.inventory_2_outlined,
          title: 'Products',
          subtitle: 'Add and manage jewellery products',
          active: true,
          onTap: _openProducts,
        ),
        _buildManagementCard(
          icon: Icons.shopping_bag_outlined,
          title: 'Orders',
          subtitle: 'View and manage customer orders',
          active: true,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminOrdersScreen(),
            ),
          ),
        ),
        _buildManagementCard(
          icon: Icons.people_outline_rounded,
          title: 'Customers',
          subtitle: 'View registered customers',
          active: true,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminCustomersScreen(),
            ),
          ),
        ),
        _buildManagementCard(
          icon: Icons.local_offer_outlined,
          title: 'Offers',
          subtitle: 'Create and manage special offers',
          active: true,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminOffersScreen(),
            ),
          ),
        ),
        _buildManagementCard(
          icon: Icons.image_outlined,
          title: 'Banners',
          subtitle: 'Manage homepage promotional banners',
          active: true,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminBannersScreen(),
            ),
          ),
        ),
        _buildManagementCard(
          icon: Icons.settings_outlined,
          title: 'Settings',
          subtitle: 'Manage store configuration',
          active: true,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminSettingsScreen(),
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // MANAGEMENT CARD
  // =========================================================

  Widget _buildManagementCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius:
        BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFFFFFAF3)
                : cardWhite,
            borderRadius:
            BorderRadius.circular(18),
            border: Border.all(
              color: active
                  ? champagneGold.withValues(
                alpha: 0.48,
              )
                  : borderColor,
            ),
            boxShadow: [
              BoxShadow(
                color: darkBurgundy.withValues(
                  alpha: 0.035,
                ),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: active
                      ? champagneGold.withValues(
                    alpha: 0.13,
                  )
                      : softIvory,
                  borderRadius:
                  BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: active
                      ? burgundy
                      : mutedText,
                  size: 24,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,
                            style: TextStyle(
                              color: active
                                  ? burgundy
                                  : textDark,
                              fontSize: 15,
                              fontWeight:
                              FontWeight.w800,
                            ),
                          ),
                        ),

                        if (active) ...[
                          const SizedBox(width: 7),
                          Container(
                            padding:
                            const EdgeInsets
                                .symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: champagneGold
                                  .withValues(
                                alpha: 0.14,
                              ),
                              borderRadius:
                              BorderRadius
                                  .circular(6),
                            ),
                            child: const Text(
                              'ACTIVE',
                              style: TextStyle(
                                color: burgundy,
                                fontSize: 6,
                                fontWeight:
                                FontWeight.w900,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 5),

                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow:
                      TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: mutedText,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: active
                      ? burgundy
                      : softIvory,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  active
                      ? Icons.arrow_forward_rounded
                      : Icons.lock_outline_rounded,
                  color: active
                      ? champagneGold
                      : mutedText,
                  size: active ? 18 : 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // RECENT PRODUCTS
  // =========================================================

  Widget _buildRecentProductsSection(
      bool isDesktop,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSectionHeader(
                title: 'RECENT PRODUCTS',
                subtitle:
                'Latest jewellery added to your store',
                icon:
                Icons.auto_awesome_mosaic_rounded,
              ),
            ),

            TextButton.icon(
              onPressed: _openProducts,
              icon: const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
              ),
              label: const Text(
                'View All',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: TextButton.styleFrom(
                foregroundColor: burgundy,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        StreamBuilder<
            QuerySnapshot<
                Map<String, dynamic>>>(
          stream: _productsStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting &&
                !snapshot.hasData) {
              return _buildProductsLoading();
            }

            if (snapshot.hasError) {
              return _buildProductsError();
            }

            final docs =
            [...(snapshot.data?.docs ?? [])];

            docs.sort((a, b) {
              final dynamic aTime =
              a.data()['createdAt'];
              final dynamic bTime =
              b.data()['createdAt'];

              if (aTime is Timestamp &&
                  bTime is Timestamp) {
                return bTime.compareTo(aTime);
              }

              return 0;
            });

            final recentDocs =
            docs.take(6).toList();

            if (recentDocs.isEmpty) {
              return _buildEmptyProducts();
            }

            return GridView.builder(
              shrinkWrap: true,
              physics:
              const NeverScrollableScrollPhysics(),
              itemCount: recentDocs.length,
              gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount:
                isDesktop ? 3 : 1,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio:
                isDesktop ? 2.55 : 2.5,
              ),
              itemBuilder: (context, index) {
                return _buildRecentProductCard(
                  recentDocs[index],
                );
              },
            );
          },
        ),
      ],
    );
  }

  // =========================================================
  // RECENT PRODUCT CARD
  // =========================================================

  Widget _buildRecentProductCard(
      QueryDocumentSnapshot<
          Map<String, dynamic>> document,
      ) {
    final data = document.data();

    final String name =
        data['name']?.toString() ??
            'Unnamed Product';

    final String category =
        data['category']?.toString() ??
            'Jewellery';

    final String metal =
        data['metal']?.toString() ??
            'Gold';

    final String image =
        data['image']?.toString() ?? '';

    final double offer =
    _toDouble(data['offerPrice']);

    final double original =
    _toDouble(data['originalPrice']);

    final bool featured =
        data['featured'] == true;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openProducts,
        borderRadius:
        BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: cardWhite,
            borderRadius:
            BorderRadius.circular(18),
            border: Border.all(
              color: borderColor,
            ),
          ),
          child: Row(
            children: [
              _buildProductImage(
                image,
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow:
                      TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Row(
                      children: [
                        _buildTag(category),
                        const SizedBox(width: 5),
                        _buildTag(metal),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Text(
                          '₹${_formatPrice(offer)}',
                          style: const TextStyle(
                            color: burgundy,
                            fontSize: 14,
                            fontWeight:
                            FontWeight.w800,
                          ),
                        ),

                        if (original > offer) ...[
                          const SizedBox(width: 7),
                          Text(
                            '₹${_formatPrice(original)}',
                            style: const TextStyle(
                              color: mutedText,
                              fontSize: 10,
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

              if (featured)
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color:
                    champagneGold.withValues(
                      alpha: 0.12,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.star_rounded,
                    color: champagneGold,
                    size: 16,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // PRODUCT IMAGE
  // =========================================================

  Widget _buildProductImage(
      String image,
      ) {
    if (image.isEmpty) {
      return _imagePlaceholder();
    }

    return ClipRRect(
      borderRadius:
      BorderRadius.circular(14),
      child: Image.asset(
        image,
        width: 70,
        height: 70,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) {
          return _imagePlaceholder();
        },
      ),
    );
  }

  // =========================================================
  // IMAGE PLACEHOLDER
  // =========================================================

  Widget _imagePlaceholder() {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: softIvory,
        borderRadius:
        BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.diamond_outlined,
        color: champagneGold,
        size: 27,
      ),
    );
  }

  // =========================================================
  // TAG
  // =========================================================

  Widget _buildTag(String text) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: softIvory,
        borderRadius:
        BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: textMedium,
          fontSize: 8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // =========================================================
  // LOADING PRODUCTS
  // =========================================================

  Widget _buildProductsLoading() {
    return Container(
      width: double.infinity,
      height: 160,
      decoration: BoxDecoration(
        color: cardWhite,
        borderRadius:
        BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          color: burgundy,
          strokeWidth: 2.5,
        ),
      ),
    );
  }

  // =========================================================
  // EMPTY PRODUCTS
  // =========================================================

  Widget _buildEmptyProducts() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        color: cardWhite,
        borderRadius:
        BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: softIvory,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: champagneGold,
              size: 27,
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'No Products Yet',
            style: TextStyle(
              color: textDark,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Add your first jewellery product from the Products section.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mutedText,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 15),

          ElevatedButton.icon(
            onPressed: _openProducts,
            icon: const Icon(
              Icons.add_rounded,
              size: 17,
            ),
            label: const Text(
              'ADD PRODUCT',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: burgundy,
              foregroundColor: Colors.white,
              elevation: 0,
              padding:
              const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ERROR PRODUCTS
  // =========================================================

  Widget _buildProductsError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F6),
        borderRadius:
        BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE8C8C5),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: burgundy,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Unable to load products from Firebase.',
              style: TextStyle(
                color: textDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ADMIN INFO
  // =========================================================

  Widget _buildAdminInfo() {
    final User? user =
        FirebaseAuth.instance.currentUser;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            darkBurgundy,
            burgundy.withValues(
              alpha: 0.96,
            ),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius:
        BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(
              alpha: 0.15,
            ),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: champagneGold.withValues(
                alpha: 0.13,
              ),
              borderRadius:
              BorderRadius.circular(15),
              border: Border.all(
                color: champagneGold.withValues(
                  alpha: 0.25,
                ),
              ),
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: champagneGold,
              size: 27,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Text(
                  'ADMIN ACCOUNT',
                  style: TextStyle(
                    color: lightGold,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.7,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  widget.userName.isEmpty
                      ? 'Administrator'
                      : widget.userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  user?.email ??
                      'Firebase authenticated account',
                  maxLines: 1,
                  overflow:
                  TextOverflow.ellipsis,
                  style: TextStyle(
                    color:
                    Colors.white.withValues(
                      alpha: 0.65,
                    ),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          if (user != null)
            Container(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: const Color(
                  0xFF4FA477,
                ).withValues(
                  alpha: 0.14,
                ),
                borderRadius:
                BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.verified_rounded,
                    color: Color(
                      0xFF78C89A,
                    ),
                    size: 14,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'VERIFIED',
                    style: TextStyle(
                      color: Color(
                        0xFF8ED1A8,
                      ),
                      fontSize: 8,
                      fontWeight:
                      FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // =========================================================
  // DOUBLE CONVERTER
  // =========================================================

  double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value?.toString() ?? '',
    ) ??
        0;
  }

  // =========================================================
  // PRICE FORMATTER
  // =========================================================

  String _formatPrice(double value) {
    if (value == value.roundToDouble()) {
      return value
          .toInt()
          .toString()
          .replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
            (match) => ',',
      );
    }

    return value.toStringAsFixed(0);
  }
}
// =============================================================
// ADMIN OFFERS SCREEN
// =============================================================

class AdminOffersScreen extends StatefulWidget {
  const AdminOffersScreen({super.key});

  @override
  State<AdminOffersScreen> createState() => _AdminOffersScreenState();
}

class _AdminOffersScreenState extends State<AdminOffersScreen> {
  static const Color ivory = Color(0xFFF8F4EE);
  static const Color cardWhite = Color(0xFFFFFCF8);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  Future<void> _addOffer() async {
    final title = _titleController.text.trim();
    final discount = double.tryParse(_discountController.text.trim());
    if (title.isEmpty || discount == null || discount <= 0 || discount > 100) {
      _message('Enter a valid offer name and discount between 1% and 100%.');
      return;
    }

    await FirebaseFirestore.instance.collection('offers').add({
      'title': title,
      'discount': discount,
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });

    _titleController.clear();
    _discountController.clear();
    if (mounted) _message('Offer created successfully.');
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: darkBurgundy),
    );
  }

  Future<void> _toggle(String id, bool value) async {
    await FirebaseFirestore.instance.collection('offers').doc(id).update({'active': value});
  }

  Future<void> _delete(String id) async {
    await FirebaseFirestore.instance.collection('offers').doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: darkBurgundy,
        elevation: 0,
        iconTheme: const IconThemeData(color: champagneGold),
        title: const Text('OFFERS', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('offers').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Unable to load offers.\n${snapshot.error}'));
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _formCard(),
              const SizedBox(height: 20),
              const Text('CURRENT OFFERS', style: TextStyle(color: burgundy, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1)),
              const SizedBox(height: 12),
              if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData)
                const Center(child: CircularProgressIndicator(color: champagneGold))
              else if ((snapshot.data?.docs ?? []).isEmpty)
                _empty('No offers created yet.')
              else
                ...snapshot.data!.docs.map((doc) {
                  final data = doc.data();
                  final active = data['active'] == true;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: cardWhite, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)),
                    child: Row(children: [
                      Container(width: 44, height: 44, decoration: BoxDecoration(color: champagneGold.withValues(alpha: .14), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.local_offer_outlined, color: burgundy)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(data['title']?.toString() ?? 'Offer', style: const TextStyle(color: burgundy, fontSize: 15, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text('${data['discount'] ?? 0}% discount', style: const TextStyle(color: mutedText, fontSize: 12, fontWeight: FontWeight.w500)),
                      ])),
                      Switch(value: active, activeColor: champagneGold, onChanged: (v) => _toggle(doc.id, v)),
                      IconButton(onPressed: () => _delete(doc.id), icon: const Icon(Icons.delete_outline_rounded, color: burgundy)),
                    ]),
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  Widget _formCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: cardWhite, borderRadius: BorderRadius.circular(20), border: Border.all(color: borderColor)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('CREATE NEW OFFER', style: TextStyle(color: burgundy, fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        TextField(controller: _titleController, decoration: _decoration('Offer name', Icons.local_offer_outlined)),
        const SizedBox(height: 10),
        TextField(controller: _discountController, keyboardType: TextInputType.number, decoration: _decoration('Discount percentage', Icons.percent_rounded)),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _addOffer, icon: const Icon(Icons.add_rounded), label: const Text('CREATE OFFER'), style: ElevatedButton.styleFrom(backgroundColor: burgundy, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))),
      ]),
    );
  }

  InputDecoration _decoration(String hint, IconData icon) => InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: champagneGold), filled: true, fillColor: ivory, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: borderColor)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: borderColor)));

  Widget _empty(String text) => Container(padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: cardWhite, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)), child: Text(text, style: const TextStyle(color: mutedText, fontSize: 12)));
}

// =============================================================
// ADMIN BANNERS SCREEN
// =============================================================

class AdminBannersScreen extends StatefulWidget {
  const AdminBannersScreen({super.key});

  @override
  State<AdminBannersScreen> createState() => _AdminBannersScreenState();
}

class _AdminBannersScreenState extends State<AdminBannersScreen> {
  static const Color ivory = Color(0xFFF8F4EE);
  static const Color cardWhite = Color(0xFFFFFCF8);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _addBanner() async {
    final title = _titleController.text.trim();
    final image = _imageController.text.trim();
    if (title.isEmpty || image.isEmpty) {
      _message('Enter both banner title and image asset path.');
      return;
    }
    await FirebaseFirestore.instance.collection('banners').add({
      'title': title,
      'image': image,
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
    _titleController.clear();
    _imageController.clear();
    if (mounted) _message('Banner added successfully.');
  }

  void _message(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text), backgroundColor: darkBurgundy));

  Future<void> _toggle(String id, bool value) => FirebaseFirestore.instance.collection('banners').doc(id).update({'active': value});
  Future<void> _delete(String id) => FirebaseFirestore.instance.collection('banners').doc(id).delete();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(backgroundColor: darkBurgundy, elevation: 0, iconTheme: const IconThemeData(color: champagneGold), title: const Text('BANNERS', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 1.2))),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('banners').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Unable to load banners.\n${snapshot.error}'));
          final docs = snapshot.data?.docs ?? [];
          return ListView(padding: const EdgeInsets.all(20), children: [
            _formCard(),
            const SizedBox(height: 20),
            const Text('PROMOTIONAL BANNERS', style: TextStyle(color: burgundy, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1)),
            const SizedBox(height: 12),
            if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData)
              const Center(child: CircularProgressIndicator(color: champagneGold))
            else if (docs.isEmpty)
              _empty('No banners created yet.')
            else
              ...docs.map((doc) {
                final data = doc.data();
                final active = data['active'] == true;
                return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: cardWhite, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)), child: Row(children: [
                  Container(width: 72, height: 52, decoration: BoxDecoration(color: ivory, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.image_outlined, color: champagneGold, size: 26)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(data['title']?.toString() ?? 'Banner', style: const TextStyle(color: burgundy, fontSize: 14, fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(data['image']?.toString() ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: mutedText, fontSize: 11))])),
                  Switch(value: active, activeColor: champagneGold, onChanged: (v) => _toggle(doc.id, v)),
                  IconButton(onPressed: () => _delete(doc.id), icon: const Icon(Icons.delete_outline_rounded, color: burgundy)),
                ]));
              }),
          ]);
        },
      ),
    );
  }

  Widget _formCard() => Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: cardWhite, borderRadius: BorderRadius.circular(20), border: Border.all(color: borderColor)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('ADD HOMEPAGE BANNER', style: TextStyle(color: burgundy, fontSize: 15, fontWeight: FontWeight.w800)),
    const SizedBox(height: 12),
    TextField(controller: _titleController, decoration: _decoration('Banner title', Icons.title_rounded)),
    const SizedBox(height: 10),
    TextField(controller: _imageController, decoration: _decoration('Image asset path, e.g. assets/offer_banner_1.png', Icons.image_outlined)),
    const SizedBox(height: 14),
    SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _addBanner, icon: const Icon(Icons.add_photo_alternate_outlined), label: const Text('ADD BANNER'), style: ElevatedButton.styleFrom(backgroundColor: burgundy, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))),
  ]));

  InputDecoration _decoration(String hint, IconData icon) => InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: champagneGold), filled: true, fillColor: ivory, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: borderColor)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: borderColor)));
  Widget _empty(String text) => Container(padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: cardWhite, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderColor)), child: Text(text, style: const TextStyle(color: mutedText, fontSize: 12)));
}

// =============================================================
// ADMIN SETTINGS SCREEN
// =============================================================

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  static const Color ivory = Color(0xFFF8F4EE);
  static const Color cardWhite = Color(0xFFFFFCF8);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);

  final _storeName = TextEditingController(text: 'GUL JEWELS');
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _delivery = TextEditingController(text: '0');
  bool _maintenance = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _storeName.dispose();
    _phone.dispose();
    _email.dispose();
    _delivery.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final snap = await FirebaseFirestore.instance.collection('settings').doc('store').get();
      if (snap.exists) {
        final d = snap.data()!;
        _storeName.text = (d['storeName'] ?? 'GUL JEWELS').toString();
        _phone.text = (d['phone'] ?? '').toString();
        _email.text = (d['email'] ?? '').toString();
        _delivery.text = (d['deliveryCharge'] ?? 0).toString();
        _maintenance = d['maintenanceMode'] == true;
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    await FirebaseFirestore.instance.collection('settings').doc('store').set({
      'storeName': _storeName.text.trim(),
      'phone': _phone.text.trim(),
      'email': _email.text.trim(),
      'deliveryCharge': double.tryParse(_delivery.text.trim()) ?? 0,
      'maintenanceMode': _maintenance,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved successfully.'), backgroundColor: darkBurgundy));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(backgroundColor: darkBurgundy, elevation: 0, iconTheme: const IconThemeData(color: champagneGold), title: const Text('SETTINGS', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 1.2))),
      body: _loading ? const Center(child: CircularProgressIndicator(color: champagneGold)) : ListView(padding: const EdgeInsets.all(20), children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: cardWhite, borderRadius: BorderRadius.circular(20), border: Border.all(color: borderColor)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('STORE CONFIGURATION', style: TextStyle(color: burgundy, fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          _field(_storeName, 'Store name', Icons.storefront_outlined),
          const SizedBox(height: 10),
          _field(_phone, 'Contact phone', Icons.phone_outlined),
          const SizedBox(height: 10),
          _field(_email, 'Contact email', Icons.email_outlined),
          const SizedBox(height: 10),
          _field(_delivery, 'Delivery charge', Icons.local_shipping_outlined, number: true),
          const SizedBox(height: 8),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Maintenance mode', style: TextStyle(color: burgundy, fontSize: 14, fontWeight: FontWeight.w700)), subtitle: const Text('Keep this setting available for future storefront controls.', style: TextStyle(color: mutedText, fontSize: 11)), value: _maintenance, activeColor: champagneGold, onChanged: (v) => setState(() => _maintenance = v)),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined), label: const Text('SAVE SETTINGS'), style: ElevatedButton.styleFrom(backgroundColor: burgundy, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))),
        ])),
      ]),
    );
  }

  Widget _field(TextEditingController c, String hint, IconData icon, {bool number = false}) => TextField(controller: c, keyboardType: number ? TextInputType.number : TextInputType.text, decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: champagneGold), filled: true, fillColor: ivory, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: borderColor)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: borderColor))));
}
