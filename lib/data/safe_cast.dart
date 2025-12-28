List<Map<String, dynamic>> safeList(dynamic res) {
  if (res is List) {
    return res.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
  return const <Map<String, dynamic>>[];
}
Map<String, dynamic> safeMap(dynamic res) =>
    (res is Map) ? Map<String, dynamic>.from(res) : <String, dynamic>{};
