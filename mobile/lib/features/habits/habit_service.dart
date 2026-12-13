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
  final response = await http.get(Uri.parse('$baseUrl$path'));
  if (response.statusCode != 200) throw Exception('İstek başarısız: $path');
  return jsonDecode(utf8.decode(response.bodyBytes));
}

String _today() {
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}

Map<int, String> _categoryNames(List<dynamic> categories) {
  final names = <int, String>{};
  for (final category in categories) {
    names[category['id']] = category['name'];
  }
  return names;
}

bool _isDoneToday(List<dynamic> logs) {
  final today = _today();
  return logs.any((log) => log['log_date'] == today && log['completed'] == true);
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

  return Habit(
    id: id,
    name: habit['name'],
    meta: _meta(habit, categoryNames),
    streak: streak,
    done: _isDoneToday(logs),
    isActive: habit['is_active'],
  );
}

Future<List<Habit>> fetchHabits() async {
  final user = await me();
  if (user == null) throw Exception('Oturum bulunamadı');

  final habits = await _getJson('/habits?user_id=${user['id']}') as List;
  final categories = await _getJson('/categories') as List;
  final categoryNames = _categoryNames(categories);

  final futures = habits.map((habit) => _buildHabit(habit, categoryNames));
  return Future.wait(futures);
}

class HabitDetail {
  final Map<String, dynamic> habit;
  final String meta;
  final int streak;
  final List<dynamic> logs;
  final bool doneToday;

  HabitDetail({
    required this.habit,
    required this.meta,
    required this.streak,
    required this.logs,
    required this.doneToday,
  });
}

Future<HabitDetail> fetchHabitDetail(int id) async {
  final results = await Future.wait([
    _getJson('/habits/$id'),
    _getJson('/categories'),
    _getJson('/habits/$id/streak'),
    _getJson('/habits/$id/logs'),
  ]);
  final habit = results[0] as Map<String, dynamic>;
  final categoryNames = _categoryNames(results[1] as List);
  final logs = results[3] as List;

  return HabitDetail(
    habit: habit,
    meta: _meta(habit, categoryNames),
    streak: results[2]['streak'],
    logs: logs,
    doneToday: _isDoneToday(logs),
  );
}

Future<void> deleteHabit(int id) async {
  final response = await http.delete(Uri.parse('$baseUrl/habits/$id'));
  if (response.statusCode != 204) throw Exception('Alışkanlık silinemedi');
}

Future<void> markToday(int id) async {
  final response = await http.post(
    Uri.parse('$baseUrl/habits/$id/logs'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'log_date': _today(), 'completed': true}),
  );
  if (response.statusCode != 201) throw Exception('Bugün işaretlenemedi');
}

Future<void> unmarkToday(int id) async {
  final response = await http.delete(Uri.parse('$baseUrl/habits/$id/logs/${_today()}'));
  if (response.statusCode != 204) throw Exception('İşaret geri alınamadı');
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

  final response = await http.post(
    Uri.parse('$baseUrl/habits'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
  if (response.statusCode != 201) throw Exception('Alışkanlık eklenemedi');
}

Future<void> updateHabit(int id, Map<String, dynamic> body) async {
  final response = await http.put(
    Uri.parse('$baseUrl/habits/$id'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(body),
  );
  if (response.statusCode != 200) throw Exception('Alışkanlık güncellenemedi');
}
