# Contact screens — Apply Uni mobile (spec 009)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px); full-length frames are taller. Source: `Contact screens.dc.html`.

Built by Claude for spec 009 from the existing exports and the design tokens (2026-12-08). They are not Claude Design exports: review them, or redraw them in Claude Design. Arabic frames use Western digits.

| # | Screen | EN | AR | Endpoint |
|---|---|---|---|---|
| CT.1 | Contact us · student (prefilled) | en/CT1-contact-student.png | ar/CT1-contact-student.png | ContactUs/PostContactUs |
| CT.2 | Contact us · guest (empty) | en/CT2-contact-guest.png | ar/CT2-contact-guest.png | ContactUs/PostContactUs |
| CT.3 | Contact us · check your details | en/CT3-contact-errors.png | ar/CT3-contact-errors.png | — |
| CT.4 | Contact us · sending | en/CT4-contact-sending.png | ar/CT4-contact-sending.png | ContactUs/PostContactUs |
| CT.5 | Contact us · sent | en/CT5-contact-sent.png | ar/CT5-contact-sent.png | ContactUs/PostContactUs |
| CT.6 | Contact us · failed (text kept) | en/CT6-contact-failed.png | ar/CT6-contact-failed.png | ContactUs/PostContactUs |
| CT.7 | Contact us · offline | en/CT7-contact-offline.png | ar/CT7-contact-offline.png | — |
| CT.8 | Reach us · couldn’t open WhatsApp | en/CT8-contact-app-missing.png | ar/CT8-contact-app-missing.png | — |
| CT.9 | Contact us · guest, sending needs an account | en/CT9-contact-guest-needs-account.png | ar/CT9-contact-guest-needs-account.png | ContactUs/PostContactUs |

CT.9: Drawn by Claude for spec 009 (2026-12-08) from the design tokens; for Maro’s review.

## Behaviour

- Fields: name, phone (country code inside the field, default +20), message (up to 500 characters, counter under it).
- Students get name and phone prefilled from the profile and can still edit them (CT.1). Guests type them (CT.2); Send stays disabled until all three are filled.
- Validation on Send: a phone too short for its country, an empty message (CT.3).
- Sending shows a spinner in the button and locks the form (CT.4). Success replaces the form with CT.5; Done closes it.
- On failure the text stays and a banner says so (CT.6). Offline keeps the text and disables Send (CT.7).
- A guest whose send is refused because the server needs an account sees CT.9 (FR-052a): the typed name, phone and message stay, an info banner says a message can only be sent from an account for now, and a card offers Sign in and Create an account in place of Send. “Or reach us directly” stays. After signing in the student returns to the form with the text kept and name and phone prefilled. Once the server accepts guests, a guest’s send just succeeds and CT.9 is never shown.
- “Or reach us directly” opens WhatsApp, the dialler or the mail app. If the app can’t be opened, show the toast (CT.8). The real numbers and address come from config; the designs show labels only.
