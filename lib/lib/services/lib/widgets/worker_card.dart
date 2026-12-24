import 'package:flutter/material.dart';

import '../main.dart';

class WorkerCard extends StatelessWidget {
  final Map<String, dynamic> worker;
  final VoidCallback? onTap;

  const WorkerCard({
    super.key,
    required this.worker,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = worker['name'] ?? 'نام دستیاب نہیں';
    final skill = worker['skill'] ?? 'ہنر درج نہیں';
    final city = worker['city'] ?? 'شہر درج نہیں';
    final experience = worker['experience'] ?? '0';

    return Card(
      color: brandWhite,
      elevation: 2,
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(
          color: brandTeal,
          width: 0.5,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          radius: 27,
          backgroundColor: brandTeal,
          child: Text(
            name.toString().isNotEmpty
                ? name.toString()[0]
                : 'ک',
            style: const TextStyle(
              color: brandWhite,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          name.toString(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: brandTeal,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ہنر: $skill'),
              const SizedBox(height: 4),
              Text('شہر: $city'),
              const SizedBox(height: 4),
              Text('تجربہ: $experience سال'),
            ],
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: brandTeal,
          size: 18,
        ),
        onTap: onTap,
      ),
    );
  }
}
