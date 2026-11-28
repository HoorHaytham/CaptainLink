# Learning log

One short entry per build step: what we built, the concepts, what to be able to explain in the demo.

## Step 0: Setup (Nov 28)
- `flutter create --org com.hoor --platforms android .` gives the package ID `com.hoor.captain_link`, which is how Firebase identifies the Android app.
- `flutterfire configure` registered that app in Firebase project `captain-link-c95e6` (owned by the harhor11 Google account) and generated `lib/firebase_options.dart` + `android/app/google-services.json`.
- `main()` is async: `WidgetsFlutterBinding.ensureInitialized()` must run before `Firebase.initializeApp()`, because plugins talk to native code before `runApp`.
- The Firebase API key in those files is a public project ID, not a secret; security comes from Firestore/Storage rules. Real secrets (Gemini key) stay in Cloud Functions.
- Firebase requires 2-Step Verification on the Google account; without it the API just returns 403.
