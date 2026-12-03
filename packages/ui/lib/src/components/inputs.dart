import 'package:flutter/material.dart';

import '../theme/ab_theme.dart';
import '../tokens/ab_tokens.g.dart';

/// Label above the field (not floating): clearer across five languages.
class AbTextField extends StatelessWidget {
  const AbTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.helperText,
    this.prefixText,
    this.keyboardType,
    this.autofillHints,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.onChanged,
    this.textInputAction,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final String? helperText;
  final String? prefixText;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final int maxLines;
  final int? maxLength;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: context.text.titleSm),
        const SizedBox(height: AbSpace.xs),
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          autofillHints: autofillHints,
          maxLines: maxLines,
          maxLength: maxLength,
          onChanged: onChanged,
          textInputAction: textInputAction,
          style: context.text.body,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            prefixText: prefixText,
            prefixStyle: context.text.body.copyWith(color: c.textMuted),
            errorText: errorText,
            errorMaxLines: 3,
            fillColor: enabled ? c.surface : c.surfaceSunken,
            semanticCounterText: '',
          ).applyDefaults(Theme.of(context).inputDecorationTheme),
        ),
      ],
    );
  }
}

/// Search field. [readOnly] makes it a button that opens the search screen (S10 → S12).
class AbSearchBar extends StatelessWidget {
  const AbSearchBar({
    super.key,
    required this.hint,
    required this.semanticLabel,
    this.controller,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.readOnly = false,
    this.autofocus = false,
    this.loading = false,
    this.onSunkenSurface = false,
    this.clearLabel = 'Clear',
  });

  final String hint;
  final String semanticLabel;
  final TextEditingController? controller;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool readOnly;
  final bool autofocus;
  final bool loading;
  final bool onSunkenSurface;
  final String clearLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fill = onSunkenSurface ? c.surfaceSunken : c.surface;
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AbRadius.pill),
      borderSide: BorderSide(color: c.border),
    );
    return Semantics(
      label: semanticLabel,
      textField: !readOnly,
      button: readOnly,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: AbLayout.minTouch,
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              autofocus: autofocus,
              onTap: onTap,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: context.text.body,
              decoration: InputDecoration(
                hintText: hint,
                filled: true,
                fillColor: fill,
                contentPadding: const EdgeInsets.symmetric(horizontal: AbSpace.m),
                prefixIcon: Icon(Icons.search_rounded, color: c.textMuted, size: AbIconSize.lg),
                suffixIcon: controller != null && !readOnly
                    ? ListenableBuilder(
                        listenable: controller!,
                        builder: (context, _) => controller!.text.isEmpty
                            ? const SizedBox.shrink()
                            : IconButton(
                                tooltip: clearLabel,
                                icon: Icon(Icons.close_rounded, color: c.textMuted),
                                onPressed: () {
                                  controller!.clear();
                                  onChanged?.call('');
                                },
                              ),
                      )
                    : null,
                border: pill,
                enabledBorder: pill,
                focusedBorder: pill.copyWith(borderSide: BorderSide(color: c.focus, width: 2)),
              ),
            ),
          ),
          if (loading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AbSpace.l),
              child: LinearProgressIndicator(minHeight: 2),
            ),
        ],
      ),
    );
  }
}

/// − n + stepper, exposed to TalkBack as an adjustable value (components.md §3.2).
class AbQuantityStepper extends StatelessWidget {
  const AbQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.min = 1,
    this.max = 99,
    this.large = false,
    this.decrementLabel = 'Decrease',
    this.incrementLabel = 'Increase',
  });

  final int value;
  final ValueChanged<int> onChanged;
  final String label;
  final int min;
  final int max;
  final bool large;
  final String decrementLabel;
  final String incrementLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final size = large ? 40.0 : 28.0;
    Widget btn(IconData icon, String tip, VoidCallback? onTap) => SizedBox.square(
      dimension: AbLayout.minTouch,
      child: Center(
        child: Tooltip(
          message: tip,
          child: Material(
            color: onTap == null ? c.surfaceSunken : c.accentContainer,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox.square(
                dimension: size,
                child: Icon(icon, size: size * 0.6, color: onTap == null ? c.textDisabled : c.onAccentContainer),
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      label: label,
      value: '$value',
      increasedValue: value < max ? '${value + 1}' : null,
      decreasedValue: value > min ? '${value - 1}' : null,
      onIncrease: value < max ? () => onChanged(value + 1) : null,
      onDecrease: value > min ? () => onChanged(value - 1) : null,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            btn(Icons.remove_rounded, decrementLabel, value > min ? () => onChanged(value - 1) : null),
            SizedBox(
              width: large ? 40 : 28,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: large ? context.text.titleMd : context.text.titleSm,
              ),
            ),
            btn(Icons.add_rounded, incrementLabel, value < max ? () => onChanged(value + 1) : null),
          ],
        ),
      ),
    );
  }
}
