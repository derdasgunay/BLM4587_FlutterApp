import 'dart:convert';

import 'package:http/http.dart' as http;

import '../auth/auth_service.dart';

class Habit {
  final int id;
  final String name;
  final String meta;
  final int streak;
  final bool done;
  final bool isActive;

  Habit({
    required this.id,
    required this.name,
    required this.meta,
    required this.streak,
    required this.done,
    required this.isActive,
  });
}

Future<dynamic> _getJson(String path) async {
  final r = await http.get(Uri.parse('$baseUrl$path'));
  if (r.statusCode != 200) throw Exception('İstek başarısız: $path');
  return jsonDecode(utf8.decode(r.bodyBytes));
}

String _today() {
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}

String _meta(Map<String, dynamic> habit, Map<int, String> categoryNames) {
  final category = categoryNames[habit['category_id']] ?? 'Kategorisiz';
  final count = habit['target_count'];
  final frequency = habit['period'] == 'Weekly' ? 'Haftada $count kez' : 'Günde $count kez';
  return '$category · $frequency';
}

Future<Habit> _buildHabit(Map<String, dynamic> habit, Map<int, String> categoryNames) async {
  final id = habit['id'];
  final results = await Future.wait([
    _getJson('/habits/$id/streak'),
    _getJson('/habits/$id/logs'),
  ]);
  final streak = results[0]['streak'];
  final logs = results[1] as List;
  final today = _today();
  final done = logs.any((log) => log['log_date'] == today && log['completed'] == true);

  return Habit(
    id: id,
    name: habit['name'],
    meta: _meta(habit, categoryNames),
    streak: streak,
    done: done,
    isActive: habit['is_active'],
  );
}

Future<List<Habit>> fetchHabits() async {
  final user = await me();
  if (user == null) throw Exception('Oturum bulunamadı');

  final habits = await _getJson('/habits?user_id=${user['id']}') as List;
  final categories = await _getJson('/categories') as List;

  final categoryNames = <int, String>{};
  for (final category in categories) {
    categoryNames[category['id']] = category['name'];
  }

  final futures = habits.map((habit) => _buildHabit(habit, categoryNames));
  return Future.wait(futures);
}

Future<List<dynamic>> fetchCategories() async {
  final categories = await _getJson('/categories');
  return categories as List;
}

Future<Map<String, dynamic>> fetchHabit(int id) async {
  final habit = await _getJson('/habits/$id');
  return habit as Map<String, dynamic>;
}

Future<void> createHabit(Map<String, dynamic> body) async {
  final user = await me();
  if (user == null) throw Exception('Oturum bulunamadı');
  body['user_id'] = user['id'];

  final r = await http.post(
    Uri.parse('$baseUrl/habits'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
  if (r.statusCode != 201) throw Exception('Alışkanlık eklenemedi');
}

Future<void> updateHabit(int id, Map<String, dynamic> body) async {
  final r = await http.put(
    Uri.parse('$baseUrl/habits/$id'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
  if (r.statusCode != 200) throw Exception('Alışkanlık güncellenemedi');
}
