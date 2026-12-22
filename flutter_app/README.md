# AutoShorts Flutter

Open this folder in VS Code. The app uses Flutter and Dart with the AutoShorts Render backend.

On this workspace, Flutter is available in `../scratch/flutter-sdk`. Local VS Code settings point to it. The SDK and local settings are excluded from Git, so a new checkout needs its own Flutter installation.

## Run locally

1. Install the Flutter extension in VS Code and install the Flutter SDK when prompted.
2. Install Android Studio and its Android SDK for Android development. Start an emulator or connect an Android phone.
3. Run `flutter doctor` to check your setup.
4. In the VS Code terminal run `flutter pub get`.
5. Select a device in the VS Code status bar and press F5.

For a quick browser preview, run `flutter run -d chrome`. The current Windows environment has Chrome available and does not have an Android SDK installed.

The default backend is `https://autoshorts-engine.onrender.com`. To use another backend, run `flutter run --dart-define=API_URL=https://your-backend.example`.

## Build

Run `flutter build apk` for an Android APK. The output is in `build/app/outputs/flutter-apk/`.

For iPhone, use a Mac with Xcode and the Flutter SDK. Run `flutter pub get`, open `ios/Runner.xcworkspace` in Xcode, and select your development team. Use `flutter build ipa` for an archive and export.

The project also includes web and desktop runners. Build them with `flutter build web`, `flutter build windows`, `flutter build macos`, or `flutter build linux` on the corresponding host.

## App behavior

The landing screen leads to login or registration. The studio includes dashboard statistics, video generation, history, scheduling and profile settings. The YouTube connection opens in the external browser.

The session lasts while the app is running. Sign in again after restarting. Live data and video generation require the Render backend to be available.
