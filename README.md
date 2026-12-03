# Flutter Bonus Assignment - Md. Fayshal - 2220067 - Section 1

IUB CSE464 starter app with Firebase Authentication and Firestore. Sign in
with email and password or Google, then use **Go to Student List** to see and
manage live student records. The starter drawer and counter remain available.

`StudentModel` serializes the student ID, name, department and CGPA. The provider
uses separate Firestore document IDs for updates/deletes, and the new list screen
uses Firestore `snapshots()` and a `StreamBuilder` to display changes without
refreshing. New records appear first. Each account has its own private
`users/{uid}/students` collection. Previous top-level `students` demo records
are not migrated or exposed.

## Run against the cloud project

The app uses `assignent-bonus-2220067` by default:

```sh
flutter pub get
flutter run -d windows
```

Sign in with email and password on Windows. For Google Sign-In, run
`flutter run -d chrome`. After adding a student, find the account UID under
**Authentication → Users** and open **Firestore Database → Data →
users → UID → students**. The collection appears after the first successful
save. The app does not prepopulate it.

## Run locally with the Auth and Firestore emulators

Install Flutter, Firebase CLI and Java 21 or later. Run these in two terminals:

```sh
npx -y firebase-tools@latest emulators:start --only "auth,firestore" --project demo-flutter-bonus-2220067
```

```sh
flutter pub get
flutter run -d chrome --dart-define=USE_FIRESTORE_EMULATOR=true
```

Emulator mode does not require a Firebase login or cloud credentials. The
emulator UI is at `http://localhost:4000`. Use fake student
records only. Chrome supports email/password and the Auth Emulator's simulated
Google sign-in. On the Android emulator, use a debug build and email/password;
real native Google Sign-In requires cloud configuration.

If Windows uses an older Java, run `java -version` and point the first
terminal's `JAVA_HOME` and `PATH` at Java 21+. For example, if Android Studio's
bundled Java is recent enough and installed in your user profile:

```powershell
$env:JAVA_HOME = "$env:LOCALAPPDATA\Programs\Android Studio\jbr"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
```

## Refresh Firebase configuration

With the Firebase CLI signed into an account that can manage the project:

```sh
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure --project=assignent-bonus-2220067 --platforms=android,ios,web,windows --yes
npx -y firebase-tools@latest deploy --only firestore:rules --project assignent-bonus-2220067
```

Firebase deploy replaces the database's active rules; review or merge existing
rules first if the project is shared. Android Google Sign-In also needs the
debug/release signing SHA-1 registered for the correct Firebase Android app;
rerun `flutterfire configure` afterward. On iOS, configure the generated Google
client ID and reversed-client-ID URL scheme in `ios/Runner/Info.plist`. Never
commit service-account keys or other private credentials.

## Verification and submission

```sh
flutter analyze
flutter test
```

With both emulators running, `node test/firestore_rules_smoke.cjs` checks
email/password authentication, owner-only access, and field validation.

Demo sequence: sign in as the same test account in two tabs and keep the live
list open in both. Add a fake student in one tab, edit its CGPA, then delete it.
The list in the other tab should update without a refresh.

Submit the GitHub link in the assignment. GitHub uses hyphens in place of
spaces in repository names; the exact assignment title is retained above and
in the repository description. Give your instructor read access if the repository
is private. Upload the recording to Drive, give the instructor viewing access,
and paste the link into the assignment's private comment.
