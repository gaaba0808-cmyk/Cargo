import 'package:material_ui/material_ui.dart';

/// Хоосон болон алдаатай төлөвийг дэлгэцийн голд харуулна.
class MessageView extends StatelessWidget {
  const MessageView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text(message),
        if (onRetry != null)
          OutlinedButton(
            onPressed: onRetry,
            child: const Text('Дахин оролдох'),
          ),
      ],
    ),
  );
}
