# Progress Form — Overview

## What it does

Renders a multi-step form with sections and pages. Tracks progress via sidebar (large layouts) or linear progress bar (compact). Automatically manages Next/Previous navigation and updates internal state keys.

## Layout hierarchy

**Section** (multiple steps)
  → **Page** (substeps within a section)
    → **Fields** (form inputs on each page)

Each page displays its fields in a responsive grid (full-width or half-width depending on `full: true/false` config).

## Responsive layouts

- **Compact (<600dp):** No sidebar; linear progress bar at top; all content stacked vertically.
- **Medium/Large:** 30-35% sidebar with progress indicator; 65-70% body area for form.

Sidebar shows completed/current/pending sections with icons and progress indicator (dotted line).

## Example: Two-section form

```json
{
  "component": "progressForm",
  "mainTitle": "Onboarding",
  "mainSubTitle": "Welcome",
  "sections": [
    {
      "sectionName": "Account",
      "sectionIcon": "shield",
      "pages": [
        {
          "pageTitle": "Email",
          "pageSubTitle": "Enter your email",
          "fields": [
            {
              "component": "textField",
              "label": "Email",
              "full": true
            }
          ],
          "nextButton": {
            "label": "Continue",
            "onNext": {"actionType": "validateEmail"}
          }
        }
      ]
    },
    {
      "sectionName": "Profile",
      "sectionIcon": "person",
      "pages": [
        {
          "pageTitle": "Name",
          "fields": [
            {
              "component": "textField",
              "label": "Full Name",
              "full": true
            }
          ],
          "nextButton": {
            "label": "Complete"
          }
        }
      ]
    }
  ]
}
```

## State tracking

Internal keys:
- `${sectionIndex}` — current section (0-based).
- `${pageIndex}` — current page within section (0-based).

Use these in field bindings or action conditions: `{"ref": "${sectionIndex}"}` resolves to the current section index.

## Navigation

- **Next button:** Move to next page; if last page in section, advance to next section's first page.
- **Previous button:** Move to previous page; if first page, go back to last page of previous section.
- **Back gesture:** WillPopScope intercepts system back; same behavior as Previous button.

Both buttons support `enabled` conditions (boolean or state key) to disable navigation conditionally.
