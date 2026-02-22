import 'package:flutter/material.dart';
import '../../models/post.dart';

class AddAuthorDialog extends StatefulWidget {
  const AddAuthorDialog({super.key});

  @override
  State<AddAuthorDialog> createState() => _AddAuthorDialogState();
}

class _AddAuthorDialogState extends State<AddAuthorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  String _type = 'youtube'; // Default

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Author'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Author Name'),
              validator: (val) =>
                  val == null || val.isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _idController,
              decoration:
                  const InputDecoration(labelText: 'Channel ID / Sefaria Ref'),
              validator: (val) =>
                  val == null || val.isEmpty ? 'Required' : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _type,
              items: const [
                DropdownMenuItem(
                    value: 'youtube', child: Text('YouTube Channel')),
                DropdownMenuItem(value: 'sefaria', child: Text('Sefaria Text')),
              ],
              onChanged: (val) => setState(() => _type = val!),
              decoration: const InputDecoration(labelText: 'Type'),
            )
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final newAuthor = Author(
                id: _idController.text,
                name: _nameController.text,
                description:
                    _type == 'youtube' ? 'YouTube Channel' : 'Sefaria Source',
                imageUrl: _type == 'youtube'
                    ? 'https://upload.wikimedia.org/wikipedia/commons/e/ef/Youtube_logo.png'
                    : null,
              );
              Navigator.pop(context, newAuthor);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
