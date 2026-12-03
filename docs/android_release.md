# Android release artifact

Nous publishes an ARM64-only APK while the bundled local inference runtime is
ARM64-only. From the repository root, build the optimized artifact with:

```powershell
flutter build apk --release --target-platform android-arm64 --split-per-abi
```

The build output is
`build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. A published artifact
must be renamed to `Nous-<version>-arm64-v8a-release.apk`, where `<version>` is
the version in `pubspec.yaml`, and accompanied by its SHA-256 checksum.

Release signing is intentionally environment-only. Provide all four variables
or none; a partial configuration fails before the build starts:

- `NOUS_KEYSTORE_PATH`
- `NOUS_KEYSTORE_PASSWORD`
- `NOUS_KEY_ALIAS`
- `NOUS_KEY_PASSWORD`

With no signing environment, Gradle produces an unsigned verification artifact.
Never commit a keystore, signing properties, passwords, or a signed release APK.
