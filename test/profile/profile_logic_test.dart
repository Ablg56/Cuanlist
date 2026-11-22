import 'package:cuanlist/profile/profile_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateName', () {
    test('null -> error', () {
      expect(validateName(null), 'Nama tidak boleh kosong');
    });

    test('kosong -> error', () {
      expect(validateName(''), 'Nama tidak boleh kosong');
    });

    test('hanya spasi -> error', () {
      expect(validateName('   '), 'Nama tidak boleh kosong');
    });

    test('1 karakter -> error', () {
      expect(validateName('A'), 'Nama minimal 2 karakter');
    });

    test('2 karakter -> valid', () {
      expect(validateName('Ab'), isNull);
    });

    test('50 karakter -> valid', () {
      expect(validateName('A' * 50), isNull);
    });

    test('51 karakter -> error', () {
      expect(validateName('A' * 51), 'Nama maksimal 50 karakter');
    });

    test('spasi di tepi di-trim', () {
      expect(validateName('  Budi  '), isNull);
    });

    test('nama dengan spasi di dalam valid', () {
      expect(validateName('Budi Santoso'), isNull);
    });

    test('huruf non-ASCII valid', () {
      expect(validateName('Vestia Zêta'), isNull);
    });
  });

  group('validateStatus', () {
    test('null -> error', () {
      expect(validateStatus(null), 'Status tidak boleh kosong');
    });

    test('kosong -> error', () {
      expect(validateStatus(''), 'Status tidak boleh kosong');
    });

    test('hanya spasi -> error', () {
      expect(validateStatus('   '), 'Status tidak boleh kosong');
    });

    test('1 karakter -> valid', () {
      expect(validateStatus('A'), isNull);
    });

    test('30 karakter -> valid', () {
      expect(validateStatus('A' * 30), isNull);
    });

    test('31 karakter -> error', () {
      expect(validateStatus('A' * 31), 'Status maksimal 30 karakter');
    });

    test('spasi di tepi di-trim', () {
      expect(validateStatus('  Freelance  '), isNull);
    });

    test('status dengan spasi di dalam valid', () {
      expect(validateStatus('Mahasiswa Aktif'), isNull);
    });

    test('huruf non-ASCII valid', () {
      expect(validateStatus('Wirausaha'), isNull);
    });
  });

  group('detectImageMime', () {
    test('JPEG magic number', () {
      expect(detectImageMime([0xFF, 0xD8, 0xFF, 0xE0]), 'image/jpeg');
    });

    test('PNG magic number', () {
      expect(
        detectImageMime([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A]),
        'image/png',
      );
    });

    test('WEBP magic number', () {
      expect(
        detectImageMime([
          0x52, 0x49, 0x46, 0x46, // RIFF
          0x00, 0x00, 0x00, 0x00, // size
          0x57, 0x45, 0x42, 0x50, // WEBP
        ]),
        'image/webp',
      );
    });

    test('bytes terlalu pendek -> null', () {
      expect(detectImageMime([0xFF, 0xD8]), isNull);
      expect(detectImageMime([]), isNull);
    });

    test('bukan gambar -> null', () {
      expect(detectImageMime([0x00, 0x00, 0x00, 0x00]), isNull);
    });
  });

  group('extensionForMime', () {
    test('jpeg -> jpg', () {
      expect(extensionForMime('image/jpeg'), 'jpg');
    });

    test('png -> png', () {
      expect(extensionForMime('image/png'), 'png');
    });

    test('webp -> webp', () {
      expect(extensionForMime('image/webp'), 'webp');
    });

    test('tidak dikenal -> jpg', () {
      expect(extensionForMime('image/gif'), 'jpg');
    });
  });

  group('isAcceptableImage', () {
    final pngHeader = [0x89, 0x50, 0x4E, 0x47];

    test('JPEG 1 MB tepat -> true', () {
      final bytes = List<int>.filled(1024 * 1024, 0);
      bytes[0] = 0xFF;
      bytes[1] = 0xD8;
      bytes[2] = 0xFF;
      bytes[3] = 0xE0;
      expect(isAcceptableImage(bytes), isTrue);
    });

    test('JPEG 1 MB + 1 byte -> false', () {
      final bytes = List<int>.filled(1024 * 1024 + 1, 0);
      bytes[0] = 0xFF;
      bytes[1] = 0xD8;
      bytes[2] = 0xFF;
      bytes[3] = 0xE0;
      expect(isAcceptableImage(bytes), isFalse);
    });

    test('PNG kecil -> true', () {
      expect(isAcceptableImage([...pngHeader, 0, 0, 0]), isTrue);
    });

    test('bukan gambar walaupun kecil -> false', () {
      expect(isAcceptableImage([0, 0, 0, 0]), isFalse);
    });

    test('kosong -> false', () {
      expect(isAcceptableImage([]), isFalse);
    });
  });

  group('buildAvatarPath', () {
    test('format uid/nowMillis.ext', () {
      expect(
        buildAvatarPath('u1', 1732000000000, 'jpg'),
        'u1/1732000000000.jpg',
      );
    });

    test('ekstensi png', () {
      expect(
        buildAvatarPath('abc', 1234567890, 'png'),
        'abc/1234567890.png',
      );
    });
  });

  group('avatarPreview', () {
    test('hasPickedBytes -> picked', () {
      expect(
        avatarPreview(
          hasPickedBytes: true,
          removePhoto: false,
          hasExistingPhoto: true,
        ),
        AvatarPreview.picked,
      );
    });

    test('removePhoto true -> none even with existing photo', () {
      expect(
        avatarPreview(
          hasPickedBytes: false,
          removePhoto: true,
          hasExistingPhoto: true,
        ),
        AvatarPreview.none,
      );
    });

    test('removePhoto true and no existing -> none', () {
      expect(
        avatarPreview(
          hasPickedBytes: false,
          removePhoto: true,
          hasExistingPhoto: false,
        ),
        AvatarPreview.none,
      );
    });

    test('hasExistingPhoto true -> existing', () {
      expect(
        avatarPreview(
          hasPickedBytes: false,
          removePhoto: false,
          hasExistingPhoto: true,
        ),
        AvatarPreview.existing,
      );
    });

    test('nothing -> none', () {
      expect(
        avatarPreview(
          hasPickedBytes: false,
          removePhoto: false,
          hasExistingPhoto: false,
        ),
        AvatarPreview.none,
      );
    });
  });

  group('hasProfileChanges', () {
    test('hanya nama berubah -> true', () {
      expect(
        hasProfileChanges(
          originalName: 'Budi',
          newName: 'Budi Santoso',
          originalStatus: 'Personal',
          newStatus: 'Personal',
          hasPickedBytes: false,
          removePhoto: false,
          hasExistingPhoto: true,
        ),
        isTrue,
      );
    });

    test('hanya status berubah -> true', () {
      expect(
        hasProfileChanges(
          originalName: 'Budi',
          newName: 'Budi',
          originalStatus: 'Personal',
          newStatus: 'Freelance',
          hasPickedBytes: false,
          removePhoto: false,
          hasExistingPhoto: true,
        ),
        isTrue,
      );
    });

    test('hanya foto baru -> true', () {
      expect(
        hasProfileChanges(
          originalName: 'Budi',
          newName: 'Budi',
          originalStatus: 'Personal',
          newStatus: 'Personal',
          hasPickedBytes: true,
          removePhoto: false,
          hasExistingPhoto: true,
        ),
        isTrue,
      );
    });

    test('hapus dengan foto lama ada -> true', () {
      expect(
        hasProfileChanges(
          originalName: 'Budi',
          newName: 'Budi',
          originalStatus: 'Personal',
          newStatus: 'Personal',
          hasPickedBytes: false,
          removePhoto: true,
          hasExistingPhoto: true,
        ),
        isTrue,
      );
    });

    test('hapus tanpa foto lama -> false', () {
      expect(
        hasProfileChanges(
          originalName: 'Budi',
          newName: 'Budi',
          originalStatus: 'Personal',
          newStatus: 'Personal',
          hasPickedBytes: false,
          removePhoto: true,
          hasExistingPhoto: false,
        ),
        isFalse,
      );
    });

    test('tanpa perubahan -> false', () {
      expect(
        hasProfileChanges(
          originalName: 'Budi',
          newName: 'Budi',
          originalStatus: 'Personal',
          newStatus: 'Personal',
          hasPickedBytes: false,
          removePhoto: false,
          hasExistingPhoto: true,
        ),
        isFalse,
      );
    });

    test('nama berubah lalu kembali ke aslinya -> false', () {
      expect(
        hasProfileChanges(
          originalName: 'Budi',
          newName: 'Budi',
          originalStatus: 'Personal',
          newStatus: 'Personal',
          hasPickedBytes: false,
          removePhoto: false,
          hasExistingPhoto: true,
        ),
        isFalse,
      );
    });

    test('spasi di tepi diabaikan nama -> false', () {
      expect(
        hasProfileChanges(
          originalName: 'Budi',
          newName: '  Budi  ',
          originalStatus: 'Personal',
          newStatus: 'Personal',
          hasPickedBytes: false,
          removePhoto: false,
          hasExistingPhoto: true,
        ),
        isFalse,
      );
    });

    test('spasi di tepi diabaikan status -> false', () {
      expect(
        hasProfileChanges(
          originalName: 'Budi',
          newName: 'Budi',
          originalStatus: 'Personal',
          newStatus: '  Personal  ',
          hasPickedBytes: false,
          removePhoto: false,
          hasExistingPhoto: true,
        ),
        isFalse,
      );
    });
  });

  group('extractAvatarPathFromUrl', () {
    test('URL publik standar', () {
      expect(
        extractAvatarPathFromUrl(
          'https://xyz.supabase.co/storage/v1/object/public/avatars/u1/123.jpg',
        ),
        'u1/123.jpg',
      );
    });

    test('URL null -> null', () {
      expect(extractAvatarPathFromUrl(null), isNull);
    });

    test('URL kosong -> null', () {
      expect(extractAvatarPathFromUrl(''), isNull);
    });

    test('URL tanpa marker -> null', () {
      expect(
        extractAvatarPathFromUrl('https://example.com/other/path.jpg'),
        isNull,
      );
    });
  });
}
