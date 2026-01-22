import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/mood_entry.dart';
import '../widgets/mood_selector.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _selectedMood = '平静';
  final TextEditingController _noteController = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey, // 添加 key
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.menu),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer(); // 使用 key 打开
          },
        ),
        title: Text('心情日记'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}',
                  style: TextStyle(fontSize: 14),
                ),
                Text(
                  '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text('菜单', style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: Icon(Icons.bar_chart),
              title: Text('心情统计'),
              onTap: () {
                Navigator.pop(context); // 关闭抽屉
                Navigator.pushNamed(context, '/stats');
              },
            ),
            ListTile(
              leading: Icon(Icons.history),
              title: Text('历史记录'),
              onTap: () {
                Navigator.pop(context); // 关闭抽屉
                Navigator.pushNamed(context, '/history');
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('选择心情:', style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            MoodSelector(
              selectedMood: _selectedMood,
              onMoodSelected: (mood) {
                setState(() {
                  _selectedMood = mood;
                });
              },
            ),
            SizedBox(height: 20),
            TextField(
              controller: _noteController,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: '写下你的感想...',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveEntry,
              child: Text('记下此刻'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveEntry() async {
    if (_noteController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('请输入感想')),
      );
      return;
    }

    MoodEntry entry = MoodEntry(
      mood: _selectedMood,
      note: _noteController.text,
      date: DateTime.now(),
    );

    await _dbHelper.insertEntry(entry);
    _noteController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('记录成功!')),
    );
  }
}