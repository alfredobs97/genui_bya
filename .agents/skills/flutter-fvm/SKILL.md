---
name: flutter-fvm
description: Always use FVM (Flutter Version Management) when executing Flutter or Dart commands in this project.
---

# Always Use FVM for Flutter and Dart Commands

This skill enforces using `fvm` for all command-line operations related to Flutter or Dart within this repository.

## When to use this skill
- Whenever you need to execute any `flutter` command (e.g., `flutter analyze`, `flutter pub get`, `flutter test`, `flutter run`, etc.).
- Whenever you need to execute any `dart` command (e.g., `dart format`, `dart analyze`, etc.).

## Instruction
- Do **NOT** run raw `flutter <command>` or `dart <command>` commands directly.
- Always prefix the execution with `fvm`.
- Examples:
  - Instead of `flutter analyze`, use `fvm flutter analyze`
  - Instead of `flutter pub get`, use `fvm flutter pub get`
  - Instead of `flutter test`, use `fvm flutter test`
  - Instead of `dart format .`, use `fvm dart format .`
