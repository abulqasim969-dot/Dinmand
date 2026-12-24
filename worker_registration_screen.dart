import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/firestore_service.dart';

class WorkerRegistrationScreen extends StatefulWidget {
  const WorkerRegistrationScreen({super.key});

  @override
  State<WorkerRegistrationScreen> createState() => _WorkerRegistrationScreenState();
}

class _WorkerRegistrationScreenState extends State<WorkerRegistrationScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final whatsapp = TextEditingController();
  final province = TextEditingController();
  final district = TextEditingController();
  final city = TextEditingController();
  final experience = TextEditingController();
  final fee = TextEditingController();
  final description = TextEditingController();
  String skill = '';
  bool saving = false;

  @override
  void dispose() {
    for (final c in [name, phone, whatsapp, province, district, city, experience, fee, description]) {
      c.dispose();
    }
    super.dispose();
  }

  String? requiredText(String? value) =>
      value == null || value.trim().isEmpty ? 'یہ خانہ پُر کرنا ضروری ہے' : null;

  Future<void> submit() async {
    if (!formKey.currentState!.validate() || skill.isEmpty) {
      if (skill.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('براہِ کرم اپنا ہنر منتخب کریں')),
        );
      }
      return;
    }
    setState(() => saving = true);
    try {
      await FirestoreService.instance.registerWorker({
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'whatsapp': whatsapp.text.trim(),
        'province': province.text.trim(),
        'district': district.text.trim(),
        'city': city.text.trim(),
        'skill': skill,
        'experience': experience.text.trim(),
        'fee': fee.text.trim(),
        'description': description.text.trim(),
      });
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('اندراج موصول ہو گیا'),
          content: const Text('آپ کی معلومات ایڈمن کی منظوری کے بعد عوام کو دکھائی جائیں گی۔'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('ٹھیک ہے'))
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('اندراج محفوظ نہیں ہو سکا۔ انٹرنیٹ اور Firebase چیک کریں۔')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('کاریگر کا اندراج')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('اپنی درست معلومات درج کریں۔ آپ کا پروفائل منظوری کے بعد نظر آئے گا۔'),
            const SizedBox(height: 16),
            _field(name, 'پورا نام', validator: requiredText),
            _field(phone, 'موبائل نمبر', keyboard: TextInputType.phone, validator: requiredText),
            _field(whatsapp, 'واٹس ایپ نمبر (اختیاری)', keyboard: TextInputType.phone),
            _field(province, 'صوبہ', validator: requiredText),
            _field(district, 'ضلع', validator: requiredText),
            _field(city, 'شہر / علاقہ', validator: requiredText),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirestoreService.instance.activeCategories(),
              builder: (context, snapshot) {
                final items = snapshot.data?.docs ?? [];
                return DropdownButtonFormField<String>(
                  value: skill.isEmpty ? null : skill,
                  decoration: const InputDecoration(labelText: 'اپنا ہنر منتخب کریں'),
                  items: items.map((d) {
                    final n = (d.data()['name'] ?? '').toString();
                    return DropdownMenuItem(value: n, child: Text(n));
                  }).toList(),
                  onChanged: (v) => setState(() => skill = v ?? ''),
                  validator: (v) => v == null || v.isEmpty ? 'ہنر منتخب کریں' : null,
                );
              },
            ),
            const SizedBox(height: 12),
            _field(experience, 'تجربہ (مثلاً 5 سال)'),
            _field(fee, 'مزدوری / وزٹ فیس (اختیاری)'),
            _field(description, 'اپنے کام کی تفصیل', maxLines: 4),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: saving ? null : submit,
              child: saving
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: brandWhite, strokeWidth: 2))
                  : const Text('رجسٹریشن جمع کریں'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        validator: validator,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
