import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/notification/domain/models/notification_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/date_converter.dart';

/// One notification in full, like the website's notification page.
class NotificationDetailsScreen extends StatelessWidget {
  final NotificationItem notification;
  const NotificationDetailsScreen({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    final image = notification.imageFullUrl?.path ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('الإشعار')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        if (image.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CustomImageWidget(image: image, height: 200, width: double.infinity, fit: BoxFit.cover),
          ),
        if (image.isNotEmpty) const SizedBox(height: 18),
        Text(notification.title ?? '',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.4)),
        if ((notification.createdAt ?? '').isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(DateConverter.getRelativeDateStatus(notification.createdAt!, context),
              style: TextStyle(color: Theme.of(context).hintColor)),
        ],
        const SizedBox(height: 16),
        SelectableText(notification.description ?? '',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.9)),
        const SizedBox(height: 24),
        OutlinedButton(onPressed: () => Navigator.of(context).maybePop(), child: const Text('كل الإشعارات')),
      ]),
    );
  }
}
