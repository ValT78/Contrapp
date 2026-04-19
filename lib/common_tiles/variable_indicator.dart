import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class VariableIndicator<T> extends StatelessWidget {
  final MaterialColor color;
  final IconData icon;
  final double textSize;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool showShadow;
  final EdgeInsetsGeometry padding;
  final String? label;
  final ValueListenable<T>? variableNotifier;
  final T? value;
  final String Function(T value)? formatter;

  const VariableIndicator({
    super.key,
    required this.color,
    required this.icon,
    required this.textSize,
    this.width,
    this.height,
    this.borderRadius = 80,
    this.showShadow = true,
    this.padding = const EdgeInsets.fromLTRB(8, 0, 8, 0),
    this.label,
    this.variableNotifier,
    this.value,
    this.formatter,
  }) : assert(variableNotifier != null || value != null);

  @override
  Widget build(BuildContext context) {
    if (variableNotifier != null) {
      return ValueListenableBuilder<T>(
        valueListenable: variableNotifier!,
        builder: (context, currentValue, child) {
          return _buildIndicator(currentValue);
        },
      );
    }

    return _buildIndicator(value as T);
  }

  Widget _buildIndicator(T currentValue) {
    final displayValue = _formatValue(currentValue);

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: color[200],
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: color[900]!,
          width: 2,
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.5),
                  spreadRadius: 7,
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ]
            : const [],
      ),
      child: label == null
          ? _buildValueRow(displayValue)
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label!,
                  style: TextStyle(
                    fontSize: textSize * 0.55,
                    fontWeight: FontWeight.bold,
                    color: color[900]!,
                  ),
                ),
                const SizedBox(height: 6),
                _buildValueRow(displayValue),
              ],
            ),
    );
  }

  Widget _buildValueRow(String displayValue) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          color: color[900]!,
          size: textSize,
        ),
        Flexible(
          child: Text(
            displayValue,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: textSize,
              fontWeight: FontWeight.bold,
              color: color[900]!,
            ),
          ),
        ),
      ],
    );
  }

  String _formatValue(T currentValue) {
    if (formatter != null) {
      return formatter!(currentValue);
    }

    if (currentValue is int) {
      return currentValue.toString();
    }

    if (currentValue is double) {
      return currentValue.toStringAsFixed(1);
    }

    return currentValue.toString();
  }
}
