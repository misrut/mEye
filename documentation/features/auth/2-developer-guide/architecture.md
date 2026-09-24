# Authentication Architecture

## Core Classes

**AuthStatus enum** (`lib/src/features/auth/model/AuthStatus.dart`)
- States: `uninitialized`, `unauthenticated`, `authenticated`, `error`, `debugMode`
- Emitted via `IAuthRepository.status` stream; watched by AppBloc and MiAuthWrapper

**IAuthRepository** (abstract, `lib/src/features/auth/repositories/IAuthRepository.dart`)
- Holds `StorageRepository` dependency; broadcasts `StreamController<AuthStatus>` to `status` getter
- Contract methods: `isSignedIn()`, `signIn()`, `signOut()`
- `init()` — checks stored `USER_ID` on startup, emits authenticated or unauthenticated
- `completeSignIn(userId, token)` — writes to storage, emits authenticated
- `completeSignOut()` — emits unauthenticated
- Host apps subclass to inject custom providers

**GAuthRepository** (`lib/src/features/auth/repositories/GAuthRepository.dart`)
- Google Sign-In implementation; lazy-initializes via `_ensureInitialized()` (platform-specific config)
- `signIn()` — calls `googleSignIn.authenticate()`, extracts ID token + user info (name, email)
- `getIdToken()` — lightweight non-interactive token refresh via `attemptLightweightAuthentication()`
- Throws `MiException('MIS-UI-AUTH-CANCELLED')` if user cancels sign-in

## Action Dispatchers

**SignInAction** (`lib/src/features/auth/actions/SignInAction.dart`, type: `"signIn"`)
- Resolves `action['token']` and calls `authRepository.completeSignIn(userId, token)`
- Consumed after Google flow extracts ID token

**SignoutAction** (`lib/src/features/auth/actions/SignoutAction.dart`, type: `"signout"`)
- Calls `authRepository.signOut()` (deletes storage, emits unauthenticated)

## UI Wrapper

**MiAuthWrapper** (`lib/src/features/auth/ui/MiAuthWrapper.dart`)
- Stateful; watches `AppBloc` for auth status changes
- Calls `authRedirect` callback (from MiRouter) on mount and per state change
- If callback returns non-null path, navigates via `GoRouter.replace()`
- Shows loading/error widgets during redirect or if status is `uninitialized`/`error`

**LoginPage** (`lib/src/features/auth/ui/LoginPage.dart`)
- Reserved placeholder (currently empty); host apps populate with sign-in button/form
