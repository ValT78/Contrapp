import 'package:contrapp/pdf/pdf_template_exception.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TravelButton extends StatefulWidget {
  final MaterialColor color;
  final IconData icon;
  final String label;
  final double height;
  final double width;
  final double roundedBorder;
  final double textSize;
  final String? link;
  final Function? actionFunction;
  final double scaleWidthFactor;
  final bool showSnackBar;
  final ValueListenable<bool>? busyListenable;
  final String? busyLabel;

  const TravelButton(
      {super.key,
      required this.color,
      required this.icon,
      required this.label,
      required this.height,
      required this.roundedBorder,
      required this.textSize,
      this.link,
      this.actionFunction,
      required this.width,
      required this.scaleWidthFactor,
      this.showSnackBar = false,
      this.busyListenable,
      this.busyLabel});

  static TravelButtonState? of(BuildContext context) =>
      context.findAncestorStateOfType<TravelButtonState>();

  @override
  TravelButtonState createState() => TravelButtonState();
}

class TravelButtonState extends State<TravelButton> {
  bool _isHoveringButton = false;

  Future<void> _showErrorDialog(BuildContext context, Object error) async {
    final details = _PdfErrorDialogDetails.from(error);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final colorScheme = theme.colorScheme;

        return AlertDialog(
          title: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.orange.shade700,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Le modèle doit être corrigé'),
              ),
            ],
          ),
          content: SizedBox(
            width: 620,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildErrorSection(
                    theme,
                    title: 'Où corriger ?',
                    children: [
                      _buildDetailRow(
                        theme,
                        label: 'Numéro de ligne',
                        value: details.lineLabel,
                      ),
                      const SizedBox(height: 10),
                      _buildDetailRow(
                        theme,
                        label: 'Contenu de la ligne',
                        value: details.lineTextLabel,
                        selectable: true,
                        monospace: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildErrorSection(
                    theme,
                    title: 'Ce qui pose problème',
                    children: [
                      SelectableText(
                        details.message,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  if (details.suggestions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildErrorSection(
                      theme,
                      title: 'Conseils pour corriger',
                      children: details.suggestions
                          .map(
                            (suggestion) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    color: colorScheme.primary,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: SelectableText(
                                      suggestion,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: details.clipboardText),
                );
                if (!dialogContext.mounted) {
                  return;
                }
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Détail de l’erreur copié'),
                  ),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copier le détail'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildErrorSection(
    ThemeData theme, {
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    ThemeData theme, {
    required String label,
    required String value,
    bool selectable = false,
    bool monospace = false,
  }) {
    final textStyle = theme.textTheme.bodyMedium?.copyWith(
      fontFamily: monospace ? 'monospace' : null,
      fontWeight: monospace ? FontWeight.w600 : null,
    );
    final valueWidget = selectable
        ? SelectableText(value, style: textStyle)
        : Text(value, style: textStyle);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: theme.colorScheme.outlineVariant,
            ),
          ),
          child: valueWidget,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    double widthFactor = (1 +
        (MediaQuery.of(context).size.width - 1920) /
            1920 /
            widget.scaleWidthFactor);
    final buttonChild = widget.busyListenable == null
        ? _buildButton(context, widthFactor, false)
        : ValueListenableBuilder<bool>(
            valueListenable: widget.busyListenable!,
            builder: (context, isBusy, child) {
              return _buildButton(context, widthFactor, isBusy);
            },
          );

    return SizedBox(
      height: widget.height,
      width: widget.width * widthFactor,
      child: buttonChild,
    );
  }

  Widget _buildButton(BuildContext context, double widthFactor, bool isBusy) {
    return MouseRegion(
      onEnter: isBusy
          ? null
          : (PointerEnterEvent event) =>
              setState(() => _isHoveringButton = true),
      onExit: (PointerExitEvent event) =>
          setState(() => _isHoveringButton = false),
      child: AnimatedContainer(
        height:
            _isHoveringButton && !isBusy ? widget.height : widget.height * 0.9,
        transform: _isHoveringButton && !isBusy
            ? Matrix4.translationValues(0, -widget.height * 0.1, 0)
            : Matrix4.translationValues(0, 0, 0),
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton.icon(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith<Color>(
              (Set<WidgetState> states) {
                if (isBusy) {
                  return widget.color[400]!;
                }
                if (states.contains(WidgetState.hovered)) {
                  return widget.color[
                      700]!; // couleur plus foncée quand la souris passe dessus
                }
                return widget.color; // couleur d'origine
              },
            ),
            shadowColor: WidgetStateProperty.all<Color>(Colors.black), // ombre
            side: WidgetStateProperty.all<BorderSide>(
                const BorderSide(color: Colors.white, width: 2.0)), // bordure
            shape: WidgetStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(widget.roundedBorder),
              ),
            ),
            elevation: WidgetStateProperty.all<double>(10.0),
            foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
            overlayColor: WidgetStateProperty.all<Color>(
                widget.color[100]!), // couleur quand on clique sur le bouton
          ),
          icon: isBusy
              ? SizedBox(
                  width: widget.textSize * 2 * widthFactor,
                  height: widget.textSize * 2 * widthFactor,
                  child: const CircularProgressIndicator(
                    strokeWidth: 4,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Icon(widget.icon, size: widget.textSize * 2 * widthFactor),
          label: Center(
            child: Align(
              alignment: Alignment.center,
              child: Text(
                isBusy ? (widget.busyLabel ?? widget.label) : widget.label,
                style: TextStyle(
                    fontSize: widget.textSize * widthFactor,
                    fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          onPressed: isBusy
              ? null
              : () async {
                  bool actionSucceeded = true;
                  if (widget.actionFunction != null) {
                    try {
                      final result = await widget.actionFunction!();
                      if (result is bool) {
                        actionSucceeded = result;
                      }
                      if (!context.mounted) {
                        return;
                      }
                      if (actionSucceeded && widget.showSnackBar) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Contrat généré avec succès')),
                        );
                      }
                    } catch (e) {
                      actionSucceeded = false;
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Le PDF n’a pas pu être généré. Le détail est affiché.',
                          ),
                        ),
                      );
                      await _showErrorDialog(context, e);
                      if (!context.mounted) {
                        return;
                      }
                    }
                  }
                  if (!context.mounted) {
                    return;
                  }
                  if (actionSucceeded && widget.link != null) {
                    Navigator.pushNamed(context, widget.link!);
                  }
                },
        ),
      ),
    );
  }
}

class _PdfErrorDialogDetails {
  const _PdfErrorDialogDetails({
    required this.message,
    required this.lineNumber,
    required this.lineText,
    required this.suggestions,
  });

  factory _PdfErrorDialogDetails.from(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '');
    if (error is PdfTemplateException) {
      return _PdfErrorDialogDetails(
        message: error.message,
        lineNumber: error.lineNumber ?? _extractLineNumber(message),
        lineText: error.lineText,
        suggestions: error.suggestions.isNotEmpty
            ? error.suggestions
            : _defaultSuggestions(message),
      );
    }

    return _PdfErrorDialogDetails(
      message: message,
      lineNumber: _extractLineNumber(message),
      lineText: null,
      suggestions: _defaultSuggestions(message),
    );
  }

  final String message;
  final int? lineNumber;
  final String? lineText;
  final List<String> suggestions;

  String get lineLabel =>
      lineNumber == null ? 'Non indiqué' : 'Ligne $lineNumber';

  String get lineTextLabel {
    final text = lineText;
    if (text == null) {
      return 'Non disponible pour cette erreur';
    }
    if (text.trim().isEmpty) {
      return 'La ligne est vide';
    }
    return text;
  }

  String get clipboardText {
    final buffer = StringBuffer()
      ..writeln(message)
      ..writeln('Numéro de ligne : $lineLabel')
      ..writeln('Contenu de la ligne : $lineTextLabel');

    if (suggestions.isNotEmpty) {
      buffer.writeln('Conseils :');
      for (final suggestion in suggestions) {
        buffer.writeln('- $suggestion');
      }
    }

    return buffer.toString();
  }

  static int? _extractLineNumber(String message) {
    final match = RegExp(r'ligne\s+(\d+)', caseSensitive: false).firstMatch(
      message,
    );
    if (match == null) {
      return null;
    }
    return int.tryParse(match.group(1)!);
  }

  static List<String> _defaultSuggestions(String message) {
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('accolade')) {
      return const <String>[
        'Chaque variable doit commencer par "{{" et se terminer par "}}".',
        'Exemple correct : {{ entreprise }}',
      ];
    }

    if (lowerMessage.contains('variable')) {
      return const <String>[
        'Vérifiez l\'orthographe du nom placé entre les accolades.',
        'Variables fréquentes : {{ entreprise }}, {{ numeroContrat }}, {{ date }}, {{ montantHT }}',
      ];
    }

    if (lowerMessage.contains('commande')) {
      return const <String>[
        'Les commandes comme {{ equipements }}, {{ operations }} ou {{ calendrier }} doivent être écrites seules sur leur ligne.',
        'Pour les commandes avec "|", conservez le nombre de textes indiqué dans l\'exemple.',
      ];
    }

    return const <String>[
      'Relisez la ligne indiquée dans le modèle Markdown, puis relancez la génération du PDF.',
      'Si aucun numéro de ligne n\'est indiqué, vérifiez que les fichiers nécessaires au PDF sont présents.',
    ];
  }
}
