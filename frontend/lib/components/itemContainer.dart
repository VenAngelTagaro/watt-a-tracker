import 'package:flutter/material.dart';

// core
import "../core/AppTheme.dart";

class ItemContainer extends StatelessWidget {
  final String name;
  final String subtitle;
  final String price;

  const ItemContainer({
    super.key,
    required this.name,
    required this.subtitle,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Color(int.parse(AppTheme.cardPrimaryBG)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4.0,
            children: [
              Text(
                name,
                style: TextStyle(
                  color: Color(int.parse(AppTheme.secondaryColor)),
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  fontFamily: "Source Sans Pro",
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontFamily: "Source Sans Pro",
                ),
              ),
            ],
          ),
          Text(
            price,
            style: TextStyle(
              color: Color(int.parse(AppTheme.primaryColor)),
              fontSize: 20,
              fontWeight: FontWeight.w900,
              fontFamily: "Source Sans Pro",
            ),
          ),
        ],
      ),
    );
  }
}
