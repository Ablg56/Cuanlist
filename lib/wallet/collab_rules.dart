/// Aturan bisnis kolaborasi dompet (murni, tanpa Flutter/Firebase).
class CollabRules {
  /// Apakah kolaborasi boleh dinonaktifkan.
  ///
  /// [memberCount] dihitung dari daftar anggota yang tampil di sheet (memberIds),
  /// termasuk pemilik. `true` hanya bila tidak ada anggota selain pemilik
  /// (`memberCount <= 1`) dan tidak ada undangan yang masih menunggu.
  static bool canDisableCollaboration({
    required int memberCount,
    int pendingInvitationCount = 0,
  }) =>
      memberCount <= 1 && pendingInvitationCount == 0;

  /// Penjelasan singkat yang ditampilkan saat saklar kolaborasi terkunci
  /// (tidak bisa dimatikan karena masih ada anggota lain).
  static String collabLockedHint() =>
      'Hapus semua anggota untuk menonaktifkan kolaborasi';
}
