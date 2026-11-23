import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Dropdown modern berbasis Floating Anchored Menu tanpa menumpuk Bottom Sheet.
class AppDropdownField<T> extends StatefulWidget {
  final String label;
  final String hint;
  final T? value;
  final List<T> items;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;
  final String Function(T)? itemLabel;
  final bool enabled;

  const AppDropdownField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
    this.validator,
    this.itemLabel,
    this.enabled = true,
  });

  @override
  State<AppDropdownField<T>> createState() => _AppDropdownFieldState<T>();
}

class _AppDropdownFieldState<T> extends State<AppDropdownField<T>>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormFieldState<T>> _fieldKey = GlobalKey<FormFieldState<T>>();
  final GlobalKey _targetKey = GlobalKey();
  final LayerLink _layerLink = LayerLink();
  final OverlayPortalController _overlayController = OverlayPortalController();
  final TextEditingController _searchController = TextEditingController();

  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  bool _isOpen = false;
  bool _openUpward = false;
  double _fieldWidth = 280;
  double _menuMaxHeight = 240;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _scaleAnim = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didUpdateWidget(covariant AppDropdownField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fieldKey.currentState?.didChange(widget.value);
      });
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _getLabel(T item) {
    return widget.itemLabel != null ? widget.itemLabel!(item) : '$item';
  }

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  void _toggleMenu() {
    if (!widget.enabled) return;
    if (_isOpen) {
      _closeMenu();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    FocusScope.of(context).unfocus();

    final renderBox =
        _targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final size = renderBox.size;
      final offset = renderBox.localToGlobal(Offset.zero);
      final media = MediaQuery.of(context);

      final double spaceBelow = media.size.height -
          media.viewInsets.bottom -
          (offset.dy + size.height) -
          16;
      final double spaceAbove = offset.dy - media.padding.top - 16;

      _fieldWidth = size.width;
      if (spaceBelow < 190 && spaceAbove > spaceBelow) {
        _openUpward = true;
        _menuMaxHeight = spaceAbove.clamp(130.0, 260.0);
      } else {
        _openUpward = false;
        _menuMaxHeight = spaceBelow.clamp(130.0, 260.0);
      }
    }

    _searchController.clear();
    setState(() {
      _query = '';
      _isOpen = true;
    });

    _overlayController.show();
    _animController.forward(from: 0);
  }

  Future<void> _closeMenu() async {
    if (!_isOpen) return;
    await _animController.reverse();
    if (!mounted) return;
    _overlayController.hide();
    setState(() => _isOpen = false);
  }

  void _selectItem(FormFieldState<T> field, T item) {
    _closeMenu();
    if (item != widget.value) {
      field.didChange(item);
      widget.onChanged(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasValue = widget.value != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 6),
        FormField<T>(
          key: _fieldKey,
          initialValue: widget.value,
          validator: widget.validator,
          enabled: widget.enabled,
          builder: (FormFieldState<T> field) {
            return OverlayPortal(
              controller: _overlayController,
              overlayChildBuilder: (overlayContext) =>
                  _buildFloatingMenu(field),
              child: CompositedTransformTarget(
                link: _layerLink,
                child: InkWell(
                  key: _targetKey,
                  onTap: widget.enabled ? _toggleMenu : null,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    isFocused: _isOpen,
                    isEmpty: !hasValue,
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: widget.enabled
                          ? Colors.white
                          : AppColors.border.withValues(alpha: 0.2),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      errorText: field.errorText,
                      enabledBorder: _border(
                        _isOpen ? AppColors.primary : AppColors.border,
                        width: _isOpen ? 1.5 : 1,
                      ),
                      focusedBorder: _border(AppColors.primary, width: 1.5),
                      errorBorder: _border(Colors.redAccent),
                      focusedErrorBorder: _border(Colors.redAccent, width: 1.5),
                      disabledBorder: _border(
                        AppColors.border.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            hasValue
                                ? _getLabel(widget.value as T)
                                : widget.hint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight:
                                  hasValue ? FontWeight.w500 : FontWeight.w400,
                              color: hasValue
                                  ? AppColors.text
                                  : AppColors.text.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        AnimatedRotation(
                          turns: _isOpen ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 180),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 22,
                            color: _isOpen
                                ? AppColors.primary
                                : AppColors.text.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFloatingMenu(FormFieldState<T> field) {
    final bool showSearch = widget.items.length > 6;
    final filteredItems = _query.isEmpty
        ? widget.items
        : widget.items
            .where(
              (item) =>
                  _getLabel(item).toLowerCase().contains(_query.toLowerCase()),
            )
            .toList();

    return Stack(
      children: [
        // Area transparan di luar menu untuk menutup saat diklik
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _closeMenu,
          ),
        ),
        CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          targetAnchor:
              _openUpward ? Alignment.topLeft : Alignment.bottomLeft,
          followerAnchor:
              _openUpward ? Alignment.bottomLeft : Alignment.topLeft,
          offset: Offset(0, _openUpward ? -6 : 6),
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              alignment:
                  _openUpward ? Alignment.bottomCenter : Alignment.topCenter,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: _fieldWidth,
                  constraints: BoxConstraints(maxHeight: _menuMaxHeight),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.85),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showSearch) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) =>
                                setState(() => _query = val.trim()),
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.text,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Cari...',
                              hintStyle: TextStyle(
                                fontSize: 13,
                                color: AppColors.text.withValues(alpha: 0.45),
                              ),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                size: 18,
                                color: AppColors.text.withValues(alpha: 0.5),
                              ),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear_rounded,
                                        size: 16,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _query = '');
                                      },
                                    )
                                  : null,
                              isDense: true,
                              filled: true,
                              fillColor:
                                  AppColors.border.withValues(alpha: 0.25),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 9,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        Divider(
                          height: 1,
                          color: AppColors.border.withValues(alpha: 0.5),
                        ),
                      ],
                      if (filteredItems.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            'Pilihan tidak ditemukan',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.text.withValues(alpha: 0.55),
                            ),
                          ),
                        )
                      else
                        Flexible(
                          child: ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.all(6),
                            itemCount: filteredItems.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 2),
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              final bool isSelected = item == widget.value;

                              return InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => _selectItem(field, item),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary
                                            .withValues(alpha: 0.08)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _getLabel(item),
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? AppColors.primary
                                                : AppColors.text,
                                          ),
                                        ),
                                      ),
                                      if (isSelected) ...[
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.check_rounded,
                                          color: AppColors.primary,
                                          size: 18,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}