# Waymark — Works Without Signal

Waymark is an offline-first Flutter app for recording shop visits. A visit is
written to the device before any network synchronization is attempted, so
agents can keep working without a connection.

The Waymark app icon features a location pin and route markers to reflect
reliable field visits, even when there is no signal. The 1024px source artwork
is in `assets/branding/waymark_icon.png`; platform-ready sizes are installed
for Android, iOS, and web.

## Features

- Record shop name, outcome, optional notes, and visit time.
- Browse today's visits, sorted newest first, with status counts.
- Persist visits locally in Hive and retain them after successful upload.
- Automatically retry pending/failed visits on startup and when connectivity
  returns; retry them manually from the dashboard.
- Recover visits left in `Syncing` after an interrupted process.
- Use a local mock server with idempotent visit IDs and a switch to simulate
  API failures.

## Technology

- Flutter / Dart, Material 3
- GetX for routing and reactive state
- Hive for persistent local storage
- Dio for the isolated HTTP remote data source
- connectivity_plus for network-state monitoring
- uuid for unique visit IDs
- intl for date and time formatting

## Architecture

```text
lib/
  app/                 App setup, routes, and GetX bindings
  core/                Theme and connectivity service
  domain/              Visit entity and repository contract
  data/
    models/            Hive visit model and adapter
    datasources/
      local/           Hive-backed visit data source
      remote/          Remote contract, mock, and Dio implementation
    repositories/      Local-first repository implementation
    services/          Synchronization orchestration
  presentation/
    controllers/       Reactive dashboard controller
    screens/           Today's Visits and Add Visit screens
```

The repository reads from Hive for all visit queries. The mock remote is used by
the app by default; `DioVisitRemoteDataSource` is the integration point for a
real server and sends the UUID in the `Idempotency-Key` header.

## Persistence and synchronization

On save, the form validates and writes a uniquely identified pending visit to
Hive. Only after that durable write succeeds does the UI return to the dashboard
and trigger a non-blocking sync attempt. Hive is never cleared after sync.

The sync service obtains pending and failed visits locally, persists `Syncing`
before upload, then stores `Synced` only after a successful acknowledgement.
Failures are persisted as `Failed` and increment the retry count. On app
startup, interrupted `Syncing` records are reset to `Pending`. A single global
sync run prevents overlapping operations, and visits are uploaded serially.

## Demonstration

1. Run the app and add one or more visits; they appear immediately in the visit
   log.
2. Switch on **Simulate API failures** to see failed sync status and retry
   counts. Saving and local browsing continue to work.
3. Switch failures off and tap **Retry sync**. Visits move to Synced.
4. To demonstrate offline capture, disable network access on the device, save
   visits, and confirm the dashboard shows them as pending. Restore connectivity
   to trigger automatic synchronization.
5. Close and reopen the app to confirm Hive retains the visit history.

## Run

```sh
flutter pub get
flutter run
```

## Tests

```sh
flutter test
```

The tests use temporary Hive directories and a controllable in-memory remote;
they cover persistence across reload, successful and failed sync, retry, and
interrupted-sync recovery.

## Known limitations

- The bundled mock server is in-memory and forgets its received-ID set when the
  process restarts. It is for local demonstration, not durable server behavior.
- `DioVisitRemoteDataSource` needs a configured server URL and a real backend
  before it can be used in production.
- Connectivity status indicates a network interface, not guaranteed internet
  reachability; API failures are handled independently.

## Next iteration

I would add an end-to-end integration test against a small persistent test API,
including process restart and connectivity transitions on a device, then
configure the Dio adapter with environment-based endpoint settings.
