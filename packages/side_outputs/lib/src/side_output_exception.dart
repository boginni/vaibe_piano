class SideOutputException implements Exception {
  const SideOutputException(this.name, this.code);

  final String? name;

  // miniaudio's error, 1 when no device has that name, -1 where there are
  // no side devices (no FFI, as on the web).
  final int code;

  @override
  String toString() => 'SideOutputException: ${name ?? 'default'}: $code';
}
