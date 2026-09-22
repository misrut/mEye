# Exception Hierarchy and Handling

Custom exception hierarchy rooted in `MiException` with specialized subclasses for validation, snackbar display, and silent halting. Exceptions thrown by action processors are caught in `MiCubit.handleError()` and dispatched to emit appropriate state changes and UI feedback.

## MiException

Main exception class carrying error code, message, and optional contextual data. Base for all custom exceptions in the app.

**Location:** `lib/src/core/models/MiException.dart`

- Constructor: `MiException({errorCode, message, data?})`.
- Factory: `MiException.somethingWentWrong()` returns generic error (code 'INTERNAL-MIS-00').
- Not a true Dart `Exception` but caught in try-catch blocks and re-thrown by actions.

## CustomException

Older base exception class (rarely used; `MiException` preferred). Two fields: errorCode and message only (no data).

**Location:** `lib/src/core/models/CustomException.dart`

- Kept for backward compatibility; use `MiException` in new code.

## ValidationException

Thrown when form validation fails (required field empty, invalid format, etc.). `MiCubit.handleError()` emits no state change; assumes validators already showed field-level feedback.

**Location:** `lib/src/core/exception/ValidationException.dart`

- Extends `MiException` with fixed errorCode 'UI-003'.
- Constructor: `ValidationException(message?, data?)`.

## SnackbarException

Thrown to display error as non-blocking snackbar (e.g., API failure, business logic error). `MiCubit.handleError()` emits `silentError` state with the message, shows snackbar, then emits `silentSuccess` after 2 seconds.

**Location:** `lib/src/core/exception/SnackbarException.dart`

- Extends `MiException`; default errorCode 'UI-002' if not supplied.
- Message is required; used in snackbar UI.

## DoNothingException

Thrown to silently halt action execution without any error UI or message. Used when business logic forbids an action (e.g., navigation guard prevents route change).

**Location:** `lib/src/core/exception/DoNothingException.dart`

- Extends `MiException`; default errorCode 'UI-000', message 'Do Nothing'.
- `MiCubit.handleError()` catches and emits no state change; action chain stops.

## IMiExceptionHandler

Interface for interpreting API error responses and extracting error codes/messages. Decouples API layer from any specific response format.

**Location:** `lib/src/core/exception/IMiExceptionHandler.dart`

- Getters: `statusCodeKey`, `statusMessageKey`, `successCode`, `errorCode`.
- Method: `handleErrorResponse(Map? data)`.
- Used by `APIRepository` and `ApiCallAction` to check if response succeeded or failed.

## MiExceptionHandler

Concrete implementation of `IMiExceptionHandler`. Defines standard keys and success code for mEye API backend.

**Location:** `lib/src/core/exception/MiExceptionHandler.dart`

- Keys: `STATUS_CODE`, `STATUS_MESSAGE`; success code: `MIS-200`; default errorCode: empty string.
- `handleErrorResponse()` is empty (no-op).
- Used by `APIRepository` to validate responses and throw `SnackbarException` on failure.
