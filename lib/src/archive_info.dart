import 'unrar_bindings.dart' as bindings;

/// Archive-level metadata decoded from `RAROpenArchiveDataEx.Flags`.
class ArchiveInfo {
  const ArchiveInfo({
    required this.isVolume,
    required this.hasComment,
    required this.isSolid,
    required this.hasEncryptedHeaders,
    required this.isFirstVolume,
    required this.isLocked,
    required this.hasSigned,
    required this.hasRecovery,
  });

  factory ArchiveInfo.fromFlags(int flags) => ArchiveInfo(
        isVolume: (flags & bindings.ROADF_VOLUME) != 0,
        hasComment: (flags & bindings.ROADF_COMMENT) != 0,
        isSolid: (flags & bindings.ROADF_SOLID) != 0,
        hasEncryptedHeaders: (flags & bindings.ROADF_ENCHEADERS) != 0,
        isFirstVolume: (flags & bindings.ROADF_FIRSTVOLUME) != 0,
        isLocked: (flags & bindings.ROADF_LOCK) != 0,
        hasSigned: (flags & bindings.ROADF_SIGNED) != 0,
        hasRecovery: (flags & bindings.ROADF_RECOVERY) != 0,
      );

  /// Archive is part of a multi-volume set.
  final bool isVolume;

  /// Archive contains a comment.
  final bool hasComment;

  /// Archive uses solid compression.
  final bool isSolid;

  /// Archive headers are encrypted (password needed even for listing).
  final bool hasEncryptedHeaders;

  /// This is the first volume in a multi-volume set.
  final bool isFirstVolume;

  /// Archive is locked (protected against modification).
  final bool isLocked;

  /// Archive has an authenticity verification signature.
  final bool hasSigned;

  /// Archive contains a recovery record.
  final bool hasRecovery;

  @override
  String toString() => 'ArchiveInfo('
      'isVolume: $isVolume, '
      'isSolid: $isSolid, '
      'hasEncryptedHeaders: $hasEncryptedHeaders, '
      'isFirstVolume: $isFirstVolume)';
}
