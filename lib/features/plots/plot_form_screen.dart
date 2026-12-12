import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../data/garden_store.dart';
import '../../models/plot.dart';

/// Форма ділянки: створення (FR-16) і редагування (FR-18).
/// Якщо передати plot, форма працює як редагування.
class PlotFormScreen extends StatefulWidget {
  const PlotFormScreen({super.key, this.plot});

  final Plot? plot;

  @override
  State<PlotFormScreen> createState() => _PlotFormScreenState();
}

class _PlotFormScreenState extends State<PlotFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // read(): отримуємо стор без підписки (форма лише викликає його методи).
  GardenStore get _store => context.read<GardenStore>();

  late final TextEditingController _nameController =
      TextEditingController(text: widget.plot?.name ?? '');
  late final TextEditingController _typeController =
      TextEditingController(text: widget.plot?.type ?? '');
  late final TextEditingController _areaController = TextEditingController(
    text: widget.plot?.area == null ? '' : Fmt.area(widget.plot!.area!),
  );
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.plot?.description ?? '');

  bool get _isEdit => widget.plot != null;

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _areaController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String? _validateArea(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null; // поле необов'язкове
    final number = double.tryParse(text.replaceAll(',', '.'));
    if (number == null || number <= 0) return 'Введіть додатне число';
    return null;
  }

  void _onSavePressed() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final type = _typeController.text.trim();
    final area = double.tryParse(_areaController.text.replaceAll(',', '.'));
    final description = _descriptionController.text.trim();

    final String message;
    if (_isEdit) {
      _store.updatePlot(
        widget.plot!,
        name: name,
        type: type,
        area: area,
        description: description,
      );
      message = 'Зміни збережено';
    } else {
      _store.addPlot(
        Plot(
          id: _store.newId(),
          name: name,
          type: type,
          area: area,
          description: description,
        ),
      );
      message = 'Ділянку «$name» створено';
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      children: [
        PageHeader(
          title: _isEdit ? 'Редагувати ділянку' : 'Нова ділянка',
          subtitle: _isEdit ? widget.plot!.name : null,
        ),
        Text(
          _isEdit
              ? 'Усі поточні відомості вже у формі.'
              : 'Дайте ділянці назву. Інші відомості можна додати зараз '
                  'або пізніше.',
          style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),
        Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                label: 'Назва *',
                hint: 'Назвіть вашу ділянку',
                controller: _nameController,
                validator: (v) => Validators.required(
                  v?.trim(),
                  message: 'Вкажіть назву ділянки',
                ),
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Тип · необов’язково',
                hint: 'Наприклад, Город',
                controller: _typeController,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Площа, м² · необов’язково',
                hint: 'Наприклад, 12',
                controller: _areaController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: _validateArea,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Опис · необов’язково',
                hint: 'Особливості вашої ділянки',
                controller: _descriptionController,
                maxLines: 3,
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          text: _isEdit ? 'Зберегти зміни' : 'Створити ділянку',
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