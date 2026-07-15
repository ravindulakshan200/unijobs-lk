class UrlUtils {
  /// Normalizes a URL by adding https:// if scheme is missing,
  /// trimming spaces, and removing trailing slashes.
  static String? normalize(String url) {
    String trimmed = url.trim();
    if (trimmed.isEmpty) return null;

    // Check if it already has a scheme
    if (!trimmed.startsWith(RegExp(r'https?://', caseSensitive: false))) {
      // Basic check for domain-like structure before prepending
      if (trimmed.contains('.')) {
        trimmed = 'https://$trimmed';
      } else {
        return null; // Invalid domain structure
      }
    }

    try {
      final uri = Uri.parse(trimmed);

      // Reject unsupported schemes
      if (uri.scheme != 'http' && uri.scheme != 'https') {
        return null;
      }

      // Reconstruct to ensure normalization (lowercase host, removed trailing slash)
      String host = uri.host.toLowerCase();
      String path = uri.path;
      if (path.endsWith('/') && path.length > 1) {
        path = path.substring(0, path.length - 1);
      }

      String result = '${uri.scheme}://$host$path';
      if (uri.hasQuery) {
        result += '?${uri.query}';
      }
      if (uri.hasFragment) {
        result += '#${uri.fragment}';
      }

      return result;
    } catch (e) {
      return null;
    }
  }

  /// Validates if a string is a valid web URL.
  static bool isValid(String url) {
    return normalize(url) != null;
  }
}
