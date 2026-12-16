static const String keyDelivery = 'foodgo_delivery_v1';
static const String keyMenuCache = 'foodgo_menu_cache_v1';

static Map<String, dynamic>? loadDelivery() {
final raw = _prefs.getString(keyDelivery);

if (raw == null) return null;

try {
return jsonDecode(raw) as Map<String, dynamic>;
} catch (_) {
return null;
}
}

static Future<void> saveDelivery(
Map<String, dynamic> data,
) async {
final success = await _prefs.setString(
keyDelivery,
jsonEncode(data),
);

if (!success) {
throw StateError('Не удалось сохранить заказ');
}
}

static String? loadMenuCache() {
return _prefs.getString(keyMenuCache);
}

static Future<void> saveMenuCache(String raw) async {
await _prefs.setString(keyMenuCache, raw);
}