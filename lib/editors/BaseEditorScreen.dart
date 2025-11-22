import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Шаблон экранов редактирования
abstract class BaseEditorScreen extends StatefulWidget {
  final SupabaseClient supabase;
  final String tableName;
  final String idColumn;
  final String nameColumn;
  final String titleAdd;
  final String titleEdit;
  final String entityName;
  const BaseEditorScreen({
    super.key,
    required this.supabase,
    required this.tableName,
    required this.idColumn,
    required this.nameColumn,
    required this.titleAdd,
    required this.titleEdit,
    required this.entityName,
  });
}

abstract class BaseEditorScreenState<T extends BaseEditorScreen> extends State<T> {
  final TextEditingController singleFieldController = TextEditingController();
  List<Map<String, dynamic>> rows = [];
  String? editingRowId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRows();
  }

  @override
  void dispose() {
    singleFieldController.dispose();
    super.dispose();
  }

  Future<void> fetchRows() async {
    setState(() {
      isLoading = true;
    });
    try {
      final data = await widget.supabase.from(widget.tableName).select() as List<dynamic>;
      final list = data.map((e) => Map<String, dynamic>.from(e)).toList();
      setState(() {
        rows = list;
        editingRowId = null;
        singleFieldController.clear();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showError('Ошибка загрузки данных: $e');
    }
  }

  Future<void> addOrUpdateRow(Map<String, dynamic> extraFields) async {
    final name = singleFieldController.text.trim();
    if (name.isEmpty) return;
    try {
      final dataToSave = {
        widget.nameColumn: name,
        ...extraFields,
      };
      if (editingRowId == null) {
        await widget.supabase.from(widget.tableName).insert([dataToSave]);
      } else {
        await widget.supabase
            .from(widget.tableName)
            .update(dataToSave)
            .eq(widget.idColumn, editingRowId!);
        editingRowId = null;
      }
      singleFieldController.clear();
      await fetchRows();
    } catch (e) {
      _showError('Ошибка сохранения данных: $e');
    }
  }

  Future<void> deleteRow(String id) async {
    try {
      await widget.supabase.from(widget.tableName).delete().eq(widget.idColumn, id);
      if (editingRowId == id) {
        singleFieldController.clear();
        editingRowId = null;
      }
      await fetchRows();
    } catch (e) {
      _showError('Ошибка удаления данных: $e');
    }
  }

  void startEditing(Map<String, dynamic> row) {
    setState(() {
      editingRowId = row[widget.idColumn]?.toString();
      singleFieldController.text = row[widget.nameColumn] ?? '';
      onStartEditing(row);
    });
  }

  void onStartEditing(Map<String, dynamic> row) {}

  void cancelEditing() {
    setState(() {
      editingRowId = null;
      singleFieldController.clear();
      onCancelEditing();
    });
  }

  void onCancelEditing() {}

  void showError(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  void _showError(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Widget buildBody(BuildContext context) {
    Widget contentWidget;
    if (isLoading) {
      contentWidget = const Center(child: CircularProgressIndicator());
    } else {
      if (rows.isEmpty) {
        contentWidget = Center(child: Text('Список ${widget.entityName} пуст'));
      } else {
        contentWidget = ListView.builder(
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final row = rows[index];
            return ListTile(
              title: Text(row[widget.nameColumn] ?? ''),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => startEditing(row),
                  ),
                  if (row[widget.idColumn] != null)
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteRow(row[widget.idColumn].toString()),
                    ),
                ],
              ),
            );
          },
        );
      }
    }

    return Column(
      children: [
        TextField(
          controller: singleFieldController,
          decoration: InputDecoration(
            labelText: widget.entityName,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: () => addOrUpdateRow({}),
          child: Text(editingRowId == null ? 'Добавить' : 'Сохранить'),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: contentWidget,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(editingRowId == null ? widget.titleAdd : widget.titleEdit),
        actions: [
          if (editingRowId != null)
            IconButton(icon: const Icon(Icons.cancel), onPressed: cancelEditing),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: buildBody(context),
      ),
    );
  }
}
