import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_dropdown_field.dart';
import '../../core/widgets/app_picker_field.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../data/garden_store.dart';
import '../../models/plant.dart';
import 'package:provider/provider.dart';
import '../../core/utils/validators.dart';

/// Форма рослини: створення (FR-21) і редагування з переміщенням (FR-23).
/// Після збереження редагування повертає текст повідомлення (або null).
class PlantFormScreen extends StatefulWidget {
  const PlantFormScreen({super.key, this.plant, this.presetPlotId});

  final Plant? plant;
  final String? presetPlotId;

  @override
  State<PlantFormScreen> createState() => _PlantFormScreenState();
}

class _PlantFormScreenState extends State<PlantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  GardenStore get _store => context.read<GardenStore>();

  late final TextEditingController _nameController =
      TextEditingController(text: widget.plant?.name ?? '');
  late final TextEditingController _typeController =
      TextEditingController(text: widget.plant?.type ?? '');
  late final TextEditingController _notesController =
      TextEditingController(text: widget.plant?.notes ?? '');

  late String? _plotId =
      widget.plant?.plotId ?? widget.presetPlotId ?? _store.plots.first.id;
  late DateTime? _plantedDate = widget.plant?.plantedDate;

  bool get _isEdit => widget.plant != null;

  bool get _isMoving => _isEdit && _plotId != widget.plant!.plotId;

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _plantedDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _plantedDate = picked);
  }

  void _onSavePressed() {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    final type = _typeController.text.trim();
    final notes = _notesController.text.trim();

    if (_isEdit) {
      final plant = widget.plant!;
      final oldPlotName = _store.plotById(plant.plotId)?.name ?? '';
      final newPlotName = _store.plotById(_plotId!)?.name ?? '';

      _store.updatePlant(
        plant,
        name: name,
        type: type,
        notes: notes,
        plantedDate: _plantedDate,
      );

      String message = 'Зміни збережено.';
      if (_isMoving) {
        final moved = _store.movePlant(plant, _plotId!);
        message = 'Зміни збережено. $name переміщено: '
            '$oldPlotName → $newPlotName. Перенесено завдань: $moved.';
      }
      Navigator.of(context).pop(message);
    } else {
      _store.addPlant(
        Plant(
          id: _store.newId(),
          name: name,
          plotId: _plotId!,
          type: type,
          plantedDate: _plantedDate,
          notes: notes,
        ),
      );
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text('Рослину «$name» додано')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final oldPlotName =
        _isEdit ? (_store.plotById(widget.plant!.plotId)?.name ?? '') : '';
    final newPlotName = _store.plotById(_plotId!)?.name ?? '';

    return AppScaffold(
      children: [
        PageHeader(
          title: _isEdit ? 'Редагувати рослину' : 'Нова рослина',
          subtitle: _isEdit ? widget.plant!.name : null,
        ),
        Text(
          _isMoving
              ? 'Вибрано нову ділянку. Переміщення застосовується лише '
                  'після збереження.'
              : _isEdit
                  ? 'Усі поточні відомості вже у формі.'
                  : 'Додайте рослину до однієї зі своїх ділянок. '
                      'Обов’язкові лише назва та ділянка.',
          style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),
        Form(
          key: _formKey,
          child: AppTextField(
            label: 'Назва *',
            hint: 'Наприклад, Томат Черрі',
            controller: _nameController,
            validator: (v) =>
                Validators.required(v?.trim(), message: 'Вкажіть назву рослини'),
          ),
        ),
        const SizedBox(height: 14),
        AppDropdownField<String>(
          label: 'Ваша ділянка *',
          value: _plotId,
          items: [
            for (final plot in _store.plots)
              DropdownMenuItem(value: plot.id, child: Text(plot.name)),
          ],
          helper: _isMoving ? 'Переміщення: $oldPlotName → $newPlotName.' : null,
          onChanged: (value) => setState(() => _plotId = value),
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: 'Тип · необов’язково',
          hint: 'Наприклад, Овочева культура',
          controller: _typeController,
        ),
        const SizedBox(height: 14),
        AppPickerField(
          label: 'Дата висаджування · необов’язково',
          hint: 'ДД.ММ.РРРР',
          valueText:
              _plantedDate == null ? null : Fmt.shortDate(_plantedDate!),
          onTap: _pickDate,
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: 'Нотатки · необов’язково',
          hint: 'Що важливо пам’ятати?',
          controller: _notesController,
          maxLines: 3,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          text: _isEdit ? 'Зберегти зміни' : 'Додати рослину',
          onPressed: _onSavePressed,
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          text: 'Скасувати',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
