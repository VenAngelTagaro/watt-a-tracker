import 'package:flutter/material.dart';

void showStatusBanner(
  BuildContext context,
  dynamic errorMessages,
  bool status,
) {
  if (errorMessages == null) return;
  if ((errorMessages is String || errorMessages is List) &&
      errorMessages.isEmpty) {
    return;
  }

  final List<Widget> banners = (errorMessages is List)
      ? errorMessages
            .where((item) => item != null && item.toString().isNotEmpty)
            .map((item) => banner(item.toString(), status))
            .toList()
      : [banner(errorMessages.toString(), status)];

  if (banners.isEmpty) return;

  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      content: Column(mainAxisSize: MainAxisSize.min, children: banners),
    ),
  );
}

Row banner(String message, bool status) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: status ? Colors.green : Colors.red,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    ],
  );
}
