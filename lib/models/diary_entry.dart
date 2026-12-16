/// Одна запись дневника: фото + координаты + подпись + время.
class DiaryEntry {
  final String id;
  final String imagePath;
  final String caption;
  final DateTime timestamp;
  final double? latitude;
  final double? longitude;
  final double? accuracy;

  const DiaryEntry({
    required this.id,
    required this.imagePath,
    required this.caption,
    required this.timestamp,
    this.latitude,
    this.longitude,
    this.accuracy,
  });

  // Объект -> Map (для сохранения в JSON)
  Map<String, dynamic> toJson() => {
    'id': id,
    'imagePath': imagePath,
    'caption': caption,
    'timestamp': timestamp.toIso8601String(),
    'latitude': latitude,
    'longitude': longitude,
    'accuracy': accuracy,
  };

  // Map -> объект
  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: (json['id'] as String?) ?? '',
      imagePath: (json['imagePath'] as String?) ?? '',
      caption: (json['caption'] as String?) ?? '',
      timestamp:
          DateTime.tryParse((json['timestamp'] as String?) ?? '') ??
          DateTime.now(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
    );
  }
}

/// 2026-11-24 14:30:15
String formatDateTime(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)} '
      '${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
}

/// 43.2389° N, 76.8897° E
String formatCoords(double lat, double lng) {
  final ns = lat >= 0 ? 'N' : 'S';
  final ew = lng >= 0 ? 'E' : 'W';
  return '${lat.abs().toStringAsFixed(4)}° $ns, '
      '${lng.abs().toStringAsFixed(4)}° $ew';
}
