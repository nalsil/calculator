# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Flutter calculator application. Currently a minimal Flutter project with basic scaffold.

## Development Commands

### Setup
```bash
# Install dependencies
flutter pub get

# Verify Flutter environment
flutter doctor
```

### Running the App
```bash
# Run on connected device/emulator
flutter run

# Run on specific device
flutter devices  # List available devices
flutter run -d <device-id>

# Hot reload: Press 'r' in terminal
# Hot restart: Press 'R' in terminal
# Quit: Press 'q' in terminal
```

### Build Commands
```bash
# Build APK (Android)
flutter build apk

# Build app bundle (Android)
flutter build appbundle

# Build iOS (requires macOS)
flutter build ios

# Build for web
flutter build web

# Build for desktop (Windows)
flutter build windows

# Build for desktop (Linux)
flutter build linux

# Build for desktop (macOS)
flutter build macos
```

### Testing
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/widget_test.dart

# Run tests with coverage
flutter test --coverage
```

### Code Quality
```bash
# Run static analysis
flutter analyze

# Format code
dart format .

# Format specific file/directory
dart format lib/
```

### Clean & Reset
```bash
# Clean build artifacts
flutter clean

# Rebuild after clean
flutter pub get
```

## Project Structure

```
lib/
  main.dart          # App entry point with MaterialApp setup
```

## Architecture Notes

- **Entry Point**: `main.dart` contains the `main()` function and root `MainApp` widget
- **UI Framework**: Uses Material Design via `MaterialApp`
- **State Management**: Currently uses `StatelessWidget` (no state management configured)
- **Multi-Platform**: Supports Android, iOS, Web, Windows, Linux, and macOS

## Development Notes

- Flutter SDK version: ^3.9.2
- Linting: Uses `flutter_lints: ^5.0.0` package
- Material Design is enabled in `pubspec.yaml`
- No test directory exists yet - tests need to be created in `test/` directory
