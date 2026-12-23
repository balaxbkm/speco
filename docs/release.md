# Building and releasing Speco

## Run it

```
flutter pub get
flutter run --flavor dev
```

`dev` installs as "Speco Dev" beside the real app. Both flavors show Google's
test ads until you add your own IDs.

## Check it

```
dart analyze
flutter test
```

Add `--dart-define=SHOTS=/some/folder` to save a picture of each screen.

## Before the first release

1. **Check every exam preset against the official notice.** The numbers in
   `assets/data/exam_presets.json` were gathered from exam guides, not from
   the exam bodies. Wrong limits mean rejected forms.
2. Add a contact address to `assets/data/privacy_policy.md`, and publish the
   same text at a public web address. Both stores ask for the link.
3. Create the AdMob apps and units. In AdMob, open Privacy & messaging and
   publish a European consent message, and an IDFA message for iOS. Without
   them the consent form never appears.
4. Never tap your own live ads. Use the test IDs for testing.

## Real IDs and keys

None of these files go in git.

| File | Holds |
|---|---|
| `config/prod.json` | Ad unit IDs. Copy `config/prod.example.json`. |
| `android/key.properties` | Signing key and Android AdMob app ID |
| `ios/Flutter/Admob.xcconfig` | `ADMOB_APP_ID=ca-app-pub-...~...` |

`android/key.properties`:

```
storeFile=../speco-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
admobAppId=ca-app-pub-...~...
```

`storeFile` is read from the `android` folder. Make the key once and back it up:

```
keytool -genkey -v -keystore speco-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

## Android

```
flutter build appbundle --release --flavor prod --dart-define-from-file=config/prod.json
```

Output: `build/app/outputs/bundle/prodRelease/app-prod-release.aab`.

- Runs on Android 7.0 (API 24) and newer.
- In Play Console, create a one-time product with ID `remove_ads_pro`, set the
  price and activate it. It works only in builds installed from a Play test
  track, with your account added as a licence tester.
- Data safety form: photos and files are not collected. Declare what the
  AdMob SDK collects (device IDs, approximate location, ad interactions), and
  that the app contains ads.

Permissions in the app: internet, network state, and gallery writing on
Android 10 and older. The ads and billing libraries add the advertising ID and
billing permissions. There is no camera permission, because photos are taken in
the phone's own camera app.

## iOS

Needs a Mac with Xcode.

```
flutter build ipa --release --dart-define-from-file=config/prod.json
```

- Bundle ID `com.ansverse.speco`. Choose your team under Signing in Xcode.
- In App Store Connect, create a non-consumable purchase `remove_ads_pro`.
  "Restore Purchases" is in Settings and in the Pro sheet.
- Add the current SKAdNetwork list from Google's AdMob iOS guide to
  `ios/Runner/Info.plist`. Only Google's own entry is there now.
- To get a separate dev app, duplicate the Runner scheme and build
  configurations in Xcode as `dev` and `prod`. Until then, leave out
  `--flavor` on iOS.

## How ads behave

- Banner on Home and Exam presets only.
- A full-screen ad can appear after exports 2, 4, 6 and so on, only when Done
  is tapped on the result. Saving and sharing the same file is one export.
- With Pro, the ad library is not started.

## Store text

Do not claim the app is fully offline: ads and purchases use the internet.
"Photos and PDFs are never uploaded" is true.
