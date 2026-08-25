# Tiny Mac App - Agent Operating Manual

This repository is for one focused native macOS utility built with SwiftUI and
distributed through GitHub Releases.

## Prime Directive

Keep it small. The app should have one short-sentence job, one primary window
or menu-bar surface, and no accounts, backend, analytics, ads, or telemetry.
Avoid network access unless the app's single job strictly requires it. Prefer
Apple frameworks over dependencies when they provide equivalent behavior.

Do not create Domain, Data, DesignSystem, Core, or Utilities modules by default.
Start in the app target and extract only after real complexity appears.

## Definition of Done

1. Logic change: reproduce with a failing Swift Testing test, fix it, then run
   `scripts/test.sh`.
2. Swift source change: run `scripts/lint.sh`.
3. App change: run `scripts/build.sh`.
4. UI change: launch the built app and inspect the changed flow.
5. Harness change: run `scripts/verify.sh` and `scripts/test-template.sh`.
6. Release: run `scripts/release.sh <version>` only after manual exercise and
   explicit owner authorization.

Never claim a command passed without running it. Never weaken or delete a test
to make a change green.

Use Swift 6 strict concurrency, structured concurrency, value types, and native
macOS controls. Keep SwiftUI view bodies declarative and put testable operations
in small non-view types. Do not add signing capabilities, entitlements, network
domains, or credentials without explicit owner approval.

Preserve unrelated work and never use destructive Git commands to clean the
checkout. For non-trivial work, use a task branch or isolated worktree.
