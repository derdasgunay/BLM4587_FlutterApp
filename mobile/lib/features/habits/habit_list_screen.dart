import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'habit_service.dart';
import 'widgets/habit_card.dart';

class HabitListScreen extends StatefulWidget {
  const HabitListScreen({super.key});

  @override
  State<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends State<HabitListScreen> {
  late Future<List<Habit>> _habitsFuture = fetchHabits();

  void _refresh() {
    final future = fetchHabits();
    setState(() {
      _habitsFuture = future;
    });
  }

  Future<void> _openForm() async {
    final saved = await Navigator.pushNamed(context, AppRoutes.habitForm);
    if (saved == true) _refresh();
  }

  Future<void> _openDetail(int habitId) async {
    await Navigator.pushNamed(context, AppRoutes.habitDetail, arguments: habitId);
    _refresh();
  }

  Future<void> _toggleToday(Habit habit) async {
    try {
      if (habit.done) {
        await unmarkToday(habit.id);
      } else {
        await markToday(habit.id);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('İşlem kaydedilemedi')),
      );
    }
    if (!mounted) return;
    _refresh();
  }

  Widget _buildBody(AsyncSnapshot<List<Habit>> snapshot) {
    final isLoading = snapshot.connectionState != ConnectionState.done;
    if (isLoading && !snapshot.hasData) {
      return const Padding(
        padding: EdgeInsets.only(top: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (snapshot.hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Alışkanlıklar yüklenemedi'),
          const SizedBox(height: 12),
          FilledButton(onPressed: _refresh, child: const Text('Tekrar dene')),
        ],
      );
    }

    final habits = snapshot.data!;
    if (habits.isEmpty) {
      return const Text('Henüz alışkanlığın yok');
    }

    return Column(
      children: [
        for (final habit in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: HabitCard(
              name: habit.name,
              meta: habit.meta,
              streak: habit.streak,
              done: habit.done,
              isActive: habit.isActive,
              onTap: () => _openDetail(habit.id),
              onToggle: () => _toggleToday(habit),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
          children: [
            const Text(
              'Alışkanlıklarım',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Habit>>(
              future: _habitsFuture,
              builder: (context, snapshot) => _buildBody(snapshot),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        label: const Text(
          '+ Yeni alışkanlık',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
