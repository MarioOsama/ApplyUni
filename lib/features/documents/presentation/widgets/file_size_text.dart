/// A file size for D.6's "{name} is {size}": mebibytes with one decimal,
/// rounded up, then " MB", in Western digits whatever the language.
///
/// Rounding up keeps the sentence true next to a 15 MB limit: a file one
/// byte over 15 MiB reads "15.1 MB", never "15.0 MB". Negative sizes read
/// as 0. The result is Latin text; wrap it with `ltr` where it sits in an
/// Arabic sentence.
String formatFileSizeMb(int bytes) {
  const bytesPerMb = 1024 * 1024;
  final clamped = bytes < 0 ? 0 : bytes;
  // Integer arithmetic, so no floating-point rounding can drop a tenth.
  final tenths = (clamped * 10 + bytesPerMb - 1) ~/ bytesPerMb;
  return '${tenths ~/ 10}.${tenths % 10} MB';
}
