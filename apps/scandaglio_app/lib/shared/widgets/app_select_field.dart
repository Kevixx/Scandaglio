import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';

/// Option displayed inside an [AppSelectField].
@immutable
final class SelectOption<T> {
  const SelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Cohesive, bordered dropdown selector matching Scandaglio's input fields
/// and Light/Dark surfaces, replacing stock Material dropdowns.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final String label;
  final T? value;
  final List<SelectOption<T>> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final theme = Theme.of(context);
    final selected = options.where((o) => o.value == value).firstOrNull;

    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      menuChildren: [
        for (final option in options)
          MenuItemButton(
            onPressed: () => onChanged(option.value),
            trailingIcon: option.value == value
                ? Icon(Icons.check_rounded, size: 17, color: p.accent)
                : const SizedBox(width: 17),
            child: Text(
              option.label,
              style: TextStyle(
                fontWeight: option.value == value
                    ? FontWeight.w600
                    : FontWeight.w400,
                color: option.value == value ? p.accent : p.ink,
              ),
            ),
          ),
      ],
      builder: (context, controller, child) => Semantics(
        button: true,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          child: InputDecorator(
            isFocused: controller.isOpen,
            isEmpty: selected == null,
            decoration: InputDecoration(
              labelText: label,
              suffixIcon: Icon(
                Icons.unfold_more_rounded,
                size: 18,
                color: controller.isOpen ? p.accent : p.inkMuted,
              ),
            ),
            child: Text(
              selected?.label ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }
}
