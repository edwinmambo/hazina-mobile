# Hazina Mobile (`hazina-mobile`)

Offline-first **Flutter 3.50 + Dart 3.14 + `material_ui` + Riverpod 3 (`@riverpod`) + GoRouter + Dio + Drift SQLite** mobile OS for Kenyan **Chamas, Merry-Go-Rounds & SACCOs**, styled with the **Mercury** fintech design system (`DESIGN.md`).

## Direct Android APK Download (Always Latest)

- **Direct APK Download (Latest Release):** [hazina-release.apk](https://github.com/edwinmambo/hazina-mobile/releases/latest/download/hazina-release.apk)
- **All GitHub Releases:** https://github.com/edwinmambo/hazina-mobile/releases/latest
- **Web Companion:** https://edwinmambo.github.io/hazina-web/

## Key Capabilities

- **4-Step Chama Setup Wizard:** Create a Chama with unlimited contribution frequencies (`Daily`, `Weekly`, `Bi-Weekly`, `Thrice / Month`, `Monthly`, `Half-Yearly`, `Yearly`, `Ad-Hoc`, `Custom`), Merry-Go-Round turn rotation, group event turns, optional Chama loans, and single-point M-Pesa collection channels (`Send Money`, `Pochi`, `Till`, `Paybill`).
- **Real 1-Tap Google Sign-In & Modern Auth Hub:** Seamless Google Sign-In + Email/Phone registration with automatic phone pre-onboarding linking and WhatsApp deep-linked invites (`https://edwinmambo.github.io/hazina-web/join/<code>` and `hazina://join/<code>`).
- **Privacy-Safe M-Pesa SMS Parser & Split Contributions:** Paste an M-Pesa confirmation SMS (personal wallet balances are automatically stripped and never stored) and split one payment across multiple members in the same round using a full member checklist.
- **Custom Roles & Multi-Role Governance:** Assign multiple roles or create custom leadership roles (`Group Leader`, `Assistant Treasurer`, etc.) for small or large Chamas.
- **Biometric / 4-Digit Quick PIN Lock, Optical Privacy Blur & PDF Reporting:** Member Passbook PDFs, Treasurer AGM/Cycle Progress PDFs, and offline-first Drift SQLite caching with UUID-idempotent sync outbox.

## Commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format --line-length 100 lib/ test/
flutter analyze
flutter test
flutter build apk --release --dart-define=API_BASE_URL=https://YOUR_API_HOST/api/v1
```
