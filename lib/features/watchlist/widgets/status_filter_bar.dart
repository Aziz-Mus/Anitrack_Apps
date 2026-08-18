import 'package:flutter/material.dart';
import '../../../core/widgets/pill_chip.dart';

class StatusFilterBar extends StatelessWidget {
  final List<String> statusOptions;
  final String selectedStatus;
  final Function(String) onStatusSelected;

  const StatusFilterBar({
    super.key,
    required this.statusOptions,
    required this.selectedStatus,
    required this.onStatusSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: statusOptions.length,
        itemBuilder: (context, index) {
          final status = statusOptions[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: PillChip(
              label: status,
              isSelected: status == selectedStatus,
              onTap: () => onStatusSelected(status),
            ),
          );
        },
      ),
    );
  }
}
