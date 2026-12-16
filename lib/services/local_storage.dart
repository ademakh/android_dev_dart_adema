import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/diary_entry.dart';
import '../models/note_item.dart';
import '../models/recipe.dart';

class LocalStorage {
  static const String keyDarkMode = 'app_theme_dark_mode';
  static const String keyUserName = 'user_display_name';
  static const String keyNotes = 'notes_json_list';
  static const String keyFavorites = 'favorites_list';
  static const String keyCart = 'cart_json_list';
  static const String keyProductsCache = 'products_cache_json';
  static const String keyDiary = 'photo_diary_json_list';

  static const String keyDelivery = 'foodgo_delivery_v1';
  static const String keyMenuCache = 'foodgo_menu_cache_v1';

  static late SharedPreferences _prefs;

  static final ValueNotifier<bool> isDark = ValueNotifier<bool>(false);

  static final ValueNotifier<String> userName = ValueNotifier<String>(
    'Guest User',
  );

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    isDark.value = _prefs.getBool(keyDarkMode) ?? false;

    userName.value = _prefs.getString(keyUserName) ?? 'Guest User';
  }

  // Theme

  static Future<void> setDarkMode(bool value) async {
    isDark.value = value;

    await _prefs.setBool(keyDarkMode, value);
  }

  // Username

  static Future<void> saveUserName(String name) async {
    userName.value = name;

    await _prefs.setString(keyUserName, name);
  }

  // JSON

  static List<dynamic> _readJsonList(String key) {
    final raw = _prefs.getString(key);

    if (raw == null) return [];

    try {
      return jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      return [];
    }
  }

  static Future<void> _writeJsonList(
    String key,
    List<Map<String, dynamic>> list,
  ) async {
    await _prefs.setString(key, jsonEncode(list));
  }

  // Notes

  static List<NoteItem> loadNotes() {
    return _readJsonList(keyNotes)
        .map((item) => NoteItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveNotes(List<NoteItem> notes) {
    return _writeJsonList(
      keyNotes,
      notes.map((item) => item.toJson()).toList(),
    );
  }

  // Cart

  static List<Recipe> loadCart() {
    return _readJsonList(keyCart)
        .map((item) => Recipe.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveCart(List<Recipe> items) {
    return _writeJsonList(keyCart, items.map((item) => item.toJson()).toList());
  }

  // Photo Diary

  static List<DiaryEntry> loadDiary() {
    return _readJsonList(keyDiary)
        .map((item) => DiaryEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> saveDiary(List<DiaryEntry> entries) {
    return _writeJsonList(
      keyDiary,
      entries.map((item) => item.toJson()).toList(),
    );
  }

  // Favorites

  static Set<String> loadFavorites() {
    return (_prefs.getStringList(keyFavorites) ?? <String>[]).toSet();
  }

  static Future<void> saveFavorites(Set<String> favorites) async {
    await _prefs.setStringList(keyFavorites, favorites.toList());
  }

  // Product API Cache

  static String? loadProductsCache() {
    return _prefs.getString(keyProductsCache);
  }

  static Future<void> saveProductsCache(String rawJson) async {
    await _prefs.setString(keyProductsCache, rawJson);
  }

  // Delivery and orders

  static Map<String, dynamic>? loadDelivery() {
    final raw = _prefs.getString(keyDelivery);

    if (raw == null) return null;

    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveDelivery(Map<String, dynamic> data) async {
    final success = await _prefs.setString(keyDelivery, jsonEncode(data));

    if (!success) {
      throw StateError('Не удалось сохранить данные');
    }
  }

  // Food Menu Cache

  static String? loadMenuCache() {
    return _prefs.getString(keyMenuCache);
  }

  static Future<void> saveMenuCache(String raw) async {
    await _prefs.setString(keyMenuCache, raw);
  }
}
