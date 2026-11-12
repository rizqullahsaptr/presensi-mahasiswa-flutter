import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/class_provider.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/soft_icon_badge.dart';

class CreateClassScreen extends StatefulWidget {
  const CreateClassScreen({super.key});

  @override
  State<CreateClassScreen> createState() => _CreateClassScreenState();
}

class _CreateClassScreenState extends State<CreateClassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _course = TextEditingController();
  final _label = TextEditingController();
  final _semester = TextEditingController(text: 'Ganjil 2026/2027');
  final _description = TextEditingController();

  @override
  void dispose() {
    _course.dispose();
    _label.dispose();
    _semester.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final result = await context.read<LecturerClassProvider>().createClass(
      namaMataKuliah: _course.text,
      labelKelas: _label.text,
      semester: _semester.text,
      deskripsi: _description.text,
    );
    if (!mounted) return;
    if (result != null) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Kelas berhasil dibuat'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Bagikan kode ini kepada mahasiswa:'),
              const SizedBox(height: 12),
              SelectableText(
                result.joinCode,
                style: const TextStyle(
                  fontSize: 28,
                  letterSpacing: 5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Selesai'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LecturerClassProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Kelas')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Center(child: SoftIconBadge(icon: Icons.layers_outlined)),
              const SizedBox(height: 20),
              const Text(
                'Ruang belajar baru',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Siapkan kelas, lalu bagikan kode kepada mahasiswa.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 24),
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _course,
                      decoration: const InputDecoration(
                        labelText: 'Mata kuliah',
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _label,
                      decoration: const InputDecoration(
                        labelText: 'Kelas',
                        hintText: 'H',
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _semester,
                      decoration: const InputDecoration(labelText: 'Semester'),
                      validator: _required,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _description,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi (opsional)',
                      ),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed:
                          provider.operationState == ClassOperationState.loading
                          ? null
                          : _submit,
                      child:
                          provider.operationState == ClassOperationState.loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Buat Kelas'),
                    ),
                    if (provider.operationState ==
                        ClassOperationState.error) ...[
                      const SizedBox(height: 10),
                      Text(
                        provider.errorMessage ?? 'Kelas gagal dibuat.',
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Kolom ini wajib diisi.' : null;
}
