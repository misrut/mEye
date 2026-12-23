# CollapsibleGroupMessage

Renders collapsible category groups that expand to show child items (e.g., products within a category).

**Location:** `lib/src/features/chat/ui/messages/CollapsibleGroupMessage/`

- `data` — list of group objects; each may contain nested items under a key
- `groupCard`, `childCard` — component configs for collapsed/expanded card views
- `innerChildListKey` — key path to child list within each group data
- `startAsCollapsed` — initial state (default: true)
- Group card animates width/height on toggle; shows category photo + overlay gradient when present
- **Split:** CollapsibleGroupMessage (widget) + CollapsibleGroupMessageBuilder (builder) + CollapsibleGroupCard (stateful body)
- **Gotcha:** scrolls to focus on expand; child cards built as ProductMessageCard with inline action. ProductMessageCard now lives in `misrut_commerce`; the direct construction in CollapsibleGroupCard.dart is unresolved (see deviations-from-plan.md).
