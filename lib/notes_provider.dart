import 'package:flutter/material.dart';

class Note {
  final String text;
  final bool isImportant;

  Note({
    required this.text,
    this.isImportant = false,
  });

  Note copyWith({String? text, bool? isImportant}) {
    return Note(
      text: text ?? this.text,
      isImportant: isImportant ?? this.isImportant,
    );
  }
}

class NotesProvider extends ChangeNotifier {
  final List<Note> _notes = [];
  int? _editingIndex;

  List<Note> get notes => List.unmodifiable(_notes);
  int? get editingIndex => _editingIndex;

  // Сохранение новой или обновление существующей заметки
  void saveNote(String text) {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) return;

    if (_editingIndex == null) {
      _notes.add(Note(text: trimmedText));
    } else {
      // Сохраняем статус важности при обновлении текста
      final currentNote = _notes[_editingIndex!];
      _notes[_editingIndex!] = currentNote.copyWith(text: trimmedText);
    }

    _editingIndex = null;
    notifyListeners();
  }

  // Начало редактирования (по долгому нажатию или кнопке)
  void startEditing(int index) {
    _editingIndex = index;
    notifyListeners();
  }

  // Отмена редактирования
  void cancelEditing() {
    _editingIndex = null;
    notifyListeners();
  }

  // Двойное нажатие: переключение статуса важности
  void toggleImportant(int index) {
    final note = _notes[index];
    _notes[index] = note.copyWith(isImportant: !note.isImportant);
    notifyListeners();
  }

  // Свайп вправо: сброс статуса важности до обычного
  void removeImportantStatus(int index) {
    final note = _notes[index];
    if (note.isImportant) {
      _notes[index] = note.copyWith(isImportant: false);
      notifyListeners();
    }
  }

  // Свайп влево / кнопка: удаление заметки
  void deleteNote(int index) {
    if (_editingIndex == index) {
      _editingIndex = null;
    } else if (_editingIndex != null && _editingIndex! > index) {
      _editingIndex = _editingIndex! - 1;
    }

    _notes.removeAt(index);
    notifyListeners();
  }
}
