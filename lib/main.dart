import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'notes_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => NotesProvider(),
      child: const NotesApp(),
    ),
  );
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Заметки',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const NotesScreen(),
    );
  }
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _textController = TextEditingController();
  NotesProvider? _notesProvider;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _notesProvider?.removeListener(_onProviderChanged);
    _notesProvider = Provider.of<NotesProvider>(context, listen: false);
    _notesProvider?.addListener(_onProviderChanged);
  }

  void _onProviderChanged() {
    final editingIndex = _notesProvider?.editingIndex;
    if (editingIndex != null) {
      final currentText = _notesProvider!.notes[editingIndex].text;
      if (_textController.text != currentText) {
        _textController.text = currentText;
      }
    } else {
      _textController.clear();
    }
  }

  @override
  void dispose() {
    _notesProvider?.removeListener(_onProviderChanged);
    _textController.dispose();
    super.dispose();
  }
  // Диалоговое окно для просмотра полного текста по onTap
  void _showFullNoteDialog(BuildContext context, Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Text('Просмотр заметки'),
            if (note.isImportant) ...[
              const SizedBox(width: 8),
              const Text('⭐️'),
            ],
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            note.text,
            style: const TextStyle(fontSize: 16),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotesProvider>();
    final isEditing = provider.editingIndex != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои Заметки'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _textController,
              decoration: InputDecoration(
                labelText: isEditing ? 'Редактировать заметку' : 'Введите текст заметки',
                border: const OutlineInputBorder(),
                suffixIcon: isEditing
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => context.read<NotesProvider>().cancelEditing(),
                        tooltip: 'Отмена',
                      )
                    : null,
              ),
              maxLines: null,
            ),
            const SizedBox(height: 12.0),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.read<NotesProvider>().saveNote(_textController.text);
                },
                icon: Icon(isEditing ? Icons.check : Icons.add),
                label: Text(isEditing ? 'Обновить заметку' : 'Сохранить'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                ),
              ),
            ),
            const SizedBox(height: 20.0),
            Expanded(
              child: provider.notes.isEmpty
                  ? const Center(
                      child: Text(
                        'Заметок пока нет',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: provider.notes.length,
                      itemBuilder: (context, index) {
                        final note = provider.notes[index];

                        return Dismissible(
                          key: ObjectKey(note),
                          // Фон при свайпе вправо (сброс важности)
                          background: Container(
                            color: Colors.blueGrey,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            margin: const EdgeInsets.symmetric(vertical: 4.0),
                            child: const Row(
                              children: [
                                Icon(Icons.star_border, color: Colors.white),
                                SizedBox(width: 8),
                                Text('Обычная', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                          // Фон при свайпе влево (удаление)
                          secondaryBackground: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            margin: const EdgeInsets.symmetric(vertical: 4.0),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text('Удалить', style: TextStyle(color: Colors.white)),
                                SizedBox(width: 8),
                                Icon(Icons.delete, color: Colors.white),
                              ],
                            ),
                          ),
                          confirmDismiss: (direction) async {
                            if (direction == DismissDirection.endToStart) {
                              return true; // Удаляем при свайпе влево
                            } else if (direction == DismissDirection.startToEnd) {
                              // Снимаем важность при свайпе вправо без удаления
                              context.read<NotesProvider>().removeImportantStatus(index);
                              return false;
                            }
                            return false;
                          },
                          onDismissed: (direction) {
                            if (direction == DismissDirection.endToStart) {
                              context.read<NotesProvider>().deleteNote(index);
                            }
                          },
                          child: Card(
                            color: note.isImportant ? Colors.amber.shade100 : null,
                            margin: const EdgeInsets.symmetric(vertical: 4.0),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _showFullNoteDialog(context, note),
                              onDoubleTap: () {
                                context.read<NotesProvider>().toggleImportant(index);
                              },
                              onLongPress: () {
                                context.read<NotesProvider>().startEditing(index);
                              },
                              child: ListTile(
                                leading: note.isImportant
                                    ? const Text('⭐️', style: TextStyle(fontSize: 22))
                                    : null,
                                title: Text(
                                  note.text,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () {
                                        context.read<NotesProvider>().startEditing(index);
                                      },
                                      tooltip: 'Редактировать',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () {
                                        context.read<NotesProvider>().deleteNote(index);
                                      },
                                      tooltip: 'Удалить',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
