# Fieldnotes 📍

A small Flutter app for the very normal field-agent problem of visiting shops all day and losing signal halfway through. Log what happened, keep it on the phone, and let sync catch up when the network comes back.

[▶ Watch the Fieldnotes demo on Google Drive](https://drive.google.com/file/d/1O6YfDN9NGy8vw0fHHMm5PsBhM7NRPHfb/view?usp=sharing)

## Give it a go

You’ll need Flutter and an Android or iOS device/emulator. From the project folder:

```sh
flutter pub get
flutter run
```

The app stores visits in SQLite on the device, so they stick around when you close and reopen it. The Today screen shows the visits for the current local day and each visit’s sync status.

## Try the offline bit

Turn off Wi-Fi and mobile data on the device. The status in the app should switch to **Offline**. Add a visit anyway. It should stay on the phone and wait. Turn connectivity back on, and the app will notice the change and try the queued visits again.

The app listens to network connectivity changes with `connectivity_plus`. That tells it whether the device has a network connection available. It doesn’t prove that the internet or a particular server can be reached. In this demo, sync goes to an in-memory local stub, not a real backend, so a true server outage needs a failing endpoint to demonstrate end to end.

## What’s inside

- Two screens, Today and Log a visit
- Shop name, outcome and optional note
- Optional shop-front photo, saved in app documents
- SQLite persistence across app restarts
- Retry queue with increasing delays and a five-minute cap
- BLoC state management for the visit list, connectivity and sync status
- A local stub endpoint so the sync flow can be developed without a server

## Project layout

```text
lib/
├── bloc/today/       # Today screen state and events
├── models/           # Visit data model
├── repositories/     # SQLite access
├── screens/          # Today and visit form
├── services/         # Sync worker and endpoint stub
└── widgets/          # Visit card
```

## Checks

```sh
flutter analyze
flutter test
```

The tests cover form validation and sync retry behavior, including persistence through a restart and duplicate protection when sync runs overlap.

## A couple of known edges

The endpoint is in memory, so “Synced” is only an acknowledgment from the demo stub and disappears when the app process ends. Connectivity status can say connected while the internet is unreachable, so actual upload errors are still handled by the retry worker. Background sync is not scheduled while the app is closed.

If I had another pass, I’d point the worker at a small idempotent API and add background scheduling. That would let us verify recovery across both network outages and app restarts against a durable server.
