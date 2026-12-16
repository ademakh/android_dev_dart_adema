import 'package:flutter/material.dart';

import '../models/note_item.dart';
import '../services/local_storage.dart';

/// Вкладка «Заметки»: список хранится на диске как один JSON.
class NotesView extends StatefulWidget {
  const NotesView({super.key});

  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  final _noteController = TextEditingController();
  late List<NoteItem> _notes;

  @override
  void initState() {
    super.initState();
    _notes = LocalStorage.loadNotes(); // загрузка с диска
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _nowText() {
    final d = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)}.${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  Future<void> _addNote() async {
    final title = _noteController.text.trim();
    if (title.isEmpty) return;

    final note = NoteItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      dateText: _nowText(),
    );

    setState(() => _notes.insert(0, note)); // prepend: новая сверху
    _noteController.clear();
    await LocalStorage.saveNotes(_notes);
  }

  Future<void> _toggleNote(NoteItem note, bool? value) async {
    setState(() => note.isCompleted = value ?? false);
    await LocalStorage.saveNotes(_notes);
  }

  Future<void> _deleteNote(NoteItem note) async {
    setState(() => _notes.removeWhere((n) => n.id == note.id));
    await LocalStorage.saveNotes(_notes);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Заголовок с именем (fallback 'Guest User' уже внутри LocalStorage)
        ValueListenableBuilder<String>(
          valueListenable: LocalStorage.userName,
          builder: (context, name, child) => Text(
            'Привет, $name',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Новая заметка',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _addNote(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Добавить',
              onPressed: _addNote,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_notes.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: Text('Заметок пока нет')),
          )
        else
          ..._notes.map(
            (note) => Card(
              child: ListTile(
                leading: Checkbox(
                  value: note.isCompleted,
                  onChanged: (value) => _toggleNote(note, value),
                ),
                title: Text(
                  note.title,
                  style: TextStyle(
                    decoration: note.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                subtitle: Text(note.dateText),
                trailing: IconButton(
                  tooltip: 'Удалить',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _deleteNote(note),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
