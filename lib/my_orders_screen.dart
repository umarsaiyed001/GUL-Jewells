import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'order_details_screen.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  // ============================================================
  // PREMIUM GUL JEWELS COLORS
  // ============================================================

  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);

  // ============================================================
  // CONTROLLERS / STATE
  // ============================================================

  final TextEditingController _searchController =
  TextEditingController();

  String _searchText = '';
  String _selectedStatus = 'All';

  final List<String> _statuses = const [
    'All',
    'Pending',
    'Confirmed',
    'Processing',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      if (!mounted) return;

      setState(() {
        _searchText = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // HELPERS
  // ============================================================

  double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value?.toString() ?? '',
    ) ??
        0;
  }

  int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value?.toString() ?? '',
    ) ??
        0;
  }

  String _formatIndianNumber(num number) {
    final value = number.round().toString();

    if (value.length <= 3) {
      return value;
    }

    final lastThree = value.substring(value.length - 3);

    var rest = value.substring(
      0,
      value.length - 3,
    );

    final parts = <String>[];

    while (rest.length > 2) {
      parts.insert(
        0,
        rest.substring(
          rest.length - 2,
        ),
      );

      rest = rest.substring(
        0,
        rest.length - 2,
      );
    }

    if (rest.isNotEmpty) {
      parts.insert(0, rest);
    }

    return '${parts.join(',')},$lastThree';
  }

  String _price(dynamic value) {
    return '₹${_formatIndianNumber(_toDouble(value))}';
  }

  String _safeString(dynamic value) {
    return value?.toString().trim() ?? '';
  }

  String _status(dynamic value) {
    final raw = _safeString(value);

    if (raw.isEmpty) {
      return 'Pending';
    }

    switch (raw.toLowerCase()) {
      case 'pending':
        return 'Pending';

      case 'confirmed':
        return 'Confirmed';

      case 'processing':
        return 'Processing';

      case 'shipped':
        return 'Shipped';

      case 'delivered':
        return 'Delivered';

      case 'cancelled':
      case 'canceled':
        return 'Cancelled';

      default:
        return raw[0].toUpperCase() +
            raw.substring(1);
    }
  }

  // ============================================================
  // DATE FORMAT
  // ============================================================

  String _formatDate(dynamic value) {
    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    }

    if (date == null) {
      return 'Date unavailable';
    }

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    final hour = date.hour % 12 == 0
        ? 12
        : date.hour % 12;

    final minute = date.minute
        .toString()
        .padLeft(2, '0');

    final period = date.hour >= 12
        ? 'PM'
        : 'AM';

    return '$day/$month/$year • '
        '$hour:$minute $period';
  }

  // ============================================================
  // ORDER ITEM COUNT
  // ============================================================

  int _itemCount(dynamic items) {
    if (items is! List) {
      return 0;
    }

    int total = 0;

    for (final item in items) {
      if (item is Map) {
        total += _toInt(item['quantity']);
      }
    }

    return total;
  }

  // ============================================================
  // SEARCH / FILTER
  // ============================================================

  bool _matchesSearch(
      QueryDocumentSnapshot<Map<String, dynamic>> document,
      ) {
    if (_searchText.isEmpty) {
      return true;
    }

    final data = document.data();

    final orderId = document.id.toLowerCase();

    final customerName =
    _safeString(data['customerName']).toLowerCase();

    final email =
    _safeString(data['email']).toLowerCase();

    final city =
    _safeString(data['city']).toLowerCase();

    final status =
    _status(data['status']).toLowerCase();

    return orderId.contains(_searchText) ||
        customerName.contains(_searchText) ||
        email.contains(_searchText) ||
        city.contains(_searchText) ||
        status.contains(_searchText);
  }

  bool _matchesStatus(
      QueryDocumentSnapshot<Map<String, dynamic>> document,
      ) {
    if (_selectedStatus == 'All') {
      return true;
    }

    final status =
    _status(document.data()['status']);

    return status == _selectedStatus;
  }

  // ============================================================
  // STATUS COLORS / ICONS
  // ============================================================

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending':
        return champagneGold;

      case 'Confirmed':
        return const Color(0xFFB48A3A);

      case 'Processing':
        return const Color(0xFF8D6E63);

      case 'Shipped':
        return const Color(0xFF6B7A8F);

      case 'Delivered':
        return const Color(0xFF66896A);

      case 'Cancelled':
        return const Color(0xFFB64D4D);

      default:
        return mutedText;
    }
  }

  Color _statusBackground(String status) {
    switch (status) {
      case 'Pending':
        return const Color(0xFFFFF4D9);

      case 'Confirmed':
        return const Color(0xFFF7EACB);

      case 'Processing':
        return const Color(0xFFF0E6E1);

      case 'Shipped':
        return const Color(0xFFE7ECF2);

      case 'Delivered':
        return const Color(0xFFE4F0E5);

      case 'Cancelled':
        return const Color(0xFFF8E2E2);

      default:
        return softIvory;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Pending':
        return Icons.schedule_rounded;

      case 'Confirmed':
        return Icons.verified_rounded;

      case 'Processing':
        return Icons.settings_rounded;

      case 'Shipped':
        return Icons.local_shipping_outlined;

      case 'Delivered':
        return Icons.check_circle_rounded;

      case 'Cancelled':
        return Icons.cancel_outlined;

      default:
        return Icons.info_outline_rounded;
    }
  }

  // ============================================================
  // OPEN ORDER DETAILS
  // ============================================================

  void _openOrderDetails(
      QueryDocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderDetailsScreen(
          orderId: document.id,
          orderData: data,
        ),
      ),
    );
  }

  // ============================================================
  // MAIN BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return _buildNotLoggedIn();
    }

    return Scaffold(
      backgroundColor: ivory,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: StreamBuilder<
            QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('orders')
              .where(
            'userId',
            isEqualTo: user.uid,
          )
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return _buildLoading();
            }

            if (snapshot.hasError) {
              return _buildError(
                snapshot.error.toString(),
              );
            }

            if (!snapshot.hasData) {
              return _buildEmpty();
            }

            final documents =
            snapshot.data!.docs.toList();

            // Firestore ordering is intentionally done
            // locally so this screen does not require
            // a composite Firestore index.
            documents.sort(
                  (a, b) {
                final aTime =
                _timestampValue(
                  a.data()['createdAt'],
                );

                final bTime =
                _timestampValue(
                  b.data()['createdAt'],
                );

                return bTime.compareTo(aTime);
              },
            );

            final filtered = documents.where(
                  (document) {
                return _matchesSearch(document) &&
                    _matchesStatus(document);
              },
            ).toList();

            return RefreshIndicator(
              color: champagneGold,
              backgroundColor: darkBurgundy,
              onRefresh: () async {
                // Firestore StreamBuilder already gives
                // real-time updates. This short delay gives
                // RefreshIndicator a smooth refresh action.
                await Future.delayed(
                  const Duration(
                    milliseconds: 450,
                  ),
                );
              },
              child: LayoutBuilder(
                builder: (
                    context,
                    constraints,
                    ) {
                  final desktop =
                      constraints.maxWidth >= 900;

                  return SingleChildScrollView(
                    physics:
                    const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: desktop ? 34 : 16,
                      vertical: 20,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints:
                        const BoxConstraints(
                          maxWidth: 1180,
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            _buildHeader(
                              documents.length,
                            ),
                            const SizedBox(height: 18),
                            _buildSearchBar(),
                            const SizedBox(height: 14),
                            _buildStatusFilters(),
                            const SizedBox(height: 22),
                            if (filtered.isEmpty)
                              _buildNoResults()
                            else
                              _buildOrders(
                                filtered,
                                desktop,
                              ),
                            const SizedBox(height: 30),
                            _buildFooter(),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  // ============================================================
  // APP BAR
  // ============================================================

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: darkBurgundy,
      elevation: 0,
      iconTheme: const IconThemeData(
        color: champagneGold,
      ),
      titleSpacing: 18,
      title: Row(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: champagneGold,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.diamond_outlined,
              color: darkBurgundy,
              size: 21,
            ),
          ),
          const SizedBox(width: 11),
          const Text(
            'MY ORDERS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(int orderCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: darkBurgundy,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(
              alpha: 0.14,
            ),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: champagneGold,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: darkBurgundy,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Orders',
                  style: TextStyle(
                    color: lightGold,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  orderCount == 0
                      ? 'Your jewellery orders will appear here.'
                      : '$orderCount order${orderCount == 1 ? '' : 's'} placed with GUL JEWELS',
                  style: TextStyle(
                    color: Colors.white.withValues(
                      alpha: 0.68,
                    ),
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SEARCH
  // ============================================================

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: borderColor,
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
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText:
          'Search order ID, status, city...',
          hintStyle: const TextStyle(
            color: mutedText,
            fontSize: 12,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: champagneGold,
          ),
          suffixIcon:
          _searchText.isEmpty
              ? null
              : IconButton(
            onPressed: () {
              _searchController.clear();
            },
            icon: const Icon(
              Icons.close_rounded,
              color: mutedText,
              size: 19,
            ),
          ),
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 15,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // STATUS FILTERS
  // ============================================================

  Widget _buildStatusFilters() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _statuses.length,
        separatorBuilder: (_, __) =>
        const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = _statuses[index];
          final selected =
              _selectedStatus == status;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedStatus = status;
              });
            },
            child: AnimatedContainer(
              duration:
              const Duration(milliseconds: 180),
              padding:
              const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? burgundy
                    : Colors.white,
                borderRadius:
                BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? burgundy
                      : borderColor,
                ),
                boxShadow: selected
                    ? [
                  BoxShadow(
                    color:
                    burgundy.withValues(
                      alpha: 0.12,
                    ),
                    blurRadius: 10,
                    offset:
                    const Offset(0, 4),
                  ),
                ]
                    : null,
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : burgundy,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // ORDERS LIST
  // ============================================================

  Widget _buildOrders(
      List<QueryDocumentSnapshot<Map<String, dynamic>>>
      documents,
      bool desktop,
      ) {
    if (desktop) {
      return GridView.builder(
        shrinkWrap: true,
        physics:
        const NeverScrollableScrollPhysics(),
        itemCount: documents.length,
        gridDelegate:
        const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 560,
          mainAxisExtent: 260,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemBuilder: (context, index) {
          return _buildOrderCard(
            documents[index],
          );
        },
      );
    }

    return Column(
      children: documents.map(
            (document) {
          return Padding(
            padding:
            const EdgeInsets.only(bottom: 14),
            child: _buildOrderCard(document),
          );
        },
      ).toList(),
    );
  }

  // ============================================================
  // ORDER CARD
  // ============================================================

  Widget _buildOrderCard(
      QueryDocumentSnapshot<Map<String, dynamic>>
      document,
      ) {
    final data = document.data();

    final status = _status(
      data['status'],
    );

    final total = _toDouble(
      data['total'],
    );

    final items = data['items'];

    final itemCount = _itemCount(items);

    final date = _formatDate(
      data['createdAt'],
    );

    final customerName =
    _safeString(
      data['customerName'],
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _openOrderDetails(document);
        },
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: borderColor,
            ),
            boxShadow: [
              BoxShadow(
                color: darkBurgundy.withValues(
                  alpha: 0.045,
                ),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                // TOP ROW
                Row(
                  children: [
                    Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        color: softIvory,
                        borderRadius:
                        BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        color: champagneGold,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ORDER ID',
                            style: TextStyle(
                              color: mutedText,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            document.id,
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: burgundy,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _statusBadge(status),
                  ],
                ),

                const SizedBox(height: 15),

                Divider(
                  height: 1,
                  color: borderColor,
                ),

                const SizedBox(height: 14),

                // CUSTOMER / DATE
                Row(
                  children: [
                    Expanded(
                      child: _miniInfo(
                        icon:
                        Icons.person_outline_rounded,
                        title: 'CUSTOMER',
                        value: customerName.isEmpty
                            ? 'Customer'
                            : customerName,
                      ),
                    ),
                    Expanded(
                      child: _miniInfo(
                        icon:
                        Icons.calendar_today_outlined,
                        title: 'ORDER DATE',
                        value: date,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // ITEMS / TOTAL
                Row(
                  children: [
                    Expanded(
                      child: _miniInfo(
                        icon:
                        Icons.shopping_bag_outlined,
                        title: 'ITEMS',
                        value:
                        '$itemCount item${itemCount == 1 ? '' : 's'}',
                      ),
                    ),
                    Expanded(
                      child: _miniInfo(
                        icon:
                        Icons.currency_rupee_rounded,
                        title: 'TOTAL',
                        value: _price(total),
                        valueBold: true,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // VIEW DETAILS
                Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: softIvory,
                    borderRadius:
                    BorderRadius.circular(13),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'VIEW ORDER DETAILS',
                        style: TextStyle(
                          color: burgundy,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.7,
                        ),
                      ),
                      Spacer(),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: champagneGold,
                        size: 17,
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

  // ============================================================
  // STATUS BADGE
  // ============================================================

  Widget _statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: _statusBackground(status),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _statusIcon(status),
            color: _statusColor(status),
            size: 13,
          ),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              color: _statusColor(status),
              fontSize: 9,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MINI INFO
  // ============================================================

  Widget _miniInfo({
    required IconData icon,
    required String title,
    required String value,
    bool valueBold = false,
  }) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: champagneGold,
          size: 17,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 7.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: burgundy,
                  fontSize: 10.5,
                  fontWeight: valueBold
                      ? FontWeight.w900
                      : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // NO SEARCH RESULTS
  // ============================================================

  Widget _buildNoResults() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 55,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 70,
            width: 70,
            decoration: BoxDecoration(
              color: softIvory,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: champagneGold,
              size: 32,
            ),
          ),
          const SizedBox(height: 17),
          const Text(
            'No Orders Found',
            style: TextStyle(
              color: burgundy,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Try changing your search or status filter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mutedText,
              fontSize: 11,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () {
              setState(() {
                _selectedStatus = 'All';
                _searchController.clear();
              });
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: burgundy,
              side: const BorderSide(
                color: champagneGold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: const Text(
              'CLEAR FILTERS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY ORDERS
  // ============================================================

  Widget _buildEmpty() {
    return SingleChildScrollView(
      physics:
      const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(22),
      child: Center(
        child: ConstrainedBox(
          constraints:
          const BoxConstraints(maxWidth: 520),
          child: Container(
            margin:
            const EdgeInsets.only(top: 80),
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(27),
              border: Border.all(
                color: borderColor,
              ),
              boxShadow: [
                BoxShadow(
                  color: darkBurgundy.withValues(
                    alpha: 0.05,
                  ),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  height: 92,
                  width: 92,
                  decoration: BoxDecoration(
                    color: softIvory,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: champagneGold,
                    size: 43,
                  ),
                ),
                const SizedBox(height: 21),
                const Text(
                  'NO ORDERS YET',
                  style: TextStyle(
                    color: burgundy,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Your GUL JEWELS orders will appear here after you place your first order.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 11.5,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // LOADING
  // ============================================================

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: darkBurgundy,
              borderRadius:
              BorderRadius.circular(19),
            ),
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: champagneGold,
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Loading your orders...',
            style: TextStyle(
              color: burgundy,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR
  // ============================================================

  Widget _buildError(String error) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints:
          const BoxConstraints(maxWidth: 520),
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: borderColor,
            ),
          ),
          child: Column(
            children: [
              Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8E2E2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_off_rounded,
                  color: Color(0xFFB64D4D),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Could Not Load Orders',
                style: TextStyle(
                  color: burgundy,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please check your internet connection and try again.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 11,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 17),
              ElevatedButton(
                onPressed: () {
                  setState(() {});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: burgundy,
                  foregroundColor: Colors.white,
                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(13),
                  ),
                ),
                child: const Text(
                  'TRY AGAIN',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // NOT LOGGED IN
  // ============================================================

  Widget _buildNotLoggedIn() {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: darkBurgundy,
        iconTheme: const IconThemeData(
          color: champagneGold,
        ),
        title: const Text(
          'MY ORDERS',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.3,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints:
            const BoxConstraints(maxWidth: 480),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: borderColor,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 76,
                  width: 76,
                  decoration: BoxDecoration(
                    color: softIvory,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    color: champagneGold,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'LOGIN REQUIRED',
                  style: TextStyle(
                    color: burgundy,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please login to view your orders.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // FOOTER
  // ============================================================

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: darkBurgundy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: champagneGold,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.diamond_outlined,
              color: darkBurgundy,
              size: 19,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Text(
                  'GUL JEWELS',
                  style: TextStyle(
                    color: lightGold,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Crafted with elegance • Made to last',
                  style: TextStyle(
                    color: Colors.white.withValues(
                      alpha: 0.55,
                    ),
                    fontSize: 8.5,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.verified_outlined,
            color: champagneGold,
            size: 20,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TIMESTAMP HELPER
  // ============================================================

  DateTime _timestampValue(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}