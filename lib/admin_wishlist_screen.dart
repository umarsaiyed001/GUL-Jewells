import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminWishlistScreen extends StatelessWidget {
  const AdminWishlistScreen({super.key});

  static const Color ivory = Color(0xFFF8F4EE);
  static const Color softIvory = Color(0xFFF1EAE1);
  static const Color cardWhite = Color(0xFFFFFCF8);
  static const Color burgundy = Color(0xFF5A1725);
  static const Color darkBurgundy = Color(0xFF3E0D18);
  static const Color champagneGold = Color(0xFFC6A15B);
  static const Color lightGold = Color(0xFFD8BC82);
  static const Color mutedText = Color(0xFF80766D);
  static const Color borderColor = Color(0xFFE9DED0);
  static const Color textDark = Color(0xFF32171E);

  Stream<QuerySnapshot<Map<String, dynamic>>> get _wishlistStream =>
      FirebaseFirestore.instance.collection('wishlists').snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> get _productsStream =>
      FirebaseFirestore.instance.collection('products').snapshots();

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  int _firebaseProductId(String documentId) {
    int hash = 0;
    for (final code in documentId.codeUnits) {
      hash = ((hash * 31) + code) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(backgroundColor: darkBurgundy, elevation: 0, iconTheme: const IconThemeData(color: champagneGold), title: const Text('WISHLIST', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.5))),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _wishlistStream,
        builder: (context, wishSnapshot) {
          if (wishSnapshot.hasError) return _message('Could not load wishlist data.\n${wishSnapshot.error}');
          if (wishSnapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: champagneGold));

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _productsStream,
            builder: (context, productSnapshot) {
              final productDocs = productSnapshot.data?.docs ?? [];
              final productById = <int, Map<String, dynamic>>{};
              for (final doc in productDocs) {
                productById[_firebaseProductId(doc.id)] = {'firebaseId': doc.id, ...doc.data()};
              }

              final docs = wishSnapshot.data?.docs ?? [];
              final active = docs.where((d) {
                final ids = d.data()['productIds'];
                return ids is List && ids.isNotEmpty;
              }).toList();
              final totalItems = active.fold<int>(0, (sum, doc) {
                final ids = doc.data()['productIds'];
                return sum + (ids is List ? ids.length : 0);
              });

              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
                children: [
                  _header(active.length, totalItems),
                  const SizedBox(height: 16),
                  if (active.isEmpty) _message('No customer wishlist data yet.') else ...active.map((doc) => _wishlistCard(doc, productById)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _header(int users, int items) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: darkBurgundy, borderRadius: BorderRadius.circular(23), boxShadow: [BoxShadow(color: darkBurgundy.withValues(alpha: .15), blurRadius: 20, offset: const Offset(0, 8))]),
        child: Wrap(spacing: 35, runSpacing: 18, children: [
          _stat(Icons.people_alt_outlined, 'USERS WITH WISHLIST', '$users'),
          _stat(Icons.favorite_rounded, 'WISHLIST ITEMS', '$items'),
        ]),
      );

  Widget _stat(IconData icon, String title, String value) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: champagneGold.withValues(alpha: .14), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: lightGold, size: 21)),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(color: Colors.white.withValues(alpha: .52), fontSize: 8.5, fontWeight: FontWeight.w700, letterSpacing: 1)), const SizedBox(height: 3), Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900))]),
      ]);

  Widget _wishlistCard(QueryDocumentSnapshot<Map<String, dynamic>> doc, Map<int, Map<String, dynamic>> productById) {
    final data = doc.data();
    final name = (data['userName'] ?? data['name'] ?? 'Customer').toString();
    final email = (data['email'] ?? '').toString();
    final rawIds = data['productIds'];
    final ids = rawIds is List ? rawIds.map(_toInt).where((e) => e != 0).toList() : <int>[];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardWhite, borderRadius: BorderRadius.circular(19), border: Border.all(color: borderColor), boxShadow: [BoxShadow(color: darkBurgundy.withValues(alpha: .035), blurRadius: 12, offset: const Offset(0, 5))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 44, height: 44, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: champagneGold.withValues(alpha: .16)), child: const Icon(Icons.favorite_rounded, color: burgundy, size: 21)),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(color: textDark, fontSize: 14, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(email.isEmpty ? 'Email not available' : email, style: const TextStyle(color: mutedText, fontSize: 10))])),
          Text('${ids.length} item${ids.length == 1 ? '' : 's'}', style: const TextStyle(color: burgundy, fontSize: 10, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 10),
        Text('CUSTOMER ID: ${doc.id}', style: const TextStyle(color: mutedText, fontSize: 8.5, fontWeight: FontWeight.w700, letterSpacing: .3)),
        const SizedBox(height: 12),
        ...ids.map((id) {
          final p = productById[id];
          final productName = p?['name']?.toString() ?? 'Product ID $id';
          final category = p?['category']?.toString() ?? 'Product no longer available';
          final price = p?['offerPrice'];
          return Container(margin: const EdgeInsets.only(bottom: 7), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9), decoration: BoxDecoration(color: softIvory, borderRadius: BorderRadius.circular(10)), child: Row(children: [const Icon(Icons.diamond_outlined, color: champagneGold, size: 16), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(productName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: textDark, fontSize: 10.5, fontWeight: FontWeight.w700)), Text(category, style: const TextStyle(color: mutedText, fontSize: 8.5))])), if (price != null) Text('₹${_price(price)}', style: const TextStyle(color: burgundy, fontSize: 10, fontWeight: FontWeight.w800))]));
        }),
      ]),
    );
  }

  String _price(dynamic value) {
    final n = value is num ? value : double.tryParse(value?.toString() ?? '') ?? 0;
    return n.round().toString();
  }

  Widget _message(String text) => Center(child: Padding(padding: const EdgeInsets.all(30), child: Container(width: double.infinity, padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: cardWhite, borderRadius: BorderRadius.circular(19), border: Border.all(color: borderColor)), child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: mutedText, fontSize: 12, height: 1.5)))));
}
