import 'dart:io';
import 'package:birthday_app/providers_Model/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../providers_Model/BirthdayModel.dart';

import 'package:go_router/go_router.dart';

class AddEditScreen extends ConsumerStatefulWidget {
  final int? editId;
  const AddEditScreen({Key? key, this.editId}) : super(key: key);

  @override
  ConsumerState<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends ConsumerState<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _positionCtrl = TextEditingController();
  DateTime? _selectedDate;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    if (widget.editId != null) _loadExisting();
  }

  Future<void> _loadExisting() async {
    final db = ref.read(databaseProvider);
    final map = await db.getUser(widget.editId!);
    if (map != null) {
      final b = Birthday.fromMap(map);
      setState(() {
        _nameCtrl.text = b.name ?? '';
        _positionCtrl.text = b.position ?? '';
        _selectedDate = DateTime.fromMillisecondsSinceEpoch(b.birthdate);
        _imagePath = b.imagePath;
      });
    }
  }

  Future<void> _pickImage() async {
    final p = ImagePicker();
    final file = await p.pickImage(source: ImageSource.gallery);
    if (file != null) setState(() => _imagePath = file.path);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 50),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pick a date')));
      return;
    }

    final birthday = Birthday(
      name: _nameCtrl.text.trim(),
      birthdate: _selectedDate!.millisecondsSinceEpoch,
      imagePath: _imagePath,
      position: _positionCtrl.text.trim(),
    );

    final notifier = ref.read(birthdayListProvider.notifier);
    if (widget.editId == null) {
      await notifier.addBirthday(birthday);
    } else {
      await notifier.updateBirthday(widget.editId!, birthday);
    }

    context.pop(); // go back
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _positionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editId != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Birthday' : 'Add Birthday')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _positionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Position (optional)',
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _selectedDate == null
                      ? 'Pick birth date'
                      : '${_selectedDate!.toLocal()}'.split(' ')[0],
                ),
                leading: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),
              const SizedBox(height: 8),
              if (_imagePath != null)
                SizedBox(height: 120, child: Image.file(File(_imagePath!))),
              TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo),
                label: Text(
                  _imagePath == null ? 'Choose photo' : 'Change photo',
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                child: Text(isEdit ? 'Update' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
