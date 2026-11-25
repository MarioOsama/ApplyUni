# Document download: PROVISIONAL, no capture

The API has no download of an uploaded document (`GET Documents/mine` returns a `driveId` but no
way to read the bytes). The backend has been asked for one (research R9, `contracts/` "Download
(PROVISIONAL)"); Maro chose to ask rather than read Drive directly.

Until it ships there is no fixture. The preview is built against an assumed contract
(`GET Documents/file?type=Passport` returns the raw bytes with a `content-type`; 404 when the slot
is empty; 401 without a session). When the real endpoint exists, capture it on dev and prod, replace
this note with fixtures, and recheck the preview's tests.

This is a release blocker for spec 007 (CLAUDE.md §15). Never ship it as is.
