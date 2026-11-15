import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/attendance_model.dart';
import '../../models/class_member_model.dart';
import '../../models/class_model.dart';
import '../../models/session_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/session_provider.dart';
import '../../services/session_repository.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/session_week_picker.dart';
import 'class_recap_screen.dart';

class LecturerClassDetailScreen extends StatelessWidget {
  const LecturerClassDetailScreen({
    super.key,
    required this.classModel,
    this.initialTab = 0,
  });

  final ClassModel classModel;
  final int initialTab;

  static Route<void> route(
    BuildContext context, {
    required ClassModel classModel,
    int initialTab = 0,
  }) {
    final classes = context.read<LecturerClassProvider>();
    final sessions = context.read<LecturerSessionProvider>();
    return MaterialPageRoute<void>(
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: classes),
          ChangeNotifierProvider.value(value: sessions),
        ],
        child: LecturerClassDetailScreen(
          classModel: classModel,
          initialTab: initialTab,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(classModel.namaMataKuliah),
              Text(
                'Kelas ${classModel.labelKelas} • ${classModel.semester}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(88),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: SoftCard(
                padding: const EdgeInsets.all(5),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.navy,
                  splashBorderRadius: BorderRadius.circular(AppRadii.md),
                  splashFactory: InkRipple.splashFactory,
                  overlayColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.pressed) ||
                        states.contains(WidgetState.focused)) {
                      return AppColors.navy.withValues(alpha: .10);
                    }
                    return null;
                  }),
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.navyAccent, AppColors.navy],
                    ),
                  ),
                  tabs: const [
                    Tab(
                      icon: Icon(Icons.people_outline, size: 20),
                      text: 'Peserta',
                      height: 58,
                    ),
                    Tab(
                      icon: Icon(Icons.calendar_today_outlined, size: 20),
                      text: 'Pertemuan',
                      height: 58,
                    ),
                    Tab(
                      icon: Icon(Icons.analytics_outlined, size: 20),
                      text: 'Rekap',
                      height: 58,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _ParticipantsTab(classModel: classModel),
            _MeetingsTab(classModel: classModel),
            ClassRecapScreen(classModel: classModel, embedded: true),
          ],
        ),
      ),
    );
  }
}

class _ParticipantsTab extends StatefulWidget {
  const _ParticipantsTab({required this.classModel});

  final ClassModel classModel;

  @override
  State<_ParticipantsTab> createState() => _ParticipantsTabState();
}

class _ParticipantsTabState extends State<_ParticipantsTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.read<LecturerClassProvider>();
    return StreamBuilder<List<ClassMemberModel>>(
      stream: provider.watchMembers(widget.classModel.classId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Peserta gagal dimuat.'));
        }
        final members = (snapshot.data ?? const <ClassMemberModel>[]).where((
          member,
        ) {
          final needle = _query.toLowerCase();
          return member.nama.toLowerCase().contains(needle) ||
              member.identitas.toLowerCase().contains(needle);
        }).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            SoftCard(
              child: Row(
                children: [
                  const Icon(Icons.key_outlined, color: AppColors.navy),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kode gabung kelas',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                        SelectableText(
                          widget.classModel.joinCode,
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${snapshot.data?.where((item) => item.isActive).length ?? 0} aktif',
                    style: const TextStyle(
                      color: AppColors.navyAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: const InputDecoration(
                hintText: 'Cari nama atau NIM',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 14),
            if (members.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(
                  child: Text(
                    'Belum ada peserta yang cocok.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              )
            else
              ...members.map(
                (member) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.powderBlue,
                          child: Text(
                            _initial(member.nama),
                            style: const TextStyle(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                member.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                member.identitas,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: member.isActive,
                          onChanged: (active) => provider.setMemberActive(
                            classId: widget.classModel.classId,
                            studentId: member.studentId,
                            active: active,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MeetingsTab extends StatefulWidget {
  const _MeetingsTab({required this.classModel});

  final ClassModel classModel;

  @override
  State<_MeetingsTab> createState() => _MeetingsTabState();
}

class _MeetingsTabState extends State<_MeetingsTab> {
  DateTime? _selectedDate;
  late Stream<List<SessionModel>> _sessions;
  @override
  void initState() {
    super.initState();
    _sessions = context.read<LecturerSessionProvider>().watchClassSessions(
      widget.classModel.classId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SessionModel>>(
      stream: _sessions,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Pertemuan gagal dimuat.'));
        }
        final sessions = snapshot.data ?? const <SessionModel>[];
        final filtered = _selectedDate == null
            ? sessions
            : sessions
                  .where(
                    (session) => DateUtils.isSameDay(
                      DateTime.fromMillisecondsSinceEpoch(session.waktuDibuat),
                      _selectedDate,
                    ),
                  )
                  .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            SessionWeekPicker(
              anchor: sessions.isEmpty
                  ? DateTime.now()
                  : DateTime.fromMillisecondsSinceEpoch(
                      sessions.first.waktuDibuat,
                    ),
              selected: _selectedDate,
              onChanged: (date) => setState(() => _selectedDate = date),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Pertemuan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton.icon(
                  onPressed: () =>
                      _showCreateMeeting(context, widget.classModel),
                  icon: const Icon(Icons.add, size: 17),
                  label: const Text(
                    'Buat Pertemuan',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(
                  child: Text(
                    'Belum ada pertemuan pada tanggal ini.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              )
            else
              ...filtered.map(
                (session) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _MeetingCard(session: session),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MeetingCard extends StatelessWidget {
  const _MeetingCard({required this.session});

  final SessionModel session;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<LecturerSessionProvider>();
    return StreamBuilder<List<AttendanceEntry>>(
      stream: provider.watchSessionAttendance(session.sessionId),
      builder: (context, snapshot) {
        final entries = snapshot.data ?? const <AttendanceEntry>[];
        final hadir = entries.where((item) => item.status == 'Hadir').length;
        final fraction = entries.isEmpty ? 0.0 : hadir / entries.length;
        return SoftCard(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pertemuan ${session.nomorPertemuan ?? '-'}',
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          session.judulSesi,
                          style: const TextStyle(
                            color: AppColors.navyAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (session.informasiPertemuan.isNotEmpty)
                          Text(
                            session.informasiPertemuan,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  SoftCard(
                    padding: EdgeInsets.zero,
                    child: IconButton(
                      tooltip: 'Kelola Kehadiran',
                      onPressed: () => _showRoster(context, session),
                      icon: const Icon(
                        Icons.arrow_outward,
                        size: 18,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                ],
              ),
              if (session.isAktif) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.key_outlined,
                      size: 16,
                      color: AppColors.navy,
                    ),
                    const SizedBox(width: 6),
                    SelectableText(
                      session.kodePresensi,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  _StatusPill(active: session.isAktif),
                  const Spacer(),
                  Text(
                    '$hadir / ${entries.length} hadir',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: SizedBox(
                  height: 12,
                  child: Stack(
                    children: [
                      const ColoredBox(
                        color: AppColors.powderBlue,
                        child: SizedBox.expand(),
                      ),
                      FractionallySizedBox(
                        heightFactor: 1,
                        widthFactor: fraction,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.progressStart,
                                AppColors.progressMiddle,
                                AppColors.progressEnd,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: SoftCard(
                  padding: EdgeInsets.zero,
                  child: TextButton.icon(
                    onPressed: () => session.isAktif
                        ? _close(context, provider)
                        : _open(context, provider),
                    icon: Icon(
                      session.isAktif
                          ? Icons.stop_circle_outlined
                          : Icons.play_arrow_rounded,
                      size: 16,
                    ),
                    label: Text(
                      session.isAktif ? 'Tutup Sesi' : 'Buka Sesi',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _open(
    BuildContext context,
    LecturerSessionProvider provider,
  ) async {
    final result = await provider.openClassSession(session.sessionId);
    if (!context.mounted) return;
    final message = switch (result) {
      OpenSessionResult.opened ||
      OpenSessionResult.reopened => 'Sesi berhasil dibuka.',
      OpenSessionResult.classAlreadyHasActiveSession =>
        'Tutup sesi aktif lain di kelas ini terlebih dahulu.',
      OpenSessionResult.noParticipants =>
        'Tambahkan peserta aktif sebelum membuka sesi.',
      null => provider.errorMessage ?? 'Sesi gagal dibuka.',
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _close(
    BuildContext context,
    LecturerSessionProvider provider,
  ) async {
    final success = await provider.closeClassSession(session.sessionId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Sesi ditutup.' : provider.errorMessage ?? 'Gagal.',
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: active ? AppColors.powderBlue : AppColors.background,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          active ? Icons.sensors : Icons.lock_outline,
          size: 13,
          color: AppColors.navyAccent,
        ),
        const SizedBox(width: 5),
        Text(
          active ? 'Sesi aktif' : 'Ditutup',
          style: TextStyle(
            color: active ? AppColors.navyAccent : AppColors.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

Future<void> _showCreateMeeting(
  BuildContext context,
  ClassModel classModel,
) async {
  final provider = context.read<LecturerSessionProvider>();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => ChangeNotifierProvider.value(
      value: provider,
      child: _CreateMeetingSheet(classModel: classModel),
    ),
  );
}

class _CreateMeetingSheet extends StatefulWidget {
  const _CreateMeetingSheet({required this.classModel});

  final ClassModel classModel;

  @override
  State<_CreateMeetingSheet> createState() => _CreateMeetingSheetState();
}

class _CreateMeetingSheetState extends State<_CreateMeetingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _title = TextEditingController();
  final _information = TextEditingController();

  @override
  void dispose() {
    _number.dispose();
    _title.dispose();
    _information.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final result = await context
        .read<LecturerSessionProvider>()
        .createClassSession(
          classId: widget.classModel.classId,
          nomorPertemuan: int.parse(_number.text),
          judulSesi: _title.text.trim(),
          informasiPertemuan: _information.text.trim(),
        );
    if (!mounted) return;
    if (result != null) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LecturerSessionProvider>();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Buat Pertemuan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _number,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Pertemuan ke-'),
                validator: (value) {
                  final number = int.tryParse(value ?? '');
                  return number == null || number <= 0
                      ? 'Masukkan nomor pertemuan yang valid.'
                      : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Judul'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Judul wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _information,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Informasi (opsional)',
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: provider.actionState == SessionActionState.loading
                    ? null
                    : _submit,
                child: const Text('Simpan Pertemuan'),
              ),
              if (provider.actionState ==
                  SessionActionState.recoverableError) ...[
                const SizedBox(height: 8),
                Text(
                  provider.errorMessage ?? 'Pertemuan gagal dibuat.',
                  style: const TextStyle(color: AppColors.danger),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showRoster(BuildContext context, SessionModel session) async {
  final provider = context.read<LecturerSessionProvider>();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => ChangeNotifierProvider.value(
      value: provider,
      child: _SessionRosterSheet(session: session),
    ),
  );
}

class _SessionRosterSheet extends StatelessWidget {
  const _SessionRosterSheet({required this.session});

  final SessionModel session;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<LecturerSessionProvider>();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .72,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Kehadiran • Pertemuan ${session.nomorPertemuan ?? '-'}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<AttendanceEntry>>(
                stream: provider.watchSessionAttendance(session.sessionId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final entries = snapshot.data!;
                  if (entries.isEmpty) {
                    return const Center(child: Text('Belum ada peserta.'));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(entry.nama),
                        subtitle: Text(entry.identitas),
                        trailing: _AttendanceStatusMenu(
                          status: _editableStatus(entry.status),
                          studentName: entry.nama,
                          onChanged: (status) {
                            provider.correctAttendance(
                              sessionId: session.sessionId,
                              studentId: entry.studentId,
                              status: status,
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceStatusMenu extends StatelessWidget {
  const _AttendanceStatusMenu({
    required this.status,
    required this.studentName,
    required this.onChanged,
  });

  final String status;
  final String studentName;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    clipBehavior: Clip.antiAlias,
    crossAxisUnconstrained: false,
    alignmentOffset: const Offset(-128, 4),
    style: MenuStyle(
      alignment: Alignment.bottomRight,
      fixedSize: const WidgetStatePropertyAll(Size.fromWidth(128)),
      backgroundColor: const WidgetStatePropertyAll(AppColors.surface),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
    ),
    menuChildren: [
      for (final option in const ['Hadir', 'Izin', 'Sakit', 'Alpha'])
        MenuItemButton(
          onPressed: () => onChanged(option),
          clipBehavior: Clip.antiAlias,
          style: MenuItemButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            foregroundColor: AppColors.navy,
            backgroundColor: option == status
                ? AppColors.powderBlue
                : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
          ),
          trailingIcon: option == status
              ? const Icon(Icons.check_rounded, size: 18)
              : const SizedBox(width: 18),
          child: Text(option),
        ),
    ],
    builder: (context, controller, child) => TextButton(
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
      style: TextButton.styleFrom(
        backgroundColor: AppColors.powderBlue,
        foregroundColor: AppColors.navy,
        minimumSize: const Size(100, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      child: Semantics(
        label: 'Ubah status $studentName',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(status),
            const SizedBox(width: 6),
            const Icon(Icons.expand_more_rounded, size: 18),
          ],
        ),
      ),
    ),
  );
}

String _editableStatus(String value) =>
    const {'Hadir', 'Izin', 'Sakit', 'Alpha'}.contains(value) ? value : 'Alpha';

String _initial(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
}
