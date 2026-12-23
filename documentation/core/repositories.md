# Core Repositories

Abstraction layer for data access: encrypted storage, HTTP client, app state, user data, and error reporting.

## StorageRepository

Encrypted local storage via Flutter Secure Storage (platform-native encryption).

**Location:** `lib/src/core/repositories/StorageRepository.dart`

- `init()` — load keys to memory on startup
- `write()`, `get()`, `delete()` — key-value persistence
- `readSync()` — fast in-memory read (no I/O)
- **Gotcha:** `readSync()` reads cache populated at `init()`, not live storage

## APIRepository

HTTP client wrapping Dio; handles multiple base URLs (API, assets, public), token management, error logging.

**Location:** `lib/src/core/repositories/APIRepository.dart`

- `post()` — HTTP request with header/token injection, error handling, optional response headers
- `updateToken()`, `setTokenFromStorage()`, `clear()` — token lifecycle
- **Gotcha:** 403 responses trigger `authRepository.signOut()`; all errors logged to crash reporter if provided

## IAppRepository (Abstract)

Contract for app-level state: status tracking and configuration retrieval.

**Location:** `lib/src/core/repositories/IAppRepository.dart`

- `init()`, `ready()` — init to uninitialized, then working status
- `updateStatus()` — emit status changes on stream
- `getAppConfig()` — abstract; implemented by subclass

## AppRepository

Concrete implementation of app status and config loading (API or bundled).

**Location:** `lib/src/core/repositories/AppRepository.dart`

- `getAppConfig()` — fetch via injected callback (API or bundled JSON)
- `updateStatus()` — emit status on broadcast stream
- `clear()` — reset cached config
- **Gotcha:** config callback determines API vs. bundled; no retry logic

## IUserRepository (Abstract)

Contract for user data management.

**Location:** `lib/src/core/repositories/IUserRepository.dart`

- `getUserFromAPI()` — abstract; subclass fetches user details
- `setUser()` — cache user, persist ID to storage
- `clear()` — clear cache and storage

## MiUserRepository

Concrete user repository; fetches from `/gl` API endpoint with workflow pattern.

**Location:** `lib/src/core/repositories/MiUserRepository.dart`

- `getUserFromAPI()` — GET user from storage ID via `/gl` endpoint (workflow: `user`, action: `getUserDetails`)
- Caches result in the base `user` field (read it through `IUserRepository.user`)
- **Gotcha:** only fetches if USER_ID already in storage

## MiDataKeys

Injectable, immutable key schema for identity/session data (`lib/src/core/config/MiDataKeys.dart`). Defaults equal the literals mEye always used.

- Fields and defaults: `userId` = `USER_ID`, `merchId` = `MERCH_ID`, `merchRole` = `MERCH_ROLE`, `userType` = `USER_TYPE`, `merchantType` = `MERCHANT_TYPE`, `userStorageKey` = `USER_ID`, `tokenStorageKey` = `TOKEN`, `responseDataKey` = `DATA`, `userWorkflow` = `user`, `getUserDetailsAction` = `getUserDetails`
- Shared default: `MiDataKeys.defaults`
- Injection: optional named constructor param `dataKeys` on `StorageRepository`, `APIRepository`, `IUserRepository` (and `MiUserRepository`), `IAuthRepository` (and `GAuthRepository`), and `User` (field `keys`)
- **Gotcha:** `userStorageKey` and `tokenStorageKey` are secure-storage keys. Changing them logs every installed user out.

## IMiReportingRepository

Interface for crash/error reporting (pluggable: Crashlytics, Sentry, custom).

**Location:** `lib/src/core/repositories/IMiReportingRepository.dart`

- `reportError()` — report exception with optional stack trace and fatal flag
- `log()` — custom debug message
- Optional integration: APIRepository logs errors if provided
