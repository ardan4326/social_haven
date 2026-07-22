Release notes (summary)

- Added Firebase features:
  - Auth (email + Google), Firestore realtime chat, Firebase Storage, FCM push notifications.
- Notifications:
  - In-app notifications list and mark-as-read (Firestore). Local notification display when messages arrive.
- Image handling:
  - Client-side compression for `File` and `Uint8List` uploads in `StorageRepositoryImpl`.
  - UI image caching added (`cached_network_image`) on main pages.
- Architecture:
  - Providers refactored to extend `BaseProvider` for consistent loading/error handling.
- Tests:
  - Widget test updated to a self-contained counter to avoid Firebase initialization during unit tests.

Next steps:
- Complete Play Store checklist and finalize signing configs.
- Add end-to-end integration tests for login flows and push notifications.
- Coordinate with backend to verify device-token registration and `firebase_uid` handling.
- Update README with developer setup and deployment instructions.

