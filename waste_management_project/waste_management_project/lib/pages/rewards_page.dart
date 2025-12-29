import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/custom_appbar.dart';
import 'dart:math';

class RewardsPage extends StatefulWidget {
  const RewardsPage({super.key});

  @override
  State<RewardsPage> createState() => _RewardsPageState();
}

class _RewardsPageState extends State<RewardsPage> {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;
  final String? uid = FirebaseAuth.instance.currentUser?.uid;

  // Define redemption options: points required -> coupon value
  final List<Map<String, dynamic>> redemptionOptions = [
    {'points': 50, 'value': '₹50'},
    {'points': 100, 'value': '₹120'},
    {'points': 200, 'value': '₹250'},
  ];

  // Utility: generate a readable coupon code
  String _generateCouponCode() {
    final rnd = Random();
    final part1 = String.fromCharCodes(List.generate(3, (_) => rnd.nextInt(26) + 65));
    final part2 = rnd.nextInt(9000) + 1000;
    return 'WM-$part1-$part2';
  }

  Future<void> _redeemOption(int requiredPoints, String value) async {
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not logged in'), backgroundColor: Colors.red));
      return;
    }

    final userRef = _fs.collection('users').doc(uid);
    final couponsRef = _fs.collection('coupons');

    try {
      await _fs.runTransaction((tx) async {
        final snap = await tx.get(userRef);
        final current = (snap.exists && snap.data()!.containsKey('points')) ? (snap.data()!['points'] as int) : 0;

        if (current < requiredPoints) {
          throw Exception('Not enough points');
        }

        final newPoints = current - requiredPoints;
        tx.update(userRef, {'points': newPoints});

        final couponCode = _generateCouponCode();
        tx.set(couponsRef.doc(), {
          'code': couponCode,
          'userId': uid,
          'value': value,
          'platform': 'Amazon/Flipkart',
          'used': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Redeemed successfully! Check your coupons.'), backgroundColor: Colors.green));
    } catch (e) {
      final msg = (e is Exception && e.toString().contains('Not enough points')) ? 'You do not have enough points.' : 'Failed to redeem: $e';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    }
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> _userStream() {
    if (uid == null) {
      // return an empty stream that never emits (caller must handle null uid)
      return const Stream.empty().cast<DocumentSnapshot<Map<String, dynamic>>>();
    }
    return _fs.collection('users').doc(uid).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _couponsStream() {
    if (uid == null) return const Stream.empty().cast<QuerySnapshot<Map<String, dynamic>>>();
    return _fs.collection('coupons').where('userId', isEqualTo: uid).orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> _claimCoupon(DocumentSnapshot<Map<String, dynamic>> doc) async {
    if (doc.data()?['used'] == true) return;
    try {
      await doc.reference.update({'used': true, 'usedAt': FieldValue.serverTimestamp()});
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coupon claimed!'), backgroundColor: Colors.green));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to claim coupon: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar("Rewards"),
      body: uid == null
          ? const Center(child: Text('Please login to view rewards'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Points card (real-time)
                  StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: _userStream(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return Card(
                          elevation: 4,
                          child: SizedBox(
                            height: 120,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        );
                      }
                      final data = snapshot.data!.data();
                      final points = data != null && data.containsKey('points') ? data['points'] as int : 0;

                      return Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.star, size: 36, color: Colors.amber),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Your Reward Points', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 8),
                                    Text('$points Points', style: TextStyle(fontSize: 22, color: Colors.green.shade800, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 8),
                                    LinearProgressIndicator(
                                      value: (points >= 200) ? 1.0 : (points / 200.0),
                                      minHeight: 8,
                                    ),
                                    const SizedBox(height: 6),
                                    Text('Earn more points to unlock bigger coupons', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  // Redemption options
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text('Redeem Points', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: redemptionOptions.map((opt) {
                              return ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade700,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () => _redeemOption(opt['points'] as int, opt['value'] as String),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(opt['value'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                      const SizedBox(height: 4),
                                      Text('${opt['points']} pts', style: const TextStyle(fontSize: 12)),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Coupons list header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Your Coupons', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      // you could show a "How to use" button here
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Coupons list
                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _couponsStream(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                        final docs = snapshot.data!.docs;
                        if (docs.isEmpty) return const Center(child: Text('No coupons yet. Earn points to redeem.'));
                        return ListView.builder(
                          itemCount: docs.length,
                          itemBuilder: (context, i) {
                            final doc = docs[i];
                            final d = doc.data();
                            final used = d['used'] == true;
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                leading: Icon(Icons.card_giftcard, color: used ? Colors.grey : Colors.amber),
                                title: Text('${d['code'] ?? '—'}  •  ${d['value'] ?? ''}'),
                                subtitle: Text('${d['platform'] ?? ''}  •  ${d['createdAt'] != null ? (d['createdAt'] is Timestamp ? (d['createdAt'] as Timestamp).toDate().toLocal().toString().split('.')[0] : d['createdAt'].toString()) : ''}'),
                                trailing: used
                                    ? Chip(label: const Text('Used'), backgroundColor: Colors.grey.shade300)
                                    : ElevatedButton(
                                        onPressed: () => _claimCoupon(doc),
                                        child: const Text('Claim'),
                                      ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
