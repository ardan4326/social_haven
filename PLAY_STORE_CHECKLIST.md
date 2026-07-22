Play Store Release Checklist

- [ ] Update `versionCode` and `versionName` in `app/build.gradle.kts`.
- [ ] Generate and securely store Android signing key (keystore) and add signing config to Gradle.
- [ ] Add `keystore.properties` to `.gitignore` and reference signing config in `app/build.gradle.kts`.
- [ ] Verify `minSdkVersion` and `targetSdkVersion` compatibility (target latest stable Android SDK).
- [ ] Remove debug flags and logging for release builds (`debugPrint`, dev-only endpoints).
- [ ] Ensure `android:exported` attributes set correctly for activities/services in `AndroidManifest.xml` (Android 12+ requirement).
- [ ] Add proper notification icon (white-on-transparent) and configure `default_notification_icon` in manifest for FCM.
- [ ] Verify Firebase `google-services.json` is present in `app/` and matches production project.
- [ ] Add SHA-1 and SHA-256 keys to Firebase console for Google Sign-In.
- [ ] ProGuard / R8: enable and test release build, add rules for Firebase and dependencies if required.
- [ ] Verify runtime permissions flows and privacy-sensitive features are documented.
- [ ] Add Privacy Policy and link in Play Console (and inside app if required).
- [ ] Run `flutter build appbundle` and test the generated AAB (`bundletool` or internal testing track).
- [ ] Test push notifications (FCM) and background handlers on physical devices.
- [ ] Test login flows (email, Google) end-to-end including server token exchange with PHP backend.
- [ ] Verify image upload/download (compressed images) work on release build and performance is acceptable.
- [ ] Check battery/network impact of background services (FCM, realtime streams) and adjust if needed.
- [ ] Prepare release notes and screenshots for Play Console.
- [ ] Run final `flutter analyze` and `flutter test` before publishing.

Notes:
- Keep PHP backend authoritative for user/account actions; ensure server accepts `firebase_uid` where applicable.
- Ensure device-token registration endpoints on PHP are ready to receive tokens and trigger FCM.
