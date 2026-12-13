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

  Future<void> _openPage(String route, {int? habitId}) async {
    final saved = await Navigator.pushNamed(context, route, arguments: habitId);
    if (saved == true) {
      setState(() => _habitsFuture = fetchHabits());
    }
  }

  Widget _buildBody(AsyncSnapshot<List<Habit>> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Padding(
        padding: EdgeInsets.only(top: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (snapshot.hasError) {
      return const Text('Alışkanlıklar yüklenemedi');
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
              onTap: () => _openPage(AppRoutes.habitDetail, habitId: habit.id),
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
        onPressed: () => _openPage(AppRoutes.habitForm),
        label: const Text(
          '+ Yeni alışkanlık',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
