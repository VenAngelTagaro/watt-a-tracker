import 'package:flutter/material.dart';

// core
import 'package:frontend/core/AppTheme.dart';

class RowButton extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final void Function(int index) onSelected;

  const RowButton({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 10.0,
        children: [
          for (int i = 0; i < labels.length; i++)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                textStyle: TextStyle(
                  fontSize: 14.0,
                  fontFamily: "Source Sans Pro",
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: i == selectedIndex
                    ? Color(int.parse(AppTheme.primaryColor))
                    : Color(int.parse(AppTheme.secondaryBackground)),
                foregroundColor: i == selectedIndex
                    ? Color(int.parse(AppTheme.primaryBackground))
                    : Color(int.parse(AppTheme.secondaryColor)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => onSelected(i),
              child: Text(labels[i]),
            ),
        ],
      ),
    );
  }
}
