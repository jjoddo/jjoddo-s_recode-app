import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../models/record_item.dart';
import '../utils/tag_utils.dart';

class RecordEditScreen extends StatefulWidget {
  final String selectedMainTag;
  final RecordItem? existingRecord;

  const RecordEditScreen({
    super.key,
    required this.selectedMainTag,
    this.existingRecord,
  });

  @override
  State<RecordEditScreen> createState() => _RecordEditScreenState();
}

class _RecordEditScreenState extends State<RecordEditScreen> {
  late final TextEditingController titleController;
  late final TextEditingController contentController;

  late List<String> tags;
  String? imagePath;

  bool get isEditMode => widget.existingRecord != null;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.existingRecord?.title ?? "",
    );

    contentController = TextEditingController(
      text: widget.existingRecord?.content ?? "",
    );

    imagePath = widget.existingRecord?.imagePath;

    tags = widget.existingRecord != null
        ? List<String>.from(widget.existingRecord!.tags)
        : [widget.selectedMainTag];

    if (!tags.contains(widget.selectedMainTag)) {
      tags.insert(0, widget.selectedMainTag);
    }

    _sortTags();
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _sortTags();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? "기록 수정" : "기록 추가"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "제목"),
            ),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(labelText: "내용"),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            const Text("이미지 1장"),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 160,
                color: Colors.grey[300],
                child: imagePath == null
                    ? const Center(
                        child: Icon(Icons.image, size: 40),
                      )
                    : Image.file(
                        File(imagePath!),
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            if (imagePath != null)
              TextButton(
                onPressed: () {
                  setState(() {
                    imagePath = null;
                  });
                },
                child: const Text("이미지 삭제"),
              ),
            const SizedBox(height: 16),
            const Text("태그"),
            Wrap(
              spacing: 8,
              children: [
                ...tags.map(
                  (t) => InputChip(
                    label: Text(t),
                    onDeleted: t == widget.selectedMainTag
                        ? null
                        : () {
                            setState(() {
                              tags.remove(t);
                            });
                          },
                  ),
                ),
                ActionChip(
                  label: const Text("+ 태그 추가"),
                  onPressed: _addRecordTag,
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveRecord,
              child: Text(isEditMode ? "수정 저장" : "저장"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();

    final pickedImage = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedImage == null) return;

    final appDir = await getApplicationDocumentsDirectory();

    final imageDir = Directory("${appDir.path}/record_images");

    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }

    final originalFile = File(pickedImage.path);
    final extension = pickedImage.path.split('.').last;
    final fileName = "record_${DateTime.now().millisecondsSinceEpoch}.$extension";

    final savedImage = await originalFile.copy("${imageDir.path}/$fileName");

    setState(() {
      imagePath = savedImage.path;
    });
  }

  void _saveRecord() {
    final title = titleController.text.trim();
    final content = contentController.text.trim();

    if (title.isEmpty) return;

    if (!tags.contains(widget.selectedMainTag)) {
      tags.insert(0, widget.selectedMainTag);
    }

    _sortTags();

    final record = RecordItem(
      title: title,
      content: content,
      tags: List<String>.from(tags),
      imagePath: imagePath,
    );

    Navigator.pop(context, record);
  }

  void _addRecordTag() async {
    final tag = await _inputDialog("기록 태그 추가");

    if (tag != null && tag.trim().isNotEmpty) {
      setState(() {
        final newTag = normalizeRecordTag(tag);

        if (newTag.isNotEmpty && !containsTagIgnoreCase(tags, newTag)) {
          tags.add(newTag);
          _sortTags();
        }
      });
    }
  }

  void _sortTags() {
    tags.sort((a, b) {
      if (a == widget.selectedMainTag) return -1;
      if (b == widget.selectedMainTag) return 1;
      return a.compareTo(b);
    });
  }

  Future<String?> _inputDialog(String title, {String initialValue = ""}) async {
    final controller = TextEditingController(text: initialValue);

    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("취소"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text("확인"),
          ),
        ],
      ),
    );
  }
}