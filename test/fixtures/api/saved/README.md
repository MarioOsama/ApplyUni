# Saved (wishlist) API fixtures

Real responses from the Abeer System API **dev server** for spec 006's Saved list, stored on the
student's account through the `Wishlist` endpoints
(`specs/006-apply-saved-compare/contracts/apply-saved-api.md` §1, research R1). The saved DTO,
data source and repository tests parse and replay them.

Each file has the shape of `test/fixtures/api/core/`:

```json
{ "status": 200, "headers": { "content-type": "application/json; charset=utf-8" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: only the headers recorded in the capture, with lower-case names.
- `body`: the captured body, unchanged.

## Source

`specs/006-apply-saved-compare/api-samples-2026-11-10.json`, captured 2026-11-10T14:30+02:00 on
the dev server (`API_BASE_URL` in `env/dev.json`) with a throwaway student account. Credentials,
tokens and the sign-in requests are not kept. The bodies hold public catalogue data only
(programmes and universities), so nothing was masked.

The four `prod_*` files were captured on **prod** on 2026-12-22 with the "ApplyUni Review" demo
account (spec 010, T013/T014); the raw replies stay outside the repo in
`~/Projects/apply_uni/api-captures/2026-12-22/prod/raw/`. The bodies hold public catalogue data
only, so nothing was masked.

Every endpoint needs a session: without one the server answers 401 with no body.

| File | Request (capture name) | Case |
|---|---|---|
| `wishlist_list_empty_200.json` | `GET /api/Wishlist` (`wishlist_list_empty_200`) | a new account: `data` [] |
| `wishlist_list_three_200.json` | `GET /api/Wishlist` (`wishlist_list_three_200`) | three saved programmes, newest first, each with its `program` summary |
| `wishlist_add_200.json` | `POST /api/Wishlist/272` (`wishlist_add_200`) | saved: the new entry, `createdDate` with an offset |
| `wishlist_add_again_200.json` | `POST /api/Wishlist/272` (`wishlist_add_again`) | saving it again: 200, the same entry, `createdDate` without an offset |
| `wishlist_add_unknown_program_400.json` | `POST /api/Wishlist/999999` (`wishlist_add_unknown_program`) | 400 wrapper "Program not found." |
| `wishlist_remove_200.json` | `DELETE /api/Wishlist/367` (`wishlist_remove_200`) | removed: `data` true |
| `wishlist_remove_not_saved_400.json` | `DELETE /api/Wishlist/367` (`wishlist_remove_again`) | removing it again: 400 wrapper "Program is not in the wishlist." |
| `prod_wishlist_list_empty_200.json` | `GET /api/Wishlist` (prod, `A13`, 2026-12-22) | captured on prod 2026-12-22, a new demo account: `data` [], the same as dev's `wishlist_list_empty_200.json` |
| `prod_wishlist_list_two_200.json` | `GET /api/Wishlist` (prod, `A19`, 2026-12-22) | captured on prod 2026-12-22, two saved programmes, newest first (ids 2 and 1); each `program` has the dev keys; the newer one has `duration`, `intake`, `feePerYear` and `feePerYearUsd` null; `createdDate` has no offset (the add reply's has `+02:00`) |
| `prod_wishlist_add_200.json` | `POST /api/Wishlist/54` (prod, `B3`, 2026-12-22) | captured on prod 2026-12-22, saved: the new entry, `createdDate` with a `+02:00` offset (as dev's `wishlist_add_200.json`) |
| `prod_wishlist_remove_200.json` | `DELETE /api/Wishlist/586` (prod, `B6`, 2026-12-22) | captured on prod 2026-12-22, removed: `data` true (as dev's `wishlist_remove_200.json`) |
| `wishlist_no_token_401.json` | `GET /api/Wishlist` (`wishlist_list_no_token_401`) | no session: 401, `www-authenticate: Bearer`, no body |

## PROVISIONAL

| File | Why |
|---|---|
| `wishlist_item_null_program_PROVISIONAL.json` | Hand-made from `wishlist_list_three_200.json` with the oldest item's `program` set to `null`. Never captured: it pins the rule "an item whose programme is gone is dropped" (data-model §3.1). Replace it with a capture if the server ever sends one. |

## Tests that use them

`test/features/saved/saved_fixtures.dart` lists every file and `saved_fixtures_test.dart` checks
the folder and the list agree. Parsed and replayed by
`test/features/saved/data/models/wishlist_models_test.dart`,
`data/datasources/saved_remote_data_source_test.dart` and
`data/repositories/saved_repository_impl_test.dart`; the router flow tests
(`test/app/router/guest_save_flow_test.dart`, `tab_root_page_test.dart`,
`saved_compare_flow_test.dart`) answer their `Wishlist` requests with them.
`wishlist_item_null_program_PROVISIONAL.json` is not a capture, but it blocks nothing: it only pins
the rule for an item whose programme is gone.
