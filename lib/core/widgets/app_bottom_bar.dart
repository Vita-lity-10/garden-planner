import 'package:flutter/material.dart';

import '../constants/app_icons.dart';
import '../theme/app_colors.dart';

class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<_BarItem> _items = [
    _BarItem('Головна', AppIcons.home),
    _BarItem('Ділянки', AppIcons.plots),
    _BarItem('Рослини', AppIcons.plants),
    _BarItem('Завдання', AppIcons.tasks),
    _BarItem('Профіль', AppIcons.profile),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.greenLight, // колір заливає й смугу під системними кнопками
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64, // тепер це справжня висота
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _BarButton(
                    item: _items[i],
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarItem {
  const _BarItem(this.label, this.icon);

  final String label;
  final ImageProvider icon;
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _BarItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Активний розділ рожевий, решта темні, як на макеті.
    final color = selected ? AppColors.error : AppColors.textDark;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56, // ширина пілюлі
            height: 28,
            decoration: BoxDecoration(
              color: selected ? AppColors.errorLight : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(child: ImageIcon(item.icon, size: 22, color: color)),
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            maxLines: 1,
            textScaler: TextScaler.noScaling, // не залежить від шрифту телефона
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}