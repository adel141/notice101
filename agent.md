# Agent Instructions --- Notice 101

## 1. Project Goal

Build **Notice 101**, a small Flutter notice-board app on a single
screen.

Students must be able to: - Browse school notices. - Clearly distinguish
unread notices from read notices. - Open a notice inline by expanding
its card; there is **no separate detail screen**. - Mark a notice as
read immediately when it is opened. - See the unread count update
immediately. - Recover gracefully if saving a read-state change fails.

Prioritize a complete, reliable implementation of the core requirements
over starting optional features.

## 2. Required Technology

Use the following stack: - Latest stable Flutter. - Dart 3. -
`flutter_riverpod` with `riverpod_annotation` code generation. -
`go_router`. - `dio`. - `freezed`. - `easy_localization` for English and
Bangla.

Use mock data only. Do not add real API keys or depend on a real
backend.

## 3. Architecture and Project Structure

Organize code by feature:

``` text
lib/
  app/
  core/
    theme/
    localization/
    routing/
    storage/
  features/
    notices/
      data/
      domain/
      presentation/
```

Architecture rules: - Keep data access, business logic, and UI
responsibilities separate. - Screens and presentation widgets must never
import the data layer directly. - The presentation layer should
communicate through Riverpod providers/notifiers and domain-facing
abstractions. - Fetch notices through a repository abstraction. -
Implement the mock API behind the repository. A plain fake class is
acceptable; a Dio mock adapter is also acceptable. - Keep models
immutable where practical and use Freezed where it adds value. - Use
Riverpod code generation consistently if code generation is
configured. - Keep routing configured with `go_router`, even though the
primary experience is a single screen. - Do not introduce unnecessary
layers, packages, or abstractions.

## 4. Notice Data Model

The supplied mock data uses these fields:

  -----------------------------------------------------------------------
  Field                               Meaning
  ----------------------------------- -----------------------------------
  `id`                                Unique notice identifier

  `category`                          Notice category, such as `classes`,
                                      `general`, or `exams`

  `title_en`                          English title

  `title_bn`                          Bangla title

  `body_en`                           English body

  `body_bn`                           Bangla body

  `published_at`                      Publication time

  `is_read`                           Whether the notice has been read
  -----------------------------------------------------------------------

Use the supplied fictional notice data as the source for the local JSON
fixture. The brief describes 12 notices, while the visible example on
page 4 shows five sample records. Do not invent additional notice
content and present it as supplied data. If the full 12-record dataset
is not present in the project assets, make the fixture easy to extend
and document that limitation.

All user-facing text must be localized. Do not hard-code visible UI
strings in widgets.

## 5. Mock API and Repository

No real server is required. Implement a local fake API that behaves like
the specified endpoints:

  ------------------------------------------------------------------------
  Method and path                     Expected result
  ----------------------------------- ------------------------------------
  `GET /notices`                      `200` with
                                      `{ server_time, notices: [...] }`;
                                      returns all notices

  `GET /notices?filter=unread`        Same response shape; returns only
                                      notices where `is_read` is `false`

  `POST /notices/{id}/read`           `200` with `{ id, is_read: true }`;
                                      marks one notice as read

  `POST /notices/read-all`            `200` with `{ updated: <count> }`;
                                      marks all notices as read
  ------------------------------------------------------------------------

Requirements: - Keep read flags in the mock API's in-memory state. -
After a successful save, subsequent GET requests must return the updated
read state. - Persist read flags locally so they survive an app
restart. - Keep the API behind a repository; the UI must not call the
fake API directly. - Simulate network latency so the loading state can
be seen. The detailed state requirement specifies a **5-second delay**
for verifying skeleton loading; the mock API overview also mentions
approximately half a second. Use a configurable delay and default to 5
seconds for the required loading-state demonstration. Document the
setting so it can be changed easily. - Do not generate random failures.
Add a small debug switch or injectable one-shot failure controller that
makes the **next load** or **next save** fail once, then resets
automatically. - Support retry after a load failure. - Return
controlled, meaningful failures from the fake API; never expose raw
exception text to users.

## 6. Main Screen and UI Requirements

Create one notices screen containing:

-   A screen title: **Notices**.
-   A **Mark all read** action.
-   Filter chips for **All** and **Unread**.
-   An unread-count badge.
-   A scrollable list of notice cards.
-   Pull-to-refresh.
-   Inline card expansion to reveal the full notice body.

Each notice card should: - Show its title, category, and publication
time. - Show a clear unread indicator, such as a `New` label and/or an
icon. - Make unread status understandable without relying on color
alone. - Visually emphasize unread notices. - Fade read notices back
while keeping text legible. - Expand in place when tapped. - Mark the
notice read immediately when opened. - Update the unread count
immediately.

Do not navigate to a separate notice-details page.

### Optimistic read behavior

When a student opens an unread notice: 1. Update the UI immediately to
mark it read. 2. Update the unread count immediately. 3. Send the save
request through the repository. 4. If the save succeeds, retain the read
state. 5. If the save fails, restore the notice to unread and restore
the unread count. 6. Show a friendly snackbar with a **Retry** action.
7. Do not show a raw error message.

Apply the same optimistic-update and rollback principle to **Mark all
read**.

Protect all read actions against double taps and duplicate in-flight
requests. Ensure a failed operation cannot leave the local UI and
persisted state inconsistent.

### Empty, loading, and error states

Every list/fetch screen must implement all three states:

**Loading** - Display skeleton placeholders, not a blank screen or an
indefinite spinner. - Keep the mock API delay enabled. - Verify the
skeleton remains visible throughout the configured 5-second delay.

**Empty** - Show a friendly empty-state illustration/icon and message. -
For an empty Unread filter, use the message: **You're all caught up**. -
For an entirely empty notice collection, communicate that no notices are
available yet.

**Error** - Show a clear, friendly message such as **Couldn't load
notices**. - Include a **Retry** action. - Verify the error state using
the one-shot load-failure switch or by disabling network access if the
implementation uses a network-backed mock. - Verify Retry works after
the failure condition is cleared.

### Failed-save state

If marking a notice as read fails: - Roll the notice back to unread. -
Restore the unread count. - Keep the interaction understandable and
non-disruptive. - Show a snackbar similar to **Couldn't mark as read**
with a **Retry** action. - Do not show raw exception details.

### Visual direction

The interface should feel calm, clear, and easy to scan.

Suggested palette: - Primary cyan: `#0891B2` - Light cyan surface:
`#E6F6FA` - Dark text: `#0F2530` - Error/accent red: `#E5484D`

Design guidance: - Unread notices should stand out at a glance. - Read
notices should recede visually without becoming difficult to read. - Use
consistent spacing, typography, card shapes, and iconography. - Use
theme-defined colors and spacing rather than scattering raw values
through widgets. - Support both light and dark mode. - Maintain
accessible contrast and do not use color as the only unread indicator. -
Use the supplied wireframes as the visual reference: page 1 shows the
notice list, inline-expanded notice, and failed-save snackbar; page 2
shows loading, empty, and error states.

## 7. Localization

Support: - English (`en`) - Bangla (`bn`)

Use `easy_localization`. - Put all user-visible labels, messages, button
text, filter names, and error/empty-state copy in localization files. -
Localize notice title and body using the corresponding
`title_en`/`title_bn` and `body_en`/`body_bn` fields. - Ensure the
layout handles Bangla text without clipping or overflow. - Do not
hard-code user-facing strings in presentation widgets.

## 8. Persistence and State Management

Use Riverpod for application state.

The state should cover at least: - Notice collection. - Current
filter. - Expanded notice ID, if one notice is expanded at a time. -
Loading, empty, and error conditions. - Unread count. - In-flight read
operations. - Mark-all-read operation status. - Refresh status.

Persistence rules: - Store read flags locally. - Restore saved read
flags when the app starts. - Reconcile persisted flags with the mock
notice fixture before displaying the final state. - Ensure a successful
read remains read after app restart. - Ensure a failed optimistic save
is rolled back and is not accidentally persisted as a successful read.

Choose an appropriate local-storage package and keep storage access
behind a small abstraction. Do not add a real backend.

## 9. Optional Bonus Features

Only implement these after the required features work correctly: 1.
Category filter chips. 2. Swipe to mark a notice read or unread, with an
Undo action. 3. An attachment chip when a notice contains a link.

Do not let bonus features delay or destabilize the core requirements.

## 10. Testing and Verification

Verify the following behaviors manually and, where practical, with
automated tests:

-   Initial notice load.
-   Skeleton placeholders remain visible during the configured 5-second
    delay.
-   Empty state appears when the mock response contains no notices.
-   Error state appears after a one-shot load failure.
-   Retry succeeds after the failure switch resets.
-   All filter shows all notices.
-   Unread filter shows only unread notices.
-   Unread count is correct and updates immediately.
-   Opening a notice expands it in place and marks it read immediately.
-   Opening a read notice does not incorrectly decrement the unread
    count.
-   Successful read state is returned by the next GET.
-   Read state survives an app restart.
-   Failed single-read save rolls back the UI and unread count.
-   Failed mark-all-read operation rolls back correctly.
-   Snackbar Retry can successfully retry a failed save.
-   Double taps do not create duplicate operations.
-   Pull-to-refresh reloads the list.
-   English and Bangla layouts display correctly.
-   Light and dark themes are usable.
-   No raw exception text is displayed to users.

## 11. Code Quality and Commands

Before considering the work complete: - Run `dart format .`. - Run
`flutter analyze` and resolve all project issues introduced by this
implementation. - Run relevant tests. - Regenerate code for
Riverpod/Freezed when required by the project setup. - Do not leave
broken generated files, unused imports, avoidable analyzer warnings, or
placeholder TODO implementations for required features.

Do not claim a command passed unless it was actually run and its output
checked.

## 12. Deliverables

The completed submission must include:

1.  Git repository with at least **3 meaningful commits**.
2.  Flutter project with clean formatting and `flutter analyze`.
3.  README containing:
    -   How to run the app.
    -   Key architectural and technical decisions.
    -   Features intentionally cut or not implemented.
    -   What could be improved with more time.
    -   An AI usage log containing every prompt used, recorded one by
        one in a file.
4.  Screenshots of every required screen/state on one phone:
    -   Notices list.
    -   Notice opened inline.
    -   Failed-save rollback/snackbar.
    -   Loading.
    -   Empty.
    -   Error.
5.  A 30-second screen recording demonstrating the app.

Do not fabricate screenshots, test results, commits, or verification
claims.

## 13. Recommended Implementation Order

Work in this order and keep the app runnable at each stage:

1.  Inspect the existing repository and identify its current structure
    and dependencies.
2.  Set up the feature structure, theme, routing, and localization.
3.  Define the notice model and add the local JSON fixture.
4.  Implement the fake API, one-shot failure controls, local
    persistence, and repository.
5.  Implement Riverpod state management.
6.  Build the notice list, filters, unread badge, and notice cards.
7.  Add inline expansion and optimistic mark-as-read.
8.  Add Mark all read with optimistic update and rollback.
9.  Implement loading, empty, error, and retry states.
10. Add pull-to-refresh and verify persistence across restart.
11. Verify English/Bangla and light/dark modes.
12. Run formatting, analysis, and tests.
13. Prepare README, AI usage log, screenshots, recording, and meaningful
    Git commits.
14. Only then consider bonus features.

## 14. Agent Working Rules

-   First inspect the existing codebase before creating or changing
    files.
-   Preserve working project conventions unless they conflict with this
    brief.
-   Do not assume a file, package, feature, or test exists; inspect it.
-   Do not silently replace the required stack with a different
    framework or architecture.
-   Do not add a real API, API key, authentication system, or unrelated
    feature.
-   Keep the core user flow simple and reliable.
-   Explain significant design and implementation decisions in the
    README.
-   Keep the project understandable: the developer must be able to
    explain every submitted file and design choice.
-   When blocked by missing information, state the exact gap instead of
    inventing requirements.
-   Update the AI usage log with each AI prompt used during development.
-   Make small, meaningful changes and verify them before moving on.
-   Do not mark a requirement complete until it has been implemented and
    verified.
