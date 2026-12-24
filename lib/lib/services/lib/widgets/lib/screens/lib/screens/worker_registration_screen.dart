import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../main.dart';
import '../services/firestore_service.dart';

class WorkerRegistrationScreen extends StatefulWidget {
  const WorkerRegistrationScreen({super.key});

  @override
  State<WorkerRegistrationScreen> createState() =>
      _WorkerRegistrationScreenState();
}

class _WorkerRegistrationScreenState
    extends State<WorkerRegistrationScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final districtController = TextEditingController();
  final experienceController = TextEditingController();
  final descriptionController = TextEditingController();

  String selectedSkill = '';
  bool submitting = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    cityController.dispose();
    districtController.dispose();
    experienceController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> submitRegistration() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedSkill.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('براہ کرم اپنا ہنر منتخب کریں۔'),
        ),
      );
      return;
    }

    setState(() => submitting = true);

    try {
      await FirestoreService.instance.registerWorker({
        'name': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'skill': selectedSkill,
        'city': cityController.text.trim(),
        'district': districtController.text.trim(),
        'experience': experienceController.text.trim(),
        'description': descriptionController.text.trim(),
      });

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('درخواست موصول ہوگئی'),
          content: const Text(
            'آپ کی رجسٹریشن درخواست جمع ہوگئی ہے۔ '
            'ایڈمن کی منظوری کے بعد آپ کا پروفائل نظر آئے گا۔',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('ٹھیک ہے'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('رجسٹریشن میں مسئلہ پیش آیا: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => submitting = false);
      }
    }
  }

  Widget buildField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: brandTeal),
          ),
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return 'یہ خانہ پُر کرنا ضروری ہے۔';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('کاریگر رجسٹریشن'),
      ),
      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: FirestoreService.instance.activeCategories(),
        builder: (context, snapshot) {
          final categories = <String>[];

          if (snapshot.hasData) {
            for (final doc in snapshot.data!.docs) {
              final name =
                  (doc.data()['name'] ?? '').toString();

              if (name.isNotEmpty) {
                categories.add(name);
              }
            }
          }

          if (selectedSkill.isNotEmpty &&
              !categories.contains(selectedSkill)) {
            selectedSkill = '';
          }

          return Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                const Text(
                  'اپنی معلومات درج کریں',
                  style: TextStyle(
                    color: brandTeal,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'آپ کی درخواست ایڈمن کی منظوری کے لیے بھیجی جائے گی۔',
                ),
                const SizedBox(height: 22),

                buildField('پورا نام', nameController),

                buildField(
                  'موبائل نمبر',
                  phoneController,
                  keyboardType: TextInputType.phone,
                ),

                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'اپنا ہنر منتخب کریں',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                DropdownButtonFormField<String>(
                  value: selectedSkill.isEmpty
                      ? null
                      : selectedSkill,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  hint: const Text('ہنر منتخب کریں'),
                  items: categories.map((category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedSkill = value ?? '';
                    });
                  },
                ),

                const SizedBox(height: 15),

                if (snapshot.hasError)
                  const Text(
                    'ہنر کی فہرست لوڈ نہیں ہو سکی۔',
                    style: TextStyle(color: brandTeal),
                  ),

                if (snapshot.hasData && categories.isEmpty)
                  const Text(
                    'ابھی کوئی ہنر شامل نہیں کیا گیا۔',
                  ),

                buildField('شہر', cityController),

                buildField('ضلع', districtController),

                buildField(
                  'کتنے سال کا تجربہ ہے؟',
                  experienceController,
                  keyboardType: TextInputType.number,
                ),

                buildField(
                  'اپنے کام کی مختصر تفصیل',
                  descriptionController,
                  maxLines: 4,
                  required: false,
                ),

                const SizedBox(height: 10),

                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed:
                        submitting ? null : submitRegistration,
                    icon: submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: brandWhite,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send),
                    label: Text(
                      submitting
                          ? 'درخواست بھیجی جا رہی ہے...'
                          : 'رجسٹریشن جمع کریں',
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
