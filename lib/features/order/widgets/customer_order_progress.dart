import 'package:flutter/material.dart';

import 'package:flutter_sixvalley_ecommerce/features/order/domain/models/customer_tracking_stage.dart';

export 'package:flutter_sixvalley_ecommerce/features/order/domain/models/customer_tracking_stage.dart';

class CustomerOrderProgress extends StatelessWidget {
  final List<CustomerTrackingStage> stages;

  const CustomerOrderProgress({super.key, required this.stages});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final stage in stages)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            stage.done ? Icons.check_circle_outline :
              stage.current ? Icons.radio_button_checked : Icons.radio_button_unchecked,
            color: stage.done || stage.current ? Theme.of(context).colorScheme.primary : null,
          ),
          title: Text(stage.label),
          selected: stage.current,
        ),
    ],
  );
}
