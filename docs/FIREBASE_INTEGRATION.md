Firebase integration summary

What was added:
- Firebase Auth (Email + Google) integrated; PHP backend remains authoritative for API tokens (client exchanges firebase UID with PHP server).
- Cloud Firestore: used for realtime chat (collections `chats/{chatId}/messages`), user profiles, and notifications read-state.
- Firebase Storage: image uploads (profile, events, places, chat). Client-side compression implemented in `StorageRepositoryImpl` for both `File` and `Uint8List` upload paths.
- FCM: configured with local notifications and navigation hooks; device tokens are still registered to PHP via existing HTTP endpoints.

Developer notes:
- Storage compression:
  - `lib/data/repositories/storage_repository_impl.dart` compresses `File` uploads and now compresses byte uploads via `_compressBytes`.
  - UI upload points should call repository methods (`UserRepositoryImpl.updateProfile`, `EventRepository` methods, etc.).
- Notifications:
  - `NotificationProvider` reads from Firestore for in-app listing; server uses stored device tokens to send pushes through FCM.
  - PushNotificationService shows local notifications and refreshes `NotificationProvider` on message arrival/tap.
- Tests:
  - `test/widget_test.dart` replaced with a self-contained widget test to avoid Firebase initialization in unit tests. Keep integration tests separate.

What to verify on backend:
- PHP endpoints accept `firebase_uid` and return API tokens as before.
- Endpoints to register/unregister device tokens exist and map tokens to user accounts.

How to run locally:
- Ensure `google-services.json` (Android) is in `app/` and, for iOS, the necessary plist is configured.
- Run:

```bash
flutter pub get
flutter analyze
flutter test
``` 

