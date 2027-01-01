# Jesselicious contracts

This internal Dart package contains data-only boundaries shared by the app host and isolated Jesselicious
feature modules. The journal insights contract accepts derived training-day metrics and optional mood/period
signals; it intentionally contains no note text, record IDs, persistence, UI, or platform APIs.

The host is responsible for adapting app records and honoring tracker opt-ins. Feature packages may depend on
these contracts and Dart SDK libraries, but must not import app implementation paths.
