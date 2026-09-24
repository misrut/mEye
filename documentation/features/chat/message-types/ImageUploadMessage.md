# ImageUploadMessage

Renders image upload UI with file picker, preview gallery, and optional tagging.

**Location:** `lib/src/features/chat/ui/messages/ImageUploadMessage/`

**messageType key:** `"imageUpload"`

- `imagePath` — S3 path or List of paths; updated on upload
- `folderPath` — S3 folder destination
- `public` — public/private S3 visibility; default false
- `allowMultiple` — allow multiple file selection; default true
- `maxImages` — max files allowed (validates on add)
- `signedUrlApi` — Map with API config for S3 signed URL generation
- `maxUploadSize` — max file size in KB; enforced before upload
- `allowedExtensions` — List of valid file types (default: `['jpg', 'png', 'jpeg']`)
- `label` & `description` — UI text for upload button
- `imageTaggingKey` — optional state key for image metadata/tag
- **Widget/Builder/Card split:** ImageUploadMessage → ImageUploadMessageBuilder → ImageUploadMessageCard
- **Gotcha:** Files validated by size and count before upload; tagging page optional; shows upload spinner per image
