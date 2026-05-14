import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_data.dart';
import '../models/category_item.dart';
import '../screens/main_screen.dart';
import '../services/storage_service.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  AppData appData = AppData(categories: []);
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final loadedData = await StorageService.loadData();

    setState(() {
      appData = loadedData;
      _sortCategories();
      isLoading = false;
    });
  }

  Future<void> _saveData() async {
    await StorageService.saveData(appData);
  }

  Future<void> _exportJson() async {
    try {
      final jsonString = const JsonEncoder.withIndent("  ").convert(
        appData.toJson(),
      );

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: const Text("JSON 내보내기"),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: SingleChildScrollView(
                child: SelectableText(jsonString),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(text: jsonString),
                  );

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("JSON 내용이 복사되었습니다."),
                    ),
                  );
                },
                child: const Text("전체 복사"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("닫기"),
              ),
            ],
          );
        },
      );
    } catch (e) {
      _showMessage("내보내기 중 오류가 발생했습니다.");
    }
  }

  Future<void> _importJson() async {
    final controller = TextEditingController();

    try {
      if (!mounted) return;

      final jsonText = await showDialog<String>(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: const Text("JSON 불러오기"),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: TextField(
                controller: controller,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: "여기에 백업 JSON 내용을 붙여넣으세요.",
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("취소"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, controller.text);
                },
                child: const Text("불러오기"),
              ),
            ],
          );
        },
      );

      if (jsonText == null || jsonText.trim().isEmpty) {
        return;
      }

      final decoded = jsonDecode(jsonText.trim());
      final importedData = AppData.fromJson(decoded);

      setState(() {
        appData = importedData;
        _sortCategories();
      });

      await _saveData();

      _showMessage("불러오기가 완료되었습니다.");
    } catch (e) {
      _showMessage("불러오기 실패: JSON 내용을 확인해주세요.");
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    _sortCategories();

    return Scaffold(
      appBar: AppBar(
        title: const Text("쪼또의 기록앱"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ...appData.categories.map((c) => _categoryBox(c)),
                    const SizedBox(height: 20),
                    _addBox(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _categoryBox(CategoryItem category) {
    return GestureDetector(
      onLongPress: () => _showEditDeleteMenu(
        title: "카테고리 관리",
        onEdit: () => _editMainCategory(category),
        onDelete: () {
          setState(() {
            appData.categories.remove(category);
          });
          _saveData();
        },
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MainScreen(
                  category: category,
                  onDataChanged: _saveData,
                ),
              ),
            );

            setState(() {
              _sortCategories();
            });

            _saveData();
          },
          child: Container(
            width: 220,
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              category.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }

  Widget _addBox() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: _addMainCategory,
        child: Container(
          width: 220,
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            "+ 카테고리 추가",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text("편집 안내"),
                subtitle: Text("항목을 길게 누르면 수정 또는 삭제할 수 있습니다."),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.file_upload),
                title: const Text("내보내기"),
                onTap: () {
                  Navigator.pop(context);
                  _exportJson();
                },
              ),
              ListTile(
                leading: const Icon(Icons.file_download),
                title: const Text("불러오기"),
                onTap: () {
                  Navigator.pop(context);
                  _importJson();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _addMainCategory() async {
    final name = await _inputDialog("카테고리 추가");

    if (name != null && name.trim().isNotEmpty) {
      setState(() {
        appData.categories.add(
          CategoryItem(
            name: name.trim(),
            subCategories: [],
          ),
        );
        _sortCategories();
      });

      _saveData();
    }
  }

  void _editMainCategory(CategoryItem category) async {
    final newName = await _inputDialog(
      "카테고리 수정",
      initialValue: category.name,
    );

    if (newName != null && newName.trim().isNotEmpty) {
      setState(() {
        category.name = newName.trim();
        _sortCategories();
      });

      _saveData();
    }
  }

  void _sortCategories() {
    appData.categories.sort((a, b) => a.name.compareTo(b.name));
  }

  void _showEditDeleteMenu({
    required String title,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(title: Text(title)),
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text("수정"),
                onTap: () {
                  Navigator.pop(context);
                  onEdit();
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text("삭제"),
                onTap: () {
                  Navigator.pop(context);
                  onDelete();
                },
              ),
            ],
          ),
        );
      },
    );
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