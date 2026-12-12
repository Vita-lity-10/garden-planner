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
import '../../models/garden_task.dart';
import 'notification_screens.dart';
import 'task_detail_screen.dart';
import 'package:provider/provider.dart';
import '../../core/utils/validators.dart';

/// Форма завдання: створення (FR-28) і редагування (FR-30)
/// з вбудованим налаштуванням нагадування (FR-34).
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({
    super.key,
    this.task,
    this.presetPlotId,
    this.presetPlantId,
  });

  final GardenTask? task;
  final String? presetPlotId;
  final String? presetPlantId;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  GardenStore get _store => context.read<GardenStore>();

  late final TextEditingController _titleController =
      TextEditingController(text: widget.task?.title ?? '');
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.task?.description ?? '');

  late TaskType _type = widget.task?.type ?? TaskType.watering;
  late DateTime _date = widget.task?.date ?? DateTime.now();
  late String _plotId = widget.task?.plotId ??
      _plotOfPresetPlant() ??
      widget.presetPlotId ??
      _store.plots.first.id;
  late String? _plantId = widget.task?.plantId ?? widget.presetPlantId;

  late bool _reminderOn = widget.task?.reminderAt != null;
  late DateTime? _reminderDate = widget.task?.reminderAt;
  late TimeOfDay? _reminderTime = widget.task?.reminderAt == null
      ? null
      : TimeOfDay.fromDateTime(widget.task!.reminderAt!);

  bool get _isEdit => widget.task != null;

  String? _plotOfPresetPlant() {
    final plantId = widget.presetPlantId;
    if (plantId == null) return null;
    return _store.plantById(plantId)?.plotId;
  }

  /// Рослина має належати вибраній ділянці, інакше це «Без рослини».
  String? get _validPlantId {
    final plants = _store.plantsOfPlot(_plotId);
    return plants.any((plant) => plant.id == _plantId) ? _plantId : null;
  }

  String _placeText() {
    final plotName = _store.plotById(_plotId)?.name ?? '—';
    final plantName = _validPlantId == null
        ? 'Без рослини'
        : (_store.plantById(_validPlantId!)?.name ?? 'Без рослини');
    return '$plotName · $plantName';
  }

  String _timeText(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDate(DateTime initial) {
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
  }

  Future<void> _pickTaskDate() async {
    final picked = await _pickDate(_date);
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickReminderDate() async {
    final picked = await _pickDate(_reminderDate ?? _date);
    if (picked != null && mounted) setState(() => _reminderDate = picked);
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null && mounted) setState(() => _reminderTime = picked);
  }

  void _onReminderSwitched(bool value) {
    setState(() {
      _reminderOn = value;
      if (value) {
        _reminderDate ??= _date;
        _reminderTime ??= const TimeOfDay(hour: 8, minute: 0);
      }
    });
  }

  /// true — можна планувати нагадування; false — зберегти без нього;
  /// null — користувач скасував збереження.
  Future<bool?> _checkNotificationPermission(String title) async {
    if (_store.notificationsAllowed == null) {
      _store.notificationsAllowed = await askNotificationPermission(context);
      if (!mounted) return null;
    }
    if (_store.notificationsAllowed == true) return true;

    final saveWithout = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NotificationDeniedScreen(
          taskTitle: title,
          taskDate: _date,
          placeText: _placeText(),
        ),
      ),
    );
    return saveWithout == true ? false : null;
  }

    Future<void> _onSavePressed() async {
      if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    DateTime? reminderAt;
    if (_reminderOn && _reminderDate != null && _reminderTime != null) {
      reminderAt = DateTime(
        _reminderDate!.year,
        _reminderDate!.month,
        _reminderDate!.day,
        _reminderTime!.hour,
        _reminderTime!.minute,
      );
    }

    if (reminderAt != null) {
      final canNotify = await _checkNotificationPermission(title);
      if (!mounted) return;
      if (canNotify == null) return; // користувач скасував
      if (!canNotify) reminderAt = null; // зберігаємо без нагадування
    }

    if (_isEdit) {
      _store.updateTask(
        widget.task!,
        title: title,
        type: _type,
        date: _date,
        plotId: _plotId,
        plantId: _validPlantId,
        description: description,
        reminderAt: reminderAt,
      );

      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(const SnackBar(content: Text('Зміни збережено')));
    } else {
      final task = GardenTask(
        id: _store.newId(),
        title: title,
        type: _type,
        date: _date,
        plotId: _plotId,
        plantId: _validPlantId,
        description: description,
        reminderAt: reminderAt,
      );
      _store.addTask(task);

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => TaskDetailScreen(
            taskId: task.id,
            banner: 'Завдання створено зі статусом «Заплановане».',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final plants = _store.plantsOfPlot(_plotId);

    String reminderHelper;
    if (_isEdit && widget.task!.reminderAt != null) {
      reminderHelper = 'Було: ${Fmt.dateTime(widget.task!.reminderAt!)}. '
          'Після збереження старе нагадування буде замінено.';
    } else {
      reminderHelper =
          'Після створення: Заплановане. Нагадування необов’язкове.';
    }

    return AppScaffold(
      children: [
        PageHeader(
          title: _isEdit ? 'Редагувати завдання' : 'Нове завдання',
          subtitle: _isEdit
              ? '${widget.task!.title} · зміни ще не збережено'
              : '* Обов’язкові поля',
        ),
        Form(
          key: _formKey,
          child: AppTextField(
            label: 'Назва *',
            hint: 'Наприклад, Полити томати',
            controller: _titleController,
            validator: (v) =>
                Validators.required(v?.trim(), message: 'Вкажіть назву завдання'),
          ),
        ),
        const SizedBox(height: 14),
        AppDropdownField<TaskType>(
          label: 'Тип роботи *',
          value: _type,
          items: [
            for (final type in TaskType.values)
              DropdownMenuItem(value: type, child: Text(type.label)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _type = value);
          },
        ),
        const SizedBox(height: 14),
        AppPickerField(
          label: 'Дата виконання *',
          valueText: Fmt.shortDate(_date),
          onTap: _pickTaskDate,
        ),
        const SizedBox(height: 14),
        AppDropdownField<String>(
          label: 'Ділянка *',
          value: _plotId,
          items: [
            for (final plot in _store.plots)
              DropdownMenuItem(value: plot.id, child: Text(plot.name)),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _plotId = value;
                _plantId = null; // рослини іншої ділянки не підходять
              });
            }
          },
        ),
        const SizedBox(height: 14),
        AppDropdownField<String?>(
          label: 'Рослина · необов’язково',
          value: _validPlantId,
          helper: 'Лише рослини вибраної ділянки.',
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('Без рослини'),
            ),
            for (final plant in plants)
              DropdownMenuItem<String?>(
                value: plant.id,
                child: Text(plant.name),
              ),
          ],
          onChanged: (value) => setState(() => _plantId = value),
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: 'Опис · необов’язково',
          hint: 'Додайте деталі роботи',
          controller: _descriptionController,
          maxLines: 3,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const Icon(Icons.notifications_none, color: AppColors.textDark),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('Нагадування', style: TextStyle(fontSize: 15)),
            ),
            Switch(value: _reminderOn, onChanged: _onReminderSwitched),
          ],
        ),
        if (_reminderOn) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppPickerField(
                  label: 'Дата нагадування',
                  valueText: _reminderDate == null
                      ? null
                      : Fmt.shortDate(_reminderDate!),
                  onTap: _pickReminderDate,
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 130,
                child: AppPickerField(
                  label: 'Час',
                  valueText:
                      _reminderTime == null ? null : _timeText(_reminderTime!),
                  icon: Icons.access_time,
                  onTap: _pickReminderTime,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Text(
          reminderHelper,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          text: _isEdit ? 'Зберегти зміни' : 'Створити завдання',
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
