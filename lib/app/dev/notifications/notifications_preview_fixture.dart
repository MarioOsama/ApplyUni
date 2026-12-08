/// A copy of the `data` of the edge-case fixture
/// `test/fixtures/api/notifications/list_provisional_200.json`, for the
/// Notifications screens (spec 008, T029).
///
/// The field names are real (captured 2026-12-05, `list_dev_200.json`); the
/// items themselves are hand-made edge cases, not a capture. `lib/` cannot
/// read test fixtures at runtime, so the text is copied here; a test
/// compares it with the fixture and fails when they drift.
///
/// It keeps the fixture's edge cases on purpose: an Arabic item, a long
/// text, an item with no date, a blank item and one with no id (the last
/// two are skipped when the list is read, as in the app).
const String notificationsPreviewFixture = '''
[
  {
    "id": 101,
    "title": "Document needed",
    "content": "Please upload a clear copy of your passport's photo page in My documents so we can send your application to the universities you chose. Make sure all four corners show, the text is sharp and there is no glare. A PDF, JPG or PNG file up to 15 MB is fine. If you already uploaded it, you can replace it at any time. Our team checks new uploads every working day. We will tell you here when it moves on.",
    "isRead": false,
    "createdAt": "2026-12-02T10:15:00+02:00"
  },
  {
    "id": 102,
    "title": "We couldn't reach you",
    "content": "Our team tried to call you about your application. Please check your phone number in Profile.",
    "isRead": false,
    "createdAt": "2026-12-01T09:00:00"
  },
  {
    "id": 103,
    "title": "مستند مطلوب",
    "content": "نحتاج إلى نسخة واضحة من صفحة الصورة في جواز سفرك لإرسال طلبك إلى الجامعات التي اخترتها. يرجى رفعها من قسم مستنداتي والتأكد من ظهور حواف الصفحة الأربعة وأن النص مقروء وخالٍ من الانعكاسات. يمكنك رفع ملف PDF أو JPG أو PNG حتى 15 ميغابايت، واستبداله في أي وقت. يراجع فريقنا الملفات الجديدة كل يوم عمل، وسنخبرك هنا فور انتقال طلبك إلى الخطوة التالية. شكراً لاختيارك عبير للتعليم، ونحن معك حتى يصلك القبول.",
    "isRead": true,
    "createdAt": "2026-11-30T14:30:00+02:00"
  },
  {
    "id": 104,
    "title": "Application sent",
    "content": "Your application was sent to 3 universities. We will tell you here when there is news.",
    "isRead": true,
    "createdAt": "2026-11-28T16:45:00"
  },
  {
    "id": 105,
    "title": "Welcome to Apply Uni",
    "content": "Browse universities, save the programmes you like and apply in a few taps.",
    "isRead": true
  },
  {
    "id": 106,
    "title": "",
    "content": "   ",
    "isRead": false,
    "createdAt": "2026-11-27T08:00:00"
  },
  {
    "title": "Reminder",
    "content": "This item has no id, so the app cannot open it or mark it as read.",
    "isRead": false,
    "createdAt": "2026-11-26T08:00:00"
  }
]
''';
