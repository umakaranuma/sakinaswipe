/// A file size for people, e.g. "420 KB" or "3.4 MB".
String formatBytes(int bytes) {
  const kilobyte = 1024;
  const megabyte = kilobyte * 1024;
  if (bytes < megabyte) return '${(bytes / kilobyte).ceil()} KB';
  return '${(bytes / megabyte).toStringAsFixed(1)} MB';
}

/// The calendar day of [time] as `yyyy-mm-dd`, for data that resets daily.
String dayKey(DateTime time) => time.toIso8601String().substring(0, 10);
