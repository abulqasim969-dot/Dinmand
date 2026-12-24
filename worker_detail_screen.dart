import 'package:flutter/material.dart';
import '../main.dart';
import '../services/firestore_service.dart';

class WorkerDetailScreen extends StatefulWidget {
  final String workerId;
  final Map<String, dynamic> worker;
  const WorkerDetailScreen({super.key, required this.workerId, required this.worker});

  @override
  State<WorkerDetailScreen> createState() => _WorkerDetailScreenState();
}

class _WorkerDetailScreenState extends State<WorkerDetailScreen> {
  final customer = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final note = TextEditingController();
  bool sending = false;

  @override
  void dispose() {
    customer.dispose();
    phone.dispose();
    address.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> book() async {
    if (customer.text.trim().isEmpty || phone.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نام اور موبائل نمبر درج کریں')),
      );
      return;
    }
    setState(() => sending = true);
    try {
      await FirestoreService.instance.createBooking({
        'workerId': widget.workerId,
        'workerName': widget.worker['name'] ?? '',
        'customerName': customer.text.trim(),
        'customerPhone': phone.text.trim(),
        'address': address.text.trim(),
        'note': note.text.trim(),
      });
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('آپ کی درخواست بھیج دی گئی ہے')),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('درخواست بھیجی نہیں جا سکی')),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.worker;
    return Scaffold(
      appBar: AppBar(title: const Text('کاریگر کی تفصیل')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: brandTeal.withOpacity(.12),
            child: const Icon(Icons.engineering, color: brandTeal, size: 42),
          ),
          const SizedBox(height: 12),
          Center(child: Text('${w['name'] ?? ''}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
          Center(child: Text('${w['skill'] ?? ''}', style: const TextStyle(color: brandTeal))),
          const Divider(height: 28),
          _line('شہر', w['city']),
          _line('ضلع', w['district']),
          _line('صوبہ', w['province']),
          _line('تجربہ', w['experience']),
          _line('مزدوری / فیس', w['fee']),
          _line('موبائل', w['phone']),
          _line('تفصیل', w['description']),
          const SizedBox(height: 18),
          const Text('کاریگر سے کام کی درخواست بھیجیں',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(controller: customer, decoration: const InputDecoration(labelText: 'آپ کا نام')),
          const SizedBox(height: 10),
          TextField(controller: phone, keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'آپ کا موبائل نمبر')),
          const SizedBox(height: 10),
          TextField(controller: address, decoration: const InputDecoration(labelText: 'کام کا پتہ')),
          const SizedBox(height: 10),
          TextField(controller: note, maxLines: 3,
              decoration: const InputDecoration(labelText: 'کام کی تفصیل')),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: sending ? null : book,
            child: Text(sending ? 'درخواست بھیجی جا رہی ہے...' : 'درخواست بھیجیں'),
          ),
        ],
      ),
    );
  }

  Widget _line(String label, dynamic value) {
    final text = (value ?? '').toString();
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 105, child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold))),
        Expanded(child: Text(text)),
      ]),
    );
  }
}
