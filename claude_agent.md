# Claude agent log

One entry per completed task. Append new versions at the bottom.

## v1 — 2026-12-15 — invite_cart
- New feature `lib/features/invite_cart/`: view-only "Invites" page
  (`GET /invite-cart/`) with total count, search, status filter and pull to
  refresh.
- Dashboard: third card "Invites", shown only to a Superadmin. The third card
  moves below the first two on narrower windows.
- 401 clears the token and opens login; 403 shows the backend detail.
- `lib/utils/util.dart`: added `parseUtcDate()` and `isSuperadmin()`.
- `invite`: no code change needed; it already shows the backend detail and
  keeps the form. Its test now uses the "pending invite" 400 message.
- Replaced the default Flutter counter test, which could never pass here, with
  an app start test.

## v2 — 2026-12-15 — all_users date fix
- "Joined" dates are now converted from UTC to local time, so they no longer
  show the wrong day near midnight.

## v3 — 2026-12-15 — invites as a dialog
- The Invites card now opens a dialog, like Invite User and All Users, instead
  of a separate page.
- Dashboard cards are two per row, so Invites sits below Invite User.

## v4 — 2026-12-15 — invite_verify and invite_accept
- Two new features for invited users: check the invite code, then create a
  password. Started from "Use your invite code" on the login page.
- After the account is created the user is signed in automatically, with the
  email the backend returned.
- Shared: `utils/form_widgets.dart`, `utils/invite_problem.dart`, and
  `apiErrorMessage(firstOnly: true)` for the first 422 message.
