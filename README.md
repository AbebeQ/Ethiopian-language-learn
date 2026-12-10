# Ethiopian Languages

A Flutter language-learning app for Amharic, Tigrigna, Afaan Oromo, Afar, Somali, and English.

## Features

- **Interactive Lessons**: Engage in interactive language lessons designed to improve your speaking, listening, reading, and writing skills.
- **Six Ethiopian and International Languages**: Learn Amharic, Tigrigna, Afaan Oromo, Afar, Somali, or English.
- **Progress Tracking**: Track your learning progress and achievements.
- **Quiz and Challenges**: Test your knowledge with quizzes and language challenges.
- **Community**: Connect with other learners and practice Ethiopian language skills.
- **Instructor**: Connect with personel instructor via video call.










## Installation

To run this app locally, follow these steps:

1. From this workspace, install Flutter dependencies:

   ```bash
   flutter pub get
   ```

## Backend

The NestJS/PostgreSQL API in `server/` is required. It stores accounts, profiles, lessons, course content, progress, leaderboard data, chat, and profile images. Configure PostgreSQL and `JWT_SECRET`, then follow [server setup](server/README.md) before signing in. The Flutter app defaults to localhost on desktop/web and `10.0.2.2` on Android emulators; use `--dart-define=API_BASE_URL=http://<host>:3001` for a physical device.

Linux desktop builds require the `libsecret-1` development package for secure local token storage.

## Contributions

Contributions to this project are welcome! If you find any issues or want to add new features, feel free to open a pull request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

The app is designed specifically for Amharic, Tigrigna, Afaan Oromo, Afar, Somali, and English learners.

