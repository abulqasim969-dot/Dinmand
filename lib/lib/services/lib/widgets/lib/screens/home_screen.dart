import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../main.dart';
import '../services/firestore_service.dart';
import '../widgets/worker_card.dart';
import 'worker_detail_screen.dart';
import 'worker_registration_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController =
      TextEditingController();

  String selectedCategory = 'تمام ہنر';
  String searchText = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  bool matches(Map<String, dynamic> data) {
    final query = searchText.trim().toLowerCase();

    final categoryOk = selectedCategory == 'تمام ہنر' ||
        (data['skill'] ?? '').toString() == selectedCategory;

    final text = [
      data['name'],
      data['skill'],
      data['city'],
      data['district'],
      data['province'],
    ].join(' ').toLowerCase();

    return categoryOk &&
        (query.isEmpty || text.contains(query));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ہنرمند پاکستان',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'ایڈمن لاگ اِن',
            onPressed: () {
              Navigator.pushNamed(context, '/admin-login');
            },
            icon: const Icon(
              Icons.admin_panel_settings_outlined,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: brandTeal,
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'پاکستان کے ہنرمند، ایک جگہ',
                  style: TextStyle(
                    color: brandWhite,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'اپنے شہر میں قابل کاریگر تلاش کریں',
                  style: TextStyle(color: brandWhite),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: 'نام، ہنر یا شہر تلاش کریں',
                    prefixIcon: Icon(
                      Icons.search,
                      color: brandTeal,
                    ),
                    filled: true,
                    fillColor: brandWhite,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(
            height: 58,
            child: StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream:
                  FirestoreService.instance.activeCategories(),
              builder: (context, snapshot) {
                final names = <String>['تمام ہنر'];

                if (snapshot.hasData) {
                  for (final doc in snapshot.data!.docs) {
                    final name =
                        (doc.data()['name'] ?? '').toString();

                    if (name.isNotEmpty) {
                      names.add(name);
                    }
                  }
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: names.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final name = names[index];
                    final selected =
                        selectedCategory == name;

                    return ChoiceChip(
                      label: Text(name),
                      selected: selected,
                      selectedColor:
                          brandTeal.withOpacity(0.15),
                      onSelected: (_) {
                        setState(() {
                          selectedCategory = name;
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),

          Expanded(
            child: StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream:
                  FirestoreService.instance.approvedWorkers(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      'ڈیٹا لوڈ نہیں ہو سکا۔ Firebase سیٹنگ چیک کریں۔',
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: brandTeal,
                    ),
                  );
                }

                final docs = snapshot.data!.docs
                    .where((doc) => matches(doc.data()))
                    .toList();

                if (docs.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'ابھی کوئی منظور شدہ کاریگر موجود نہیں۔\nآپ اپنا اندراج بھیج سکتے ہیں۔',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];

                    return WorkerCard(
                      worker: doc.data(),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => Directionality(
                              textDirection: TextDirection.rtl,
                              child: WorkerDetailScreen(
                                workerId: doc.id,
                                worker: doc.data(),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        backgroundColor: brandTeal,
        foregroundColor: brandWhite,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const Directionality(
                textDirection: TextDirection.rtl,
                child: WorkerRegistrationScreen(),
              ),
            ),
          );
        },
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('کاریگر رجسٹر کریں'),
      ),
    );
  }
}
