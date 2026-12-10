int? asInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

double? asDouble(dynamic v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

DateTime? asDate(dynamic v) =>
    v is String && v.isNotEmpty ? DateTime.tryParse(v)?.toLocal() : null;

/// Unwraps `{"data": ...}` resources; returns the map itself when not wrapped.
Map<String, dynamic> unwrap(dynamic json) {
  if (json is Map<String, dynamic>) {
    final data = json['data'];
    if (data is Map<String, dynamic>) return data;
    return json;
  }
  return <String, dynamic>{};
}

List<Map<String, dynamic>> listOf(dynamic json) {
  final data = json is Map ? json['data'] : json;
  if (data is! List) return const [];
  return data.whereType<Map<String, dynamic>>().toList();
}
