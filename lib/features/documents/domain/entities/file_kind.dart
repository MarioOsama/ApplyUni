/// What a document's file is (spec 007, data-model §2.1).
enum FileKind {
  /// A PDF.
  pdf,

  /// A JPEG image.
  jpg,

  /// A PNG image.
  png,

  /// Anything else, or a name with no known ending.
  unknown;

  /// The kind a file [name]'s ending says, ignoring case.
  ///
  /// `.pdf` is [pdf], `.jpg` and `.jpeg` are [jpg], `.png` is [png]; every
  /// other name, including one with no ending, is [unknown]. Picked files
  /// and preview bytes are told apart by their content instead.
  static FileKind fromFileName(String name) {
    final lower = name.trim().toLowerCase();
    if (lower.endsWith('.pdf')) return pdf;
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return jpg;
    if (lower.endsWith('.png')) return png;
    return unknown;
  }
}
