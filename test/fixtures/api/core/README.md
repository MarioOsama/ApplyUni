# Core API fixtures

Real responses from the Abeer System API, used by
`test/core/network/api_response_parser_test.dart` (and the API client tests) to
pin down the response envelope and the error shapes (research R3).

Each file has the shape:

```json
{ "status": 200, "headers": { "www-authenticate": "Bearer" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: only the headers recorded in the capture, with lower-case names
  (dio normalises header names to lower case). `{}` when none were recorded.
- `body`: the captured body, unchanged. `null` means the response had no body.

No personal data: trace ids were masked at capture time.

| File | Source capture | Request | Case |
|---|---|---|---|
| `envelope_success_list.json` | `api-samples-2026-10-22.json` | `GET /api/Universities` | 200 wrapper with a list. **Truncated**: the capture had 28 items in `data`; only the first was kept |
| `envelope_success_empty_list.json` | `api-samples-2026-10-22.json` | `GET /api/Notifications/GetNotifications` | 200 wrapper, `data: []` |
| `rejected_400_no_application.json` | `api-samples-2026-10-22.json` | `GET /api/Application/mine` | 400 wrapper, `success: false` |
| `validation_problem_missing_query.json` | `api-samples-2026-10-22.json` | `GET /api/Data/files` without `sheetId` | 400 problem details, key `sheetId` |
| `validation_problem_upload.json` | `api-samples-2026-10-22.json` | `POST /api/Data/upload`, empty multipart | 400 problem details, keys `File`, `Name`, `SheetId` |
| `unauthorized_401_no_token.json` | `api-samples-2026-10-22b.json` | `GET /api/Notifications/GetNotifications`, no token | 401, no body, `WWW-Authenticate: Bearer` |
| `unauthorized_401_invalid_token.json` | `api-samples-2026-10-22b.json` | `GET /api/Notifications/GetNotifications`, junk token | 401, no body, `WWW-Authenticate: Bearer error="invalid_token"` |
| `prod_unauthorized_401_invalid_token.json` | prod capture plan A18, 2026-12-16 | `GET /api/Wishlist` on prod, made-up bearer token | captured on prod 2026-12-16, no session: 401, no body, `WWW-Authenticate: Bearer error="invalid_token", error_description="The signature key was not found"` (dev's has no `error_description`) |
| `not_found_404_empty.json` | `api-samples-2026-10-22b.json` | `GET /api/DoesNotExist` | 404 unknown route, no body |
| `not_found_rejected_400_a.json` | `api-samples-2026-10-22b.json` | agent endpoint, unknown id | "not found" returned as a 400 wrapper |
| `not_found_rejected_400_b.json` | `api-samples-2026-10-22b.json` | agent endpoint, unknown id | "not found" returned as a 400 wrapper |
| `not_found_empty_success_200.json` | `api-samples-2026-10-22b.json` | back-office endpoint, unknown id | "not found" returned as a 200 wrapper with `data: []` |
| `validation_problem_bad_path_param.json` | `api-samples-2026-10-22b.json` | agent endpoint, non-numeric id | 400 problem details, key `id` |
| `validation_problem_malformed_body.json` | `api-samples-2026-10-22b.json` | `POST /api/Auth/create`, body `{` | 400 problem details, keys `""` and `model` |

The `api-samples-2026-10-22b.json` capture used back-office and agent endpoints
**for shape research only**. The app never calls them, so those fixtures are
named by case, not by endpoint.
