# liga_indonesia

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Local API

The app uses the Liga Indonesia backend at
`http://192.168.1.9:3000/api/v1` by default. Start the backend and make sure
the phone/emulator can reach `192.168.1.9` on port `3000`. The app and backend
must be on the same local network when using a physical device.

To use a different backend address, run Flutter with:

```shell
flutter run --dart-define=API_BASE_URL=http://192.168.1.9:3000/api/v1
```

Public competition, club, player, match, and standings data is loaded from the
API. The database must contain these records for the lists to be populated.
The Fantasy squad is loaded and saved to the signed-in user's account. Guest
squad selections remain local to the current app session until the user signs
in. News is loaded from `/api/v1/news`; only published articles appear.

## Akun pengguna

Login dan pendaftaran tersedia dari tab **Profile**. Pendaftaran memakai
`POST /api/v1/auth/register`; login memakai `POST /api/v1/auth/login`.
Access token disimpan menggunakan secure storage perangkat dan dipakai untuk
memulihkan sesi melalui `/api/v1/auth/me`. Pendaftaran otomatis membuat tim
Fantasy di backend. Endpoint admin tidak digunakan oleh login pengguna.
