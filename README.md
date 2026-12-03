# Flutter Bonus Assignment - Md. Fayshal - 2220067 - Section 1

IUB CSE464 starter app with Firestore-backed student management. Add a student,
open **Go to Student List** for the live records, then use the edit and delete
buttons on each row. The drawer and counter from the starter remain available.

`StudentModel` serializes the student ID, name, department and CGPA. The provider
uses separate Firestore document IDs for updates/deletes, and the new list screen
uses Firestore `snapshots()` and a `StreamBuilder` to display changes without
refreshing. New records appear first.

## Run locally with the Firestore Emulator

Install Flutter, Firebase CLI and Java 21 or later. Run these in two terminals:

```sh
firebase emulators:start --only firestore --project demo-flutter-bonus-2220067
```

```sh
flutter pub get
flutter run -d chrome
```

The app defaults to the emulator; it does not require a Firebase login or cloud
credentials. The emulator UI is at `http://localhost:4000`. For an Android
emulator, use a debug build; FlutterFire maps `localhost` to `10.0.2.2`.
Use fake student records only.

If Windows uses an older Java, run `java -version` and point the first
terminal's `JAVA_HOME` and `PATH` at Java 21+. For example, if Android Studio's
bundled Java is recent enough and installed in your user profile:

```powershell
$env:JAVA_HOME = "$env:LOCALAPPDATA\Programs\Android Studio\jbr"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
```

## Connect your own cloud Firebase project

The signed-in account hit its Google Cloud project quota during setup. The
repository contains a cloud configuration placeholder; it is **not** connected
to a live cloud project yet. Once you have project quota, create a new Firebase
project and its default Cloud Firestore database in the Firebase Console. Then:

```sh
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id> --platforms=android,ios,web --yes
firebase deploy --only firestore:rules --project <your-project-id>
flutter run -d chrome --dart-define=USE_FIRESTORE_EMULATOR=false
```

Use `dart pub global run flutterfire_cli:flutterfire configure ...` if the CLI
executable is not on `PATH`. Save the generated `lib/firebase_options.dart` for
your project. Never commit service-account keys or other private credentials.

**Demo rules only:** The included rules allow unauthenticated CRUD only on the
`students` collection and validate student fields. Anyone who can reach a
deployed demo database can still read, edit or delete its student records. Do
not deploy these rules to an existing or production database. After grading,
replace them with authenticated rules or disable access.

## Verification and submission

```sh
flutter analyze
flutter test
```

Demo sequence: keep the live list open in one tab, add a fake student in a
second tab, show the record appear without refreshing, edit its CGPA, then
delete it and show it disappear in both tabs.

Submit the GitHub link in the assignment. GitHub uses hyphens in place of
spaces in repository names; the exact assignment title is retained above and
in the repository description. Give your instructor read access if the repository
is private. Upload the recording to Drive, give the instructor viewing access,
and paste the link into the assignment's private comment.
