import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color cardBlue = Color(0xFF1565C0);
const Color cardDarkBlue = Color(0xFF0D47A1);
const Color cardBackground = Color(0xFFF5F8FF);

class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  bool isLoading = true;
  bool isSaving = false;

  bool isFrozen = false;
  bool isBlocked = false;
  bool showDetails = false;
  bool onlinePayments = true;

  double dailyLimit = 500;

  DocumentReference<Map<String, dynamic>>? get cardRef {
    final user = _auth.currentUser;

    if (user == null) return null;

    return _firestore.collection('cards').doc(user.uid);
  }

  @override
  void initState() {
    super.initState();
    loadCard();
  }

  // LOAD CARD FROM FIREBASE
  Future<void> loadCard() async {
    try {
      final user = _auth.currentUser;

      if (user == null) {
        throw Exception('Please login first');
      }

      final ref = _firestore
          .collection('cards')
          .doc(user.uid);

      final snapshot = await ref.get();

      if (!snapshot.exists) {
        await ref.set({
          'customerId': user.uid,
          'isFrozen': false,
          'isBlocked': false,
          'onlinePayments': true,
          'dailyLimit': 500.0,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        final data = snapshot.data()!;

        if (mounted) {
          setState(() {
            isFrozen = data['isFrozen'] ?? false;
            isBlocked = data['isBlocked'] ?? false;
            onlinePayments =
                data['onlinePayments'] ?? true;
            dailyLimit =
                (data['dailyLimit'] ?? 500).toDouble();
          });
        }
      }
    } catch (e) {
      if (mounted) {
        showMessage(
          'Card loading failed: ${e.toString()}',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // SAVE CARD SETTINGS
  Future<void> saveSettings({
    bool? frozen,
    bool? blocked,
    bool? online,
    double? limit,
  }) async {
    if (isSaving) return;

    final ref = cardRef;

    if (ref == null) {
      showMessage('Please login first');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final Map<String, dynamic> updates = {};

      if (frozen != null) {
        updates['isFrozen'] = frozen;
      }

      if (blocked != null) {
        updates['isBlocked'] = blocked;
      }

      if (online != null) {
        updates['onlinePayments'] = online;
      }

      if (limit != null) {
        updates['dailyLimit'] = limit;
      }

      await ref.update(updates);

      if (!mounted) return;

      setState(() {
        if (frozen != null) isFrozen = frozen;
        if (blocked != null) isBlocked = blocked;
        if (online != null) onlinePayments = online;
        if (limit != null) dailyLimit = limit;
      });

      showMessage('Card settings saved successfully');
    } catch (e) {
      if (mounted) {
        showMessage(
          'Saving failed: ${e.toString()}',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // BLOCK CARD
  Future<void> blockCard() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block Card'),
        content: const Text(
          'Are you sure you want to block this demo card?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, true),
            child: const Text('Block Card'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await saveSettings(
        blocked: true,
        frozen: false,
      );
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    final holderName = user?.email
            ?.split('@')
            .first
            .replaceAll('.', ' ')
            .toUpperCase() ??
        'SMARTBANK CUSTOMER';

    return Scaffold(
      backgroundColor: cardBackground,
      appBar: AppBar(
        title: const Text('My Cards'),
        centerTitle: true,
        backgroundColor: cardBlue,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Virtual Debit Card',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // CARD DESIGN
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          cardBlue,
                          cardDarkBlue,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius:
                          BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: cardBlue.withOpacity(0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'SMARTBANK',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                            const Icon(
                              Icons.contactless,
                              color: Colors.white,
                              size: 30,
                            ),
                          ],
                        ),

                        const SizedBox(height: 25),

                        const Icon(
                          Icons.memory,
                          color: Colors.white,
                          size: 38,
                        ),

                        const SizedBox(height: 18),

                        Text(
                          showDetails
                              ? '4582 9012 3456 7890'
                              : '•••• •••• •••• 7890',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            letterSpacing: 2,
                          ),
                        ),

                        const SizedBox(height: 22),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'CARD HOLDER',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    holderName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                    overflow:
                                        TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),

                            const Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'EXPIRES',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  '12/29',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(width: 15),

                            const Icon(
                              Icons.credit_card,
                              color: Colors.white,
                              size: 35,
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        if (showDetails)
                          const Text(
                            'DEMO CVV: 123',
                            style: TextStyle(
                              color: Colors.white,
                            ),
                          ),

                        if (isBlocked || isFrozen)
                          Container(
                            margin:
                                const EdgeInsets.only(top: 12),
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.circular(8),
                            ),
                            child: Text(
                              isBlocked
                                  ? 'BLOCKED'
                                  : 'FROZEN',
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // SHOW DETAILS
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        showDetails = !showDetails;
                      });
                    },
                    icon: Icon(
                      showDetails
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    label: Text(
                      showDetails
                          ? 'Hide Card Details'
                          : 'Show Card Details',
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Card Management',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // FREEZE CARD
                  Card(
                    child: SwitchListTile(
                      secondary: const Icon(
                        Icons.ac_unit,
                        color: cardBlue,
                      ),
                      title: const Text(
                        'Freeze Card',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        isBlocked
                            ? 'Card is blocked'
                            : isFrozen
                                ? 'Card is temporarily frozen'
                                : 'Temporarily stop card usage',
                      ),
                      value: isFrozen,
                      onChanged: isBlocked || isSaving
                          ? null
                          : (value) {
                              saveSettings(frozen: value);
                            },
                    ),
                  ),

                  // ONLINE PAYMENTS
                  Card(
                    child: SwitchListTile(
                      secondary: const Icon(
                        Icons.language,
                        color: cardBlue,
                      ),
                      title: const Text(
                        'Online Payments',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        'Allow online card payments',
                      ),
                      value: onlinePayments,
                      onChanged: isBlocked || isSaving
                          ? null
                          : (value) {
                              saveSettings(online: value);
                            },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // DAILY LIMIT
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Daily Spending Limit',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            '\$${dailyLimit.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: cardBlue,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Slider(
                            value: dailyLimit
                                .clamp(50.0, 2000.0),
                            min: 50,
                            max: 2000,
                            divisions: 39,
                            activeColor: cardBlue,
                            label:
                                '\$${dailyLimit.toStringAsFixed(0)}',
                            onChanged: isBlocked || isSaving
                                ? null
                                : (value) {
                                    setState(() {
                                      dailyLimit = value;
                                    });
                                  },
                            onChangeEnd: (value) {
                              saveSettings(limit: value);
                            },
                          ),

                          const Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text('\$50'),
                              Text('\$2,000'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // BLOCK CARD
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed:
                          isBlocked || isSaving
                              ? null
                              : blockCard,
                      icon: const Icon(Icons.block),
                      label: Text(
                        isBlocked
                            ? 'Card Blocked'
                            : 'Block Card',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),

                  if (isSaving) ...[
                    const SizedBox(height: 15),
                    const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ],

                  const SizedBox(height: 20),

                  const Center(
                    child: Text(
                      'SmartBank Virtual Card Demo',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}