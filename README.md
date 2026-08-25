# Tiny Mac App Template

A deliberately small, dependency-free starting point for focused native macOS
utilities built with SwiftUI and distributed through GitHub Releases.

## Use This Template

1. Select **Use this template** on GitHub and create a repository for the app.
2. Clone the new repository.
3. Configure its app name and bundle identifier once:

```sh
scripts/configure.sh "Example Tool" com.example.example-tool
scripts/verify.sh
```

The configurator renames the Swift package, executable target, source and test
directories, app entry point, display name, and release metadata. It refuses to
run after the placeholder has already been replaced.

## Included Harness

- Swift 6.2 package using SwiftUI, MainActor default isolation, and strict
  concurrency.
- Swift Testing smoke coverage.
- Repository-local Swift module caches for managed environments.
- Doctor, format lint, test, build, package, and GitHub Release scripts.
- Native `.app` assembly, optional app-icon compilation, code signing, ZIP
  archive creation, and SHA-256 checksum generation.
- An end-to-end template rehearsal covering configuration, verification,
  package metadata, signing, archive integrity, and one-shot configuration.

Run the normal checks with:

```sh
scripts/verify.sh
VERSION=0.1.0 scripts/package.sh
```

Add an `Resources/AppIcon.icon` asset or `Resources/AppIcon.icns` when the app
has an icon. Releases are explicit publication actions:

```sh
scripts/release.sh 0.1.0
```

Open `Package.swift` in Xcode for previews and interactive development.
