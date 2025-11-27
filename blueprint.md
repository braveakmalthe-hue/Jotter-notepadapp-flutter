# Jotter App Blueprint

## Overview

Jotter is a comprehensive Android notepad app designed for seamless note-taking, organization, and effortless recall across all devices.

## Project Style, Design, and Features

### Version 1.0.0

*   **Project Initialization:**
    *   Set up the initial Flutter project structure.
    *   Configured the `pubspec.yaml` with the app name `jotter` and a descriptive summary.
    *   Set `publish_to: "none"` to prevent accidental publishing.

*   **Core Dependencies:**
    *   **`google_fonts`**: Integrated for custom typography to enhance the visual appeal of the app.
    *   **`provider`**: Chosen for state management to handle the application's data flow and UI updates efficiently.
    *   **`go_router`**: Implemented for declarative navigation, enabling a robust and scalable routing solution.
    *   **`shared_preferences`**: Used for simple, persistent key-value data storage, such as user settings.
    *   **`intl`**: Included for internationalization and localization, allowing for easy formatting of dates and other locale-specific data.
    *   **`uuid`**: Added to generate unique identifiers for notes.

*   **Development Dependencies:**
    *   **`flutter_lints`**: Enforced to maintain code quality and consistency.
    *   **`flutter_launcher_icons`**: Configured to generate custom app launcher icons from an image asset.

*   **App Icon:**
    *   A custom launcher icon is specified at `assets/icons/dreamflow_icon.jpg`.

## Current Plan

*   **Objective**: Set up the initial project structure and dependencies for the Jotter app.
*   **Steps:**
    1.  ~~Update `pubspec.yaml` with app details and dependencies.~~ (Completed)
    2.  ~~Run `flutter pub get` to install the new dependencies.~~ (Completed)
    3.  Create the basic folder structure for the app (e.g., `lib/screens`, `lib/models`, `lib/providers`).
    4.  Set up the main application theme and text styles using `google_fonts`.
    5.  Implement the basic routing using `go_router`.
    6.  Create a simple home screen to display notes.
