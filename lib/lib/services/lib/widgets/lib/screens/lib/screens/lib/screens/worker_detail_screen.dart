import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../main.dart';

class WorkerDetailScreen extends StatelessWidget {
  final String workerId;
  final Map<String, dynamic> worker;

  const WorkerDetailScreen({
    super.key,
    required this.workerId,
    required this.worker,
  });

  Future<void> callWorker(BuildContext context) async {
    final phone = (worker['phone'] ?? '').toString().trim();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('موبائل نمبر دستیاب نہیں ہے۔'),
        ),
      );
      return;
    }

    final uri = Uri(
      scheme: 'tel',
      path: phone,
    );

    if (!await launchUrl(uri)) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('کال شروع نہیں ہو سکی۔'),
        ),
      );
    }
  }

  Widget detailRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: brandTeal),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: brandTeal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(value.isEmpty ? 'درج نہیں' : value),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = (worker['name'] ?? '').toString();
    final phone = (worker['phone'] ?? '').toString();
    final skill = (worker['skill'] ?? '').toString();
    final city = (worker['city'] ?? '').toString();
    final district = (worker['district'] ?? '').toString();
    final experience =
        (worker['experience'] ?? '').toString();
    final description =
        (worker['description'] ?? '').toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('کاریگر کا پروفائل'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: brandTeal,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: brandWhite,
                  child: Text(
                    name.isNotEmpty ? name[0] : 'ک',
                    style: const TextStyle(
                      color: brandTeal,
                      fontSize: 35,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  name.isEmpty ? 'نام دستیاب نہیں' : name,
                  style: const TextStyle(
                    color: brandWhite,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  skill,
                  style: const TextStyle(
                    color: brandWhite,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.verified,
                      color: brandWhite,
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'منظور شدہ کاریگر',
                      style: TextStyle(color: brandWhite),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Card(
            color: brandWhite,
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  detailRow(
                    Icons.build,
                    'ہنر',
                    skill,
                  ),
                  const Divider(),
                  detailRow(
                    Icons.location_city,
                    'شہر',
                    city,
                  ),
                  const Divider(),
                  detailRow(
                    Icons.map,
                    'ضلع',
                    district,
                  ),
                  const Divider(),
                  detailRow(
                    Icons.work_history,
                    'تجربہ',
                    experience.isEmpty
                        ? ''
                        : '$experience سال',
                  ),
                  const Divider(),
                  detailRow(
                    Icons.phone,
                    'موبائل نمبر',
                    phone,
                  ),
                  const Divider(),
                  detailRow(
                    Icons.description,
                    'کام کی تفصیل',
                    description,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => callWorker(context),
              icon: const Icon(Icons.call),
              label: const Text(
                'کاریگر سے رابطہ کریں',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
