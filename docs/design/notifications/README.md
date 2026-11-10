# Notifications screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Notifications Screens.dc.html`.

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| N.1 | Notifications · placeholder (signed in) | en/N1-notifications-placeholder.png | ar/N1-notifications-placeholder.png | new, from 5.4 |

Built by Claude on 2026-11-07 from 5.4, the empty-state pattern and the design tokens. It is not
a Claude Design export: review it, or redraw it in Claude Design.

Notes
- N.1 is what the bell opens for a signed-in student until spec 010 builds notifications
  (`Notifications/GetNotifications`, 5.4 in UI v2). Spec 005 shows the bell with no unread dot. Guests see G.6 instead: [`../guest/`](../guest/README.md).
- The real list and push states are 5.4 and 5.5 in the UI v2 page.

## Implemented by (spec 005)

The files that build each frame, EN and AR alike. Dev tools → "Catalogue screens" (dev flavor)
opens each state on its own, with no server.

| # | Files |
|---|---|
| N.1 | `lib/app/router/notifications_placeholder_page.dart` |
