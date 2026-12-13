import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common.dart';
import 'habit_service.dart';

const _months = ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];

String _shortDate(String isoDate) {
  final date = DateTime.parse(isoDate);
  return '${date.day} ${_months[date.month - 1]}';
}

String _textOrDash(String? value) {
  if (value == null || value.isEmpty) return '—';
  return value;
}

class HabitDetailScreen extends StatefulWidget {
  const HabitDetailScreen({super.key});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  late int _habitId;
  Future<HabitDetail>? _detailFuture;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_detailFuture != null) return;
    _habitId = ModalRoute.of(context)!.settings.arguments as int;
    _detailFuture = fetchHabitDetail(_habitId);
  }

  void _reload() {
    final future = fetchHabitDetail(_habitId);
    setState(() {
      _detailFuture = future;
    });
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openEditForm() async {
    final saved = await Navigator.pushNamed(context, AppRoutes.habitForm, arguments: _habitId);
    if (saved == true) _reload();
  }

  Future<void> _toggleToday(bool doneToday) async {
    setState(() => _busy = true);
    try {
      if (doneToday) {
        await unmarkToday(_habitId);
      } else {
        await markToday(_habitId);
      }
    } catch (_) {
      if (mounted) _showMessage('İşlem kaydedilemedi');
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _reload();
  }

  Future<bool> _confirmDelete() async {
    final answer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Alışkanlık silinsin mi?'),
        content: const Text('Bütün kayıtlarıyla birlikte silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Evet, sil'),
          ),
        ],
      ),
    );
    return answer == true;
  }

  Future<void> _delete() async {
    final confirmed = await _confirmDelete();
    if (!confirmed) return;
    try {
      await deleteHabit(_habitId);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) _showMessage('Alışkanlık silinemedi');
    }
  }

  Widget _buildContent(HabitDetail detail) {
    final habit = detail.habit;
    final logs = detail.logs;
    final period = habit['period'] == 'Weekly' ? 'Haftalık' : 'Günlük';
    final status = habit['is_active'] ? 'Aktif' : 'Pasif';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      children: [
        Text(
          habit['name'],
          style: const TextStyle(
            fontSize: 28,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(detail.meta, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
        const SizedBox(height: 16),
        _StreakBanner(streak: detail.streak),
        const SizedBox(height: 16),
        InfoCard(rows: [
          InfoRow('Periyot', period),
          InfoRow('Hedef', '${habit['target_count']} kez'),
          InfoRow('Durum', status),
        ]),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Alışkanlık döngüsü',
          children: [
            _LoopRow(label: 'İşaret', value: _textOrDash(habit['cue'])),
            _LoopRow(label: 'Cazip kıl', value: _textOrDash(habit['attraction'])),
            _LoopRow(label: 'Kolay adım', value: _textOrDash(habit['easy_step'])),
            _LoopRow(label: 'Ödül', value: _textOrDash(habit['reward']), showDivider: false),
          ],
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Kayıtlar',
          children: [
            if (logs.isEmpty) const Text('Henüz kayıt yok'),
            for (var i = 0; i < logs.length; i++)
              _LogRow(
                date: _shortDate(logs[i]['log_date']),
                done: logs[i]['completed'],
                note: logs[i]['note'] ?? 'Not yok',
                showDivider: i > 0,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildActions(HabitDetail detail) {
    final isActive = detail.habit['is_active'] == true;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            OutlinedButton(
              onPressed: _busy ? null : _delete,
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('Sil'),
            ),
            const SizedBox(width: 10),
            if (isActive)
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : () => _toggleToday(detail.doneToday),
                  child: Text(detail.doneToday ? 'Geri al' : 'Bugün yaptım'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(AsyncSnapshot<HabitDetail> snapshot) {
    final isLoading = snapshot.connectionState != ConnectionState.done;
    if (isLoading && !snapshot.hasData) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return const Center(child: Text('Alışkanlık yüklenemedi'));
    }

    final detail = snapshot.data!;
    return Column(
      children: [
        Expanded(child: _buildContent(detail)),
        _buildActions(detail),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: _openEditForm,
            style: TextButton.styleFrom(foregroundColor: AppColors.ink),
            child: const Text('Düzenle'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<HabitDetail>(
        future: _detailFuture,
        builder: (context, snapshot) => _buildBody(snapshot),
      ),
    );
  }
}

class _StreakBanner extends StatelessWidget {
  const _StreakBanner({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Mevcut seri',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.onPrimaryMuted,
            ),
          ),
          Text(
            '$streak gün',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _LoopRow extends StatelessWidget {
  const _LoopRow({required this.label, required this.value, this.showDivider = true});

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: AppColors.divider))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryText,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 14, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({
    required this.date,
    required this.done,
    required this.note,
    required this.showDivider,
  });

  final String date;
  final bool done;
  final String note;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(top: BorderSide(color: AppColors.divider))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(date, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  done ? 'Yapıldı' : 'Yapılmadı',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: done ? AppColors.ink : AppColors.danger,
                  ),
                ),
                const SizedBox(height: 2),
                Text(note, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
