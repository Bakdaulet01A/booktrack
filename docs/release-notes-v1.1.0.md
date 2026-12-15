# BookTrack v1.1.0

Second release of BookTrack, the Final Project for the Mobile Development course. Changes since [v1.0.0](https://github.com/Bakdaulet01A/booktrack/releases/tag/v1.0.0).

## What's new

- **Open in Open Library**: Book Details has a button that opens the book's page on openlibrary.org in the browser. If no browser opens, a message shows the link.
- **Saved confirmation**: after you save reading progress, My Library and Book Details show what was saved, for example "Saved: The Hobbit — 150 of 310 pages". Going back or discarding changes shows nothing.
- **Readable Retry**: the Retry button on the offline banners (Explore, My Library) now uses the banner's text colour in the light and dark themes; before, it was hard to read.

## Under the hood

- Answers that arrive after a screen is closed are dropped, with tests.
- Each of 17 named rules was broken on purpose and turned a test red (`docs/rule-tests.md`).
- 152 offline tests; a fast exam suite of 25 of them runs in about 6 s (`docs/test-suites.md`).

## Downloads

| File | For | SHA-256 |
|---|---|---|
| `booktrack-v1.1.0-arm64-v8a-release.apk` | most Android phones (64-bit ARM) | `62e28a058e8b11e19c7140169881c178d2ed270be814560b9aefb1f5968aae4c` |
| `booktrack-v1.1.0-armeabi-v7a-release.apk` | older 32-bit ARM phones | `5eafab51761aa94ab3c6c634ae5f8bf5dc355fc0241677a174d94436e32eb765` |
| `booktrack-v1.1.0-x86_64-release.apk` | x86_64 emulators | `d8878bb4faa86b11a80522718f5c3b7ad1d07a7a1fc998b6081d9da69ccf6fbb` |

`SHA256SUMS` (from the release archive) also lists the hashes of the debug symbol files; the symbols themselves are kept privately and are not published. Android 7.0 (API 24) or newer. Version 1.1.0, build 3 (version codes 1003 / 2003 / 4003 per ABI), and is signed with the same key as v1.0.0, so Android accepts it as an update of v1.0.0 (not yet tried on a device).

## Verified

- Signed with the same BookTrack release key as v1.0.0 (certificate SHA-256 `a93941cf5f06d02edcc1f845f2e8e9d85015c8bf0ef22399d8c37092960b55be`); `apksigner` verifies all three APKs.
- Built with `--obfuscate --split-debug-info` and `env/prod.json`; not debuggable; INTERNET and CAMERA permissions; applicationId `com.bakdaulet.booktrack`.
- 152 offline tests pass; `flutter analyze` reports no issues.

## Known limitations

- Not yet tested on a physical Android phone.
- MockAPI and DummyJSON are public demo services: the library is shared demo data, not a private account.
- iOS was not built (developed on Windows).

Full history: [CHANGELOG.md](https://github.com/Bakdaulet01A/booktrack/blob/v1.1.0/CHANGELOG.md).
