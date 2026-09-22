# Message types catalog

Complete reference of all 16 message types, their fields, and rendering behavior.

---

## Message

**Component name**: `"message"`

**Extends**: Message (base)

**Purpose**: Plain text with optional images and action buttons.

**Props**:
- text (string): message body
- images (array): image objects with s3Url, s3Path
- profilePhoto (string, optional): URL to profile pic (displayed on left for bot messages)
- actions (array, optional): action buttons to display below text
- maxLines (int, optional): max lines for text (default 4)
- textStyle (string, optional): style name (e.g., 'bodyLarge')
- sentByClient (bool): if true, right-aligned, no spinner; if false, left-aligned

**Rendering**:
- Single image: full-width (max 300px).
- Multiple images: grid layout (2 side-by-side, 3 in 2+1, 4 in 2x2, etc., up to 6 shown).
- Text: bubble with rounded corners; tertiary (sent) vs white (received).
- Actions (if present): rendered below text via buildCards() (returned as null in base Message; subclasses override).

**Example JSON**:
```json
{
  "component": "message",
  "text": "Here's your order",
  "images": [{ "s3Url": "https://..." }],
  "sentByClient": false,
  "profilePhoto": "https://misrut.com/logo.png"
}
```

---

## Product

**Component name**: `"product"`

**Extends**: ChatMessageCardList

**Purpose**: Render products as cards (image, name, price, add-to-cart button).

**Props**:
- data (array): array of product objects
  - Each product: { name, price, image, productId, ... }
- showMerchDetails (bool, optional): show merchant logo/name
- showCartButton (bool, optional, default true): show "Add to cart" button
- action (object, optional): action to fire when product is tapped

**Rendering**:
- 2-column grid (crossAxisCount = 2).
- Each card shows: image (top), name, price, cart button.
- Cards are tappable; tap fires action with product data.

**Example JSON**:
```json
{
  "component": "product",
  "data": [
    { "name": "Apple", "price": 5.0, "image": "https://...", "productId": 123 }
  ],
  "showCartButton": true,
  "action": { "actionType": "addToCart", "productId": "${data.productId}" }
}
```

---

## Order

**Component name**: `"order"`

**Extends**: ChatMessageCardList

**Purpose**: Display order status, items, payment options.

**Props**:
- data (array): array of order objects
  - Each order: { orderId, status, items, totalPrice, ... }
- action (object, optional): action to fire on card tap

**Rendering**:
- 1-column layout (single order details).
- Shows order ID, status badge, item list, total.
- Card is tappable; fires action with order data.

**Example JSON**:
```json
{
  "component": "order",
  "data": [
    { "orderId": "ORD123", "status": "confirmed", "totalPrice": 50.0 }
  ],
  "action": { "actionType": "viewOrderDetails", "orderId": "${data.orderId}" }
}
```

---

## OrderSummary

**Component name**: `"orderSummary"`

**Extends**: ChatMessageCardList

**Purpose**: Cart or receipt summary with line items and totals.

**Props**:
- data (object): summary object
  - items (array): line items { name, quantity, price, ... }
  - subtotal, tax, total
- action (object, optional): action on tap

**Rendering**:
- Vertical list of items with quantity and price.
- Subtotal, tax, and grand total at bottom.
- Tap fires action (e.g., "proceed to payment").

**Example JSON**:
```json
{
  "component": "orderSummary",
  "data": {
    "items": [
      { "name": "Apple", "quantity": 2, "price": 5.0 },
      { "name": "Banana", "quantity": 1, "price": 3.0 }
    ],
    "subtotal": 13.0,
    "tax": 1.30,
    "total": 14.30
  },
  "action": { "actionType": "proceedToPayment" }
}
```

---

## Image

**Component name**: `"image"`

**Extends**: Message (but overrides image rendering)

**Purpose**: Image gallery (single or grid).

**Props**:
- images (array): image URLs or { s3Url, s3Path } objects
- text (string, optional): caption below images

**Rendering**:
- Delegates to Message._buildImages() and _buildImageGrid().
- Single image: full-width.
- Multiple: grid layout (up to 6 shown).
- Tappable: opens full-screen viewer (ImageViewDialog).

**Example JSON**:
```json
{
  "component": "image",
  "images": [
    "https://...",
    "https://..."
  ],
  "text": "Product gallery"
}
```

---

## ImageUpload

**Component name**: `"imageUpload"`

**Extends**: Message

**Purpose**: File picker and S3 upload UI.

**Props**:
- cameraConfig (object):
  - uploadedImagesPath (string): data key where uploaded images are stored (e.g., "${CHAT_UPLOADED_IMAGES}")
  - endpoint (string): server endpoint to upload to
  - maxFiles (int, optional): max images to upload
- text (string, optional): instruction text

**Rendering**:
- Button: "Pick image" or "Take photo".
- On tap: opens file/camera picker.
- On select: uploads to endpoint (via host app's upload action).
- Stores result in uploadedImagesPath.

**Example JSON**:
```json
{
  "component": "imageUpload",
  "text": "Share a photo of your meal",
  "cameraConfig": {
    "uploadedImagesPath": "${CHAT_UPLOADED_IMAGES}",
    "endpoint": "/upload/images",
    "maxFiles": 5
  }
}
```

---

## Address

**Component name**: `"address"`

**Extends**: ChatMessageCardList

**Purpose**: Address selection UI (list of addresses or address form).

**Props**:
- data (array): array of address objects
  - Each: { id, street, city, zipcode, ... }
- action (object, optional): action to fire on selection

**Rendering**:
- Vertical list of address cards.
- Each card shows street, city, zip.
- Tap selects; fires action with selected address.

**Example JSON**:
```json
{
  "component": "address",
  "data": [
    { "id": "addr1", "street": "123 Main St", "city": "NYC", "zipcode": "10001" }
  ],
  "action": { "actionType": "selectAddress", "addressId": "${data.id}" }
}
```

---

## Category

**Component name**: `"category"`

**Extends**: ChatMessageCardList

**Purpose**: Category/menu navigation cards.

**Props**:
- data (array): array of category objects
  - Each: { id, name, icon, description, ... }
- action (object, optional): action on selection

**Rendering**:
- 2-column grid.
- Each card shows icon/image, name, description.
- Tap fires action with category data.

**Example JSON**:
```json
{
  "component": "category",
  "data": [
    { "id": "cat1", "name": "Vegetables", "icon": "https://..." },
    { "id": "cat2", "name": "Fruits", "icon": "https://..." }
  ],
  "action": { "actionType": "selectCategory", "categoryId": "${data.id}" }
}
```

---

## Merchant

**Component name**: `"merchant"`

**Extends**: ChatMessageCardList

**Purpose**: Merchant info card (logo, name, rating, address).

**Props**:
- data (object or array): merchant info
  - name, logo, rating, address, phone, ...
- action (object, optional): tap action

**Rendering**:
- Card with merchant logo (top), name, rating, address.
- Tap fires action (e.g., "call merchant").

**Example JSON**:
```json
{
  "component": "merchant",
  "data": {
    "name": "Fresh Mart",
    "logo": "https://...",
    "rating": 4.8,
    "address": "456 Oak Ave",
    "phone": "555-1234"
  },
  "action": { "actionType": "callMerchant" }
}
```

---

## Action

**Component name**: `"action"`

**Extends**: ChatMessageCardList

**Purpose**: Buttons or quick-reply options in a grid.

**Props**:
- data (array): array of action objects
  - Each: { label, action, large (bool), center (bool), ... }
- large (bool, optional): if true, buttons are larger
- center (bool, optional): if true, buttons are centered

**Rendering**:
- 2-column grid (configurable).
- Each button shows label, fires action on tap.
- Respects active flag (inactive buttons don't respond).

**Example JSON**:
```json
{
  "component": "action",
  "data": [
    { "label": "Yes", "action": { "actionType": "addMessage", "message": {...} } },
    { "label": "No", "action": { "actionType": "addMessage", "message": {...} } }
  ],
  "large": false,
  "center": false
}
```

---

## CollapsibleGroup

**Component name**: `"collapsibleGroup"`

**Extends**: ChatMessageCardList

**Purpose**: Expandable list of items (e.g., order details, FAQ).

**Props**:
- data (array): array of group objects
  - Each: { title, items (array), expanded (bool), ... }
- action (object, optional): action on item tap

**Rendering**:
- Header (title) with expand/collapse arrow.
- On expand: show items below header.
- Items are tappable; fire action with item data.

**Example JSON**:
```json
{
  "component": "collapsibleGroup",
  "data": [
    {
      "title": "Order Details",
      "expanded": false,
      "items": [
        { "label": "Shipping", "value": "$5.00" }
      ]
    }
  ]
}
```

---

## CustomCard

**Component name**: `"customCard"`

**Extends**: ChatMessageCardList

**Purpose**: Custom-rendered card UI (host-app-defined).

**Props**:
- data (object or array): custom data structure
- action (object, optional): tap action
- customConfig (object): host-app-specific styling/layout hints

**Rendering**:
- Delegates to host app's CustomCardChatBuilder.
- Renders data according to customConfig.

**Example JSON**:
```json
{
  "component": "customCard",
  "data": { "promotion": "Buy 1 Get 1", "discount": "50%" },
  "customConfig": { "bgColor": "#FF5733", "layout": "horizontal" },
  "action": { "actionType": "redeemPromotion" }
}
```

---

## LargeCard

**Component name**: `"largeCard"`

**Extends**: ChatMessageCardList

**Purpose**: Large container with nested child components.

**Props**:
- data (object): container data
  - children (array of component configs): nested messages to render inside
- layout (string, optional): 'vertical' or 'horizontal'

**Rendering**:
- Large card container.
- Renders child components inside (via meye factory).
- Child components inherit scoped widget args.

**Example JSON**:
```json
{
  "component": "largeCard",
  "data": {
    "children": [
      { "component": "message", "text": "Welcome!" },
      { "component": "product", "data": [...] }
    ]
  },
  "layout": "vertical"
}
```

---

## SmallCard

**Component name**: `"smallCard"`

**Extends**: ChatMessageCardList

**Purpose**: Simple 3-line text card with tap action.

**Props**:
- text (string): main text
- subtitle (string, optional): secondary text
- icon (string, optional): icon URL
- action (object, optional): tap action

**Rendering**:
- Icon (left), text (center), tap opens action.
- Simple, compact layout.

**Example JSON**:
```json
{
  "component": "smallCard",
  "text": "View Order Status",
  "subtitle": "Tap to see details",
  "icon": "https://...",
  "action": { "actionType": "viewOrderDetails", "orderId": "${orderId}" }
}
```

---

## ChatMessageCard (internal)

**Component name**: `"chatMessageCard"`

**Extends**: Message

**Purpose**: Base card component (internal infrastructure, rarely used directly in JSON).

**Props**: Generic card props (padding, margin, color, etc.).

---

## ChatMessageCardList (internal)

**Component name**: `"chatMessageCardList"`

**Extends**: Message

**Purpose**: List container rendering items as message cards (internal).

**Props**: Generic list props (data array, grid layout, etc.).

---

## Summary table

| Type | Component | Grid | Tappable | Example data |
|---|---|---|---|---|
| Message | message | N/A | Optional actions | text, images |
| Product | product | 2 col | Yes | product array |
| Order | order | 1 col | Yes | order array |
| OrderSummary | orderSummary | 1 col | Yes | items, totals |
| Image | image | N/A | Yes (gallery) | image URLs |
| ImageUpload | imageUpload | N/A | Yes (button) | upload config |
| Address | address | 1 col | Yes | address array |
| Category | category | 2 col | Yes | category array |
| Merchant | merchant | 1 col | Yes | merchant object |
| Action | action | 2 col | Yes | button array |
| CollapsibleGroup | collapsibleGroup | 1 col | Yes | group array |
| CustomCard | customCard | Varies | Optional | custom object |
| LargeCard | largeCard | N/A | Optional | children array |
| SmallCard | smallCard | N/A | Yes | text, icon |
| ChatMessageCard | chatMessageCard | N/A | Varies | generic |
| ChatMessageCardList | chatMessageCardList | Varies | Optional | data array |
