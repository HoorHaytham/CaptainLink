# Learning log

One short entry per build step: what we built, the concepts, what to be able to explain in the demo.

## Step 0: Setup (Nov 28)
- `flutter create --org com.hoor --platforms android .` gives the package ID `com.hoor.captain_link`, which is how Firebase identifies the Android app.
- `flutterfire configure` registered that app in Firebase project `captain-link-c95e6` (owned by the harhor11 Google account) and generated `lib/firebase_options.dart` + `android/app/google-services.json`.
- `main()` is async: `WidgetsFlutterBinding.ensureInitialized()` must run before `Firebase.initializeApp()`, because plugins talk to native code before `runApp`.
- The Firebase API key in those files is a public project ID, not a secret; security comes from Firestore/Storage rules. Real secrets (Gemini key) stay in Cloud Functions.
- Firebase requires 2-Step Verification on the Google account; without it the API just returns 403.

## Step 1: App shell (Dec 3)
- Theme (`app/theme.dart`): wireframe colours for light/dark + a `ThemeExtension` for extra brand colours; 4 fonts bundled in `assets/fonts` so the app looks the same offline.
- Languages: text lives in `app_en.arb` / `app_ar.arb`; `flutter gen-l10n` makes `AppLocalizations`. Choosing Arabic flips the whole layout right-to-left automatically.
- Provider (L6): `MultiProvider` at the root; `SettingsProvider` is a `ChangeNotifier` → `notifyListeners()` rebuilds the app with the new theme/language. SharedPreferences (L5) saves the choice for next launch.
- go_router: `StatefulShellRoute` = bottom bar where each tab keeps its history. The guard `appRedirect` (role + location → allowed or redirect) runs before every navigation: signed out → login; on login while signed in → home; coach can't open /client pages and vice versa. Tested in `test/redirect_test.dart`.
- Sign-in is still a fake `DevSessionProvider`; step 2 swaps it for Firebase Auth.

## Step 2: Auth + profile photo (Dec 3)
- Backend choice: Firebase Spark (Auth, Firestore, FCM) + Supabase free (Storage, later Edge Functions), because Blaze needs a card. The brief allows "any other storage backend".
- Sign-up = `createUserWithEmailAndPassword`, then a `users/{uid}` doc with name + role (+ photoUrl). Firebase keeps the login on the phone, so the session survives restarts (persistent sessions).
- `SessionProvider` listens to two live streams: `authStateChanges` (who) → `users/{uid}` snapshots (role). `notifyListeners()` re-runs the router guard, which sends each role home; a splash screen shows while loading.
- Firestore rules: read/write only your own user doc; the role can't change after sign-up (a client can't make themselves a coach).
- Photo: `image_picker` (camera/gallery, shrunk to 512 px) → Supabase Storage `avatars/{uid}/avatar.jpg`. Supabase trusts the Firebase ID token (third-party auth); its SQL policies check the token's `iss`/`aud` and only allow the folder named after its `sub` (the uid).
