import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/diary_entry.dart';
import '../services/local_storage.dart';
import 'web_camera_screen.dart';

class PhotoDiaryScreen extends StatefulWidget {
  const PhotoDiaryScreen({super.key});

  @override
  State<PhotoDiaryScreen> createState() => _PhotoDiaryScreenState();
}

class _PhotoDiaryScreenState extends State<PhotoDiaryScreen> {
  final _picker = ImagePicker();
  final _captionController = TextEditingController();

  late List<DiaryEntry> _entries;

  String? _photoPath; // путь к выбранному фото
  Position? _position; // последние координаты
  DateTime? _timestamp; // время снимка / получения GPS
  bool _locating = false; // идёт поиск GPS -> показываем спиннер

  @override
  void initState() {
    super.initState();
    _entries = LocalStorage.loadDiary(); // дневник с диска
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  // ---------- Помощники UI ----------

  void _showSnack(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          action: action,
        ),
      );
  }

  Future<void> _showSettingsDialog(
    String title,
    String message,
    VoidCallback onOpen,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              onOpen();
            },
            child: const Text('Открыть настройки'),
          ),
        ],
      ),
    );
  }

  /// На телефоне фото лежит в файле, в браузере (Edge) это blob-ссылка.
  Widget _buildImage(String path, {BoxFit fit = BoxFit.cover}) {
    Widget broken(BuildContext c, Object e, StackTrace? s) =>
        const Center(child: Icon(Icons.broken_image_outlined));

    if (kIsWeb) {
      return Image.network(path, fit: fit, errorBuilder: broken);
    }
    return Image.file(File(path), fit: fit, errorBuilder: broken);
  }

  // ---------- Разрешение на камеру (permission_handler) ----------

  Future<bool> _ensureCameraPermission() async {
    final isMobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    if (!isMobile) return true;

    var status = await Permission.camera.status;

    if (status.isDenied) {
      status = await Permission.camera.request();
    }

    if (!mounted) return false;

    if (status.isPermanentlyDenied) {
      await _showSettingsDialog(
        'Нужен доступ к камере',
        'Разрешение отклонено. Включите камеру в настройках приложения.',
        () => openAppSettings(),
      );
      return false;
    }

    if (!status.isGranted) {
      _showSnack('Без доступа к камере фото сделать нельзя');
      return false;
    }

    return true;
  }
  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final XFile? file;

      if (kIsWeb && source == ImageSource.camera) {
        // Камера для браузера
        file = await Navigator.push<XFile>(
          context,
          MaterialPageRoute(
            builder: (_) => const WebCameraScreen(),
          ),
        );
      } else {
        // Камера и галерея на телефоне
        if (source == ImageSource.camera &&
            !await _ensureCameraPermission()) {
          return;
        }

        if (!mounted) return;

        file = await _picker.pickImage(
          source: source,
          imageQuality: 80,
          maxWidth: 1080,
        );
      }

      if (file == null || !mounted) return;

      setState(() {
        _photoPath = file!.path;
        _timestamp = DateTime.now();
        _position = null;
      });

      if (source == ImageSource.camera) {
        await _fetchLocation();
      }
    } catch (error) {
      if (!mounted) return;

      _showSnack(
        'Не удалось получить фото: $error',
      );
    }
  }

  // ---------- GPS (geolocator) ----------

  Future<void> _fetchLocation() async {
    if (_locating) return;

    setState(() => _locating = true);

    try {
      // Проверка разрешений на телефоне
      if (!kIsWeb) {
        final serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

        if (!mounted) return;

        if (!serviceEnabled) {
          _showSnack('Включите геолокацию');
          return;
        }

        var permission =
        await Geolocator.checkPermission();

        if (permission == LocationPermission.denied) {
          permission =
          await Geolocator.requestPermission();
        }

        if (!mounted) return;

        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          _showSnack('Разрешите доступ к геолокации');
          return;
        }
      }

      // Получение координат на Web и Android
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      setState(() {
        _position = position;
        _timestamp ??= DateTime.now();
      });

      _showSnack('Геолокация успешно получена');

    } catch (error) {
      if (!mounted) return;

      _showSnack(
        'Не удалось получить геолокацию: $error',
      );
    } finally {
      if (mounted) {
        setState(() => _locating = false);
      }
    }
  }

  // ---------- Дневник ----------

  Future<void> _saveEntry() async {
    final path = _photoPath;
    if (path == null) {
      _showSnack('Сначала сделайте или выберите фото');
      return;
    }

    final caption = _captionController.text.trim();
    if (caption.isEmpty) {
      _showSnack('Введите подпись к записи');
      return;
    }

    final entry = DiaryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      imagePath: path,
      caption: caption,
      timestamp: _timestamp ?? DateTime.now(),
      latitude: _position?.latitude,
      longitude: _position?.longitude,
      accuracy: _position?.accuracy,
    );

    setState(() {
      _entries.insert(0, entry); // новая запись сверху
      _photoPath = null;
      _position = null;
      _timestamp = null;
      _captionController.clear();
    });

    await LocalStorage.saveDiary(_entries);
    if (!mounted) return;
    _showSnack('Запись сохранена в дневник');
  }

  Future<void> _deleteEntry(DiaryEntry entry) async {
    setState(() => _entries.removeWhere((e) => e.id == entry.id));
    await LocalStorage.saveDiary(_entries);
  }

  // ---------- UI ----------

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.deepOrange),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pos = _position;

    return Scaffold(
      appBar: AppBar(title: const Text('📸 Narxoz Photo Journal')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ----- Превью фото -----
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 240,
              width: double.infinity,
              color: scheme.surfaceContainerHighest,
              child: _photoPath == null
                  ? Center(
                      child: Icon(
                        Icons.camera_alt_outlined,
                        size: 72,
                        color: Colors.grey.shade500,
                      ),
                    )
                  : _buildImage(_photoPath!),
            ),
          ),
          const SizedBox(height: 16),

          // ----- Данные GPS -----
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _infoRow(
                    Icons.place,
                    'Latitude',
                    pos == null ? '—' : pos.latitude.toStringAsFixed(6),
                  ),
                  _infoRow(
                    Icons.place,
                    'Longitude',
                    pos == null ? '—' : pos.longitude.toStringAsFixed(6),
                  ),
                  _infoRow(
                    Icons.terrain,
                    'Altitude',
                    pos == null ? '—' : '${pos.altitude.toStringAsFixed(1)} m',
                  ),
                  _infoRow(
                    Icons.my_location,
                    'Accuracy',
                    pos == null
                        ? '—'
                        : '± ${pos.accuracy.toStringAsFixed(1)} m',
                  ),
                  _infoRow(
                    Icons.access_time,
                    'Timestamp',
                    _timestamp == null ? '—' : formatDateTime(_timestamp!),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ----- Камера / галерея -----
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Take Photo'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Pick Gallery'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ----- GPS (со спиннером) -----
          SizedBox(
            height: 48,
            child: _locating
                ? const Center(child: CircularProgressIndicator())
                : FilledButton.tonalIcon(
                    onPressed: _fetchLocation,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Fetch Current GPS Location'),
                  ),
          ),

          const Divider(height: 32),

          // ----- Подпись и сохранение -----
          TextField(
            controller: _captionController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Caption',
              hintText: 'Campus Quad at Narxoz',
              prefixIcon: Icon(Icons.edit_note),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: _saveEntry,
              icon: const Icon(Icons.save),
              label: const Text('SAVE ENTRY TO DIARY'),
            ),
          ),

          const SizedBox(height: 24),
          const Text(
            '📜 Diary Entries',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          // ----- Лента записей -----
          if (_entries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('Записей пока нет')),
            )
          else
            ..._entries.map((entry) {
              final hasCoords =
                  entry.latitude != null && entry.longitude != null;

              return Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: _buildImage(entry.imagePath),
                    ),
                  ),
                  title: Text(
                    entry.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${hasCoords ? formatCoords(entry.latitude!, entry.longitude!) : 'Координаты не получены'}\n'
                    '${formatDateTime(entry.timestamp)}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: 'Удалить',
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deleteEntry(entry),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
