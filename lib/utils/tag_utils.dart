String normalizeMainTag(String tag) {
  tag = tag.trim();
  if (tag.isEmpty) return tag;
  if (!tag.startsWith("#")) tag = "#$tag";
  return tag;
}

String normalizeRecordTag(String tag) {
  return tag.trim();
}

bool containsTagIgnoreCase(List<String> tags, String tag) {
  return tags.any((t) => t.toLowerCase() == tag.toLowerCase());
}