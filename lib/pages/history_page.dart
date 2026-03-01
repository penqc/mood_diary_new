import 'dart:io';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/mood_entry.dart';
import 'package:intl/intl.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<MoodEntry> _entries = [];
  List<int> _selectedIds = [];
  bool _isSelectMode = false;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  void _loadEntries() async {
    List<MoodEntry> entries = await _dbHelper.getAllEntries();
    setState(() {
      _entries = entries.reversed.toList(); // 最新的在前面
      _selectedIds.clear();
      _isSelectMode = false;
    });
  }

  // 切换选择模式
  void _toggleSelectMode() {
    setState(() {
      _isSelectMode = !_isSelectMode;
      if (!_isSelectMode) {
        _selectedIds.clear();
      }
    });
  }

  // 选择/取消选择单条记录
  void _toggleSelectItem(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  // 全选/取消全选
  void _toggleSelectAll() {
    setState(() {
      if (_selectedIds.length == _entries.length) {
        _selectedIds.clear();
      } else {
        _selectedIds = _entries.map((entry) => entry.id!).toList();
      }
    });
  }

  // 删除选中的日记
  void _deleteSelectedEntries() async {
    if (_selectedIds.isEmpty) return;

    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text(
          _selectedIds.length == 1
              ? '确定要删除这条日记吗？'
              : '确定要删除这${_selectedIds.length}条日记吗？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    for (int id in _selectedIds) {
      await _deleteEntryById(id);
    }

    _loadEntries();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _selectedIds.length == 1
              ? '日记删除成功'
              : '${_selectedIds.length}条日记删除成功',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // 根据ID删除单条日记
  Future<void> _deleteEntryById(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      'mood_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 删除单条日记（通过长按菜单）
  void _deleteSingleEntry(int id, BuildContext context) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这条日记吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await _deleteEntryById(id);
    _loadEntries();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('日记删除成功')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSelectMode
            ? Text('已选择 ${_selectedIds.length} 项')
            : const Text('历史记录'),
        actions: _buildAppBarActions(),
      ),
      body: _entries.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('暂无记录', style: TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        ),
      )
          : ListView.builder(
        itemCount: _entries.length,
        itemBuilder: (context, index) {
          MoodEntry entry = _entries[index];
          bool isSelected = _selectedIds.contains(entry.id);

          return GestureDetector(
            onTap: () {
              if (_isSelectMode) {
                _toggleSelectItem(entry.id!);
              } else {
                _showDetailDialog(entry, context);
              }
            },
            onLongPress: () {
              if (!_isSelectMode) {
                setState(() {
                  _isSelectMode = true;
                  _selectedIds.add(entry.id!);
                });
              }
            },
            child: Card(
              margin: const EdgeInsets.all(8),
              color: isSelected ? Colors.blue[50] : null,
              elevation: isSelected ? 4 : 2,
              child: ListTile(
                leading: _buildLeading(entry, isSelected),
                title: Text('心情: ${entry.mood}'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('yyyy-MM-dd HH:mm').format(entry.date),
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        if (entry.imagePaths.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.photo, size: 14, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(
                            '${entry.imagePaths.length}张',
                            style: const TextStyle(fontSize: 12, color: Colors.blue),
                          ),
                        ]
                      ],
                    ),
                  ],
                ),
                trailing: _isSelectMode
                    ? Checkbox(
                  value: isSelected,
                  onChanged: (value) {
                    _toggleSelectItem(entry.id!);
                  },
                )
                    : PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('删除', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'delete') {
                      _deleteSingleEntry(entry.id!, context);
                    }
                  },
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: _isSelectMode && _selectedIds.isNotEmpty
          ? FloatingActionButton.extended(
        onPressed: _deleteSelectedEntries,
        icon: const Icon(Icons.delete),
        label: const Text('删除选中'),
        backgroundColor: Colors.red,
      )
          : null,
    );
  }

  // 构建左侧图标
  Widget _buildLeading(MoodEntry entry, bool isSelected) {
    if (isSelected) {
      return const Icon(Icons.check_circle, color: Colors.blue);
    }

    return Icon(
      _getMoodIcon(entry.mood),
      color: _getMoodColor(entry.mood),
      size: 32,
    );
  }

  // 构建AppBar操作按钮
  List<Widget> _buildAppBarActions() {
    if (_isSelectMode) {
      return [
        IconButton(
          icon: Icon(
            _selectedIds.length == _entries.length
                ? Icons.deselect
                : Icons.select_all,
          ),
          onPressed: _toggleSelectAll,
          tooltip: _selectedIds.length == _entries.length ? '取消全选' : '全选',
        ),
        if (_selectedIds.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteSelectedEntries,
            tooltip: '删除选中',
          ),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: _toggleSelectMode,
          tooltip: '取消选择',
        ),
      ];
    } else {
      return [
        if (_entries.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _toggleSelectMode,
            tooltip: '批量删除',
          ),
      ];
    }
  }

  // 显示详情对话框
  void _showDetailDialog(MoodEntry entry, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 心情类型
                  Row(
                    children: [
                      Icon(_getMoodIcon(entry.mood), color: _getMoodColor(entry.mood), size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '心情: ${entry.mood}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 感想
                  const Text(
                    '感想:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      entry.note,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 发布时间
                  const Text(
                    '发布时间:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 20, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('yyyy年MM月dd日 HH:mm').format(entry.date),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 图片展示
                  if (entry.imagePaths.isNotEmpty) ...[
                    const Text(
                      '图片:',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1,
                      ),
                      itemCount: entry.imagePaths.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            _showImageFullScreen(entry.imagePaths[index], context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: FileImage(File(entry.imagePaths[index])),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                  ],

                  // 关闭按钮
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('关闭'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // 显示图片全屏
  void _showImageFullScreen(String imagePath, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              InteractiveViewer(
                panEnabled: true,
                minScale: 0.5,
                maxScale: 3,
                child: Image.file(
                  File(imagePath),
                  fit: BoxFit.contain,
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 获取心情图标
  IconData _getMoodIcon(String mood) {
    switch (mood) {
      case '愤怒':
        return Icons.mood_bad;
      case '伤心':
        return Icons.sentiment_dissatisfied;
      case '平静':
        return Icons.sentiment_neutral;
      case '喜悦':
        return Icons.mood;
      default:
        return Icons.help;
    }
  }

  // 获取心情颜色
  Color _getMoodColor(String mood) {
    switch (mood) {
      case '愤怒':
        return Colors.red;
      case '伤心':
        return Colors.blue;
      case '平静':
        return Colors.green;
      case '喜悦':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}