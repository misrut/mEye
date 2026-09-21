# GL — rules

Load when: editing the GL (generic layout/router) feature.

Renders generic UI from JSON config via MyRouter and GLPage; enables serverless page customization. Couples GLCubit state management with MiPage JSON dispatch and GoRouter for web/mobile branching.

## Conventions

- **Cubit pattern:** GLCubit extends MiCubit, manages GLState (immutable with copyWith), overrides `invokeCustomAction()` (currently no-op) and `handleError()` to emit silentError messages.
- **Router factory:** MyRouter splits web (dynamic URL routing via `/:URL`) and mobile (multi-route appRouter); expose as static `router` getter.
- **GLPage:** Stateful widget mounts GLCubit and merges `uiConfig` JSON into pageArgs before passing to MiPage<GLCubit>.
- **Error handling:** GLCubit catches MiException; emits PageState.silentError with message (2s timeout).
- **DefaultPage:** Route resolver for pattern matching (`:param` syntax); used as mobile fallback.

## Reference docs

See documentation/features/simple-features.md § GL for detailed GLState fields, route config structure, and error recovery patterns.
