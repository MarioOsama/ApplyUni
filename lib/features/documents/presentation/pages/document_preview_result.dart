/// What a document preview tells the screen under it when it closes (spec
/// 007 US6, US7).
enum DocumentPreviewResult {
  /// The student tapped Replace: My documents opens the source sheet (D.3)
  /// for the document's type, skipping the replace sheet (D.9).
  replace,

  /// The student deleted the document from the preview. My documents has
  /// nothing more to do: the repository's status stream already took the
  /// file out of its list.
  deleted,
}
