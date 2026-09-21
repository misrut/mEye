# purchaseOrderingPageLayout — AGENTS.md

Load when: editing `purchaseOrderingPageLayout` (lib/src/features/purchase_ordering/).

## Conventions

- **componentName:** `"purchaseOrderingPageLayout"` | **typeValue:** `"purchaseOrdering"`
- **Extends:** NestedListPageLayout; inherits all group/item rendering logic
- **CRITICAL GOTCHA:** Reads cart items from **cubit STATE** (`cartBaseData.ITEMS`) NOT from componentConfig—unlike all other layouts. Changes to cart invoke `purchaseCartAction_*` custom actions
- **Data fields:** Items must have `CUST_ORDER_DETAIL_ITEM_NAME`/`ITEM_NAME`, `CUST_ORDER_DETAIL_BATCH_CODE`, `CUST_ORDER_DETAIL_QTY`/`QTY`, optional `CUST_ORDER_DETAIL_EXPIRY_DATE`
- **Layout:** Bottom padding 360dp on mobile, 40dp on desktop+

## Reference docs

See `documentation/features/page-layouts.md#purchase-ordering-page-layout` and `documentation/features/cart.md` (cart data it reads).
