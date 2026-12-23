# Auth — rules

Load when: editing the auth feature (sign-in/sign-out).

Handles user sign-in via Google, persists credentials, and maintains auth status stream. Self-contained: repository (IAuthRepository/GAuthRepository), actions (SignInAction/SignoutAction), models (AuthStatus), and UI (MiAuthWrapper/LoginPage).

## Conventions

- **Repository split:** IAuthRepository (abstract interface with StreamController<AuthStatus>) + GAuthRepository (Google Sign-In implementation). Both expose `status` stream for auth state changes.
- **Actions are dispatched:** SignInAction and SignoutAction each define a static `actionType` constant (`"signIn"`, `"signout"`) and implement `execute()` to invoke repository methods.
- **UI guards routes:** MiAuthWrapper wraps protected routes; checks auth status and redirects via `authRedirect` callback if needed.
- **AuthStatus enum:** unauthenticated → authenticated flow; also tracks error and debugMode states.
- **Storage integration:** credentials stored via StorageRepository (passed to IAuthRepository constructor).

## Reference docs

See documentation/features/simple-features.md § Authentication for detailed API contracts and platform-specific gotchas (Firebase config, serverClientId).
