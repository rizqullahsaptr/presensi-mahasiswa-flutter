import { describe, it, before, after, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import fs from 'fs';

let testEnv;

const classData = {
  lecturerId: 'dosen1',
  namaMataKuliah: 'Mobile Programming',
  labelKelas: 'H',
  semester: 'Ganjil 2026/2027',
  deskripsi: '',
  joinCode: 'ABC123',
  status: 'aktif',
  createdAt: 1000,
  updatedAt: 1000,
};

const sessionData = {
  classId: 'kelas1',
  nomorPertemuan: 12,
  judulSesi: 'Stateful Widget',
  informasiPertemuan: '',
  lecturerId: 'dosen1',
  kodePresensi: 'SESI12',
  kodePresensiAktif: 'SESI12',
  status: 'aktif',
  waktuDibuat: 1000,
  waktuDibuka: 1100,
};

before(async () => {
  const rulesPath = new URL('../database.rules.json', import.meta.url);
  testEnv = await initializeTestEnvironment({
    projectId: 'presensi-class-rules-test',
    database: {
      host: '127.0.0.1',
      port: 9000,
      rules: fs.readFileSync(rulesPath, 'utf8'),
    },
  });
});

after(async () => {
  if (testEnv) await testEnv.cleanup();
});

beforeEach(async () => {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.database();
    await db.ref().set(null);
    await db.ref('users/dosen1').set({
      nama: 'Dosen Satu', email: 'dosen1@test.com', identitas: 'D001', role: 'dosen',
    });
    await db.ref('users/dosen2').set({
      nama: 'Dosen Dua', email: 'dosen2@test.com', identitas: 'D002', role: 'dosen',
    });
    await db.ref('users/mhs1').set({
      nama: 'Mahasiswa Satu', email: 'mhs1@test.com', identitas: 'M001', role: 'mahasiswa',
    });
    await db.ref('users/mhs2').set({
      nama: 'Mahasiswa Dua', email: 'mhs2@test.com', identitas: 'M002', role: 'mahasiswa',
    });
  });
});

async function seedClass({ withMember = false, withSession = false } = {}) {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.database();
    await db.ref('classes/kelas1').set(classData);
    await db.ref('classJoinCodes/ABC123').set({
      classId: 'kelas1', lecturerId: 'dosen1',
    });
    if (withMember) {
      await db.ref('classMembers/kelas1/mhs1').set({
        nama: 'Mahasiswa Satu',
        identitas: 'M001',
        joinedAt: 1000,
        status: 'aktif',
        joinCode: 'ABC123',
      });
      await db.ref('users/mhs1/classIds/kelas1').set(true);
    }
    if (withSession) {
      await db.ref('sessions/sesi1').set(sessionData);
      await db.ref('activeSessionCodes/SESI12').set({
        sessionId: 'sesi1', lecturerId: 'dosen1',
      });
    }
  });
}

describe('Class, membership, and class-session rules', () => {
  it('opening a closed class session writes participant children and activates all indexes', async () => {
    await seedClass({ withMember: true });
    await testEnv.withSecurityRulesDisabled(async context => {
      const closed = { ...sessionData, status: 'ditutup' };
      delete closed.kodePresensiAktif;
      await context.database().ref('sessions/sesi1').set(closed);
    });
    const owner = testEnv.authenticatedContext('dosen1').database();
    const participants = { mhs1: { nama: 'Mahasiswa Satu', identitas: 'M001', includedAt: 1200 } };
    await assertSucceeds(owner.ref('classes/kelas1/activeSessionId').set('sesi1'));
    await assertSucceeds(owner.ref('activeSessionCodes/SESI12').set({sessionId: 'sesi1', lecturerId: 'dosen1'}));
    // Parent overwrite is intentionally forbidden by child-scoped permissions.
    await assertFails(owner.ref('sessionParticipants/sesi1').set(participants));
    await assertSucceeds(owner.ref('sessionParticipants/sesi1').update(participants));
    await assertSucceeds(owner.ref().update({
      'sessions/sesi1/status': 'aktif',
      'sessions/sesi1/kodePresensiAktif': 'SESI12',
      'sessions/sesi1/waktuDibuka': 1300,
      'users/mhs1/participantSessionIds/sesi1': true,
      'users/mhs1/activeSessionIds/sesi1': true,
    }));
    const student = testEnv.authenticatedContext('mhs1').database();
    assert.equal((await student.ref('sessions/sesi1/status').once('value')).val(), 'aktif');
    assert.equal((await student.ref('users/mhs1/activeSessionIds/sesi1').once('value')).val(), true);
  });

  it('join sequence reads code and own membership before writing, then reads protected class', async () => {
    await seedClass();
    const student = testEnv.authenticatedContext('mhs1').database();
    const code = await assertSucceeds(student.ref('classJoinCodes/ABC123').once('value'));
    const classId = code.val().classId;
    await assertFails(student.ref(`classes/${classId}`).once('value'));
    const before = await assertSucceeds(student.ref(`classMembers/${classId}/mhs1`).once('value'));
    assert.equal(before.exists(), false);
    await assertSucceeds(student.ref().update({
      [`classMembers/${classId}/mhs1`]: {nama: 'Mahasiswa Satu', identitas: 'M001', joinedAt: 1200, status: 'aktif', joinCode: 'ABC123'},
      [`users/mhs1/classIds/${classId}`]: true,
    }));
    const joinedClass = await assertSucceeds(student.ref(`classes/${classId}`).once('value'));
    assert.equal(joinedClass.val().namaMataKuliah, 'Mobile Programming');
  });

  it('archived class rejects first join even when the student knows its code', async () => {
    await seedClass();
    await testEnv.withSecurityRulesDisabled(async context => {
      await context.database().ref('classes/kelas1/status').set('diarsipkan');
    });
    const student = testEnv.authenticatedContext('mhs1').database();
    await assertFails(student.ref().update({
      'classMembers/kelas1/mhs1': {nama: 'Mahasiswa Satu', identitas: 'M001', joinedAt: 1200, status: 'aktif', joinCode: 'ABC123'},
      'users/mhs1/classIds/kelas1': true,
    }));
    const membership = await student.ref('classMembers/kelas1/mhs1').once('value');
    assert.equal(membership.exists(), false);
  });

  it('1. dosen creates and reads only a class owned by the same uid', async () => {
    const owner = testEnv.authenticatedContext('dosen1').database();
    await assertSucceeds(owner.ref('classes/kelas1').set(classData));
    await assertSucceeds(owner.ref('classes/kelas1').once('value'));

    const other = testEnv.authenticatedContext('dosen2').database();
    await assertFails(other.ref('classes/kelas1').once('value'));
    await assertFails(other.ref('classes/kelas1').update({ labelKelas: 'A' }));
  });

  it('2. class join code supports exact child lookup but not parent enumeration', async () => {
    await seedClass();
    const student = testEnv.authenticatedContext('mhs1').database();
    const snap = await assertSucceeds(student.ref('classJoinCodes/ABC123').once('value'));
    assert.strictEqual(snap.val().classId, 'kelas1');
    await assertFails(student.ref('classJoinCodes').once('value'));
  });

  it('3. student joins only their own membership with a matching code', async () => {
    await seedClass();
    const student = testEnv.authenticatedContext('mhs1').database();
    const membership = {
      nama: 'Mahasiswa Satu', identitas: 'M001', joinedAt: 1200,
      status: 'aktif', joinCode: 'ABC123',
    };
    await assertSucceeds(student.ref('classMembers/kelas1/mhs1').set(membership));
    await assertFails(student.ref('classMembers/kelas1/mhs2').set(membership));
    await assertFails(student.ref('classMembers/kelas1/mhs1').update({ joinCode: 'SALAH1' }));
  });

  it('4. inactive own membership can reactivate but cannot forge profile identity', async () => {
    await seedClass({ withMember: true });
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.database().ref('classMembers/kelas1/mhs1/status').set('nonaktif');
    });
    const student = testEnv.authenticatedContext('mhs1').database();
    await assertSucceeds(student.ref('classMembers/kelas1/mhs1').update({
      status: 'aktif', joinCode: 'ABC123',
    }));
    await assertFails(student.ref('classMembers/kelas1/mhs1').update({ nama: 'Palsu' }));
  });

  it('5. owner deactivates a member and another lecturer cannot', async () => {
    await seedClass({ withMember: true });
    const owner = testEnv.authenticatedContext('dosen1').database();
    await assertSucceeds(owner.ref('classMembers/kelas1/mhs1/status').set('nonaktif'));

    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.database().ref('classMembers/kelas1/mhs1/status').set('aktif');
    });
    const other = testEnv.authenticatedContext('dosen2').database();
    await assertFails(other.ref('classMembers/kelas1/mhs1/status').set('nonaktif'));
  });

  it('6. student cannot add themselves to a session snapshot or active index', async () => {
    await seedClass({ withMember: true, withSession: true });
    const student = testEnv.authenticatedContext('mhs1').database();
    await assertFails(student.ref('sessionParticipants/sesi1/mhs1').set({
      nama: 'Mahasiswa Satu', identitas: 'M001', includedAt: 1200,
    }));
    await assertFails(student.ref('users/mhs1/activeSessionIds/sesi1').set(true));
  });

  it('7. only the class owner writes a participant snapshot', async () => {
    await seedClass({ withMember: true, withSession: true });
    const participant = {
      nama: 'Mahasiswa Satu', identitas: 'M001', includedAt: 1200,
    };
    const owner = testEnv.authenticatedContext('dosen1').database();
    await assertSucceeds(owner.ref('sessionParticipants/sesi1/mhs1').set(participant));

    const other = testEnv.authenticatedContext('dosen2').database();
    await assertFails(other.ref('sessionParticipants/sesi1/mhs2').set(participant));
  });

  it('8. attendance requires an active session participant snapshot', async () => {
    await seedClass({ withMember: true, withSession: true });
    const attendance = {
      sessionId: 'sesi1', studentId: 'mhs1', status: 'Hadir', waktuPresensi: 1300,
    };
    const student = testEnv.authenticatedContext('mhs1').database();
    await assertFails(student.ref('attendance/sesi1/mhs1').set(attendance));

    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.database().ref('sessionParticipants/sesi1/mhs1').set({
        nama: 'Mahasiswa Satu', identitas: 'M001', includedAt: 1200,
      });
    });
    await assertSucceeds(student.ref('attendance/sesi1/mhs1').set(attendance));
  });

  it('9. a lecturer cannot overwrite an active code claimed by another session', async () => {
    await seedClass({ withSession: true });
    const other = testEnv.authenticatedContext('dosen2').database();
    await assertFails(other.ref('activeSessionCodes/SESI12').set({
      sessionId: 'sesi2', lecturerId: 'dosen2',
    }));
  });

  it('10. class activeSessionId must reference the owner class session', async () => {
    await seedClass({ withSession: true });
    const owner = testEnv.authenticatedContext('dosen1').database();
    await assertSucceeds(owner.ref('classes/kelas1/activeSessionId').set('sesi1'));

    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.database().ref('sessions/sesi2').set({
        ...sessionData, classId: 'kelas-lain', kodePresensi: 'SESI22', kodePresensiAktif: 'SESI22',
      });
    });
    await assertFails(owner.ref('classes/kelas1/activeSessionId').set('sesi2'));
  });

  it('11. owner can release the active code and other lecturer cannot', async () => {
    await seedClass({ withSession: true });
    const other = testEnv.authenticatedContext('dosen2').database();
    await assertFails(other.ref('activeSessionCodes/SESI12').remove());
    const owner = testEnv.authenticatedContext('dosen1').database();
    await assertSucceeds(owner.ref('activeSessionCodes/SESI12').remove());
  });

  it('12. student reads only their participant record and exact active code', async () => {
    await seedClass({ withMember: true, withSession: true });
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.database().ref('sessionParticipants/sesi1/mhs1').set({
        nama: 'Mahasiswa Satu', identitas: 'M001', includedAt: 1200,
      });
    });
    const student = testEnv.authenticatedContext('mhs1').database();
    await assertSucceeds(student.ref('sessionParticipants/sesi1/mhs1').once('value'));
    await assertFails(student.ref('sessionParticipants/sesi1').once('value'));
    const code = await assertSucceeds(student.ref('activeSessionCodes/SESI12').once('value'));
    assert.strictEqual(code.val().sessionId, 'sesi1');
    await assertFails(student.ref('activeSessionCodes').once('value'));
  });

  it('13. only owner corrects attendance for a snapshotted student', async () => {
    await seedClass({ withMember: true, withSession: true });
    await testEnv.withSecurityRulesDisabled(async (context) => {
      const db = context.database();
      await db.ref('sessionParticipants/sesi1/mhs1').set({
        nama: 'Mahasiswa Satu', identitas: 'M001', includedAt: 1200,
      });
      await db.ref('attendance/sesi1/mhs1').set({
        sessionId: 'sesi1', studentId: 'mhs1', status: 'Hadir', waktuPresensi: 1300,
      });
    });
    const owner = testEnv.authenticatedContext('dosen1').database();
    await assertSucceeds(owner.ref('attendance/sesi1/mhs1').update({
      status: 'Izin', updatedBy: 'dosen1', updatedAt: 1400,
    }));
    const other = testEnv.authenticatedContext('dosen2').database();
    await assertFails(other.ref('attendance/sesi1/mhs1').update({ status: 'Sakit' }));
  });

  it('14. first join writes membership and own class index atomically', async () => {
    await seedClass();
    const student = testEnv.authenticatedContext('mhs1').database();
    await assertSucceeds(student.ref().update({
      'classMembers/kelas1/mhs1': {
        nama: 'Mahasiswa Satu', identitas: 'M001', joinedAt: 1200,
        status: 'aktif', joinCode: 'ABC123',
      },
      'users/mhs1/classIds/kelas1': true,
    }));
  });

  it('15. owner can claim a unique join code before creating its class', async () => {
    const owner = testEnv.authenticatedContext('dosen1').database();
    await assertSucceeds(owner.ref('classJoinCodes/NEW123').set({
      classId: 'kelas2', lecturerId: 'dosen1',
    }));
    await assertSucceeds(owner.ref('classes/kelas2').set({
      ...classData, joinCode: 'NEW123',
    }));

    const other = testEnv.authenticatedContext('dosen2').database();
    await assertFails(other.ref('classJoinCodes/NEW123').set({
      classId: 'kelas-lain', lecturerId: 'dosen2',
    }));
  });

  it('16. owner can query sessions by owned classId', async () => {
    await seedClass({ withSession: true });
    const owner = testEnv.authenticatedContext('dosen1').database();
    const snap = await assertSucceeds(
      owner.ref('sessions').orderByChild('classId').equalTo('kelas1').once('value')
    );
    assert.ok(snap.val().sesi1);

    const other = testEnv.authenticatedContext('dosen2').database();
    await assertFails(
      other.ref('sessions').orderByChild('classId').equalTo('kelas1').once('value')
    );
  });

  it('17. owner writes participant indexes only after snapshot exists', async () => {
    await seedClass({ withMember: true, withSession: true });
    const owner = testEnv.authenticatedContext('dosen1').database();
    await assertFails(owner.ref('users/mhs1/activeSessionIds/sesi1').set(true));
    await assertSucceeds(owner.ref('sessionParticipants/sesi1/mhs1').set({
      nama: 'Mahasiswa Satu', identitas: 'M001', includedAt: 1200,
    }));
    await assertSucceeds(owner.ref().update({
      'users/mhs1/participantSessionIds/sesi1': true,
      'users/mhs1/activeSessionIds/sesi1': true,
    }));
  });

  it('18. close clears owner claims and participant active index atomically', async () => {
    await seedClass({ withMember: true, withSession: true });
    await testEnv.withSecurityRulesDisabled(async (context) => {
      const db = context.database();
      await db.ref('classes/kelas1/activeSessionId').set('sesi1');
      await db.ref('sessionParticipants/sesi1/mhs1').set({
        nama: 'Mahasiswa Satu', identitas: 'M001', includedAt: 1200,
      });
      await db.ref('users/mhs1/activeSessionIds/sesi1').set(true);
    });
    const owner = testEnv.authenticatedContext('dosen1').database();
    await assertSucceeds(owner.ref().update({
      'sessions/sesi1/status': 'ditutup',
      'sessions/sesi1/kodePresensiAktif': null,
      'sessions/sesi1/waktuDitutup': 1400,
      'classes/kelas1/activeSessionId': null,
      'activeSessionCodes/SESI12': null,
      'users/mhs1/activeSessionIds/sesi1': null,
    }));
  });
});
