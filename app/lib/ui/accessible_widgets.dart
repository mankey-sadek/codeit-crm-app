import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/brand_system.dart';
import '../core/accessibility.dart';

/// Accessible UI Components
/// Enhanced widgets with built-in accessibility support

/// Accessible Button with minimum touch target
class AccessibleButton extends StatelessWidget {
  const AccessibleButton({
    super.key,
    required this.child,
    required this.onPressed,
    required this.semanticLabel,
    this.tooltip,
    this.minSize = AccessibilityHelper.minTouchTarget,
    this.padding,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final String? tooltip;
  final double minSize;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: Size(minSize, minSize),
        padding: padding,
      ),
      child: child,
    );

    return Semantics(
      label: semanticLabel,
      hint: tooltip,
      button: true,
      enabled: onPressed != null,
      onTap: onPressed,
      child: Tooltip(message: tooltip ?? semanticLabel, child: button),
    );
  }
}

/// Accessible Icon Button
class AccessibleIconButton extends StatelessWidget {
  const AccessibleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.tooltip,
    this.size = 48,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      hint: tooltip,
      button: true,
      enabled: onPressed != null,
      onTap: onPressed,
      child: Tooltip(
        message: tooltip ?? semanticLabel,
        child: IconButton(
          icon: icon,
          onPressed: onPressed,
          iconSize: size * 0.5,
          constraints: BoxConstraints(minWidth: size, minHeight: size),
        ),
      ),
    );
  }
}

/// Accessible Text Field
class AccessibleTextField extends StatelessWidget {
  const AccessibleTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.semanticLabel,
    this.onChanged,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? semanticLabel;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int? maxLines;
  final int? minLines;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel ?? label ?? hint,
      textField: true,
      enabled: enabled,
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label, hintText: hint),
        onChanged: onChanged,
        keyboardType: keyboardType,
        obscureText: obscureText,
        maxLines: maxLines,
        minLines: minLines,
        enabled: enabled,
      ),
    );
  }
}

/// Accessible Card (Tappable)
class AccessibleCard extends StatelessWidget {
  const AccessibleCard({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.semanticHint,
    this.padding,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final String? semanticHint;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final card = Card(
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onTap!();
              },
        child: Padding(
          padding: padding ?? EdgeInsets.all(BrandSpacing.md),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      return Semantics(
        label: semanticLabel,
        hint: semanticHint ?? 'اضغط للمزيد',
        button: true,
        onTap: onTap,
        child: card,
      );
    }

    return Semantics(label: semanticLabel, child: card);
  }
}

/// Accessible List Tile
class AccessibleListTile extends StatelessWidget {
  const AccessibleListTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.semanticLabel,
  });

  final Widget? leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      onTap: onTap,
      child: ListTile(
        leading: leading,
        title: title,
        subtitle: subtitle,
        trailing: trailing,
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onTap!();
              },
        minVerticalPadding: 12,
      ),
    );
  }
}

/// Accessible Switch
class AccessibleSwitch extends StatelessWidget {
  const AccessibleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      value: value ? 'مفعّل' : 'غير مفعّل',
      toggled: value,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: Switch(value: value, onChanged: onChanged),
    );
  }
}

/// Accessible Checkbox
class AccessibleCheckbox extends StatelessWidget {
  const AccessibleCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool?>? onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      value: value ? 'محدد' : 'غير محدد',
      checked: value,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: Checkbox(value: value, onChanged: onChanged),
    );
  }
}

/// Accessible Progress Indicator
class AccessibleProgress extends StatelessWidget {
  const AccessibleProgress({
    super.key,
    this.value,
    this.semanticLabel,
    this.semanticValue,
  });

  final double? value;
  final String? semanticLabel;
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final percentage = value != null
        ? '${(value! * 100).toInt()}%'
        : 'جاري التحميل';

    return Semantics(
      label: semanticLabel ?? 'مؤشر التقدم',
      value: semanticValue ?? percentage,
      child: value != null
          ? LinearProgressIndicator(value: value)
          : const LinearProgressIndicator(),
    );
  }
}

/// Accessible Image
class AccessibleImage extends StatelessWidget {
  const AccessibleImage({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.width,
    this.height,
    this.fit,
  });

  final ImageProvider image;
  final String semanticLabel;
  final double? width;
  final double? height;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: Image(
        image: image,
        width: width,
        height: height,
        fit: fit,
        semanticLabel: semanticLabel,
      ),
    );
  }
}

/// Accessible Badge
class AccessibleBadge extends StatelessWidget {
  const AccessibleBadge({
    super.key,
    required this.child,
    required this.count,
    this.semanticLabel,
  });

  final Widget child;
  final int count;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel ?? 'لديك $count إشعار جديد',
      value: count.toString(),
      child: Badge(
        label: Text(count.toString()),
        isLabelVisible: count > 0,
        child: child,
      ),
    );
  }
}

/// Accessible Divider
class AccessibleDivider extends StatelessWidget {
  const AccessibleDivider({super.key, this.semanticLabel});

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(label: semanticLabel ?? 'فاصل', child: const Divider());
  }
}

/// Accessible Tab Bar
class AccessibleTabBar extends StatelessWidget {
  const AccessibleTabBar({
    super.key,
    required this.tabs,
    required this.semanticLabels,
    this.controller,
    this.onTap,
  });

  final List<Widget> tabs;
  final List<String> semanticLabels;
  final TabController? controller;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    assert(
      tabs.length == semanticLabels.length,
      'Tabs and semantic labels must have same length',
    );

    return TabBar(
      controller: controller,
      tabs: List.generate(
        tabs.length,
        (index) => Semantics(
          label: semanticLabels[index],
          button: true,
          selected: controller?.index == index,
          child: tabs[index],
        ),
      ),
      onTap: (index) {
        HapticFeedback.lightImpact();
        onTap?.call(index);
      },
    );
  }
}
