# Authentication Overview

## What It Does

Auth handles three core tasks: user sign-in (extracting ID token and user info from Google), persisting credentials to secure storage, and streaming auth status (unauthenticated, authenticated, error, debugMode) for route guards and UI adapters.

## Why It's Isolated

Auth is a thin wrapper over Google Sign-In and local storage—no API calls, no complex state. The abstract IAuthRepository contract lets host apps subclass and inject custom providers (SAML, OAuth2, mock) without touching meye's core. SignInAction and SignoutAction are bare-bone dispatchers; the real work lives in the repository.

## Real Usage

Host app constructs `GAuthRepository(storageRepository, serverClientId)`, registers it in MiCubit, and calls `init()` on startup to restore session. MiAuthWrapper watches `authStatus` stream and redirects unauthenticated users to `/login`. MiRouter's `authRedirect` hook then gates routes based on `pageConfig['requireAuth']`.
