# Generator documentation

Deep documentation for the mEye generator (`create_app` scaffolding tool).

The generator creates new Flutter apps pre-configured with mEye's JSON-driven routing, theming, and app config system. It runs once when you bootstrap a host application.

---

## Quick navigation

### For newcomers: start here

1. **What is it?** → [What is the generator?](1-functional-guide/what-is-the-generator.md)
2. **Concepts** → [Concepts](1-functional-guide/concepts.md)
3. **Glossary** → [Glossary](1-functional-guide/glossary.md)

### For developers: how to run and extend it

1. **How it works** → [Architecture](2-developer-guide/architecture.md)
2. **Run it** → [Getting started](2-developer-guide/getting-started.md)
3. **Customize it** → [Extending](2-developer-guide/extending.md)

### For deep dives: internals and gotchas

1. **What files it creates** → [Templates catalog](3-implementation/templates-catalog.md)
2. **Known issues** → [Deviations from plan](3-implementation/deviations-from-plan.md)

---

## Full structure

```
documentation/generator/
  README.md                        ← You are here
  
  1-functional-guide/              ← For product owners & newcomers
    README.md                       ← Index
    what-is-the-generator.md        ← What it does, who uses it, when
    concepts.md                     ← Key ideas (scaffolding, templates, app config, etc.)
    glossary.md                     ← Term definitions
  
  2-developer-guide/               ← For developers using & extending the generator
    README.md                       ← Index
    architecture.md                 ← How it works internally
    getting-started.md              ← Run commands and troubleshooting
    extending.md                    ← Add/modify templates and scaffolding
  
  3-implementation/                ← For maintainers & deep troubleshooters
    README.md                       ← Index
    templates-catalog.md            ← Complete list of generated files
    deviations-from-plan.md         ← Real gotchas & TODOs in the code
```

---

## Source code reference

The generator source is located in:

- **Entry point:** `bin/create_app.dart`
- **Core logic:** `lib/src/generator/create_app_command.dart`
- **Rendering engine:** `lib/src/generator/template_engine.dart`
- **Route merging:** `lib/src/generator/app_config_generator.dart`
- **Dependency patching:** `lib/src/generator/pubspec_patcher.dart`
- **Templates:**
  - `lib/src/generator/templates/auth_templates.dart`
  - `lib/src/generator/templates/no_auth_templates.dart`
  - `lib/src/generator/templates/shared_templates.dart`

---

## Common tasks

**I want to understand what the generator does:**  
→ Read [What is the generator?](1-functional-guide/what-is-the-generator.md)

**I want to run the generator to create a new app:**  
→ Follow [Getting started](2-developer-guide/getting-started.md)

**I want to add a new template or modify the scaffolding:**  
→ Read [Extending](2-developer-guide/extending.md)

**I want to know exactly what files are created:**  
→ See [Templates catalog](3-implementation/templates-catalog.md)

**The generator is not working; I need to debug:**  
→ Check [Deviations from plan](3-implementation/deviations-from-plan.md) for known issues

**I want to understand the full architecture:**  
→ Read [Architecture](2-developer-guide/architecture.md) and browse the source code linked above

---

## Related documentation

- [mEye framework overview](../index.md)
- [App config format](../app_config.md)
- [JSON page specification](../json_page_spec.md)
- [Repository system](../repositories.md)

---

## Version

This documentation was written for mEye ^3.1.0. If you're using a significantly older or newer version, some details (dependency versions, file paths, template structure) may differ.
