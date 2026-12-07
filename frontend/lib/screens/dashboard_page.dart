import 'package:flutter/material.dart';

// core
import "../core/AppTheme.dart";
import "../core/UserSession.dart";

// screens
import "./login_page.dart";

// componetns
import "../components/donutChart.dart";
import "../components/rowButtons.dart";
import "../components/itemContainer.dart";

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreen();
}

class _DashboardScreen extends State<DashboardScreen> {
  int _consumptionEstimateLabel = 0;
  String _consumerLabel = "By Category";
  bool _loading = true;

  final List<String> labels = [
    "Currently",
    "Daily",
    "Weekly",
    "Monthly",
    "Yearly",
  ];

  final List<Color> palette = const [
    Color(0xFF4057FF),
    Color(0xFFE040FB),
    Color(0xFF7C4DFF),
    Color(0xFF9E9E9E), // color for "Others"
  ];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      await UserSession.loadItems();
    } catch (e) {
      // iwan ko lang din to ha
    }

    if (!mounted) return;
    setState(() => _loading = false);

    try {
      await UserSession.loadRates().timeout(const Duration(seconds: 5));
    } catch (e) {
      // iwan ko lang din to ha
    }

    if (!mounted) return;
    setState(() {});
  }

  // totals per category (or per item) from the user's items
  List<Map<String, dynamic>> get consumers {
    final grouped = <String, Map<String, dynamic>>{};

    for (final i in UserSession.items) {
      final name =
          (_consumerLabel == "By Category" ? i["category"] : i["name"])
              as String;
      final kwh = (i["dailyKwh"] as num).toDouble();

      grouped.putIfAbsent(
        name,
        () => {"name": name, "value": 0.0, "appliances": 0, "kwh": 0.0},
      );

      grouped[name]!["value"] += kwh;
      grouped[name]!["kwh"] += kwh;
      grouped[name]!["appliances"] += (i["quantity"] as num).toInt();
    }

    final list = grouped.values.toList();
    list.sort((a, b) => (b["value"] as double).compareTo(a["value"] as double));
    return list;
  }

  List<Map<String, dynamic>> get topConsumers {
    final shown = consumers.take(3).toList();
    final others = consumers
        .skip(3)
        .fold<double>(0, (sum, c) => sum + c["value"]);

    if (others > 0) {
      shown.add({"name": "Others", "value": others});
    }
    return shown;
  }

  // total kWh for the selected estimate button
  double get overallKwh {
    final daily = UserSession.items.fold<double>(
      0,
      (sum, i) => sum + (i["dailyKwh"] as num).toDouble(),
    );

    switch (_consumptionEstimateLabel) {
      case 2:
        return daily * 7;
      case 3:
        return daily * 30;
      case 4:
        return daily * 365;
      default:
        return daily; // Currently, Daily
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final hasItems = UserSession.items.isNotEmpty;

    return SingleChildScrollView(
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 20.0,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14.0,
                children: [
                  Text(
                    "Overall Consumption",
                    style: TextStyle(
                      fontSize: 24.0,
                      color: Color(int.parse(AppTheme.secondaryColor)),
                      fontFamily: "Source Sans Pro",
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 168.0,
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 16.0,
                    ),
                    decoration: BoxDecoration(
                      color: Color(int.parse(AppTheme.cardPrimaryBG)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "₱",
                          style: TextStyle(
                            fontSize: 64.0,
                            fontFamily: "Source Sans Pro",
                            fontWeight: FontWeight.w900,
                            color: Color(int.parse(AppTheme.primaryColor)),
                          ),
                        ),
                        Text(
                          UserSession.pesos(overallKwh),
                          style: TextStyle(
                            color: Color(int.parse(AppTheme.secondaryColor)),
                            fontSize: 36.0,
                            fontFamily: "Source Sans Pro",
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RowButton(
                    labels: labels,
                    selectedIndex: _consumptionEstimateLabel,
                    onSelected: (i) {
                      setState(() {
                        _consumptionEstimateLabel = i;
                      });
                    },
                  ),

                  // NEW: shows whether the rate is live or the fallback
                  Text(
                    UserSession.usingFallback
                        ? "Estimated rate ₱ ${UserSession.rate.toStringAsFixed(4)} / kWh (Meralco rates not loaded)"
                        : "₱ ${UserSession.rate.toStringAsFixed(4)} / kWh (Meralco ${UserSession.rateDate})",
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),

                  Text(
                    "Consumers",
                    style: TextStyle(
                      fontSize: 24.0,
                      color: Color(int.parse(AppTheme.secondaryColor)),
                      fontFamily: "Source Sans Pro",
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  if (!hasItems)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        color: Color(int.parse(AppTheme.cardPrimaryBG)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        spacing: 8.0,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 48,
                            color: Color(int.parse(AppTheme.primaryColor)),
                          ),
                          Text(
                            "No items yet",
                            style: TextStyle(
                              color: Color(int.parse(AppTheme.secondaryColor)),
                              fontSize: 18,
                              fontFamily: "Source Sans Pro",
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            "Add your appliances in Manage Items to see your consumption here.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(int.parse(AppTheme.secondaryColor)),
                              fontSize: 12,
                              fontFamily: "Source Sans Pro",
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Color(int.parse(AppTheme.cardPrimaryBG)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              DonutChart(
                                values: [
                                  for (final c in topConsumers)
                                    c["value"] as double,
                                ],
                                colors: [
                                  for (int i = 0; i < topConsumers.length; i++)
                                    palette[i],
                                ],
                              ),
                              Text(
                                "kWh",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontFamily: "Source Sans Pro",
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 10.0,
                            children: [
                              for (int i = 0; i < topConsumers.length; i++)
                                Row(
                                  spacing: 8.0,
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      color: palette[i],
                                    ),
                                    Text(
                                      topConsumers[i]["name"] as String,
                                      style: TextStyle(
                                        color: Color(
                                          int.parse(AppTheme.secondaryColor),
                                        ),
                                        fontSize: 12,
                                        fontFamily: "Source Sans Pro",
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Row(
                      spacing: 10.0,
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _consumerLabel == "By Category"
                                  ? Color(int.parse(AppTheme.primaryColor))
                                  : Color(
                                      int.parse(AppTheme.secondaryBackground),
                                    ),
                              foregroundColor: _consumerLabel == "By Category"
                                  ? Color(int.parse(AppTheme.primaryBackground))
                                  : Color(int.parse(AppTheme.secondaryColor)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadiusGeometry.circular(8),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _consumerLabel = "By Category";
                              });
                            },
                            child: Text(
                              "By Category",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontFamily: "Source Sans Pro",
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _consumerLabel == "By Items"
                                  ? Color(int.parse(AppTheme.primaryColor))
                                  : Color(
                                      int.parse(AppTheme.secondaryBackground),
                                    ),
                              foregroundColor: _consumerLabel == "By Items"
                                  ? Color(int.parse(AppTheme.primaryBackground))
                                  : Color(int.parse(AppTheme.secondaryColor)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadiusGeometry.circular(8),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _consumerLabel = "By Items";
                              });
                            },
                            child: Text(
                              "By Items",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontFamily: "Source Sans Pro",
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      spacing: 12.0,
                      children: [
                        for (final c in consumers)
                          ItemContainer(
                            name: c["name"] as String,
                            subtitle:
                                "${c["appliances"]} active appliances • ${(c["kwh"] as double).toStringAsFixed(2)} kWh",
                            price:
                                "₱ ${UserSession.pesos(c["value"] as double)}",
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
