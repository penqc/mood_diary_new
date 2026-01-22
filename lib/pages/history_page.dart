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

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  void _loadEntries() async {
    List<MoodEntry> entries = await _dbHelper.getAllEntries();
    setState(() {
      _entries = entries;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('历史记录')),
      body: _entries.isEmpty
          ? Center(child: Text('暂无记录'))
          : ListView.builder(
        itemCount: _entries.length,
        itemBuilder: (context, index) {
          MoodEntry entry = _entries[index];
          return Card(
            margin: EdgeInsets.all(8),
            child: ListTile(
              leading: Icon(_getMoodIcon(entry.mood)),
              title: Text('心情: ${entry.mood}'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('感想: ${entry.note}'),
                  Text('日期: ${DateFormat('yyyy-MM-dd').format(entry.date)}'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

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
}