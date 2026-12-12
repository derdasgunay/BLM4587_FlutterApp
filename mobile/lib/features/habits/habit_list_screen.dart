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
  late final Future<List<Habit>> _habitsFuture = fetchHabits();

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
              onTap: () => Navigator.pushNamed(context, AppRoutes.habitDetail),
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
        onPressed: () => Navigator.pushNamed(context, AppRoutes.habitForm),
        label: const Text(
          '+ Yeni alışkanlık',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
