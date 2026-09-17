import 'package:contrapp/common_tiles/custom_form_field.dart';
import 'package:flutter/material.dart';
import 'package:contrapp/main.dart';

class TvaButton extends StatefulWidget {
  const TvaButton({
    super.key,
    this.width = 430,
    this.height = 100,
  });

  final double width;
  final double height;

  @override
  State<TvaButton> createState() => _TvaButtonState();
}

class _TvaButtonState extends State<TvaButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  late FocusNode _textFieldFocusNode;
  late TextEditingController textFieldController;

  bool _isClicked = variablesContrat['hasCustomTva'];
  double storedTva = customTva;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _offsetAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.3, 0.0),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _textFieldFocusNode = FocusNode();
    textFieldController = TextEditingController(text: customTva.toString());
    _textFieldFocusNode.addListener(() {
      if (_textFieldFocusNode.hasFocus) {
        textFieldController.selection = TextSelection(
          baseOffset: 0,
          extentOffset: textFieldController.text.length,
        );
      }
    });

    if (_isClicked) {
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttonWidth = widget.width;
    final buttonHeight = widget.height;
    final fieldWidth = buttonWidth * (200 / 430);
    final toggleWidth = buttonWidth * (330 / 430);
    final activeFieldOffset = buttonWidth * (230 / 430);
    final iconSize = buttonHeight * 0.6;
    final textSize = buttonHeight * 0.3;
    final horizontalGap = buttonWidth * (10 / 430);
    final internalPadding = EdgeInsets.all(buttonHeight * 0.1);
    final borderRadius = BorderRadius.circular(buttonHeight * 0.1);

    return ClipRect(
      child: SizedBox(
        width: buttonWidth,
        height: buttonHeight,
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 400),
              left: _isClicked ? activeFieldOffset : 0,
              child: CustomFormField(
                color: Colors.teal,
                icon: Icons.percent,
                textSize: buttonHeight * 0.57,
                onChanged: (value) {
                  customTva = value;
                  storedTva = value;
                },
                height: buttonHeight,
                width: fieldWidth,
                initValue: customTva,
                label: 'Taux TVA',
                valueFormatter: formatDecimalNumber,
                focusNode: _textFieldFocusNode,
                controller: textFieldController,
              ),
            ),
            SlideTransition(
                position: _offsetAnimation,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _isClicked = !_isClicked;
                      variablesContrat['hasCustomTva'] = _isClicked;
                      if (_isClicked) {
                        _controller.forward();
                        _textFieldFocusNode.requestFocus();
                        customTva = storedTva;
                      } else {
                        _controller.reverse();
                        _textFieldFocusNode.unfocus();
                        customTva = 20;
                      }
                    });
                  },
                  child: Material(
                    color: Colors
                        .transparent, // Pour que le Material soit transparent
                    child: Container(
                      width: toggleWidth,
                      padding: internalPadding,
                      alignment: Alignment.centerRight,
                      decoration: BoxDecoration(
                        borderRadius:
                            borderRadius, // Ajouter des bords arrondis
                        color: _isClicked ? Colors.teal : Colors.red[700],
                      ),
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.end, // Ajout de cette ligne
                        children: [
                          Icon(
                            _isClicked
                                ? Icons.check_box_rounded
                                : Icons.attach_money_rounded,
                            color: Colors.white,
                            size: iconSize,
                          ),
                          SizedBox(width: horizontalGap),
                          Text(
                            'Modifier\n   TVA',
                            style: TextStyle(
                              fontSize:
                                  textSize, // Augmenter la taille du texte entré
                              color: Colors
                                  .white, // Changer la couleur du texte entré en magenta
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _textFieldFocusNode.dispose();
    textFieldController.dispose();
    super.dispose();
  }
}
