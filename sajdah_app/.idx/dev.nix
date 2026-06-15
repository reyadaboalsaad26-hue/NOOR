{ pkgs, ... }: {

  # ── Project IDX configuration for Sajdah App ──
  # This file tells IDX what tools and SDKs to pre-install.
  # After first open, run: flutter pub get && flutter build apk --release

  channel = "stable";

  # Pre-install Flutter + Android SDK + Java
  packages = [
    pkgs.flutter
    pkgs.dart
    pkgs.jdk17
    pkgs.android-tools          # adb, fastboot
    pkgs.gradle
    pkgs.git
  ];

  # Environment variables
  env = {
    ANDROID_HOME = "${pkgs.android-sdk}";
    FLUTTER_ROOT = "${pkgs.flutter}";
    GRADLE_OPTS = "-Xmx4g -Dorg.gradle.daemon=false";
  };

  # Post-startup tasks
  idx = {
    extensions = [
      "dart-code.flutter"
      "dart-code.dart-code"
      "bierner.github-markdown-preview"
    ];

    workspace = {
      onCreate = {
        # Runs once when the workspace is first created
        install = ''
          flutter config --android-sdk "$ANDROID_HOME"
          flutter precache
          flutter pub get
          echo "✅ Dependencies installed. Ready to build!"
        '';
      };

      onStart = {
        # Runs every time the workspace starts
        welcome = ''
          echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
          echo "  Sajdah – Islamic Prayer App"
          echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
          echo ""
          echo "  📌 Build APK:"
          echo "     flutter build apk --release --split-per-abi"
          echo ""
          echo "  📌 Run on device/emulator:"
          echo "     flutter run"
          echo ""
          echo "  📌 Run tests:"
          echo "     flutter test"
          echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        '';
      };
    };

    # Enable Android emulator
    enableAndroid = true;

    # Enable web preview
    enableWeb = true;
  };
}
