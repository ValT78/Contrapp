import 'package:contrapp/common_tiles/bouncy_action_button.dart';
import 'package:contrapp/common_tiles/custom_form_field.dart';
import 'package:contrapp/common_tiles/super_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SavedValuePicker extends StatefulWidget {
  const SavedValuePicker({
    super.key,
    required this.values,
    required this.selectedValue,
    required this.normalizeValue,
    required this.onSelect,
    required this.onAdd,
    required this.onRemove,
    required this.onSetFavorite,
    required this.color,
    required this.icon,
    required this.itemIcon,
    required this.title,
    required this.emptySelectionText,
    required this.emptyListText,
    required this.favoriteLabel,
    required this.favoriteTooltip,
    required this.currentFavoriteTooltip,
    required this.addLabel,
    required this.addDialogTitle,
    required this.inputLabel,
    required this.inputHint,
    required this.emptyInputError,
    required this.duplicateInputError,
    required this.addEmptySnackText,
    required this.setFavoriteErrorText,
    required this.removeTitle,
    required this.removeQuestion,
    required this.removeWarning,
    this.infoText,
    this.displayValue,
    this.removedValueDisplay,
    this.menuWidth = 560,
    this.entryHeight = 70,
    this.inputTextSize = 38,
  });

  final List<String> Function() values;
  final String Function() selectedValue;
  final String Function(String value) normalizeValue;
  final void Function(String value) onSelect;
  final Future<bool> Function(String value) onAdd;
  final Future<void> Function(String value) onRemove;
  final Future<bool> Function(String value) onSetFavorite;
  final MaterialColor color;
  final IconData icon;
  final IconData itemIcon;
  final String title;
  final String emptySelectionText;
  final String emptyListText;
  final String favoriteLabel;
  final String favoriteTooltip;
  final String currentFavoriteTooltip;
  final String addLabel;
  final String addDialogTitle;
  final String inputLabel;
  final String inputHint;
  final String emptyInputError;
  final String duplicateInputError;
  final String addEmptySnackText;
  final String setFavoriteErrorText;
  final String removeTitle;
  final String removeQuestion;
  final String removeWarning;
  final String? infoText;
  final String Function(String value)? displayValue;
  final String Function(String value)? removedValueDisplay;
  final double menuWidth;
  final double entryHeight;
  final double inputTextSize;

  @override
  State<SavedValuePicker> createState() => _SavedValuePickerState();
}

class _SavedValuePickerState extends State<SavedValuePicker> {
  final MenuController _menuController = MenuController();

  static const double _menuFooterHeight = 56;

  List<String> get _values => List<String>.from(widget.values());

  String get _selectedValue {
    return widget.normalizeValue(widget.selectedValue());
  }

  String get _favoriteValue {
    return _values.isNotEmpty ? _values.first : '';
  }

  double get _menuVerticalOffset {
    final int rows = _values.isEmpty ? 1 : _values.length;
    return rows * widget.entryHeight + _menuFooterHeight + 12;
  }

  @override
  Widget build(BuildContext context) {
    final selectedValue = _selectedValue;
    final displayValue = _formatDisplayValue(selectedValue);

    return MenuAnchor(
      controller: _menuController,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll<Color?>(
          widget.color[50],
        ),
        surfaceTintColor:
            const WidgetStatePropertyAll<Color?>(Colors.transparent),
        side: WidgetStatePropertyAll<BorderSide?>(
          BorderSide(color: widget.color[200]!),
        ),
        shape: WidgetStatePropertyAll<OutlinedBorder?>(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        alignment: AlignmentDirectional.bottomStart,
      ),
      alignmentOffset: Offset(0, -_menuVerticalOffset),
      menuChildren: _buildMenuChildren(selectedValue),
      builder: (context, controller, child) {
        return InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          child: Container(
            height: 90,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: widget.color[100]!.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(
                  widget.icon,
                  color: widget.color[900],
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: widget.color[600],
                        ),
                      ),
                      Text(
                        selectedValue.isEmpty
                            ? widget.emptySelectionText
                            : displayValue,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: widget.color[900],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  controller.isOpen
                      ? Icons.arrow_drop_up
                      : Icons.arrow_drop_down,
                  color: widget.color[900],
                  size: 40,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildMenuChildren(String selectedValue) {
    final values = _values;
    final favoriteValue = _favoriteValue;
    final menuChildren = <Widget>[];

    if (values.isEmpty) {
      menuChildren.add(
        SizedBox(
          width: widget.menuWidth,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              widget.emptyListText,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: widget.color[700],
              ),
            ),
          ),
        ),
      );
    } else {
      for (final value in values) {
        menuChildren.add(_buildMenuEntry(value, selectedValue, favoriteValue));
      }
    }

    menuChildren.add(
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Divider(height: 1),
      ),
    );
    menuChildren.add(
      SizedBox(
        width: widget.menuWidth,
        child: TextButton.icon(
          onPressed: _showAddDialog,
          icon: const Icon(Icons.add),
          label: Align(
            alignment: Alignment.centerLeft,
            child: Text(widget.addLabel),
          ),
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            foregroundColor: Colors.green[800],
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            textStyle: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );

    return menuChildren;
  }

  Widget _buildMenuEntry(
    String value,
    String selectedValue,
    String favoriteValue,
  ) {
    final isFavoriteValue = value == favoriteValue;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: () => _selectValue(value),
              style: TextButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    selectedValue == value ? Icons.check : widget.itemIcon,
                    size: 18,
                    color: widget.color[900],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatDisplayValue(value),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: widget.color[900],
                          ),
                        ),
                        if (isFavoriteValue)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  size: 16,
                                  color: Colors.amber[800],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  widget.favoriteLabel,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber[900],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Tooltip(
              message: isFavoriteValue
                  ? widget.currentFavoriteTooltip
                  : widget.favoriteTooltip,
              child: SizedBox(
                width: 44,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor:
                        isFavoriteValue ? Colors.amber[600] : Colors.amber[800],
                    disabledBackgroundColor: Colors.amber[300],
                    disabledForegroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                  ),
                  onPressed:
                      isFavoriteValue ? null : () => _setFavoriteValue(value),
                  child: Icon(
                    isFavoriteValue ? Icons.star : Icons.star_outline,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SizedBox(
              width: 44,
              height: 44,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.red,
                  padding: EdgeInsets.zero,
                ),
                onPressed: () => _confirmRemoveValue(value),
                child: const Icon(Icons.delete, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectValue(String value) {
    setState(() {
      widget.onSelect(value);
    });
    _menuController.close();
  }

  Future<void> _setFavoriteValue(String value) async {
    final wasUpdated = await widget.onSetFavorite(value);
    if (!mounted) {
      return;
    }

    if (wasUpdated) {
      setState(() {});
      _menuController.close();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.setFavoriteErrorText)),
      );
    }
  }

  Future<void> _showAddDialog() async {
    _menuController.close();

    final focusNode = FocusNode();
    final controller = TextEditingController();
    String? errorText;
    final screenWidth = MediaQuery.of(context).size.width;

    final newValue = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return KeyboardListener(
              focusNode: focusNode,
              onKeyEvent: (KeyEvent event) {
                if (event is KeyDownEvent &&
                    event.logicalKey == LogicalKeyboardKey.escape) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: Dialog(
                child: Container(
                  width: screenWidth * 2 / 3,
                  height: MediaQuery.of(dialogContext).size.height * 2 / 3,
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      SuperTitle(
                        title: widget.addDialogTitle,
                        color: Colors.green,
                        fontSize: 45,
                      ),
                      if (widget.infoText != null) ...[
                        const SizedBox(height: 24),
                        _buildInfoBox(widget.infoText!),
                      ],
                      const SizedBox(height: 24),
                      CustomFormField(
                        color: Colors.green,
                        icon: widget.icon,
                        textSize: widget.inputTextSize,
                        width: screenWidth * 2 / 3 - 100,
                        label: widget.inputLabel,
                        hintText: widget.inputHint,
                        initValue: controller.text,
                        controller: controller,
                        onChanged: (String _) {
                          if (errorText != null) {
                            setDialogState(() {
                              errorText = null;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      if (errorText != null)
                        Text(
                          errorText!,
                          style: TextStyle(
                            color: Colors.red[800],
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      const Spacer(),
                      _buildDialogActions(
                        dialogContext,
                        screenWidth,
                        controller,
                        setDialogState,
                        (value) => errorText = value,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    focusNode.dispose();
    controller.dispose();

    if (newValue == null) {
      return;
    }

    final wasAdded = await widget.onAdd(newValue);
    if (!mounted) {
      return;
    }

    if (wasAdded) {
      setState(() {});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.addEmptySnackText)),
      );
    }
  }

  Widget _buildInfoBox(String infoText) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Text(
        infoText,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.green[900],
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDialogActions(
    BuildContext dialogContext,
    double screenWidth,
    TextEditingController controller,
    StateSetter setDialogState,
    void Function(String? value) setErrorText,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TravelButton(
          color: Colors.red,
          icon: Icons.close,
          label: 'Annuler',
          roundedBorder: 16,
          height: 110 * screenWidth / 1920,
          width: screenWidth / 4.8,
          textSize: 34 * screenWidth / 1920,
          actionFunction: () {
            Navigator.of(dialogContext).pop();
          },
          scaleWidthFactor: 1,
        ),
        const SizedBox(width: 20),
        TravelButton(
          color: Colors.green,
          icon: Icons.add,
          label: 'Ajouter',
          roundedBorder: 16,
          height: 110 * screenWidth / 1920,
          width: screenWidth / 4.3,
          textSize: 34 * screenWidth / 1920,
          actionFunction: () {
            final value = widget.normalizeValue(controller.text);
            if (value.isEmpty) {
              setDialogState(() {
                setErrorText(widget.emptyInputError);
              });
              return;
            }

            if (_values.contains(value)) {
              setDialogState(() {
                setErrorText(widget.duplicateInputError);
              });
              return;
            }

            Navigator.of(dialogContext).pop(value);
          },
          scaleWidthFactor: 1,
        ),
      ],
    );
  }

  Future<void> _confirmRemoveValue(String value) async {
    _menuController.close();

    final focusNode = FocusNode();
    final screenWidth = MediaQuery.of(context).size.width;

    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return KeyboardListener(
          focusNode: focusNode,
          onKeyEvent: (KeyEvent event) {
            if (event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.escape) {
              Navigator.of(dialogContext).pop(false);
            }
          },
          child: Dialog(
            child: Container(
              width: screenWidth * 2 / 3,
              height: MediaQuery.of(dialogContext).size.height * 2 / 3,
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  SuperTitle(
                    title: widget.removeTitle,
                    color: Colors.red,
                    fontSize: 45,
                  ),
                  const SizedBox(height: 24),
                  _buildRemoveWarning(value),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TravelButton(
                        color: Colors.grey,
                        icon: Icons.undo,
                        label: 'Annuler',
                        roundedBorder: 16,
                        height: 110 * screenWidth / 1920,
                        width: screenWidth / 4.8,
                        textSize: 34 * screenWidth / 1920,
                        actionFunction: () {
                          Navigator.of(dialogContext).pop(false);
                        },
                        scaleWidthFactor: 1,
                      ),
                      const SizedBox(width: 20),
                      TravelButton(
                        color: Colors.red,
                        icon: Icons.delete,
                        label: 'Supprimer',
                        roundedBorder: 16,
                        height: 110 * screenWidth / 1920,
                        width: screenWidth / 4.3,
                        textSize: 34 * screenWidth / 1920,
                        actionFunction: () {
                          Navigator.of(dialogContext).pop(true);
                        },
                        scaleWidthFactor: 1,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    focusNode.dispose();

    if (shouldRemove != true) {
      return;
    }

    await widget.onRemove(value);
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Widget _buildRemoveWarning(String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        children: [
          Text(
            widget.removeQuestion,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.red[900],
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.red[800],
                size: 34,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.removeWarning,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.red[800],
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _formatRemovedValue(value),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.red[900],
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDisplayValue(String value) {
    return widget.displayValue?.call(value) ?? value;
  }

  String _formatRemovedValue(String value) {
    return widget.removedValueDisplay?.call(value) ??
        _formatDisplayValue(value);
  }
}
