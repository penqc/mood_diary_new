import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  _StatsPageState createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  Map<String, int> _stats = {};
  String _advice = '';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() async {
    Map<String, int> stats = await _dbHelper.getMoodStats();
    setState(() {
      _stats = stats;
      _updateAdvice();
    });
  }

  void _updateAdvice() {
    if (_stats.isEmpty) {
      _advice = '暂无数据';
      return;
    }

    String maxMood = '';
    int maxCount = 0;
    _stats.forEach((mood, count) {
      if (count > maxCount) {
        maxCount = count;
        maxMood = mood;
      }
    });

    switch (maxMood) {
      case '愤怒':
        _advice = '生气伤肝，要心如止水，平易近人';
        break;
      case '伤心':
        _advice = '伤心伤肺，多与人交流，保持乐观';
        break;
      case '平静':
        _advice = '心态平和，继续保持';
        break;
      case '喜悦':
        _advice = '心情愉悦，生活更美好';
        break;
      default:
        _advice = '保持好心情';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('心情统计')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('心情分布:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            ..._stats.entries.map((entry) {
              return Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Text('${entry.key}: ', style: TextStyle(fontSize: 16)),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: entry.value / (_stats.values.reduce((a, b) => a + b) * 1.0),
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(_getMoodColor(entry.key)),
                      ),
                    ),
                    SizedBox(width: 10),
                    Text('${entry.value}次'),
                  ],
                ),
              );
            }).toList(),
            SizedBox(height: 30),
            Text('建议:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(_advice, style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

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