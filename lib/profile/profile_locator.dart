// Lokasi instance lapisan profil yang dipakai semua layar.
import 'avatar_storage.dart';
import 'firebase_profile_repository.dart';
import 'profile_repository.dart';

/// Instance profil yang dipakai semua layar.
ProfileRepository profileRepository = FirebaseProfileRepository();

/// Instance penyimpanan avatar yang dipakai semua layar.
AvatarStorage avatarStorage = AvatarStorage();
