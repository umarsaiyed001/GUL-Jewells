import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderDetailsScreen extends StatelessWidget {
  final String orderId;
  final Map<String, dynamic> orderData;

  const OrderDetailsScreen({
    super.key,
    required this.orderId,
    required this.orderData,
  });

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

  String _string(dynamic value) {
    return value?.toString().trim() ?? '';
  }

  String _price(dynamic value) {
    return '₹${_formatIndianNumber(_toDouble(value))}';
  }

  String _formatIndianNumber(num number) {
    final value = number.round().toString();

    if (value.length <= 3) {
      return value;
    }

    final lastThree =
    value.substring(value.length - 3);

    var rest =
    value.substring(0, value.length - 3);

    final parts = <String>[];

    while (rest.length > 2) {
      parts.insert(
        0,
        rest.substring(rest.length - 2),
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

  // ============================================================
  // DATE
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

    final day =
    date.day.toString().padLeft(2, '0');

    final month =
    date.month.toString().padLeft(2, '0');

    final year =
    date.year.toString();

    final hour = date.hour % 12 == 0
        ? 12
        : date.hour % 12;

    final minute =
    date.minute.toString().padLeft(2, '0');

    final period =
    date.hour >= 12 ? 'PM' : 'AM';

    return '$day/$month/$year • '
        '$hour:$minute $period';
  }

  // ============================================================
  // STATUS
  // ============================================================

  String _status() {
    final raw =
    _string(orderData['status']);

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
  // IMAGE
  // ============================================================

  String _imagePath(Map item) {
    final raw =
    _string(item['image']);

    if (raw.isEmpty) {
      return '';
    }

    if (raw.startsWith('/')) {
      return raw.substring(1);
    }

    return raw;
  }

  Widget _productImage(Map item) {
    final path = _imagePath(item);

    if (path.isEmpty) {
      return _imagePlaceholder();
    }

    final isNetwork =
        path.startsWith('http://') ||
            path.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return _imagePlaceholder();
        },
      );
    }

    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return _imagePlaceholder();
      },
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: softIvory,
      alignment: Alignment.center,
      child: const Icon(
        Icons.diamond_outlined,
        color: champagneGold,
        size: 28,
      ),
    );
  }

  // ============================================================
  // STATUS PROGRESS
  // ============================================================

  int _statusIndex(String status) {
    const statuses = [
      'Pending',
      'Confirmed',
      'Processing',
      'Shipped',
      'Delivered',
    ];

    return statuses.indexOf(status);
  }

  Widget _buildStatusTimeline() {
    final status = _status();

    if (status == 'Cancelled') {
      return _buildCancelledStatus();
    }

    const statuses = [
      'Pending',
      'Confirmed',
      'Processing',
      'Shipped',
      'Delivered',
    ];

    final currentIndex =
    _statusIndex(status);

    return _card(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'ORDER TRACKING',
            Icons.timeline_rounded,
          ),
          const SizedBox(height: 20),
          ...List.generate(
            statuses.length,
                (index) {
              final itemStatus =
              statuses[index];

              final completed =
                  index <= currentIndex;

              final active =
                  index == currentIndex;

              return _timelineItem(
                status: itemStatus,
                index: index,
                completed: completed,
                active: active,
                isLast:
                index == statuses.length - 1,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _timelineItem({
    required String status,
    required int index,
    required bool completed,
    required bool active,
    required bool isLast,
  }) {
    final color = completed
        ? champagneGold
        : borderColor;

    return SizedBox(
      height: isLast ? 58 : 72,
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 38,
            child: Column(
              children: [
                AnimatedContainer(
                  duration:
                  const Duration(milliseconds: 250),
                  height: active ? 32 : 28,
                  width: active ? 32 : 28,
                  decoration: BoxDecoration(
                    color: completed
                        ? champagneGold
                        : softIvory,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: completed
                          ? champagneGold
                          : borderColor,
                      width: 1.2,
                    ),
                    boxShadow: active
                        ? [
                      BoxShadow(
                        color:
                        champagneGold.withValues(
                          alpha: 0.25,
                        ),
                        blurRadius: 12,
                      ),
                    ]
                        : null,
                  ),
                  child: Icon(
                    _statusIcon(status),
                    size: active ? 17 : 15,
                    color: completed
                        ? darkBurgundy
                        : mutedText,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin:
                      const EdgeInsets.symmetric(
                        vertical: 4,
                      ),
                      color: index <
                          _statusIndex(_status())
                          ? champagneGold
                          : borderColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding:
              const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    status,
                    style: TextStyle(
                      color: completed
                          ? burgundy
                          : mutedText,
                      fontSize: 12,
                      fontWeight:
                      active
                          ? FontWeight.w900
                          : FontWeight.w700,
                    ),
                  ),
                  if (active) ...[
                    const SizedBox(height: 3),
                    Text(
                      status == 'Pending'
                          ? 'Your order has been received.'
                          : status == 'Confirmed'
                          ? 'Your order has been confirmed.'
                          : status == 'Processing'
                          ? 'Your jewellery is being prepared.'
                          : status == 'Shipped'
                          ? 'Your order is on the way.'
                          : 'Your order has been delivered.',
                      style: const TextStyle(
                        color: mutedText,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancelledStatus() {
    return _card(
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFFF8E2E2),
          borderRadius:
          BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE9BABA),
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: const BoxDecoration(
                color: Color(0xFFB64D4D),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order Cancelled',
                    style: TextStyle(
                      color: Color(0xFF9D3E3E),
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'This order is no longer being processed.',
                    style: TextStyle(
                      color: mutedText,
                      fontSize: 10,
                      height: 1.35,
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

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _sectionTitle(
      String title,
      IconData icon,
      ) {
    return Row(
      children: [
        Container(
          height: 34,
          width: 34,
          decoration: BoxDecoration(
            color: softIvory,
            borderRadius:
            BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: champagneGold,
            size: 19,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: burgundy,
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ORDER HEADER
  // ============================================================

  Widget _buildOrderHeader() {
    final status = _status();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: darkBurgundy,
        borderRadius:
        BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(
              alpha: 0.15,
            ),
            blurRadius: 22,
            offset: const Offset(0, 9),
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
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: champagneGold,
                  borderRadius:
                  BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: darkBurgundy,
                  size: 26,
                ),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ORDER DETAILS',
                      style: TextStyle(
                        color: lightGold,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'GUL JEWELS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              _statusBadgeDark(status),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.07,
              ),
              borderRadius:
              BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'ORDER ID',
                  style: TextStyle(
                    color: Colors.white.withValues(
                      alpha: 0.48,
                    ),
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                SelectableText(
                  orderId,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      color: lightGold,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatDate(
                        orderData['createdAt'],
                      ),
                      style: TextStyle(
                        color: Colors.white
                            .withValues(
                          alpha: 0.65,
                        ),
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadgeDark(
      String status,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: _statusBackground(status),
        borderRadius:
        BorderRadius.circular(12),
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
  // CUSTOMER DETAILS
  // ============================================================

  Widget _buildCustomerCard() {
    final name =
    _string(orderData['customerName']);

    final email =
    _string(orderData['email']);

    final phone =
    _string(orderData['phone']);

    return _card(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'CUSTOMER DETAILS',
            Icons.person_outline_rounded,
          ),
          const SizedBox(height: 17),
          _detailRow(
            Icons.person_outline_rounded,
            'Name',
            name.isEmpty ? 'Not provided' : name,
          ),
          _detailDivider(),
          _detailRow(
            Icons.email_outlined,
            'Email',
            email.isEmpty ? 'Not provided' : email,
          ),
          _detailDivider(),
          _detailRow(
            Icons.phone_outlined,
            'Phone',
            phone.isEmpty ? 'Not provided' : phone,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DELIVERY ADDRESS
  // ============================================================

  Widget _buildAddressCard() {
    final address =
    _string(orderData['address']);

    final city =
    _string(orderData['city']);

    final pincode =
    _string(orderData['pincode']);

    final locationParts = <String>[];

    if (address.isNotEmpty) {
      locationParts.add(address);
    }

    if (city.isNotEmpty) {
      locationParts.add(city);
    }

    if (pincode.isNotEmpty) {
      locationParts.add(pincode);
    }

    final fullAddress =
    locationParts.isEmpty
        ? 'Delivery address not available'
        : locationParts.join(', ');

    return _card(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'DELIVERY ADDRESS',
            Icons.location_on_outlined,
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: softIvory,
              borderRadius:
              BorderRadius.circular(15),
            ),
            child: Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: champagneGold,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    fullAddress,
                    style: const TextStyle(
                      color: burgundy,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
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
  // ITEMS
  // ============================================================

  Widget _buildItemsCard() {
    final rawItems =
    orderData['items'];

    final items = rawItems is List
        ? rawItems
        : <dynamic>[];

    return _card(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'ORDERED ITEMS',
            Icons.shopping_bag_outlined,
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const Text(
              'No item information available.',
              style: TextStyle(
                color: mutedText,
                fontSize: 11,
              ),
            )
          else
            ...items.asMap().entries.map(
                  (entry) {
                final item =
                entry.value is Map
                    ? Map<String, dynamic>.from(
                  entry.value as Map,
                )
                    : <String, dynamic>{};

                return Padding(
                  padding:
                  const EdgeInsets.only(
                    bottom: 12,
                  ),
                  child: _buildItem(
                    item,
                    entry.key,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildItem(
      Map<String, dynamic> item,
      int index,
      ) {
    final name =
    _string(item['name']).isEmpty
        ? 'Jewellery'
        : _string(item['name']);

    final category =
    _string(item['category']);

    final metal =
    _string(item['metal']);

    final quantity =
    _toInt(item['quantity']);

    final price =
    _toDouble(item['price']);

    final itemTotal =
    _toDouble(item['itemTotal']);

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: softIvory,
        borderRadius:
        BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius:
            BorderRadius.circular(12),
            child: SizedBox(
              height: 76,
              width: 76,
              child: _productImage(item),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow:
                  TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: burgundy,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                if (category.isNotEmpty)
                  Text(
                    category,
                    style: const TextStyle(
                      color: mutedText,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (metal.isNotEmpty)
                  Padding(
                    padding:
                    const EdgeInsets.only(
                      top: 2,
                    ),
                    child: Text(
                      metal,
                      style: const TextStyle(
                        color: mutedText,
                        fontSize: 9.5,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Qty: $quantity',
                        style: const TextStyle(
                          color: burgundy,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      _price(price),
                      style: const TextStyle(
                        color: mutedText,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _price(itemTotal),
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: burgundy,
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PRICE SUMMARY
  // ============================================================

  Widget _buildSummaryCard() {
    final subtotal =
    _toDouble(orderData['subtotal']);

    final delivery =
    _toDouble(orderData['deliveryCharge']);

    final total =
    _toDouble(orderData['total']);

    return _card(
      color: darkBurgundy,
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _sectionTitleDark(
            'ORDER SUMMARY',
            Icons.receipt_outlined,
          ),
          const SizedBox(height: 18),
          _summaryRow(
            'Subtotal',
            _price(subtotal),
          ),
          const SizedBox(height: 11),
          _summaryRow(
            'Delivery',
            delivery == 0
                ? 'FREE'
                : _price(delivery),
          ),
          const SizedBox(height: 14),
          Divider(
            color: Colors.white.withValues(
              alpha: 0.12,
            ),
          ),
          const SizedBox(height: 14),
          _summaryRow(
            'TOTAL',
            _price(total),
            gold: true,
            large: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
      String title,
      String value, {
        bool gold = false,
        bool large = false,
      }) {
    return Row(
      mainAxisAlignment:
      MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withValues(
              alpha: 0.68,
            ),
            fontSize: large ? 13 : 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: gold
                ? lightGold
                : Colors.white,
            fontSize: large ? 18 : 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _sectionTitleDark(
      String title,
      IconData icon,
      ) {
    return Row(
      children: [
        Container(
          height: 34,
          width: 34,
          decoration: BoxDecoration(
            color: champagneGold,
            borderRadius:
            BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: darkBurgundy,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: lightGold,
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // GENERIC CARD
  // ============================================================

  Widget _card({
    required Widget child,
    Color color = Colors.white,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: color,
        borderRadius:
        BorderRadius.circular(23),
        border: color == Colors.white
            ? Border.all(
          color: borderColor,
        )
            : null,
        boxShadow: [
          BoxShadow(
            color: darkBurgundy.withValues(
              alpha: 0.045,
            ),
            blurRadius: 17,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }

  // ============================================================
  // DETAIL ROW
  // ============================================================

  Widget _detailRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: champagneGold,
          size: 19,
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: mutedText,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: burgundy,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),
      child: Divider(
        height: 1,
        color: borderColor,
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
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: champagneGold,
              borderRadius:
              BorderRadius.circular(10),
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
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: darkBurgundy,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: champagneGold,
        ),
        title: const Text(
          'ORDER DETAILS',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            18,
            18,
            18,
            30,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints:
              const BoxConstraints(
                maxWidth: 1120,
              ),
              child: LayoutBuilder(
                builder: (
                    context,
                    constraints,
                    ) {
                  final desktop =
                      constraints.maxWidth >= 850;

                  if (desktop) {
                    return Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _buildOrderHeader(),
                        const SizedBox(height: 18),
                        Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: Column(
                                children: [
                                  _buildStatusTimeline(),
                                  const SizedBox(
                                    height: 16,
                                  ),
                                  _buildItemsCard(),
                                  const SizedBox(
                                    height: 16,
                                  ),
                                  _buildCustomerCard(),
                                  const SizedBox(
                                    height: 16,
                                  ),
                                  _buildAddressCard(),
                                ],
                              ),
                            ),
                            const SizedBox(
                              width: 20,
                            ),
                            SizedBox(
                              width: 330,
                              child:
                              _buildSummaryCard(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),
                        _buildFooter(),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      _buildOrderHeader(),
                      const SizedBox(height: 16),
                      _buildStatusTimeline(),
                      const SizedBox(height: 16),
                      _buildItemsCard(),
                      const SizedBox(height: 16),
                      _buildCustomerCard(),
                      const SizedBox(height: 16),
                      _buildAddressCard(),
                      const SizedBox(height: 16),
                      _buildSummaryCard(),
                      const SizedBox(height: 25),
                      _buildFooter(),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}