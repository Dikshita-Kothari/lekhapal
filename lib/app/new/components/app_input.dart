import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class AppInput extends StatefulWidget {
  final String label;
  final String? hint;
  final String? value;
  final ValueChanged<String>? onChanged;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool enabled;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final bool validateOnUnfocus;

  const AppInput({
    Key? key,
    required this.label,
    this.hint,
    this.value,
    this.onChanged,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.enabled = true,
    this.validator,
    this.controller,
    this.suffixIcon,
    this.prefixIcon,
    this.maxLines = 1,
    this.inputFormatters,
    this.validateOnUnfocus = false,
  }) : super(key: key);

  @override
  State<AppInput> createState() => _AppInputState();
}

class _AppInputState extends State<AppInput> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _isFocused = false;
  final GlobalKey<FormFieldState> _fieldKey = GlobalKey<FormFieldState>();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController(text: widget.value);
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
      if (!_focusNode.hasFocus && widget.validateOnUnfocus) {
        _fieldKey.currentState?.validate();
      }
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: AppTheme.fontSizeMd,
            fontWeight: AppTheme.fontWeightSemiBold,
            color: AppTheme.getTextColor(context),
          ),
        ),
        const SizedBox(height: AppTheme.spacingSm),
        AnimatedContainer(
          duration: AppTheme.animationDurationFast,
          transform: Matrix4.translationValues(0, _isFocused ? -2 : 0, 0),
          child: TextFormField(
            key: _fieldKey,
            controller: _controller,
            focusNode: _focusNode,
            onChanged: (value) {
              widget.onChanged?.call(value);
              // If there is an existing error, re-validate on change to clear it when fixed
              if (widget.validateOnUnfocus && (_fieldKey.currentState?.hasError ?? false)) {
                _fieldKey.currentState?.validate();
              }
            },
            keyboardType: widget.keyboardType,
            obscureText: widget.obscureText,
            enabled: widget.enabled,
            validator: widget.validator,
            maxLines: widget.maxLines,
            inputFormatters: widget.inputFormatters,
            style: TextStyle(
              fontSize: AppTheme.fontSizeMd,
              color: AppTheme.getTextColor(context),
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: widget.prefixIcon,
              suffixIcon: widget.suffixIcon,
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.lightBgColor
                  : AppTheme.darkBgColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                borderSide: const BorderSide(color: AppTheme.primaryStart, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                borderSide: const BorderSide(color: AppTheme.statusOverdueText),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                borderSide: const BorderSide(color: AppTheme.statusOverdueText, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingLg,
                vertical: AppTheme.spacingMd,
              ),
              hintStyle: TextStyle(
                color: AppTheme.getSecondaryTextColor(context),
                fontSize: AppTheme.fontSizeMd,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AppSearchInput extends StatefulWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final VoidCallback? onFocus;
  final VoidCallback? onUnfocus;

  const AppSearchInput({
    Key? key,
    this.hint = 'Search...',
    this.onChanged,
    this.controller,
    this.onFocus,
    this.onUnfocus,
  }) : super(key: key);

  @override
  State<AppSearchInput> createState() => _AppSearchInputState();
}

class _AppSearchInputState extends State<AppSearchInput> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      widget.onFocus?.call();
    } else {
      widget.onUnfocus?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        border: Border.all(color: AppTheme.getBorderColor(context)),
        boxShadow: [AppTheme.getShadow(context)],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingLg,
        vertical: AppTheme.spacingSm,
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        onChanged: widget.onChanged,
        style: TextStyle(
          fontSize: AppTheme.fontSizeMd,
          color: AppTheme.getTextColor(context),
        ),
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: Icon(
            Icons.search,
            color: AppTheme.getSecondaryTextColor(context),
            size: AppTheme.iconSizeMedium,
          ),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: AppTheme.getSecondaryTextColor(context),
                    size: AppTheme.iconSizeMedium,
                  ),
                  onPressed: () {
                    _controller.clear();
                    widget.onChanged?.call('');
                  },
                )
              : null,
          filled: true,
          fillColor: Theme.of(context).brightness == Brightness.light
              ? AppTheme.lightBgColor
              : AppTheme.darkBgColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
            borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
            borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
            borderSide: const BorderSide(color: AppTheme.primaryStart),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingMd,
            vertical: AppTheme.spacingSm,
          ),
          hintStyle: TextStyle(
            color: AppTheme.getSecondaryTextColor(context),
            fontSize: AppTheme.fontSizeMd,
          ),
        ),
      ),
    );
  }
}

class AppDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? hint;

  const AppDropdown({
    Key? key,
    required this.label,
    this.value,
    required this.items,
    this.onChanged,
    this.hint,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: TextStyle(
              fontSize: AppTheme.fontSizeMd,
              fontWeight: AppTheme.fontWeightSemiBold,
              color: AppTheme.getTextColor(context),
            ),
          ),
          const SizedBox(height: AppTheme.spacingSm),
        ],
        Container(
          constraints: const BoxConstraints(minHeight: 50),
          child: DropdownButtonFormField<T>(
            value: value,
            items: items,
            onChanged: onChanged,
            hint: hint != null
                ? Text(
                    hint!,
                    style: TextStyle(
                      color: AppTheme.getSecondaryTextColor(context),
                      fontSize: AppTheme.fontSizeMd,
                    ),
                    overflow: TextOverflow.ellipsis,
                  )
                : null,
            style: TextStyle(
              fontSize: AppTheme.fontSizeMd,
              color: AppTheme.getTextColor(context),
              overflow: TextOverflow.ellipsis,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.lightBgColor
                  : AppTheme.darkBgColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                borderSide: BorderSide(color: AppTheme.getBorderColor(context)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                borderSide: const BorderSide(color: AppTheme.primaryStart),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingMd,
                vertical: AppTheme.spacingMd,
              ),
            ),
            dropdownColor: AppTheme.getCardColor(context),
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: AppTheme.getSecondaryTextColor(context),
            ),
            isExpanded: true,
            menuMaxHeight: 200,
          ),
        ),
      ],
    );
  }
}
