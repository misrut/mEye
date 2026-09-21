# Progress Form — Functional Guide

Multi-step form component with section-based progress tracking. Displays fields in a responsive sidebar (desktop) or linear progress (mobile), with automatic Next/Previous button navigation.

## Quick start

In your page JSON, render a multi-section form:

```json
{
  "component": "progressForm",
  "mainTitle": "Complete Your Profile",
  "mainSubTitle": "Step by step",
  "sections": [
    {
      "sectionName": "Personal Info",
      "sectionIcon": "person",
      "mainTitle": "Tell us about you",
      "pages": [
        {
          "pageTitle": "Name & Email",
          "fields": [...]
        }
      ]
    }
  ]
}
```

**Key concept:** Sections contain pages; pages contain fields. Progress is tracked via `${sectionIndex}` and `${pageIndex}` state keys.
