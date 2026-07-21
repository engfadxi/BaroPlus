/// Returns the cover image URL for a university map from the API.
/// Falls back to a generic campus image if none is set.
String getUniversityCoverImage(Map<String, dynamic> uni) {
  final url = uni['cover_image_url'];
  if (url != null && (url as String).isNotEmpty) return url;
  return 'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?auto=format&fit=crop&w=600&q=80';
}

/// Returns the logo URL for a university map from the API.
/// Returns null if not set (caller should show an icon instead).
String? getUniversityLogoUrl(Map<String, dynamic> uni) {
  final url = uni['logo_url'];
  if (url != null && (url as String).isNotEmpty) return url;
  return null;
}
