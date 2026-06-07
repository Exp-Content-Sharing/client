# Client - Content Sharing Platform

This is a Flutter-based client application for the content sharing platform. It supports user authentication, content browsing with pagination, and uploading both text and video content.

## Project Overview

- **Purpose:** A cross-platform (primarily web/mobile) client for discovering, viewing, and uploading content.
- **Main Technologies:**
    - **Frontend Framework:** [Flutter](https://flutter.dev/)
    - **HTTP Client:** [Dio](https://pub.dev/packages/dio) with custom interceptors for authentication.
    - **Local Storage:** [Flutter Secure Storage](https://pub.dev/packages/flutter_secure_storage) for handling JWT tokens and user data.
    - **Video Playback:** [media_kit](https://pub.dev/packages/media_kit) for cross-platform video rendering.
    - **Deployment:** Dockerized web application served via Nginx, with Kubernetes Helm charts provided.

## Architecture

The project follows a feature-driven architecture:
- `lib/core/`: Contains shared logic, including the network client and configuration.
- `lib/features/`: Contains feature-specific logic organized by:
    - `auth/`: Sign-in and Sign-up flows.
    - `content/`: Content listing, detail pages, and upload functionality.
- `lib/features/<feature>/presentation/`: Pages and widgets specific to a feature.
- `test/`: Comprehensive test suite including widget tests and integration-style flow tests.

## Building and Running

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version specified in `pubspec.yaml`).
- [Dart SDK](https://dart.dev/get-started) (bundled with Flutter).

### Key Commands

- **Install dependencies:**
  ```bash
  flutter pub get
  ```

- **Run the app (Debug mode):**
  ```bash
  flutter run
  ```

- **Build for Web:**
  ```bash
  flutter build web --release
  ```

- **Run Static Analysis:**
  ```bash
  flutter analyze
  ```

- **Run Tests:**
  ```bash
  flutter test
  ```

- **Docker Build:**
  ```bash
  docker build -t content-sharing-client .
  ```

## Development Conventions

- **Code Style:** Adheres to the standard Flutter linting rules defined in `analysis_options.yaml` (uses `package:flutter_lints`).
- **Network Layer:** All API requests should use the shared `dio` instance from `lib/core/network/api_client.dart`.
- **State Management:** Currently uses standard `StatefulWidget` and `setState` for page-level state.
- **Testing:** Add widget tests for new UI components in `test/features/<feature>/`. Use `MockInterceptor` in `test/helpers/` for mocking API responses.
- **Environment Configuration:** Web builds use `web/config.json` for runtime configuration.
