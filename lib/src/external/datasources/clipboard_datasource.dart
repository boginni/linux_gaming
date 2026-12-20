import 'package:flutter/services.dart';

class ClipboardDatasource {
  const ClipboardDatasource();

  Future<void> copyText(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}
