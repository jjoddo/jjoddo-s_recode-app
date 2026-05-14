import 'dart:io';

import 'package:flutter/material.dart';

import '../models/category_item.dart';
import '../models/record_item.dart';
import '../models/sub_category.dart';
import '../utils/tag_utils.dart';
import 'record_edit_screen.dart';

class MainScreen extends StatefulWidget {
  final CategoryItem category;
  final Future<void> Function() onDataChanged;

  const MainScreen({
    super.key,
    required this.category,
    required this.onDataChanged,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String? selectedSubCategory;
  String? selectedMainTag;
  String? selectedFilterTag;

  bool isLeftPanelOpen = true;

  final List<Color> subCategoryColors = const [
    Color(0xFFEFEFEF),
    Color(0xFFE8F0FE),
    Color(0xFFFFF3E0),
    Color(0xFFE8F5E9),
    Color(0xFFF3E5F5),
  ];

  List<SubCategory> get subCategories => widget.category.subCategories;

  @override
  void initState() {
    super.initState();
    _sortAll();
    _selectFirstAvailableTag();
  }

  @override
  Widget build(BuildContext context) {
    _sortAll();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(
              isLeftPanelOpen ? Icons.menu_open : Icons.menu,
            ),
            onPressed: () {
              setState(() {
                isLeftPanelOpen = !isLeftPanelOpen;
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity;
            if (velocity == null) return;

            if (velocity > 300) {
              setState(() {
                isLeftPanelOpen = true;
              });
            } else if (velocity < -300) {
              setState(() {
                isLeftPanelOpen = false;
              });
            }
          },
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: isLeftPanelOpen ? 200 : 0,
                child: isLeftPanelOpen ? _leftPanel() : const SizedBox.shrink(),
              ),
              Expanded(child: _rightPanel()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _leftPanel() {
    return Container(
      color: Colors.grey[200],
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            ...subCategories.asMap().entries.map((entry) {
              final index = entry.key;
              final subCategory = entry.value;
              return _buildSubCategory(subCategory, index);
            }),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text("목록 추가"),
              onTap: _addSubCategory,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubCategory(SubCategory subCategory, int index) {
    return Container(
      color: subCategoryColors[index % subCategoryColors.length],
      child: ExpansionTile(
        key: PageStorageKey(subCategory.name),
        initiallyExpanded: selectedSubCategory == subCategory.name,
        title: GestureDetector(
          onLongPress: () => _showEditDeleteMenu(
            title: "목록 관리",
            onEdit: () => _editSubCategory(subCategory),
            onDelete: () => _deleteSubCategory(subCategory),
          ),
          child: Text(
            subCategory.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        children: [
          ...subCategory.mainTags.map((tag) {
            return ListTile(
              title: Text(
                tag,
                style: TextStyle(
                  color: selectedMainTag == tag ? Colors.blue : Colors.black,
                  fontWeight: selectedMainTag == tag
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
              onTap: () {
                setState(() {
                  selectedSubCategory = subCategory.name;
                  selectedMainTag = tag;
                  selectedFilterTag = null;
                });
              },
              onLongPress: () => _showEditDeleteMenu(
                title: "태그 관리",
                onEdit: () => _editMainTag(subCategory, tag),
                onDelete: () => _deleteMainTag(subCategory, tag),
              ),
            );
          }),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text("태그 추가"),
            onTap: () => _addMainTag(subCategory),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }

  Widget _rightPanel() {
    return Column(
      children: [
        if (selectedMainTag != null) _mainTagBox(),
        if (selectedMainTag != null) _filterTagLine(),
        Expanded(child: _content()),
      ],
    );
  }

  Widget _mainTagBox() {
    return GestureDetector(
      onLongPress: () {
        final sub = _selectedSubCategoryObject();
        if (sub == null || selectedMainTag == null) return;

        _showEditDeleteMenu(
          title: "현재 태그 관리",
          onEdit: () => _editMainTag(sub, selectedMainTag!),
          onDelete: () => _deleteMainTag(sub, selectedMainTag!),
        );
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            selectedMainTag!,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _filterTagLine() {
    final filterTags = _getFilterTags();

    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: filterTags.map((tag) {
          final selected = selectedFilterTag == tag;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(tag),
              selected: selected,
              onSelected: (_) {
                setState(() {
                  selectedFilterTag = selected ? null : tag;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _content() {
    if (selectedMainTag == null) {
      return const Center(child: Text("좌측에서 태그를 선택해주세요"));
    }

    final records = _currentRecords();

    final filtered = records.where((r) {
      if (!r.tags.contains(selectedMainTag)) return false;
      if (selectedFilterTag != null && !r.tags.contains(selectedFilterTag)) {
        return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) => a.title.compareTo(b.title));

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (filtered.isEmpty)
          const SizedBox(
            height: 300,
            child: Center(
              child: Text(
                "기록이 없습니다\n➕ 첫 기록을 추가해보세요",
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ...filtered.map((r) => _recordItem(r)),
        _addRecordButton(),
      ],
    );
  }

  Widget _recordItem(RecordItem r) {
    return GestureDetector(
      onTap: () => _editRecord(r),
      onLongPress: () => _showEditDeleteMenu(
        title: "기록 관리",
        onEdit: () => _editRecord(r),
        onDelete: () => _deleteRecord(r),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 70,
                height: 70,
                color: Colors.grey[300],
                 child: r.imagePath == null
                      ? const Icon(Icons.image)
                      : Image.file(
                          File(r.imagePath!),
                          fit: BoxFit.cover,
                        ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      r.content,
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      r.tags.join(" "),
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addRecordButton() {
    return ListTile(
      leading: const Icon(Icons.add),
      title: const Text("기록 추가"),
      onTap: () async {
        if (selectedMainTag == null) return;

        final newRecord = await Navigator.push<RecordItem>(
          context,
          MaterialPageRoute(
            builder: (_) => RecordEditScreen(
              selectedMainTag: selectedMainTag!,
            ),
          ),
        );

        if (newRecord != null) {
          setState(() {
            _currentRecords().add(newRecord);
            _sortCurrentRecords();
          });
          widget.onDataChanged();
        }
      },
    );
  }

  void _sortAll() {
    subCategories.sort((a, b) => a.name.compareTo(b.name));

    for (final sub in subCategories) {
      sub.mainTags.sort((a, b) => a.compareTo(b));

      for (final tag in sub.mainTags) {
        sub.recordsByTag.putIfAbsent(tag, () => []);
      }

      for (final records in sub.recordsByTag.values) {
        records.sort((a, b) => a.title.compareTo(b.title));
        for (final record in records) {
          record.tags.sort((a, b) => a.compareTo(b));
        }
      }
    }
  }

  void _selectFirstAvailableTag() {
    if (subCategories.isEmpty) return;

    selectedSubCategory = subCategories.first.name;

    if (subCategories.first.mainTags.isNotEmpty) {
      selectedMainTag = subCategories.first.mainTags.first;
    }
  }

  SubCategory? _selectedSubCategoryObject() {
    for (final sub in subCategories) {
      if (sub.name == selectedSubCategory) return sub;
    }
    return null;
  }

  List<RecordItem> _currentRecords() {
    final sub = _selectedSubCategoryObject();
    if (sub == null || selectedMainTag == null) return [];

    sub.recordsByTag.putIfAbsent(selectedMainTag!, () => []);
    return sub.recordsByTag[selectedMainTag!]!;
  }

  void _sortCurrentRecords() {
    _currentRecords().sort((a, b) => a.title.compareTo(b.title));
  }

  void _addSubCategory() async {
    final name = await _inputDialog("목록 추가");
    if (name != null && name.trim().isNotEmpty) {
      setState(() {
        subCategories.add(SubCategory(name.trim(), []));
        _sortAll();
      });
      widget.onDataChanged();
    }
  }

  void _editSubCategory(SubCategory sub) async {
    final name = await _inputDialog("목록 수정", initialValue: sub.name);
    if (name != null && name.trim().isNotEmpty) {
      setState(() {
        if (selectedSubCategory == sub.name) {
          selectedSubCategory = name.trim();
        }
        sub.name = name.trim();
        _sortAll();
      });
      widget.onDataChanged();
    }
  }

  void _deleteSubCategory(SubCategory sub) {
    setState(() {
      subCategories.remove(sub);

      if (selectedSubCategory == sub.name) {
        selectedSubCategory = null;
        selectedMainTag = null;
        selectedFilterTag = null;
        _selectFirstAvailableTag();
      }
    });
    widget.onDataChanged();
  }

  void _addMainTag(SubCategory sub) async {
    String? tag = await _inputDialog("태그 추가");

    if (tag != null && tag.trim().isNotEmpty) {
      tag = normalizeMainTag(tag);

      setState(() {
        if (!containsTagIgnoreCase(sub.mainTags, tag!)) {
          sub.mainTags.add(tag);
          sub.recordsByTag.putIfAbsent(tag, () => []);
        }
        _sortAll();
      });
      widget.onDataChanged();
    }
  }

  void _editMainTag(SubCategory sub, String oldTag) async {
    String? newTag = await _inputDialog("태그 수정", initialValue: oldTag);

    if (newTag != null && newTag.trim().isNotEmpty) {
      newTag = normalizeMainTag(newTag);
      final fixedNewTag = newTag;

      setState(() {
        if (oldTag != fixedNewTag &&
            containsTagIgnoreCase(sub.mainTags, fixedNewTag)) {
          return;
        }

        final index = sub.mainTags.indexOf(oldTag);
        if (index != -1) {
          sub.mainTags[index] = fixedNewTag;
        }

        final oldRecords = sub.recordsByTag.remove(oldTag) ?? [];
        final newRecords = sub.recordsByTag.putIfAbsent(fixedNewTag, () => []);
        newRecords.addAll(oldRecords);

        for (final record in newRecords) {
          final tagIndex = record.tags.indexOf(oldTag);
          if (tagIndex != -1) {
            record.tags[tagIndex] = fixedNewTag;
          }

          if (!record.tags.contains(fixedNewTag)) {
            record.tags.insert(0, fixedNewTag);
          }
        }

        if (selectedMainTag == oldTag) {
          selectedMainTag = fixedNewTag;
        }

        _sortAll();
      });
      widget.onDataChanged();
    }
  }

  void _deleteMainTag(SubCategory sub, String tag) {
    setState(() {
      sub.mainTags.remove(tag);
      sub.recordsByTag.remove(tag);

      if (selectedMainTag == tag) {
        selectedMainTag = null;
        selectedFilterTag = null;

        if (sub.mainTags.isNotEmpty) {
          selectedMainTag = sub.mainTags.first;
        } else {
          _selectFirstAvailableTag();
        }
      }

      _sortAll();
    });
    widget.onDataChanged();
  }

  List<String> _getFilterTags() {
    final set = <String>{};

    for (final r in _currentRecords()) {
      if (r.tags.contains(selectedMainTag)) {
        set.addAll(r.tags.where((t) => t != selectedMainTag));
      }
    }

    final list = set.toList();
    list.sort((a, b) => a.compareTo(b));
    return list;
  }

  void _editRecord(RecordItem record) async {
    if (selectedMainTag == null) return;

    final edited = await Navigator.push<RecordItem>(
      context,
      MaterialPageRoute(
        builder: (_) => RecordEditScreen(
          selectedMainTag: selectedMainTag!,
          existingRecord: record,
        ),
      ),
    );

    if (edited != null) {
      setState(() {
        record.title = edited.title;
        record.content = edited.content;
        record.tags = edited.tags;
        _sortCurrentRecords();
      });
      widget.onDataChanged();
    }
  }

  void _deleteRecord(RecordItem record) {
    setState(() {
      _currentRecords().remove(record);
    });
    widget.onDataChanged();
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