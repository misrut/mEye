class MimeUtil {
  static const Map<String, String> map = {
    'png': 'image/png',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'pdf': 'application/pdf',
    'csv': 'text/csv',
    'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'heic': 'image/heic',
    'heif': 'image/heif',
    'txt': 'text/plain',
    'json': 'application/json',
    'doc': 'application/msword',
    'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'svg': 'image/svg+xml',
    'mp3': 'audio/mpeg',
    'wav': 'audio/wav',
    'mp4': 'video/mp4',
    'webm': 'video/webm',
    'mov': 'video/quicktime',
    'avi': 'video/x-msvideo',
    'mkv': 'video/x-matroska',
    'webp': 'image/webp',
    'gif': 'image/gif',
    'aac': 'audio/aac',
    'aiff': 'audio/aiff',
    'm4a': 'audio/m4a',
    'flac': 'audio/flac',
  };

  static String fromExtension(String extension) {
    return map[extension] ?? '';
  }
}
