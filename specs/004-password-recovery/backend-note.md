# Note for the backend team: password reset (Apply Uni app)

While building the app's "forgot password" flow (2026-10-28), we found two things in
`POST /api/Auth/forgot-password` and have one question.

## 1. The request is slow because the email is sent before the reply

For a registered email, the endpoint only answers once the email has gone out. One request took
**52 seconds**, and another got no reply within 30 seconds even though its email arrived. Other
auth endpoints answer in 1–12 seconds.

The app now waits up to 90 seconds for this one request, but students still sit on a spinner for
up to a minute.

**Request**: send the email in the background (a queue or a background job) and return the
usual 200 straight away.

## 2. The delay reveals which emails have accounts

The reply text is the same for every email ("If an account exists for this email, a verification
code has been sent."), which is good. But only a registered email triggers the slow send, so
anyone timing the endpoint can tell which emails have accounts.

Sending the email in the background (point 1) fixes this too: every request then returns equally
fast.

## 3. Question: does a reset sign the account out on other devices?

After `POST /api/Auth/reset-password` succeeds, do tokens issued **before** the reset keep
working until they expire (7 days)? We saw that `change-password` does not end the current
token. For a reset, which is often done because someone else may know the password, ending older
tokens would be safer.

Nothing in the app depends on the answer, but we'd like to document it.

## For reference: what we observed (all fine, no change needed)

- A second code request for the same email within 60 s gets "Please wait 60 seconds before
  requesting a new code."
- After about five wrong codes, the next check gets "Too many attempts. Please request a new
  code.", and the code stops working.
- A newer code replaces the older one, and a code is valid for 10 minutes.
