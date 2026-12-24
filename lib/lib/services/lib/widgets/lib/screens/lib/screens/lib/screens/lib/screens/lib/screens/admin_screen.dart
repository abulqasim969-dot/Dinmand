
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/firestore_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController tabs;

  @override
  void initState() {
    super.initState();
    tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    tabs.dispose();
    super.dispose();
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ایڈمن پینل'),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'لاگ آؤٹ',
          ),
        ],
        bottom: TabBar(
          controller: tabs,
          labelColor: brandWhite,
          unselectedLabelColor: brandWhite.withOpacity(.7),
          indicatorColor: brandWhite,
          tabs: const [
            Tab(text: 'کاریگر'),
            Tab(text: 'ہنر'),
            Tab(text: 'درخواستیں'),
          ],
        ),
      ),
      body: TabBarView(
        controller: tabs,
        children: const [
          _WorkersAdminTab(),
          _CategoriesAdminTab(),
          _BookingsAdminTab(),
        ],
      ),
    );
  }
}

class _WorkersAdminTab extends StatelessWidget {
  const _WorkersAdminTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirestoreService.instance.allWorkers(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('کاریگروں کا ڈیٹا لوڈ نہیں ہوا'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: brandTeal),
          );
        }

        if (snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text('ابھی کوئی رجسٹریشن نہیں آئی'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final d = doc.data();
            final status = (d['status'] ?? 'pending').toString();

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${d['name'] ?? ''}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text('${d['skill'] ?? ''} • ${d['city'] ?? ''}'),
                    Text('فون: ${d['phone'] ?? ''}'),
                    Text(
                      'حالت: ${_statusName(status)}',
                      style: const TextStyle(
                        color: brandTeal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (status != 'approved')
                          _action(
                            context,
                            'منظور کریں',
                            Icons.check,
                            () => FirestoreService.instance
                                .setWorkerStatus(doc.id, 'approved'),
                          ),
                        if (status != 'rejected')
                          _action(
                            context,
                            'مسترد',
                            Icons.close,
                            () => FirestoreService.instance
                                .setWorkerStatus(doc.id, 'rejected'),
                          ),
                        if (status != 'suspended')
                          _action(
                            context,
                            'معطل',
                            Icons.pause,
                            () => FirestoreService.instance
                                .setWorkerStatus(doc.id, 'suspended'),
                          ),
                        if (status == 'suspended' || status == 'rejected')
                          _action(
                            context,
                            'بحال کریں',
                            Icons.refresh,
                            () => FirestoreService.instance
                                .setWorkerStatus(doc.id, 'approved'),
                          ),
                        _action(
                          context,
                          'حذف',
                          Icons.delete_outline,
                          () async {
                            final yes = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('کاریگر حذف کریں؟'),
                                content: const Text(
                                  'یہ ریکارڈ مستقل حذف ہو جائے گا۔',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('منسوخ'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('حذف'),
                                  ),
                                ],
                              ),
                            );

                            if (yes == true) {
                              await FirestoreService.instance
                                  .deleteWorker(doc.id);
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static String _statusName(String s) {
    switch (s) {
      case 'approved':
        return 'منظور شدہ';
      case 'rejected':
        return 'مسترد';
      case 'suspended':
        return 'معطل';
      default:
        return 'زیرِ منظوری';
    }
  }

  static Widget _action(
    BuildContext context,
    String label,
    IconData icon,
    Future<void> Function() action,
  ) {
    return OutlinedButton.icon(
      onPressed: () async {
        try {
          await action();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$label: کارروائی مکمل')),
            );
          }
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('کارروائی مکمل نہیں ہو سکی'),
              ),
            );
          }
        }
      },
      icon: Icon(icon, size: 16),
      label: Text(label),
    );
  }
}

class _CategoriesAdminTab extends StatelessWidget {
  const _CategoriesAdminTab();

  Future<void> addCategory(BuildContext context) async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('نیا ہنر شامل کریں'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'ہنر کا نام',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('منسوخ'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(context, controller.text.trim()),
            child: const Text('شامل کریں'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      await FirestoreService.instance.addCategory(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brandWhite,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: brandTeal,
        foregroundColor: brandWhite,
        onPressed: () => addCategory(context),
        icon: const Icon(Icons.add),
        label: const Text('نیا ہنر'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirestoreService.instance.allCategories(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('ہنر لوڈ نہیں ہوئے'));
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: brandTeal),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: snapshot.data!.docs.map((doc) {
              final d = doc.data();
              final active = d['active'] == true;

              return Card(
                child: ListTile(
                  title: Text('${d['name'] ?? ''}'),
                  subtitle: Text(active ? 'فعال' : 'غیر فعال'),
                  leading: const Icon(
                    Icons.handyman,
                    color: brandTeal,
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'toggle') {
                        await FirestoreService.instance.updateCategory(
                          doc.id,
                          '${d['name']}',
                          !active,
                        );
                      } else if (value == 'delete') {
                        await FirestoreService.instance
                            .deleteCategory(doc.id);
                      } else if (value == 'edit') {
                        final c = TextEditingController(
                          text: '${d['name']}',
                        );

                        final updated = await showDialog<String>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('ہنر کا نام تبدیل کریں'),
                            content: TextField(controller: c),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('منسوخ'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, c.text.trim()),
                                child: const Text('محفوظ'),
                              ),
                            ],
                          ),
                        );

                        if (updated != null && updated.isNotEmpty) {
                          await FirestoreService.instance.updateCategory(
                            doc.id,
                            updated,
                            active,
                          );
                        }
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('نام تبدیل کریں'),
                      ),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          active ? 'غیر فعال کریں' : 'فعال کریں',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('حذف کریں'),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _BookingsAdminTab extends StatelessWidget {
  const _BookingsAdminTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirestoreService.instance.bookings
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('درخواستیں لوڈ نہیں ہوئیں'));
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: brandTeal),
          );
        }

        if (snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('ابھی کوئی درخواست نہیں آئی'));
        }

        return ListView(
          padding: const EdgeInsets.all(12),
          children: snapshot.data!.docs.map((doc) {
            final d = doc.data();

            return Card(
              child: ListTile(
                title: Text(
                  '${d['customerName'] ?? ''} → ${d['workerName'] ?? ''}',
                ),
                subtitle: Text(
                  'فون: ${d['customerPhone'] ?? ''}\n'
                  'پتہ: ${d['address'] ?? ''}\n'
                  'تفصیل: ${d['note'] ?? ''}',
                ),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (v) =>
                      doc.reference.update({'status': v}),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'contacted',
                      child: Text('رابطہ ہو گیا'),
                    ),
                    PopupMenuItem(
                      value: 'completed',
                      child: Text('مکمل'),
                    ),
                    PopupMenuItem(
                      value: 'cancelled',
                      child: Text('منسوخ'),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
