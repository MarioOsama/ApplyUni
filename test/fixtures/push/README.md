# Push payload fixtures

Spec 008 (notifications, research R11). **PROVISIONAL.**

`push_provisional.json` is hand-made: no push has ever been received from the backend, so its
payload shape is unknown. It follows R11: an FCM message with a `notification` (`title`, `body`) and
a `data` map whose `notificationId` is a string. It carries a top-level `_provisional` key and is
replaced by a real backend push in task T060. All wording is invented.

| Case | Shape | What it checks |
|---|---|---|
| `with_id` | `notification` + `data.notificationId` `"102"` | a push that opens its notification |
| `no_data` | `notification` only | a push with no `data`: it opens the list |
| `bad_id` | `notification` + `data.notificationId` `"abc"` | an id that is not a number: it opens the list |

The file is not an API response, so it does not use the `{status, headers, body}` shape.
