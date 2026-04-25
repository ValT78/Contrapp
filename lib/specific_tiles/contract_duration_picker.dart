import 'package:contrapp/common_tiles/bouncy_action_button.dart';
import 'package:contrapp/common_tiles/custom_form_field.dart';
import 'package:contrapp/common_tiles/super_title.dart';
import 'package:contrapp/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ContractDurationPicker extends StatefulWidget {
  const ContractDurationPicker({super.key});

  @override
  State<ContractDurationPicker> createState() => _ContractDurationPickerState();
}

class _ContractDurationPickerState extends State<ContractDurationPicker> {
  final MenuController _menuController = MenuController();

  static const double _menuEntryHeight = 70;
  static const double _menuFooterHeight = 56;

  String get _selectedDuration {
    return normalizeContractDuration(
      variablesContrat['dureeContrat']?.toString() ?? '',
    );
  }

  List<String> get _durations => List<String>.from(contractDurations);

  String get _favoriteDuration {
    return _durations.isNotEmpty ? _durations.first : '';
  }

  double get _menuVerticalOffset {
    final int rows = _durations.isEmpty ? 1 : _durations.length;
    return rows * _menuEntryHeight + _menuFooterHeight + 12;
  }

  @override
  Widget build(BuildContext context) {
    final selectedDuration = _selectedDuration;

    return MenuAnchor(
      controller: _menuController,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll<Color?>(Colors.indigo[50]),
        surfaceTintColor:
            const WidgetStatePropertyAll<Color?>(Colors.transparent),
        side: WidgetStatePropertyAll<BorderSide?>(
          BorderSide(color: Colors.indigo[200]!),
        ),
        shape: WidgetStatePropertyAll<OutlinedBorder?>(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        alignment: AlignmentDirectional.bottomStart,
      ),
      alignmentOffset: Offset(0, -_menuVerticalOffset),
      menuChildren: _buildMenuChildren(selectedDuration),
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
              color: Colors.indigo[100]!.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.event_repeat,
                  color: Colors.indigo[900],
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Durée du contrat',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo[600],
                        ),
                      ),
                      Text(
                        selectedDuration.isEmpty
                            ? 'Choisir une durée'
                            : selectedDuration,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo[900],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  controller.isOpen
                      ? Icons.arrow_drop_up
                      : Icons.arrow_drop_down,
                  color: Colors.indigo[900],
                  size: 40,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildMenuChildren(String selectedDuration) {
    final durations = _durations;
    final favoriteDuration = _favoriteDuration;
    final menuChildren = <Widget>[];

    if (durations.isEmpty) {
      menuChildren.add(
        SizedBox(
          width: 560,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Aucune durée enregistrée',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.indigo[700],
              ),
            ),
          ),
        ),
      );
    } else {
      for (final duration in durations) {
        final isFavoriteDuration = duration == favoriteDuration;
        menuChildren.add(
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => _selectDuration(duration),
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
                          selectedDuration == duration
                              ? Icons.check
                              : Icons.event_note_outlined,
                          size: 18,
                          color: Colors.indigo[900],
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                duration,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.indigo[900],
                                ),
                              ),
                              if (isFavoriteDuration)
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
                                        'Favori',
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
                    message: isFavoriteDuration
                        ? 'Durée favorite actuelle'
                        : 'Définir comme durée favorite',
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: isFavoriteDuration
                              ? Colors.amber[600]
                              : Colors.amber[800],
                          disabledBackgroundColor: Colors.amber[300],
                          disabledForegroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: isFavoriteDuration
                            ? null
                            : () => _setFavoriteDuration(duration),
                        child: Icon(
                          isFavoriteDuration ? Icons.star : Icons.star_outline,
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
                      onPressed: () => _confirmRemoveContractDuration(duration),
                      child: const Icon(Icons.delete, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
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
        width: 560,
        child: TextButton.icon(
          onPressed: _showAddContractDurationDialog,
          icon: const Icon(Icons.add),
          label: const Align(
            alignment: Alignment.centerLeft,
            child: Text('Ajouter une durée'),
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

  void _selectDuration(String duration) {
    setState(() {
      selectContractDuration(duration);
    });
    _menuController.close();
  }

  Future<void> _setFavoriteDuration(String duration) async {
    final wasUpdated = await setDefaultContractDuration(duration);
    if (!mounted) {
      return;
    }

    if (wasUpdated) {
      setState(() {});
      _menuController.close();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Impossible de définir cette durée comme favorite',
          ),
        ),
      );
    }
  }

  Future<void> _showAddContractDurationDialog() async {
    _menuController.close();

    final focusNode = FocusNode();
    final controller = TextEditingController();
    String? errorText;
    final screenWidth = MediaQuery.of(context).size.width;

    final newDuration = await showDialog<String>(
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
                  height: MediaQuery.of(dialogContext).size.height / 2,
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      SuperTitle(
                        title: 'Ajouter une durée',
                        color: Colors.green,
                        fontSize: 45,
                      ),
                      const SizedBox(height: 32),
                      CustomFormField(
                        color: Colors.green,
                        icon: Icons.event_repeat,
                        textSize: 38,
                        width: screenWidth * 2 / 3 - 100,
                        label: 'Nouvelle durée',
                        hintText: '3 ans renouvelable par tacite reconduction',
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
                      Row(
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
                              final duration = normalizeContractDuration(
                                controller.text,
                              );
                              if (duration.isEmpty) {
                                setDialogState(() {
                                  errorText = 'La durée ne peut pas être vide.';
                                });
                                return;
                              }

                              if (contractDurations.contains(duration)) {
                                setDialogState(() {
                                  errorText =
                                      'Cette durée existe déjà dans le .contrapp.';
                                });
                                return;
                              }

                              Navigator.of(dialogContext).pop(duration);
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
      },
    );

    focusNode.dispose();
    controller.dispose();

    if (newDuration == null) {
      return;
    }

    final wasAdded = await addContractDuration(newDuration);
    if (!mounted) {
      return;
    }

    if (wasAdded) {
      setState(() {});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Durée vide : aucun ajout effectué')),
      );
    }
  }

  Future<void> _confirmRemoveContractDuration(String duration) async {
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
              height: MediaQuery.of(dialogContext).size.height / 2,
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  SuperTitle(
                    title: 'Suppression',
                    color: Colors.red,
                    fontSize: 45,
                  ),
                  const SizedBox(height: 24),
                  Container(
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
                          'Supprimer cette durée ?',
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
                                'Cette suppression la retirera du .contrapp pour les prochaines sessions.',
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
                          duration,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.red[900],
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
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

    await removeContractDuration(duration);
    if (!mounted) {
      return;
    }
    setState(() {});
  }
}
