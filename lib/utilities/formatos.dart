import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class FormatosEntradaUtilities extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat('#,##0', 'es_CO');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue.copyWith(text: '');

    //final int selectionIndex = newValue.selection.end;
    final String raw = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    final int? number = int.tryParse(raw);
    if (number == null) return oldValue;

    final String newText = _formatter.format(number);
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
