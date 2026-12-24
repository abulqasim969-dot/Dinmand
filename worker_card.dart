import 'package:flutter/material.dart';
import '../main.dart';

class WorkerCard extends StatelessWidget {
  final Map<String, dynamic> worker;
  final VoidCallback onTap;

  const WorkerCard({super.key, required this.worker, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final name = (worker['name'] ?? 'نام دستیاب نہیں').toString();
    final skill = (worker['skill'] ?? '').toString();
    final city = (worker['city'] ?? '').toString();
    final experience = (worker['experience'] ?? '').toString();
    final verified = worker['verified'] == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: brandTeal.withOpacity(.10),
                child: const Icon(Icons.engineering, color: brandTeal, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Flexible(
                        child: Text(name,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                      if (verified) ...[
                        const SizedBox(width: 5),
                        const Icon(Icons.verified, color: brandTeal, size: 17),
                      ]
                    ]),
                    const SizedBox(height: 4),
                    Text(skill, style: const TextStyle(color: brandTeal)),
                    const SizedBox(height: 4),
                    Text('$city  •  تجربہ: $experience',
                        style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left, color: brandTeal),
            ],
          ),
        ),
      ),
    );
  }
}
