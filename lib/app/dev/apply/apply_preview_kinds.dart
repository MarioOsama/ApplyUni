// What an Apply screens entry opens and how its stubs answer (spec 006,
// T079).

/// The 006 screens an entry opens.
enum ApplyPreviewScreen {
  /// P.1, with its Apply (AP.1) and the selection bar (AP.5).
  programme,

  /// U.7, with the selection bar and "In your application" (AP.5).
  university,

  /// Pick universities (AP.3 / AP.4).
  pick,

  /// The application form (AP.7 / AP.8).
  form,

  /// Review (AP.9 – AP.12).
  review,

  /// Sent (AP.13).
  sent,
}

/// How the stub catalogue answers the search for the universities that
/// offer a programme.
enum ApplyPreviewOfferings {
  /// With the sample universities.
  ok,

  /// Never: the screen stays on its placeholders.
  loading,

  /// With a server error.
  error,
}

/// How the stub answers the send.
enum ApplyPreviewSend {
  /// The server accepts the application.
  ok,

  /// Never: Review stays on "Sending" (AP.10).
  hang,

  /// With a server error (AP.11).
  failed,

  /// With "some universities no longer exist" (FR-034); the stub catalogue
  /// has dropped one of them.
  gone,
}

/// What the stub's list of the student's past applications holds.
enum ApplyPreviewPast {
  /// Nothing.
  none,

  /// An earlier application for the same programme at two universities.
  applied,

  /// A failed read: nothing is marked.
  failed,
}

/// How the stub answers the server's list of countries (the form's Country
/// field and its sheet).
enum ApplyPreviewCountries {
  /// With the sample list: the Arab countries and a few more, Serbia
  /// missing.
  ok,

  /// Never: the sheet stays on its placeholders.
  loading,

  /// With a server error: the sheet shows its error and Try again.
  failed,

  /// With no connection: the sheet shows the offline state.
  offline,
}

/// What the stub's documents check (spec 007 US10) answers on Review.
enum ApplyPreviewDocuments {
  /// Both documents are uploaded: no notice.
  complete,

  /// Neither is uploaded.
  bothMissing,

  /// Only the passport is missing.
  passportMissing,

  /// Only the attachment is missing.
  attachmentMissing,
}

/// What the phone's form starts with.
enum ApplyPreviewForm {
  /// The account's name and phone (AP.7).
  account,

  /// An account with neither, tapped on Review (AP.8's two messages).
  invalid,

  /// A name and no phone, tapped on Review (AP.8's own banner body).
  phoneMissing,

  /// The account's details, which the server then rejected (FR-016).
  rejected,

  /// An account with a Serbian phone (+381): a country the sample list
  /// doesn't hold, tapped on Review (AP.8's country message).
  countryNotListed,

  /// The account's details, whose country the server then rejected
  /// (FR-016: "Choose your country again").
  countryRejected,
}

/// What an entry does by itself once its screen has loaded, so the state
/// Maro reviews is on screen.
enum ApplyPreviewOpening {
  /// Nothing.
  none,

  /// P.1's Apply is tapped (AP.1's next step, or AP.2).
  apply,

  /// The selection sheet (AP.6) opens.
  sheet,

  /// The sheet's Continue is tapped (G.3 for a guest).
  continueApplying,

  /// The form's Review is tapped (AP.8), or the server's rejection shows.
  validate,

  /// Review's Send is tapped (AP.10 – AP.12).
  send,

  /// The form's Country field is tapped: its sheet opens.
  countrySheet,
}
