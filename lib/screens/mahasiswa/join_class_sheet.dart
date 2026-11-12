import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/class_provider.dart';
import '../../theme/app_tokens.dart';

class JoinClassSheet extends StatefulWidget {
  const JoinClassSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
    ),
    builder: (_) => ChangeNotifierProvider.value(
      value: context.read<StudentClassProvider>(),
      child: const JoinClassSheet(),
    ),
  );

  @override
  State<JoinClassSheet> createState() => _JoinClassSheetState();
}

class _JoinClassSheetState extends State<JoinClassSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (_controller.text.trim().length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kode kelas harus 6 karakter.')),
      );
      return;
    }
    await context.read<StudentClassProvider>().joinClass(_controller.text);
    if (!mounted) return;
    final state = context.read<StudentClassProvider>().joinState;
    final message = switch (state) {
      StudentJoinState.joined => 'Berhasil bergabung ke kelas.',
      StudentJoinState.reactivated => 'Keanggotaan kelas diaktifkan kembali.',
      StudentJoinState.alreadyMember => 'Kamu sudah menjadi anggota kelas ini.',
      StudentJoinState.invalidCode => 'Kode kelas tidak ditemukan.',
      StudentJoinState.classArchived => 'Kelas ini sudah diarsipkan.',
      StudentJoinState.error => 'Gagal bergabung. Periksa koneksi.',
      _ => null,
    };
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
    if (state == StudentJoinState.joined ||
        state == StudentJoinState.reactivated ||
        state == StudentJoinState.alreadyMember) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentClassProvider>();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Gabung kelas',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Masukkan kode 6 karakter dari dosen.',
            style: TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: 6,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Kode kelas',
              hintText: 'ABC123',
              counterText: '',
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: provider.joinState == StudentJoinState.loading
                ? null
                : _join,
            child: provider.joinState == StudentJoinState.loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Gabung'),
          ),
        ],
      ),
    );
  }
}
