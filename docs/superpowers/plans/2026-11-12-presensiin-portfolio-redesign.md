# PresensiIN Portfolio Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Mengembangkan PresensiIN dari aplikasi sesi global menjadi aplikasi presensi berbasis kelas yang aman, teruji, dan memakai UI navy yang telah disetujui untuk UAS serta portofolio.

**Architecture:** Pertahankan Flutter, Provider, Firebase Authentication, dan Firebase Realtime Database. Tambahkan domain kelas dan indeks denormalisasi yang divalidasi rules; snapshot peserta menjadi sumber kelayakan sesi, sedangkan UI membaca repository melalui provider agar dapat diuji tanpa Firebase nyata. Data lama tetap dikenali melalui `SessionModel.isLegacy` dan hanya ditampilkan sebagai arsip baca-saja.

**Tech Stack:** Flutter/Dart 3.13+, Material 3, Provider 6, Firebase Core/Auth/Realtime Database, Flutter Test, Firebase Realtime Database Emulator, Node test runner.

**Spec:** `docs/superpowers/specs/2026-11-12-presensiin-portfolio-redesign-design.md`

**Visual reference:** `docs/assets/presensiin-ui-approved-2026-11-12.png`

## Global Constraints

- Jangan menghapus, me-reset, atau melakukan seed ulang database Firebase utama.
- Jangan memasukkan password, API key, token, cookie, atau kredensial ke source, dokumentasi, log, dan test fixture.
- Tetap memakai Flutter + Realtime Database tanpa Cloud Functions dan tanpa dependency UI baru.
- Satu kelas hanya boleh memiliki satu sesi aktif; sesi yang dibuka ulang mempertahankan snapshot peserta awal.
- Peserta yang bergabung setelah sesi dibuka baru berlaku pada sesi berikutnya.
- Sesi lama tanpa `classId` tetap terbaca tetapi tidak dapat dibuka kembali, menerima presensi, atau dikoreksi dari UI baru.
- Palet utama: navy `#18334F`, navy aksen `#244E73`, medium blue `#5E8FB5`, powder blue `#E8EFF6`, latar `#F7F8FA`, teks `#17212B`; jangan gunakan aksen hijau.
- Progress fill memakai `LinearGradient` matte kiri-ke-kanan `#18334F`, `#3F6F96`, `#6EA5D0`; unfilled track tetap powder gray dan panjang fill berasal dari persentase data nyata.
- Beranda mahasiswa tidak menampilkan jam/tanggal besar atau tombol status; `Aktivitas terakhir` hanya membuka Riwayat.
- Avatar memakai inisial pengguna, bukan foto placeholder dari mockup.
- Pertahankan metode publik lama sampai seluruh pemanggil UI sudah dimigrasikan; hapus hanya setelah regression test lulus.
- Kerjakan di worktree/branch terisolasi dan pertahankan versi lama sampai paket baru terverifikasi.

## Review Focus

1. Kode kelas dipakai dua kali atau mahasiswa yang dikeluarkan bergabung kembali: hasil harus idempoten, tidak menggandakan membership, dan mengaktifkan ulang status.
2. Dua dosen mengklaim kode yang sama atau dua sesi dibuka bersamaan: indeks kode harus mencegah collision dan satu kelas tetap hanya memiliki satu sesi aktif.
3. Mahasiswa bergabung setelah sesi dibuka: ia boleh melihat kelas tetapi tidak masuk snapshot dan tidak boleh presensi pada sesi tersebut.
4. Sesi ditutup lalu dibuka kembali: snapshot, riwayat, dan kelayakan peserta harus tetap sama; indeks sesi aktif harus dibersihkan/dibuat ulang tanpa stale entry.
5. Timeout, data indeks stale, atau record legacy tanpa field baru: UI harus menampilkan state yang dapat dipahami dan tidak crash/berputar selamanya.

---

### Task 1: Safe Baseline and Approved Design Contract

**Files:**
- Create in implementation worktree: `docs/superpowers/specs/2026-11-12-presensiin-portfolio-redesign-design.md`
- Create in implementation worktree: `docs/superpowers/plans/2026-11-12-presensiin-portfolio-redesign.md`
- Create in implementation worktree: `docs/assets/presensiin-ui-approved-2026-11-12.png`
- Create: `docs/qa/baseline-2026-11-12.md`

**Interfaces:**
- Consumes: existing Git repository, existing Flutter tests, `database.rules.json`, and `test_rules` runner.
- Produces: isolated implementation branch/worktree, recorded baseline, and versioned product/UI contract used by every later task.

- [ ] **Step 1: Create an isolated worktree**

Use `superpowers:using-git-worktrees` against the course repository. Name the branch `feat/presensiin-portfolio-redesign`; do not modify the main checkout.

- [ ] **Step 2: Copy the approved spec, plan, and visual reference into the worktree**

Copy from the Codex planning copy into the same repo-relative paths listed above. Verify the PNG SHA-256 matches the planning copy.

- [ ] **Step 3: Run the existing Flutter baseline**

Run:

```powershell
flutter pub get
flutter analyze
flutter test
```

Expected: dependency resolution succeeds; record every pre-existing warning or failure exactly rather than labeling it as a new regression.

- [ ] **Step 4: Run the existing security-rules baseline**

Run:

```powershell
Push-Location test_rules
npm test
Pop-Location
```

Expected: the existing 38 rules scenarios finish with zero failures.

- [ ] **Step 5: Write the baseline record**

In `docs/qa/baseline-2026-11-12.md`, record commit hash, Flutter/Dart versions, commands, pass/fail counts, and known environment issues. Do not claim emulator/manual tests that were not run.

- [ ] **Step 6: Commit**

```powershell
git add docs
git commit -m "docs: lock PresensiIN redesign specification"
```

---

### Task 2: Domain Models and Repository Contracts

**Files:**
- Create: `lib/models/class_model.dart`
- Create: `lib/models/class_member_model.dart`
- Create: `lib/models/session_participant_model.dart`
- Create: `lib/models/attendance_summary.dart`
- Create: `lib/services/class_repository.dart`
- Create: `lib/services/session_repository.dart`
- Modify: `lib/models/session_model.dart`
- Modify: `lib/models/attendance_model.dart`
- Test: `test/domain_models_test.dart`

**Interfaces:**
- Consumes: existing `UserModel`, `SessionModel`, and `AttendanceModel` conventions.
- Produces: `ClassModel`, `ClassMemberModel`, `SessionParticipantModel`, `AttendanceSummary`, `ClassRepository`, and `SessionRepository`; all data/provider tasks use these exact types.

- [ ] **Step 1: Write failing parsing and legacy tests**

Add tests named:

```dart
test('ClassModel round-trips every persisted field', () { /* assert exact map */ });
test('SessionModel without classId is legacy', () { /* expect(isLegacy, true) */ });
test('SessionModel with classId and nomorPertemuan is not legacy', () { /* false */ });
test('active session without record resolves to Belum presensi', () {});
test('closed session without record resolves to Alpha', () {});
test('AttendanceSummary calculates exact counts and percentage', () {});
```

- [ ] **Step 2: Run the model tests and verify failure**

Run: `flutter test test/domain_models_test.dart`

Expected: FAIL because the new models/resolver do not exist.

- [ ] **Step 3: Implement immutable domain models**

Implement:

```dart
class ClassModel { /* id, lecturerId, namaMataKuliah, labelKelas, semester,
  deskripsi, joinCode, status, createdAt, updatedAt, activeSessionId */ }

class ClassMemberModel { /* classId, studentId, nama, identitas, joinedAt, status */ }
class SessionParticipantModel { /* sessionId, studentId, nama, identitas, includedAt */ }
class AttendanceSummary { /* hadir, izin, sakit, alpha, total, attendanceRate */ }
```

Each type must expose `fromMap` and `toMap`; persisted status values remain Indonesian values already used by the project.

- [ ] **Step 4: Extend session and attendance semantics**

Add nullable `classId` and `nomorPertemuan` to `SessionModel`, plus `bool get isLegacy => classId == null || classId!.isEmpty`. Add a pure resolver:

```dart
String resolveDisplayStatus({
  required bool sessionActive,
  required AttendanceModel? attendance,
});
```

Return stored status when a record exists, `Belum presensi` when active without a record, and `Alpha` when closed without a record.

- [ ] **Step 5: Define repository contracts**

`ClassRepository` must define:

```dart
Stream<List<ClassModel>> watchLecturerClasses(String lecturerId);
Stream<List<ClassModel>> watchStudentClasses(String studentId);
Stream<List<ClassMemberModel>> watchMembers(String classId);
Future<ClassModel> createClass({required String lecturerId, required String namaMataKuliah, required String labelKelas, required String semester, String deskripsi = ''});
Future<JoinClassResult> joinClass({required UserModel student, required String code});
Future<void> setMemberActive({required String lecturerId, required String classId, required String studentId, required bool active});
```

`JoinClassResult` values: `joined`, `reactivated`, `alreadyMember`, `invalidCode`, `classArchived`.

`SessionRepository` must preserve the existing read methods and add class-aware create/open/close, active-session lookup, roster, recap, and attendance methods used in Task 4.

- [ ] **Step 6: Run tests and full analysis**

Run:

```powershell
dart format lib/models lib/services/class_repository.dart lib/services/session_repository.dart test/domain_models_test.dart
flutter test test/domain_models_test.dart
flutter analyze
```

Expected: model tests PASS and no new analyzer errors.

- [ ] **Step 7: Commit**

```powershell
git add lib/models lib/services/class_repository.dart lib/services/session_repository.dart test/domain_models_test.dart
git commit -m "feat: define class attendance domain"
```

---

### Task 3: Realtime Database Schema and Security Rules

**Files:**
- Modify: `database.rules.json`
- Create: `test_rules/class_rules.test.js`
- Modify: `test_rules/test_runner.js`
- Modify: `FIREBASE_SETUP.md`

**Interfaces:**
- Consumes: paths and models from Task 2.
- Produces: authorized paths `classes`, `classJoinCodes`, `classMembers`, `sessionParticipants`, `activeSessionCodes`, plus user indexes `classIds`, `participantSessionIds`, and `activeSessionIds`.

- [ ] **Step 1: Extend the test runner for two suites**

Change the Node invocation to run `rules.test.js` and `class_rules.test.js` with `--test-concurrency=1`, preserving the existing emulator lifecycle.

- [ ] **Step 2: Write failing class and membership rules tests**

Cover exact assertions:

- lecturer creates/reads/updates only own class;
- student reads class only after active membership;
- exact `classJoinCodes/{code}` lookup succeeds but parent enumeration fails;
- first join succeeds, duplicate join is idempotent, inactive membership may reactivate;
- student cannot write another student's membership or role;
- lecturer owner can deactivate membership, other lecturer cannot;
- late join does not create `sessionParticipants` or `activeSessionIds`.

- [ ] **Step 3: Write failing session snapshot and collision tests**

Cover Review Focus items 2–4:

- only owner writes a snapshot and participant indexes;
- attendance write requires an active session and matching participant snapshot;
- outsider with a valid attendance code cannot read the session or write attendance;
- active code index cannot be overwritten by a different session;
- `classes/{classId}/activeSessionId` cannot point to another lecturer's session;
- close removes active code/index writes; reopen uses existing participant set;
- correction is allowed only for owner and snapshotted student.

- [ ] **Step 4: Run rules tests and verify failure**

Run:

```powershell
Push-Location test_rules
npm test
Pop-Location
```

Expected: new scenarios FAIL against the old rules while all old scenarios still run.

- [ ] **Step 5: Implement least-privilege rules**

Add validation for all new nodes and exact-match indexes. Preserve self-profile reads. New sessions require `classId` and `nomorPertemuan`; existing sessions without them remain readable under the legacy rules but are not writable through the new flow.

- [ ] **Step 6: Update Firebase setup documentation**

Document the new paths, indexes, rules deployment command, and emulator-test command. Do not include live credentials or seed commands for the primary database.

- [ ] **Step 7: Run both rule suites**

Run: `Push-Location test_rules; npm test; Pop-Location`

Expected: all 38 existing scenarios and every new scenario PASS with zero failures.

- [ ] **Step 8: Commit**

```powershell
git add database.rules.json test_rules FIREBASE_SETUP.md
git commit -m "feat: secure classes and session membership"
```

---

### Task 4: Class Data Layer and Providers

**Files:**
- Create: `lib/services/class_service.dart`
- Create: `lib/providers/class_provider.dart`
- Modify: `lib/utils/code_generator.dart`
- Test: `test/class_provider_test.dart`
- Test: `test/code_generator_test.dart`

**Interfaces:**
- Consumes: `ClassRepository` and class models from Task 2; authorized paths from Task 3.
- Produces: `ClassService implements ClassRepository`, `LecturerClassProvider`, and `StudentClassProvider` for the two role shells.

- [ ] **Step 1: Write failing code and provider tests**

Tests must assert:

```dart
test('generated codes are six uppercase alphanumeric characters', () {});
test('create class exposes loading success and error states', () {});
test('join maps all JoinClassResult values to distinct UI states', () {});
test('joining twice does not append a duplicate class', () {});
test('reactivation replaces inactive membership state', () {});
test('stream error is not displayed as an empty class list', () {});
```

Use a `FakeClassRepository`; no Firebase initialization in widget/unit tests.

- [ ] **Step 2: Run tests and verify failure**

Run: `flutter test test/code_generator_test.dart test/class_provider_test.dart`

Expected: FAIL because the service/providers do not exist.

- [ ] **Step 3: Implement collision-aware class creation**

`ClassService.createClass` must allocate a push ID, generate a six-character code, claim `classJoinCodes/{code}` transactionally, retry a bounded number of times on collision, then write class and owner indexes. If class creation fails after a claim, remove only the claim whose value still equals that class ID.

- [ ] **Step 4: Implement idempotent join/reactivation**

Read `classJoinCodes/{normalizedCode}`, validate active class, then issue one multi-path update for `classMembers/{classId}/{studentId}` and `users/{studentId}/classIds/{classId}`. Preserve original `joinedAt` for an already-active member; update status to active for reactivation.

- [ ] **Step 5: Implement role-specific providers**

Providers expose immutable lists plus explicit `loading`, `error`, and last-operation result. A failed stream must retain error state rather than masquerading as an empty list.

- [ ] **Step 6: Run focused and full Flutter tests**

Run:

```powershell
dart format lib/services/class_service.dart lib/providers/class_provider.dart lib/utils/code_generator.dart test
flutter test test/code_generator_test.dart test/class_provider_test.dart
flutter test
flutter analyze
```

Expected: focused and existing tests PASS; no new analyzer errors.

- [ ] **Step 7: Commit**

```powershell
git add lib/services/class_service.dart lib/providers/class_provider.dart lib/utils/code_generator.dart test
git commit -m "feat: add class membership data layer"
```

---

### Task 5: Class-Aware Sessions, Attendance, and Recap

**Files:**
- Modify: `lib/services/session_service.dart`
- Modify: `lib/providers/session_provider.dart`
- Modify: `lib/models/session_model.dart`
- Modify: `lib/models/attendance_model.dart`
- Test: `test/session_class_flow_test.dart`
- Test: `test/attendance_recap_test.dart`

**Interfaces:**
- Consumes: `SessionRepository`, class/member models, and rules paths from Tasks 2–3.
- Produces: class session lifecycle, participant snapshots, active-session indexes, membership-enforced attendance, derived Alpha, and class recap data.

- [ ] **Step 1: Write failing repository/provider tests**

Use a fake repository to test:

- create session requires `classId` and positive `nomorPertemuan`;
- a second active session returns `classAlreadyHasActiveSession`;
- no active members returns `noParticipants` without opening;
- late member is excluded from an existing snapshot;
- reopen reuses the original snapshot;
- close clears every participant `activeSessionIds` entry;
- outsider maps to `bukanPeserta`;
- duplicate attendance maps to `sudahPresensi`;
- timeout/stale index maps to an explicit recoverable error;
- recap derives `Alpha` only for closed sessions and calculates exact totals.

- [ ] **Step 2: Run focused tests and verify failure**

Run: `flutter test test/session_class_flow_test.dart test/attendance_recap_test.dart`

Expected: FAIL because class-aware methods/results are missing.

- [ ] **Step 3: Implement class session creation and opening**

Add:

```dart
Future<SessionModel> createClassSession({required String lecturerId, required String classId, required int nomorPertemuan, required String judulSesi, String informasiPertemuan = ''});
Future<OpenSessionResult> openClassSession({required String lecturerId, required String sessionId});
Future<void> closeClassSession({required String lecturerId, required String sessionId});
```

Opening claims the class's `activeSessionId`, claims `activeSessionCodes/{code}`, snapshots active members only when no snapshot exists, and writes `participantSessionIds` plus `activeSessionIds`. On a partial failure, release only claims still owned by that session.

- [ ] **Step 4: Implement safe lookup and attendance**

Normalize the input code, read `activeSessionCodes/{code}`, then read the session and participant record. Add `bukan_peserta` to provider status mapping. Attendance remains a transaction that refuses an existing record.

- [ ] **Step 5: Implement roster, recent activity, history, and recap**

Roster reads `sessionParticipants`, not all users. Student history starts from `participantSessionIds`, includes legacy `attendanceSessionIds`, derives display Alpha for closed snapshot sessions, and exposes the newest item for `Aktivitas terakhir`. Recap uses the same resolver so lecturer/student views cannot disagree.

- [ ] **Step 6: Preserve legacy read adapters**

Keep current read APIs as adapters while existing screens still compile. Reject open/close/correction for `session.isLegacy` in the new provider API.

- [ ] **Step 7: Run data-layer verification**

Run:

```powershell
dart format lib/services/session_service.dart lib/providers/session_provider.dart lib/models test
flutter test test/session_class_flow_test.dart test/attendance_recap_test.dart
flutter test
flutter analyze
Push-Location test_rules
npm test
Pop-Location
```

Expected: all suites PASS with zero new warnings/errors.

- [ ] **Step 8: Commit**

```powershell
git add lib test
git commit -m "feat: link attendance sessions to classes"
```

---

### Task 6: Navy Design System and Role Shells

**Files:**
- Create: `lib/theme/app_tokens.dart`
- Modify: `lib/theme/app_theme.dart`
- Create: `lib/widgets/soft_card.dart`
- Create: `lib/widgets/floating_nav_bar.dart`
- Create: `lib/widgets/initials_avatar.dart`
- Create: `lib/widgets/async_state_view.dart`
- Create: `lib/widgets/attendance_code_control.dart`
- Create: `lib/widgets/recent_activity_card.dart`
- Modify: `lib/screens/auth/login_screen.dart`
- Modify: `lib/screens/mahasiswa/mahasiswa_shell.dart`
- Modify: `lib/screens/dosen/dosen_shell.dart`
- Modify: `lib/main.dart`
- Test: `test/design_system_widget_test.dart`
- Test: `test/shell_navigation_test.dart`

**Interfaces:**
- Consumes: approved visual reference and providers from Tasks 4–5.
- Produces: shared tokens/components and three-tab shells used by all new screens.

- [ ] **Step 1: Write failing token and widget tests**

Assert exact palette values, 48 dp minimum primary action height, floating navigation with three destinations, initials instead of image avatar, and absence of `Keluar` as a bottom-nav destination.

- [ ] **Step 2: Write failing layout tests**

Pump at `360x640`, `412x915`, and with a simulated 300 dp keyboard inset. Assert no Flutter overflow exceptions for login, the attendance control, and both role shells.

- [ ] **Step 3: Run tests and verify failure**

Run: `flutter test test/design_system_widget_test.dart test/shell_navigation_test.dart`

Expected: FAIL against the old blue theme and navigation.

- [ ] **Step 4: Implement tokens and shared components**

Use standard Flutter/Material icons and default bundled typography. Build concentric rings from `DecoratedBox`/`Container` and subtle `BoxShadow`; do not introduce an image or UI dependency. `RecentActivityCard.onTap` navigates only to Riwayat.

- [ ] **Step 5: Replace role navigation**

Mahasiswa destinations: Beranda, Kelas, Riwayat. Dosen destinations: Beranda, Kelas, Rekap. Move profile/logout to the initials-avatar menu and retain logout confirmation.

- [ ] **Step 6: Restyle login without changing auth behavior**

Apply off-white/navy tokens, soft input surfaces, explicit loading/error states, and keyboard-safe scrolling. Preserve email/password and role routing.

- [ ] **Step 7: Run focused and regression tests**

Run:

```powershell
dart format lib/theme lib/widgets lib/screens/auth lib/screens/mahasiswa/mahasiswa_shell.dart lib/screens/dosen/dosen_shell.dart
flutter test test/design_system_widget_test.dart test/shell_navigation_test.dart
flutter test
flutter analyze
```

Expected: PASS and no overflow exceptions.

- [ ] **Step 8: Commit**

```powershell
git add lib test
git commit -m "feat: add PresensiIN navy design system"
```

---

### Task 7: Student Class and Attendance Experience

**Files:**
- Create: `lib/screens/mahasiswa/class_list_screen.dart`
- Create: `lib/screens/mahasiswa/class_detail_screen.dart`
- Create: `lib/screens/mahasiswa/join_class_sheet.dart`
- Modify: `lib/screens/mahasiswa/dashboard_mahasiswa_screen.dart`
- Modify: `lib/screens/mahasiswa/detail_sesi_mahasiswa_screen.dart`
- Modify: `lib/screens/mahasiswa/riwayat_screen.dart`
- Modify: `lib/screens/mahasiswa/mahasiswa_shell.dart`
- Test: `test/student_flow_widget_test.dart`
- Modify: `test/ui_capture_test.dart`

**Interfaces:**
- Consumes: `StudentClassProvider`, student session provider, and shared widgets.
- Produces: approved student dashboard, Kelas Saya/join/detail flow, membership-enforced presensi, filtered history, and UI capture fixtures.

- [ ] **Step 1: Write failing student flow tests**

Test these visible behaviors:

- Beranda has no large clock/date and no Hadir/Izin/Alpha action row;
- code control renders six input slots and navigates only after a valid eligible session;
- `Aktivitas terakhir` shows the newest real record and opens Riwayat;
- no activity displays an explicit empty message;
- valid class code joins once; duplicate and reactivation use distinct messages;
- class list error is not shown as empty;
- outsider code shows `Kamu bukan peserta sesi ini`;
- status summary/filter exists on Riwayat, not Beranda;
- closed or duplicate attendance shows the specific next action.

- [ ] **Step 2: Run tests and verify failure**

Run: `flutter test test/student_flow_widget_test.dart`

Expected: FAIL because the screens/behaviors are not implemented.

- [ ] **Step 3: Implement Kelas Saya and join flow**

Use low-height soft cards with course name, class/semester, and real attendance progress. `JoinClassSheet` normalizes six-character input and maps every `JoinClassResult` to specific Indonesian feedback.

- [ ] **Step 4: Implement the approved dashboard**

Match `docs/assets/presensiin-ui-approved-2026-11-12.png`: greeting with initials avatar, eligible active-session card, concentric code control, compact recent activity card, and floating navigation. Do not render sample/mock values when provider data is absent.

- [ ] **Step 5: Implement detail and history states**

Detail session confirms class, meeting, eligibility, and state before writing attendance. Riwayat includes class/status filters and distinguishes `Belum presensi`, stored statuses, derived Alpha, legacy records, loading, timeout, and empty state.

- [ ] **Step 6: Update deterministic UI captures**

Replace old capture fixtures with fake repository data labeled as synthetic test fixtures. Capture at least dashboard populated/empty, class list, detail session, attendance success, and history.

- [ ] **Step 7: Run student and full tests**

Run:

```powershell
dart format lib/screens/mahasiswa test/student_flow_widget_test.dart test/ui_capture_test.dart
flutter test test/student_flow_widget_test.dart test/ui_capture_test.dart
flutter test
flutter analyze
```

Expected: PASS with no overflow or fake production values.

- [ ] **Step 8: Commit**

```powershell
git add lib/screens/mahasiswa test
git commit -m "feat: build student class attendance flow"
```

---

### Task 8: Lecturer Class, Session, Participant, and Recap Experience

**Files:**
- Create: `lib/screens/dosen/class_list_screen.dart`
- Create: `lib/screens/dosen/create_class_screen.dart`
- Create: `lib/screens/dosen/class_detail_screen.dart`
- Create: `lib/screens/dosen/class_recap_screen.dart`
- Create: `lib/screens/dosen/legacy_session_archive_screen.dart`
- Modify: `lib/screens/dosen/dashboard_dosen_screen.dart`
- Modify: `lib/screens/dosen/buat_sesi_screen.dart`
- Modify: `lib/screens/dosen/daftar_sesi_screen.dart`
- Modify: `lib/screens/dosen/detail_sesi_dosen_screen.dart`
- Modify: `lib/screens/dosen/dosen_shell.dart`
- Test: `test/lecturer_flow_widget_test.dart`
- Modify: `test/ui_capture_test.dart`

**Interfaces:**
- Consumes: `LecturerClassProvider`, class-aware session provider, recap types, and shared design system.
- Produces: complete lecturer path from creating a class through recap/correction plus read-only legacy archive.

- [ ] **Step 1: Write failing lecturer flow tests**

Test:

- create-class validation and copyable six-character join code;
- only owned classes appear;
- detail tabs show Participants, Meetings, and Recap;
- deactivated member remains in past session recap but not future snapshots;
- opening a second active session shows a specific conflict;
- no-participant class cannot open a session;
- active roster displays `Belum presensi`, closed roster derives Alpha;
- correction updates the visible recap;
- search filters participant name/NIM;
- legacy archive has no open/close/correct buttons.

- [ ] **Step 2: Run tests and verify failure**

Run: `flutter test test/lecturer_flow_widget_test.dart`

Expected: FAIL because lecturer class screens do not exist.

- [ ] **Step 3: Implement class management**

Create/edit fields follow the spec; class cards display only real state. Detail tabs use the approved compact geometry and preserve one dominant action per screen.

- [ ] **Step 4: Migrate session management into class detail**

`BuatSesiScreen` requires `classId` and `nomorPertemuan`. The active-session card uses blue progress, powder status chip, and explicit close/reopen confirmation while preserving the original snapshot.

- [ ] **Step 5: Implement participants, correction, and recap**

Roster comes from snapshots/memberships, never from the global users collection. Corrections use the existing four statuses and refresh the same recap resolver used by student history.

- [ ] **Step 6: Implement legacy archive**

Show legacy title, information, status, and timestamp with a `Sesi lama` label. Do not expose mutations; explain that the record is preserved from the previous version.

- [ ] **Step 7: Run lecturer, capture, and full tests**

Run:

```powershell
dart format lib/screens/dosen test/lecturer_flow_widget_test.dart test/ui_capture_test.dart
flutter test test/lecturer_flow_widget_test.dart test/ui_capture_test.dart
flutter test
flutter analyze
```

Expected: PASS and no access to a global all-student roster in new flows.

- [ ] **Step 8: Commit**

```powershell
git add lib/screens/dosen test
git commit -m "feat: build lecturer class and recap flow"
```

---

### Task 9: End-to-End Regression, Release Evidence, and APK

**Files:**
- Modify: `README.md`
- Create: `docs/qa/test-scenarios.md`
- Create: `docs/qa/test-results.md`
- Create: `docs/qa/known-issues-and-fixes.md`
- Create: `docs/qa/user-test-template.md`
- Create: `docs/release/DEMO_SCRIPT.md`
- Create after actual build: `deliverables/PresensiIN-UAS-candidate.apk`
- Create after actual captures: `deliverables/screenshots/`

**Interfaces:**
- Consumes: every feature and test from Tasks 1–8.
- Produces: verified candidate build and truthful UAS/portfolio evidence; no later code depends on this task.

- [ ] **Step 1: Run formatting, static analysis, and every automated test**

Run:

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
Push-Location test_rules
npm test
Pop-Location
```

Expected: every command exits `0`. Record exact counts and tool versions in `docs/qa/test-results.md`.

- [ ] **Step 2: Build debug and release APKs**

Run:

```powershell
flutter build apk --debug
flutter build apk --release
```

Expected: both builds succeed. Copy the verified release APK to `deliverables/PresensiIN-UAS-candidate.apk` and record SHA-256.

- [ ] **Step 3: Execute the real-device/emulator smoke matrix**

With one dosen and two mahasiswa accounts, verify: login; create class; join twice; remove/reactivate; open session; outsider rejection; first/duplicate attendance; close/reopen; correction; recap/history consistency; restart persistence; offline/timeout message; legacy archive. Never write passwords into the report or terminal transcript.

- [ ] **Step 4: Capture real evidence**

Capture final app screens, not generated mockups: login, both dashboards, class join, class detail, active session, success, history, participants, recap, and error state. Label generated mockup separately as design reference if included.

- [ ] **Step 5: Conduct and record user testing only if actually performed**

Use `docs/qa/user-test-template.md`; record participants anonymously, scenario completion, observations, and fixes. Leave the section explicitly `belum dilakukan` rather than fabricating responses.

- [ ] **Step 6: Update README and demo script**

Document architecture, setup, database paths, role flows, test commands, build command, limitations, and transparent AI/external-resource acknowledgement. Do not include secrets.

- [ ] **Step 7: Final regression after documentation-only changes**

Run: `flutter test; flutter analyze`

Expected: PASS. Verify APK and repository deliverable hashes still match recorded values.

- [ ] **Step 8: Commit**

```powershell
git add README.md docs deliverables
git commit -m "chore: prepare PresensiIN UAS candidate"
```

## Self-Review Result

- **Spec coverage:** goals, non-goals, two roles, classes, membership, snapshot eligibility, sessions, four attendance statuses, recap/history, legacy data, approved UI, errors, rules, APK, and evidence each map to a task.
- **Step scan:** implementation steps define exact files, public signatures or visible behaviors; test steps name assertions and commands.
- **Type consistency:** `ClassModel`, `ClassMemberModel`, `SessionParticipantModel`, `AttendanceSummary`, `ClassRepository`, `SessionRepository`, and `JoinClassResult` are introduced once in Task 2 and consumed with the same names later.
- **Review Focus coverage:** duplicate/reactivation (Tasks 3–4), collisions (Tasks 3–5), late join and reopen (Tasks 3/5/8), stale/legacy/error data (Tasks 5/7/8/9).
- **Proportion:** the plan specifies interfaces and acceptance tests without embedding implementation bodies.

