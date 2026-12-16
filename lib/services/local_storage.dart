import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/diary_entry.dart';
import '../models/note_item.dart';
import '../models/recipe.dart';

/// Всё локальное хранилище приложения в одном месте (SharedPreferences).
class LocalStorage {
  static const String keyDarkMode = 'app_theme_dark_mode';
  static const String keyUserName = 'user_display_name';
  static const String keyNotes = 'notes_json_list';
  static const String keyFavorites = 'favorites_list';
  static const String keyCart = 'cart_json_list';
  static const String keyProductsCache = 'products_cache_json';
  static const String keyDiary = 'photo_diary_json_list';

  static late SharedPreferences _prefs;

  /// За этими значениями следят экраны: значение поменялось -> UI обновился.
  static final ValueNotifier<bool> isDark = ValueNotifier<bool>(false);
  static final ValueNotifier<String> userName =
  ValueNotifier<String>('Guest User');

  /// Вызывается в main() ДО runApp().
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    isDark.value = _prefs.getBool(keyDarkMode) ?? false;
    userName.value = _prefs.getString(keyUserName) ?? 'Guest User';
  }

  // ---------- Тема (bool) ----------
  static Future<void> setDarkMode(bool value) async {
    isDark.value = value;
    await _prefs.setBool(keyDarkMode, value);
  }

  // ---------- Имя (String) ----------
  static Future<void> saveUserName(String name) async {
    userName.value = name;
    await _prefs.setString(keyUserName, name);
  }

  // ---------- Общие помощники для JSON-списков ----------
  static List<dynamic> _readJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      return jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      return []; // повреждённый JSON не должен ронять приложение
    }
  }

  static Future<void> _writeJsonList(
      String key,
      List<Map<String, dynamic>> list,
      ) async {
    await _prefs.setString(key, jsonEncode(list));
  }

  // ---------- Заметки ----------
  static List<NoteItem> loadNotes() => _readJsonList(keyNotes)
      .map((e) => NoteItem.fromJson(e as Map<String, dynamic>))
      .toList();

  static Future<void> saveNotes(List<NoteItem> notes) =>
      _writeJsonList(keyNotes, notes.map((n) => n.toJson()).toList());

  // ---------- Корзина ----------
  static List<Recipe> loadCart() => _readJsonList(keyCart)
      .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
      .toList();

  static Future<void> saveCart(List<Recipe> items) =>
      _writeJsonList(keyCart, items.map((r) => r.toJson()).toList());

  // ---------- Дневник (LW13) ----------
  static List<DiaryEntry> loadDiary() => _readJsonList(keyDiary)
      .map((e) => DiaryEntry.fromJson(e as Map<String, dynamic>))
      .toList();

  static Future<void> saveDiary(List<DiaryEntry> entries) =>
      _writeJsonList(keyDiary, entries.map((e) => e.toJson()).toList());

  // ---------- Избранное ----------
  static Set<String> loadFavorites() =>
      (_prefs.getStringList(keyFavorites) ?? <String>[]).toSet();

  static Future<void> saveFavorites(Set<String> favorites) async {
    await _prefs.setStringList(keyFavorites, favorites.toList());
  }

  // ---------- Кэш ответа API (товары) ----------
  static String? loadProductsCache() => _prefs.getString(keyProductsCache);

  static Future<void> saveProductsCache(String rawJson) async {
    await _prefs.setString(keyProductsCache, rawJson);
  }
}