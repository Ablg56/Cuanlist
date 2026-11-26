import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/wallet/collab_rules.dart';

void main() {
  group('CollabRules.canDisableCollaboration', () {
    test('0 anggota -> boleh', () {
      expect(CollabRules.canDisableCollaboration(memberCount: 0), isTrue);
    });

    test('1 anggota (hanya pemilik) -> boleh', () {
      expect(CollabRules.canDisableCollaboration(memberCount: 1), isTrue);
    });

    test('2 anggota -> tidak boleh', () {
      expect(CollabRules.canDisableCollaboration(memberCount: 2), isFalse);
    });

    test('5 anggota -> tidak boleh', () {
      expect(CollabRules.canDisableCollaboration(memberCount: 5), isFalse);
    });

    test('undangan menunggu 1 dengan 1 anggota -> tidak boleh', () {
      expect(
        CollabRules.canDisableCollaboration(
          memberCount: 1,
          pendingInvitationCount: 1,
        ),
        isFalse,
      );
    });

    test('undangan menunggu 1 dengan 0 anggota -> tidak boleh', () {
      expect(
        CollabRules.canDisableCollaboration(
          memberCount: 0,
          pendingInvitationCount: 1,
        ),
        isFalse,
      );
    });

    test('undangan menunggu 0 dengan 2 anggota -> tidak boleh', () {
      expect(
        CollabRules.canDisableCollaboration(
          memberCount: 2,
          pendingInvitationCount: 0,
        ),
        isFalse,
      );
    });
  });

  group('CollabRules.collabLockedHint', () {
    test('teks tetap', () {
      expect(
        CollabRules.collabLockedHint(),
        'Hapus semua anggota untuk menonaktifkan kolaborasi',
      );
    });
  });
}
