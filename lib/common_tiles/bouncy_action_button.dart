import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

typedef TravelButtonErrorHandler = Future<void> Function(
  BuildContext context,
  Object error,
);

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
  final String? snackBarMessage;
  final String? errorSnackBarMessage;
  final TravelButtonErrorHandler? onActionError;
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
      this.snackBarMessage,
      this.errorSnackBarMessage,
      this.onActionError,
      this.busyListenable,
      this.busyLabel});

  static TravelButtonState? of(BuildContext context) =>
      context.findAncestorStateOfType<TravelButtonState>();

  @override
  TravelButtonState createState() => TravelButtonState();
}

class TravelButtonState extends State<TravelButton> {
  bool _isHoveringButton = false;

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
                          SnackBar(
                            content: Text(
                              widget.snackBarMessage ??
                                  'Action effectuée avec succès',
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      actionSucceeded = false;
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            widget.errorSnackBarMessage ??
                                'L’action n’a pas pu être exécutée.',
                          ),
                        ),
                      );
                      await widget.onActionError?.call(context, e);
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
