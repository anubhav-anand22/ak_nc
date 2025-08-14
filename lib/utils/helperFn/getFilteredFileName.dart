String getFilteredFileName(String oldFileName) {
  return oldFileName.replaceAll(RegExp(r'[^a-zA-Z0-9.]'), '');
}
