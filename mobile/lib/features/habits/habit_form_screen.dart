import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/common.dart';
import 'habit_service.dart';

class HabitFormScreen extends StatefulWidget {
  const HabitFormScreen({super.key, this.habitId});

  final int? habitId;

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetController = TextEditingController(text: '1');
  final _cueController = TextEditingController();
  final _attractionController = TextEditingController();
  final _easyStepController = TextEditingController();
  final _rewardController = TextEditingController();

  List<dynamic> _categories = [];
  int? _categoryId;
  String _period = 'Daily';
  bool _isActive = true;
  bool _loading = true;
  bool _loadError = false;
  bool _saving = false;

  bool get _isEditing => widget.habitId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _cueController.dispose();
    _attractionController.dispose();
    _easyStepController.dispose();
    _rewardController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final categories = await fetchCategories();
      if (_isEditing) {
        final habit = await fetchHabit(widget.habitId!);
        _fillForm(habit);
      }
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Form yüklenemedi: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _loadError = false;
    });
    _load();
  }

  void _fillForm(Map<String, dynamic> habit) {
    _nameController.text = habit['name'];
    _targetController.text = habit['target_count'].toString();
    _cueController.text = habit['cue'] ?? '';
    _attractionController.text = habit['attraction'] ?? '';
    _easyStepController.text = habit['easy_step'] ?? '';
    _rewardController.text = habit['reward'] ?? '';
    _categoryId = habit['category_id'];
    _period = habit['period'];
    _isActive = habit['is_active'];
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Ad boş olamaz';
    if (name.length > 100) return 'Ad en fazla 100 karakter olabilir';
    return null;
  }

  String? _validateTarget(String? value) {
    final target = int.tryParse(value?.trim() ?? '');
    if (target == null || target < 1 || target > 100) {
      return 'Hedef 1 ile 100 arasında bir tam sayı olmalı';
    }
    return null;
  }

  String? _textOrNull(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  Map<String, dynamic> _buildBody() {
    return {
      'name': _nameController.text.trim(),
      'category_id': _categoryId,
      'cue': _textOrNull(_cueController),
      'attraction': _textOrNull(_attractionController),
      'easy_step': _textOrNull(_easyStepController),
      'reward': _textOrNull(_rewardController),
      'period': _period,
      'target_count': int.parse(_targetController.text.trim()),
      'is_active': _isActive,
    };
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final body = _buildBody();
    try {
      if (_isEditing) {
        await updateHabit(widget.habitId!, body);
      } else {
        await createHabit(body);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage('Alışkanlık kaydedilemedi');
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _buildCategoryChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        SelectChip(
          label: 'Kategorisiz',
          selected: _categoryId == null,
          onSelected: () => setState(() => _categoryId = null),
        ),
        for (final category in _categories)
          SelectChip(
            label: category['name'],
            selected: _categoryId == category['id'],
            onSelected: () => setState(() => _categoryId = category['id']),
          ),
      ],
    );
  }

  Widget _buildFields() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        const FieldLabel('Ad *'),
        TextFormField(
          controller: _nameController,
          validator: _validateName,
          decoration: const InputDecoration(hintText: 'Örn. 20 dk kitap okuma'),
        ),
        const SizedBox(height: 20),
        const FieldLabel('Kategori'),
        _buildCategoryChips(),
        const SizedBox(height: 20),
        const FieldLabel('Periyot'),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 'Daily', label: Text('Günlük')),
            ButtonSegment(value: 'Weekly', label: Text('Haftalık')),
          ],
          selected: {_period},
          onSelectionChanged: (selection) => setState(() => _period = selection.first),
        ),
        const SizedBox(height: 20),
        const FieldLabel('Hedef sayısı *'),
        TextFormField(
          controller: _targetController,
          validator: _validateTarget,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: '1-100'),
        ),
        const SizedBox(height: 20),
        SectionCard(
          title: 'Alışkanlık döngüsü',
          children: [
            const Text(
              'İsteğe bağlı alanlar.',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            _LoopField(label: 'İşaret', hint: 'Ne zaman, nerede başlayacaksın?', controller: _cueController),
            _LoopField(label: 'Cazip kıl', hint: 'Bunu keyifli yapan ne olacak?', controller: _attractionController),
            _LoopField(label: 'Kolay adım', hint: 'İki dakikada yapılabilecek ilk adım', controller: _easyStepController),
            _LoopField(label: 'Ödül', hint: 'Bitirince kendine ne vereceksin?', controller: _rewardController),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            value: _isActive,
            onChanged: (value) => setState(() => _isActive = value),
            title: const Text('Aktif', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Pasif alışkanlıklar işaretlenemez.'),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Form bilgileri yüklenemedi'),
          const SizedBox(height: 12),
          FilledButton(onPressed: _retry, child: const Text('Tekrar dene')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError) {
      return Scaffold(appBar: AppBar(), body: _buildLoadError());
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kapat',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_isEditing ? 'Alışkanlığı düzenle' : 'Yeni alışkanlık'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: Column(
                children: [
                  Expanded(child: _buildFields()),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _saving ? null : _save,
                          child: Text(_isEditing ? 'Değişiklikleri kaydet' : 'Kaydet'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _LoopField extends StatelessWidget {
  const _LoopField({required this.label, required this.hint, required this.controller});

  final String label;
  final String hint;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            decoration: InputDecoration(hintText: hint, fillColor: AppColors.background),
          ),
        ],
      ),
    );
  }
}
