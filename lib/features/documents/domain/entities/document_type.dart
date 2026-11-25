/// The two slots of the student's documents (spec 007, data-model §2.1).
enum DocumentType {
  /// The student's passport.
  passport('Passport'),

  /// The student's other attachment (certificate, transcript, …).
  attachment('Attachment');

  const DocumentType(this.wireValue);

  /// The value the API sends and expects in `type` / `Type`.
  final String wireValue;

  /// The type named by [value], ignoring case; null when it names none.
  ///
  /// An unknown type in a reply is skipped by the caller, never a crash.
  static DocumentType? fromWire(String value) {
    final text = value.trim().toLowerCase();
    for (final type in values) {
      if (type.wireValue.toLowerCase() == text) return type;
    }
    return null;
  }
}
